extends RefCounted
# Draw a unique intersection of two independent observations. Never persist a guessed answer.
var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/relief.json"))
func active(s):
	return s.phase==6 and not s.relief.is_empty() and s.relief.stage<3
func start(s,number):
	if s.phase!=6 or active(s) or (not s.property.is_empty() and not s.property.done):return false
	s.relief={"number":posmod(number,1000000),"stage":0,"seen":[],"hints":0,"errors":0,"replay":not s.relief.is_empty()}
	return true
func manifest(r):
	var rng=RandomNumberGenerator.new()
	rng.seed=int(r.number)
	var route=rng.randi_range(0,2)
	var emblem=rng.randi_range(0,3)
	var minute=rng.randi_range(11,44)
	var lag=rng.randi_range(3,9)
	var seal=rng.randi_range(140,878)
	var other=posmod(route+rng.randi_range(1,2),3)
	var rows=[]
	for i in 3:
		if i==route:rows.append([emblem,minute])
		elif i==other:rows.append([emblem,minute+rng.randi_range(3,10)])
		else:rows.append([posmod(emblem+rng.randi_range(1,3),4),minute])
	var first=rng.randi_range(0,2)
	var bags=[seal,seal+10,seal+1]
	for k in first:bags.push_back(bags.pop_front())
	return {"rows":rows,"minute":minute,"mark":emblem,"lag":lag,"seal":seal,"bags":bags}
func matches(m,i):
	return i in range(3) and m.rows[i]==[m.mark,m.minute]
func destination(r):
	var m=manifest(r)
	for i in 3:
		if matches(m,i):return data.routes[i]
	return ""
func pending(r):
	if r.stage==1:return [destination(r)]
	var sites=[]
	if r.stage==0:
		for key in data.sites:
			if key not in r.seen:sites.append(key)
	return sites
func visit(r,key):
	if key not in pending(r):return false
	if r.stage==1:r.stage=2
	else:r.seen.append(key)
	return true
func valid(r):
	if r.is_empty():return true
	for key in ["stage","number","hints","errors"]:
		var v=r.get(key)
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or int(v)!=v or v<0:return false
		r[key]=int(v)
	if r.stage>3 or r.number>=1000000 or r.hints>3 or typeof(r.get("replay"))!=TYPE_BOOL:return false
	if typeof(r.get("seen"))!=TYPE_ARRAY:return false
	for key in r.seen:
		if key not in data.sites or r.seen.count(key)!=1:return false
	return r.stage==0 or r.seen.size()==3
func select(s,i):
	if not active(s) or i not in range(3):return false
	var r=s.relief
	if r.seen.size()!=3 or not r.stage in [0,2]:return false
	var m=manifest(r)
	var ok=matches(m,i) if r.stage==0 else m.bags[i]==m.seal
	if not ok:
		r.errors+=1
		if not r.replay and r.errors==1:s.trust=maxi(0,s.trust-3)
		return false
	r.stage+=1
	if r.stage==3 and not r.replay:
		s.xp+=maxi(10,55-r.hints*5-r.errors*10)
		s.trust=mini(100,s.trust+4)
	return true
func begin(g):
	if start(g.file.s,randi()):
		g.marker=""
		g.checkpoint()
		g.sound.play("radio")
		g.hud()
func screen(g):
	var s=g.file.s
	var r=s.relief
	g.sheet(data.title,"RADIO   /   17-C",g.hud)
	if r.is_empty() or r.stage==3:
		g.label(data.brief if r.is_empty() else data.ending,127,181,994,217,25)
		if not r.is_empty():g.label(g.t("Replay • new route, no extra XP|दोबारा जाँच • नया रास्ता, अतिरिक्त XP नहीं")+"     /     "+g.t("Errors|गलतियाँ")+"  "+str(r.errors),127,406,982,69,20,g.GOLD)
		g.btn("Accept call|कॉल लें" if r.is_empty() else "Replay case|दोबारा जाँचें",127,511,493,76,begin.bind(g),true)
		return
	var m=manifest(r)
	var seal=g.t("Dispatch • Family list, bag R-%d. The scanner pairs the packet with a van at the exit.|डिस्पैच • परिवार सूची, थैली R-%d। स्कैनर निकास पर पैकेट को वैन से जोड़ता है।")%m.seal
	var film=g.t("Exit scan • R-%d at 16:%02d on the camera. Van emblem  /  |निकास स्कैन • R-%d कैमरे पर 16:%02d। वैन का चिह्न  /  ")%[m.seal,m.minute+m.lag]+g.t(data.marks[m.mark])
	var log=g.t("Clock audit • Camera runs %d minutes fast. Manifest uses actual time.|समय जाँच • कैमरा %d मिनट आगे है। रजिस्टर में सही समय है।")%m.lag
	for j in 3:
		var id=data.sites[j]
		var text=[seal,film,log][j] if id in r.seen else g.t("Visit   /   |जाएँ   /   ")+g.t(g.file.book.places[id][2])
		g.label(text,128,176+68*j,997,65,20,g.WHITE if id in r.seen else g.GOLD)
	if r.stage==2:
		g.label("Which sealed bag matches the dispatch slip?|पर्ची से कौन सी थैली मिलती है?",127,389,990,64,22,g.GOLD)
		for j in 3:g.btn("R-%d"%m.bags[j],127+333*j,464,317,76,answer.bind(g,j))
	elif r.stage==1:
		g.label(g.t("Check the receiving desk   /   |प्राप्ति डेस्क जाँचें   /   ")+g.t(g.file.book.places[destination(r)][2]),127,397,983,81,24,g.GREEN)
	elif r.seen.size()==3:
		g.label("Select the van that carried the packet|पैकेट ले जाने वाली वैन चुनें",127,381,981,59,22,g.GOLD)
		for j in 3:
			var row=m.rows[j]
			g.btn(g.t(data.routeNames[j])+"\n16:%02d   •   "%row[1]+g.t(data.marks[row[0]]),127+j*333,447,317,91,answer.bind(g,j),false,20)
		g.btn(g.t("Hint|मदद")+"  %d/3"%r.hints,127,560,272,64,hint.bind(g))
	g.btn("Go to district|इलाके में जाएँ",722,560,390,64,g.hud,true)
func answer(g,j):
	if select(g.file.s,j):
		g.checkpoint()
		screen(g)
	else:
		g.checkpoint()
		g.message("Check the record|रिकॉर्ड जाँचें","One detail does not match. No packet was released. Compare both the scan and the dispatch entry.|एक बात नहीं मिली। कोई पैकेट नहीं दिया गया। स्कैन और डिस्पैच दोनों मिलाएँ।",screen.bind(g))
func hint(g):
	var r=g.file.s.relief
	r.hints=mini(3,r.hints+1)
	g.checkpoint()
	g.message("Field guidance|सुझाव",data.tips[r.hints-1],screen.bind(g))
