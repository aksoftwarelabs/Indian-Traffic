extends RefCounted
# Each episode persists only discoveries, its position in the review and ethical decisions.
var ops=preload("res://src/operations.gd").new()
var episodes=JSON.parse_string(FileAccess.get_file_as_string("res://data/season.json"))
const RANKS=["Constable|सिपाही","Head Constable|मुख्य सिपाही","ASI|एएसआई","SI|एसआई","Inspector|निरीक्षक","ACP|एसीपी"]
const VERDICTS=[
	"Failed investigation|जाँच असफल",
	"Incomplete justice|अधूरा इंसाफ़",
	"Complete justice|पूरा इंसाफ़"]
const OUTCOMES=[
	"The review falls apart. Witnesses withdraw after the leaks. Kapoor walks out. At the station, Naina waits with the only surviving copy of the first slip.|जानकारी लीक होने पर गवाह पीछे हटे। जाँच टूट गई। कपूर बाहर आ गया। थाने में नैना पहली पर्ची की अकेली बची कॉपी लेकर इंतज़ार कर रही है।",
	"The deputy is held responsible for the orders. The financial case against Kapoor remains open. Om mails a fresh ledger to the next review.|गलत आदेशों की ज़िम्मेदारी डिप्टी पर तय हुई। कपूर के खिलाफ़ पैसों की जाँच जारी है। ओम ने अगली समीक्षा के लिए नई बही भेजी।",
	"Om and the gatekeeper testify. The review upholds the case against both Kapoor and the deputy. At dawn Naina brings twelve riders to the station. This time they arrive on their own bikes.|ओम और चौकीदार गवाही देते हैं। कपूर और डिप्टी दोनों के खिलाफ़ मामला कायम रहा। सुबह नैना के साथ बारह लोग थाने आते हैं। इस बार अपनी बाइकों पर।"]
func valid(v):
	if v.is_empty():return true
	for key in ["i","stage","hints","mistakes","decisions","found","reports"]:
		if not v.has(key):return false
		if key in ["decisions","found","reports"]:
			if typeof(v[key])!=TYPE_ARRAY:return false
		else:
			if typeof(v[key]) not in [TYPE_INT,TYPE_FLOAT] or int(v[key])!=v[key] or v[key]<0:return false
			v[key]=int(v[key])
	if v.i>=episodes.size() or v.stage>4 or v.hints>3 or not ops.valid(v):return false
	var ep=episodes[v.i]
	var seen=[]
	for id in v.found:
		if typeof(id)!=TYPE_STRING or id in seen or id not in ep.leads.map(func(row):return row[0]):return false
		seen.append(id)
	if v.stage!=0 and seen.size()!=ep.leads.size():return false
	if v.stage==1 and ep.choice==null:return false
	if v.reports.size()!=v.i+int(v.stage in [1,2]):return false
	for j in v.reports.size():
		if v.reports[j]!=episodes[j].pair:return false
	var count=0
	for j in v.i+int(v.stage==2):
		if episodes[j].choice!=null:count+=1
	for d in v.decisions:
		if typeof(d)!=TYPE_BOOL:return false
	return count==v.decisions.size()
func current(s):
	return episodes[s.season.i]
func complete(s):
	return not s.season.is_empty() and s.season.stage==2 and s.season.i==episodes.size()-1
func next(s):
	if s.phase!=6 or complete(s):return false
	var old=s.season
	if not old.is_empty() and old.stage!=2:return false
	s.season={"i":old.get("i",-1)+1,"stage":0,"steps":[],"hints":0,"mistakes":0,"found":[],"reports":old.get("reports",[]),"decisions":old.get("decisions",[])}
	return true
func pending(s):
	var out=[]
	if ops.active(s):return [ops.site(s)]
	if not s.season.is_empty() and s.season.stage==0:
		for lead in current(s).leads:
			if lead[0] not in s.season.found:out.append(lead[0])
	return out
func discover(s,id):
	if ops.active(s) or id not in pending(s):return false
	s.season.found.append(id)
	return true
func rank(s):
	var done=1 if s.phase==6 else 0
	if not s.season.is_empty():done+=s.season.i+int(s.season.stage==2)
	var level=0
	while level<5 and done>=(level+1)*2 and s.xp>=110*(level+1) and s.integrity>=62+level*6 and s.accuracy>=55+level*6 and s.trust>=55+level*4:
		level+=1
	return RANKS[level]
