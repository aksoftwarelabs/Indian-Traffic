extends RefCounted
var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/night.json"))
const SITES=["eastgate","northtoll","westbay"]
var vans=[]
var models=[]
var selected=0
var enabled=false
func build(g):
	g.file.book.places.merge(data.sites)
	var m=g.district
	for i in 3:
		var n=m.group(g,Vector3([12.,17.5,31.][i],0,38.96))
		vans.append(n)
		for side in [-1,1]:
			for end in [-1,1]:
				m.piece(n,"c",Vector3(.821*side,.363,1.345*end),Vector3(.716,.25,.716),"131b24",Vector3(0,0,PI/2))
				m.piece(n,"c",Vector3(.959*side,.363,1.345*end),Vector3(.376,.025,.376),"9c9b8d",Vector3(0,0,PI/2))
			m.piece(n,"b",Vector3(side*.427,1.585,2.014),Vector3(.744,.558,.045),"24343b")
			m.piece(n,"b",Vector3(side*.789,.833,2.04),Vector3(.134,.434,.03),"a0321e")
			m.piece(n,"b",Vector3(side*.148,1.171,2.039),Vector3(.214,.059,.026),"282529")
		m.piece(n,"b",Vector3(0,1.008,0),Vector3(1.775,1.244,3.986),"e2e1d9")
		m.piece(n,"b",Vector3(0,1.743,.267),Vector3(1.754,.756,3.459),"dfded6")
		m.piece(n,"b",Vector3(0,1.686,-1.563),Vector3(1.69,.812,.262),"273849",Vector3(.42,0,0))
		m.piece(n,"b",Vector3(0,1.293,2.01),Vector3(.027,1.535,.036),"65665c")
		m.piece(n,"b",Vector3(0,.42,2.017),Vector3(1.836,.221,.183),"242b31")
		m.piece(n,"b",Vector3(0,.811,2.041),Vector3(.773,.202,.043),"e6b849")
		m.signboard(n,"SN-732",Vector3(0,.811,2.071),.177,"141c20")
		m.combine(n)
		var rails=m.group(n)
		for side in [-1,1]:
			m.piece(rails,"b",Vector3(side*.649,2.245,.248),Vector3(.092,.082,3.012),"182029")
			for k in [-1,1]:m.piece(rails,"b",Vector3(side*.649,2.165,.248+1.33*k),Vector3(.102,.141,.157),"182029")
		var patch=m.group(n)
		m.piece(patch,"b",Vector3(-.509,1.115,2.049),Vector3(.355,.212,.04),"ff9421",Vector3(0,0,-.15))
		var fill=OmniLight3D.new()
		n.add_child(fill)
		fill.position=Vector3(-.54,3.25,3.982)
		fill.omni_range=7.6
		fill.light_energy=2.3
		fill.light_color=Color("ffdcb1")
		models.append([rails,patch])
		n.visible=false
func reset(g):
	enabled=false
	for n in vans:n.visible=false
func pending(s):
	var out=[]
	if s.choice!=-1:return out
	for key in SITES:
		if key not in s.seen:out.append(key)
	if not out:out.append("depot")
	return out
func title(g):
	enabled=true
	g.sheet(data.title,"NIGHT PATROL   /   42     •     "+str(g.slot),g.menu)
	g.label(data.brief,128,182,989,189,23)
	g.label("Separate save. Hold Drive and steer with the other thumb. Brake, then exit near a booth. Find the SUV by its blue map marker.|अलग सेव। ड्राइव दबाएँ और दूसरे अंगूठे से मोड़ें। बूथ के पास ब्रेक लगाकर उतरें। नक्शे पर नीला निशान SUV का है।",128,377,986,107,20,g.GOLD)
	g.btn("New patrol|नई गश्त",127,524,457,75,begin.bind(g,false),true)
	var trial=g.Case.new()
	if trial.restore(g.path()) and not trial.s.night.is_empty():g.btn("Resume patrol|गश्त जारी रखें",619,524,468,75,begin.bind(g,true))
func begin(g,resume):
	enabled=true
	if resume:
		if not g.file.restore(g.path()):return
	else:
		g.file.reset(1)
		g.file.s.night={"variant":randi_range(0,2),"seen":[],"views":[],"errors":0,"hints":0,"proved":false,"choice":-1,"stops":0}
		g.drive.strikes=0
		g.checkpoint()
	g.spawn()
	var s=g.file.s.night
	g.drive.strikes=s.stops
	g.district.weather(2)
	arrange(s.variant)
	g.player.position=g.drive.car.root.position+Vector3(0,.02,1.8)
	g.hud()
	g.drive.board(g)
func arrange(variant):
	for j in 3:
		vans[j].visible=true
		models[j][0].visible=j!=(variant+1)%3
		models[j][1].visible=j!=(variant+2)%3
func valid(s):
	if s.is_empty():return true
	for k in ["variant","errors","hints","choice","stops"]:
		var v=s.get(k)
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or int(v)!=v:return false
		s[k]=int(v)
	if s.variant not in range(3) or s.hints not in range(4) or s.choice not in [-1,0,1] or s.errors<0 or s.stops<0:return false
	if typeof(s.get("proved"))!=TYPE_BOOL or typeof(s.get("seen"))!=TYPE_ARRAY or typeof(s.get("views"))!=TYPE_ARRAY:return false
	for id in s.seen:
		if id not in SITES or s.seen.count(id)>1:return false
	for v in s.views:
		if typeof(v)!=TYPE_STRING or v not in ["0","1","2"] or s.views.count(v)>1:return false
	if s.views.size()>0 and s.seen.size()!=3:return false
	if s.proved and s.views.size()!=3:return false
	return s.choice==-1 or s.proved