func verdict(s):
	return 0 if s.season.decisions.count(false)>=3 or s.integrity<60 else 2 if s.season.decisions.count(false)==0 and s.integrity>=85 and s.accuracy>=70 else 1
func solve(s,input):
	if s.season.is_empty() or s.season.stage!=0 or not pending(s).is_empty():return false
	var ep=current(s)
	var answer=ep.answer if typeof(ep.answer)==TYPE_STRING else str(ep.answer[0]) if typeof(ep.answer[0])==TYPE_STRING else str(int(ep.answer[0]))
	var ok=input==answer
	if answer in ["AC","BC","AB"] and input==answer.reverse():ok=true
	if not ok:
		s.season.mistakes+=1
		s.accuracy=maxi(0,s.accuracy-6)
		s.faults+=1
		return false
	s.season.stage=4
	return true
func cite(s,pair):
	if s.season.is_empty() or s.season.stage!=3:return false
	var ep=current(s)
	if pair!=ep.pair and pair!=ep.pair.reverse():
		s.season.mistakes+=1
		s.accuracy=maxi(0,s.accuracy-4)
		s.faults+=1
		return false
	s.season.reports.append(ep.pair)
	s.season.stage=1 if ep.choice!=null else 2
	s.xp+=maxi(30,85-s.season.hints*5-s.season.mistakes*10)
	s.accuracy=mini(100,s.accuracy+2)
	return true
func decide(s,index):
	if s.season.is_empty() or s.season.stage!=1 or index not in [0,1]:return false
	var safe=index==current(s).choice[0]
	s.season.decisions.append(safe)
	s.trust=clampi(s.trust+(4 if safe else -12),0,100)
	s.integrity=clampi(s.integrity+(2 if safe else -12),0,100)
	s.season.stage=2
	return true

func launch(g):
	if next(g.file.s):
		g.checkpoint()
		g.district.weather(current(g.file.s).light)
		g.sound.play("radio")
	open(g)
func inspect(g,id):
	if ops.active(g.file.s):
		ops.enter(g,id)
		return
	var lines=current(g.file.s).get("interviews",{}).get(id,[])
	if lines.is_empty():collect(g,id);return
	g.portrait(id,lines[0])
	for i in 2:g.btn(lines[1+i*2],68+i*582,606,564,71,reply.bind(g,id,lines[2+i*2]),false,19)
func reply(g,id,line):
	g.portrait(id,line)
	g.btn("Record statement|बयान दर्ज करें",68,606,501,71,collect.bind(g,id),true)
func collect(g,id):
	if discover(g.file.s,id):
		g.checkpoint()
		for lead in current(g.file.s).leads:
			if lead[0]==id:
				g.message(g.file.book.places[id][2],lead[1],open.bind(g),"Review leads|सुराग देखें")
func open(g):
	var s=g.file.s
	var v=s.season
	if v.is_empty():launch(g);return
	var ep=current(s)
	if v.stage==4:ops.start(g);return
	if v.stage==3:hearing(g,"");return
	g.sheet(ep.title,"%02d     /     "%(v.i+2)+ep.date+"     •     "+g.t(rank(s)),g.hud)
	if v.stage==1:
		g.label(ep.choice[1],126,202,977,145,25)
		for j in 2:g.btn(ep.choice[j+2],126,380+j*96,996,75,choose.bind(g,j))
		return
	if v.stage==2 and g.practice:
		g.label(ep.ending,126,187,977,194,24)
		g.label(g.t("Practice completed • Corrections %d   /   Hints %d|अभ्यास पूरा • सुधार %d   /   मदद %d")%[v.mistakes,v.hints],126,404,995,70,23,g.GOLD)
		g.btn("Chapter select|अध्याय चुनें",126,527,469,76,chapters.bind(g),true)
		g.btn("Title screen|मुख्य मेन्यू",628,527,472,76,g.menu)
		return
	if v.stage==2:
		g.label(ep.ending,126,175,995,148,23)
		if complete(s):
			var result=verdict(s)
			g.label(VERDICTS[result],126,331,981,58,33,g.GOLD,true)
			g.label(OUTCOMES[result],126,395,988,139,22)
			g.btn("After the review|समीक्षा के बाद",126,553,389,68,ops.hearing.epilogue.bind(g),true)
			g.btn("Patrol|गश्त करें",541,553,276,68,g.hud)
		else:
			if ep.choice!=null:g.label("Protected record • Trust +4|सुरक्षित रिकॉर्ड • भरोसा +4" if v.decisions.back() else "Department warning • Trust and integrity −12|विभागीय चेतावनी • भरोसा और ईमानदारी −12",126,339,987,63,21,g.GOLD)
			g.label(g.stats(),126,409,978,92,20,g.FAINT)
			g.btn("Next chapter|अगला अध्याय",126,535,390,74,launch.bind(g),true)
			g.btn("Patrol|गश्त करें",539,535,306,74,g.hud)
		g.btn("Reports|रिपोर्ट",866,551,237,66,report.bind(g,v.i))
		return
	g.label(ep.intro,126,172,1006,105,21)
	for j in ep.leads.size():
		var lead=ep.leads[j]
		var got=lead[0] in v.found
		var y=284+j*83
		g.panel(126,y,1006,76,"172f3c")
		g.label("ABC"[j]+"    "+g.t(g.file.book.places[lead[0]][2]),140,y+2,244,71,18,g.GREEN if got else g.GOLD)
		g.label(lead[1] if got else "Visit this location|यहाँ जाकर पता करें",393,y,721,76,18,g.WHITE if got else g.FAINT)
	if pending(s).is_empty():g.btn("Review findings|नतीजा दें",126,554,383,71,puzzle.bind(g,""),true)
	else:g.btn("Go to district|इलाके में जाएँ",126,554,383,71,g.hud,true)
	g.btn(g.t("Hint|मदद")+"   %d / 3"%v.hints,532,554,256,71,guide.bind(g))
	if v.i>0 and not g.practice:g.btn("Reports|रिपोर्ट",807,554,302,71,report.bind(g,v.i-1))
	else:g.btn("Map|नक्शा",807,554,302,71,g.citymap)
func guide(g):
	var s=g.file.s
	var v=s.season
	var todo=pending(s)
	var note=""
	if not todo.is_empty():
		note=g.t("Next unvisited lead|अगला सुराग")+"   •   "+g.t(g.file.book.places[todo[0]][2])+"\n"+g.t("Follow the gold ring on the map. You can visit leads in any order.|नक्शे का सुनहरा निशान देखो। किसी भी क्रम में सुराग देख सकते हो।")
	else:
		v.hints=mini(3,v.hints+1)
		note=g.t(current(s).tips[v.hints-1])+"\n\n"+g.t("Each new hint costs 5 XP.|हर नए सुझाव पर 5 XP कम।")
		g.checkpoint()
	g.message("Field guidance|सुझाव",note,open.bind(g))
func puzzle(g,entry):
	var ep=current(g.file.s)
	var a=ep.answer
	g.sheet("Review findings|नतीजा दें",g.t(ep.title),open.bind(g))
	g.label(ep.question,126,178,1006,76,24,g.GOLD)
	if typeof(a)==TYPE_ARRAY and typeof(a[0])!=TYPE_STRING:
		for j in 3:g.btn(a[j+1],126,276+j*92,972,76,submit.bind(g,str(j)))
	else:
		var number=typeof(a)==TYPE_STRING
		var count=a.length() if number else a[0].length()
		g.label(entry+"  _".repeat(count-entry.length()),130,261,962,72,36,g.GREEN,true)
		var keys="1234567890" if number else "ABC"
		for j in keys.length():
			var key=keys[j]
			var can=entry.length()<count and (number or not key in entry)
			var b=g.btn(key,128+(j%5)*142,348+int(j/5)*83,129,70,puzzle.bind(g,entry+key))
			b.disabled=not can
		g.btn("Reset|मिटाएँ",860,348,238,70,puzzle.bind(g,""))
		if entry.length()==count:g.btn("Submit|भेजें",860,431,238,70,submit.bind(g,entry),true)
	g.btn("Hint|मदद",126,565,222,62,guide.bind(g))
	g.btn("Read evidence|सबूत पढ़ें",367,565,304,62,open.bind(g))
func submit(g,entry):
	var ok=solve(g.file.s,entry)
	g.checkpoint()
	if ok:
		g.marker=""
		ops.start(g)
	else:g.message("Check your reasoning|फिर से जाँचें","The records do not support this conclusion. Accuracy −6. Re-read the three statements or request a hint.|रिकॉर्ड से इस नतीजे की पुष्टि नहीं हुई। सटीकता −6। तीनों बयान फिर पढ़ो या मदद लो।",open.bind(g))
func choose(g,index):
	if decide(g.file.s,index):g.checkpoint()
	open(g)