func visit(g,id):
	var s=g.file.s.night
	if id not in pending(s):return
	if id=="depot":
		if s.proved:decide(g)
		else:inspect(g,0)
		return
	if g.marker==id:g.marker=""
	s.seen.append(id)
	g.checkpoint()
	g.message(data.sites[id][2],data.records[SITES.find(id)],g.hud,"Continue patrol|गश्त जारी रखें")
func notes(g):
	var s=g.file.s.night
	if s.choice!=-1:
		g.message(data.title,g.t(data.endings[s.choice])+"\n\n"+g.t("Rating|रेटिंग")+"    %d / 100"%g.file.s.xp,g.hud)
		return
	g.sheet(data.title,"NIGHT PATROL    /    42",g.hud)
	for i in 3:
		var text=data.records[i] if SITES[i] in s.seen else data.sites[SITES[i]][2]
		g.label(text,128,187+i*111,988,105,21,g.WHITE if SITES[i] in s.seen else g.GOLD)
	g.btn("Hint|मदद",128,542,282,69,hint.bind(g))
	g.btn("Map|नक्शा",446,542,302,69,g.citymap)
	g.btn("Patrol|गश्त",783,542,324,69,g.hud,true)
func hint(g):
	var s=g.file.s.night
	s.hints=mini(3,s.hints+1)
	g.checkpoint()
	g.message(data.title,data.tips[s.hints-1],notes.bind(g))
func inspect(g,j,roof=false):
	var s=g.file.s.night
	if s.seen.size()!=3 or s.choice!=-1:return
	selected=j
	if str(j) not in s.views:
		s.views.append(str(j))
		g.checkpoint()
	g.clear("van")
	g.avatar.visible=false
	g.drive.car.root.visible=false
	var n=vans[j]
	g.cam.fov=47
	g.cam.position=n.position+(Vector3(1.66,5.39,3.44) if roof else Vector3(.96,2.54,5.79))
	g.cam.look_at(n.position+Vector3(0,1.402,.63 if roof else 1.71))
	g.panel(-900,-900,3200,980,"071721fa",0)
	g.panel(-900,517,3200,1300,"071721fa",0)
	g.label("SOUTH   /   0"+str(j+1),51,14,692,51,26,g.GOLD,true)
	g.btn("Back|वापस",1060,11,161,57,g.hud)
	g.label("Inspect all three. Identify the van that carried the boxes.|तीनों देखो। डिब्बे ले जाने वाली वैन चुनो।",48,529,1168,62,23)
	for k in 3:g.btn("0"+str(k+1),48+k*107,610,94,73,inspect.bind(g,k),k==j)
	g.btn("Rear|पीछे" if roof else "Roof|छत",381,610,221,73,inspect.bind(g,j,not roof))
	g.btn("Notes|नोट्स",618,610,196,73,notes.bind(g))
	if s.views.size()==3:g.btn("Check this van|यही वैन जाँचें",832,610,374,73,proof.bind(g,j,""),true)
func proof(g,j,pair):
	g.sheet("Support the search|जाँच का आधार","SOUTH   /   0"+str(j+1),inspect.bind(g,j))
	g.label("Select two records that jointly distinguish this van.|ऐसे दो रिकॉर्ड चुनें जिनसे इस वैन की अलग पहचान होती है।",127,174,990,88,23)
	for i in 3:
		var key=str(i)
		var next=pair.replace(key,"") if key in pair else (pair+key).right(2)
		g.btn(data.sources[i],128,270+i*79,947,68,proof.bind(g,j,next),key in pair)
	if pair.length()==2:g.btn("Submit|भेजें",128,540,522,76,review.bind(g,j,pair),true)
func supported(j,pair):
	if j not in range(3) or pair not in ["12","21"]:return false
	return models[j][0].visible and models[j][1].visible
func review(g,j,pair):
	var s=g.file.s.night
	if s.views.size()!=3 or s.proved:return
	if not supported(j,pair):
		s.errors+=1
		g.checkpoint()
		g.message("Review returned|फिर जाँचें","The van and these two sources do not agree on both details.|वैन और दोनों रिकॉर्ड से दोनों निशान साबित नहीं होते।",inspect.bind(g,j))
		return
	s.proved=true
	g.checkpoint()
	decide(g)
func decide(g):
	g.sheet("Six seals intact|छह सील सही हैं","22:58    /    SOUTH",g.hud)
	g.label("Malik witnesses the recovery. Seals 91–96 match. The booking clerk demands an arrest. No one identified the driver. What do you record?|मलिक के सामने बरामदगी हुई। सील 91–96 मिलीं। क्लर्क गिरफ़्तारी चाहता है। किसी ने चालक को नहीं पहचाना। क्या दर्ज करोगे?",127,187,991,185,25)
	for i in 2:g.btn(data.choices[i],127,392+102*i,999,81,finish.bind(g,i))
func finish(g,i):
	var s=g.file.s.night
	if not s.proved or s.choice!=-1 or i not in [0,1]:return
	g.marker=""
	s.choice=i
	g.file.s.xp=maxi(0,100-s.errors*7-s.hints*3-g.drive.strikes*4-(38 if i==0 else 0))
	g.checkpoint()
	notes(g)