func hearing(g,selected):
	var s=g.file.s
	var ep=current(s)
	g.sheet("Cite two exhibits|दो सबूत चुनें",g.t(ep.title)+"    /    "+g.t(ep.source),g.hud)
	g.label(ep.challenge,126,170,1012,81,21,g.GOLD)
	for j in 4:
		var id="ABCD"[j]
		var y=260+j*73
		var text=ep.record if j==3 else ep.leads[j][1]
		g.btn(id,126,y,70,66,mark.bind(g,selected,id),id in selected)
		g.label(text,213,y-1,917,69,18)
	g.btn("Guidance|सुझाव",126,569,255,61,proof_tip.bind(g))
	if selected.length()==2:g.btn("File proof|सबूत जमा करें",770,569,352,61,file_proof.bind(g,selected),true)
func mark(g,selected,id):
	if id in selected:selected=selected.replace(id,"")
	elif selected.length()<2:selected+=id
	else:selected=selected.right(1)+id
	hearing(g,selected)
func proof_tip(g):
	var s=g.file.s
	var v=s.season
	var ep=current(s)
	v.hints=mini(3,v.hints+1)
	g.checkpoint()
	var tip=["Split the question into two claims. Pick one source for each. Tap the letters to mark them.|सवाल के दो हिस्से करो। दोनों के लिए एक-एक रिकॉर्ड चुनो। अक्षर दबाकर निशान लगाओ।","A name, a time and an action are different claims. Compare the original record with an independent check.|नाम, समय और काम अलग बातें हैं। मूल रिकॉर्ड से अलग पुष्टि मिलाओ।","Read exhibit %s first. Which fact in the question still needs support?|पहले सबूत %s पढ़ो। सवाल की किस बात के लिए अब भी सबूत चाहिए?"][v.hints-1]
	tip=g.t(tip)
	if v.hints==3:tip=tip%ep.pair[0]
	g.message("Cross-check|मिलान",tip,open.bind(g))
func file_proof(g,pair):
	var s=g.file.s
	var ok=cite(s,pair)
	g.checkpoint()
	if not ok:
		g.message("Returned by review|फ़ाइल वापस","The two records do not substantiate both claims. Accuracy −4. Check what each source directly establishes.|दोनों रिकॉर्ड से दोनों बातें साबित नहीं हुईं। सटीकता −4। देखो हर रिकॉर्ड से सीधे क्या पता चलता है।",open.bind(g))
		return
	g.message("Exhibits accepted|सबूत मंज़ूर",current(s).reason,open.bind(g))
func chapters(g):
	g.sheet("Chapter select|अध्याय चुनें","PRACTICE    /    "+g.t("Independent of story saves • Spoilers|कहानी से अलग अभ्यास • आगे की कहानी दिखेगी"),g.menu)
	for i in 11:
		var x=126+511*(i%2)
		var y=185+int(i/2)*74
		g.btn("%02d    "%(i+2)+g.t(episodes[i].title),x,y,487,63,practice.bind(g,i),false,20)
	g.label("No saves or career XP|अभ्यास में सेव या करियर XP नहीं",644,559,480,63,19,g.GOLD,true,true)
func practice(g,i):
	if i not in range(episodes.size()):return
	g.practice=true
	g.special=false
	g.file.reset(1)
	var s=g.file.s
	s.phase=6
	s.season={"i":i,"stage":0,"steps":[],"hints":0,"mistakes":0,"found":[],"reports":[],"decisions":[]}
	g.spawn()
	g.playing=true
	g.district.weather(current(s).light)
	open(g)
func report(g,i):
	var ep=episodes[i]
	var reports=g.file.s.season.reports
	g.sheet(ep.title,"REPORT   /   %02d    •    "%(i+2)+ep.date,open.bind(g))
	g.label(ep.challenge,126,170,990,78,20,g.GOLD)
	for k in 2:
		var id=reports[i][k]
		var j="ABCD".find(id)
		var source=ep.source if j==3 else g.file.book.places[ep.leads[j][0]][2]
		var text=ep.record if j==3 else ep.leads[j][1]
		g.label(id+"     /     "+g.t(source),126,247+k*96,997,32,18,g.GREEN,true)
		g.label(text,126,277+k*96,997,67,18)
	g.label(ep.reason,126,450,994,99,20)
	if i>0:g.btn("Previous|पिछली",126,565,236,62,report.bind(g,i-1))
	if i<reports.size()-1:g.btn("Next|अगली",861,565,236,62,report.bind(g,i+1))
