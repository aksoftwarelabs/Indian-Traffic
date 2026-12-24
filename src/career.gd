extends RefCounted
var model=preload("res://src/service.gd").new()
var transfer=preload("res://src/transfer.gd").new()
var hall=preload("res://src/welfare.gd").new()
var lineup=preload("res://src/lineup.gd").new()
var enabled=false
var p={}
var q={}
var w={}
var idle=0.
var tick_time=0.
var since_save=0.
var strikes=0
var suspended=false
func reset():
	enabled=false
	p={}
	w={}
	q={}
	suspended=false
	tick_time=0.
	idle=0.
	since_save=0.
func enter(g):
	reset()
	enabled=true
	var f=g.Case.new()
	var path=g.path()
	if f.restore(path) and not f.s.career.is_empty():
		g.file.s=f.s
	elif FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak"):
		g.message("Save unreadable|सेव नहीं खुली","Both copies failed validation. Your files are unchanged. Try a different slot.|सेव की कॉपी नहीं खुली। फ़ाइलें सुरक्षित रखी हैं। दूसरा स्लॉट चुनें।",g.menu)
		return
	else:
		g.file.reset(1)
		g.file.s.career=model.profile(randi_range(1,99999999))
	g.spawn()
	p=g.file.s.career
	strikes=0
	if p.branch>=0:
		load_job(g,p.branch)
		g.checkpoint()
	roster(g)
func rank(g):return g.t(g.file.season.RANKS[p.rank])
func active_time():
	return "%dh %02dm"%[int(p.clock/3600.),int(p.clock/60.)%60]
func roster(g):
	if g.playing:g.checkpoint()
	g.clear("career")
	g.playing=false
	g.panel(-900,-600,3300,2100,"06141cef",0)
	g.panel(58,45,6,83,g.GOLD,1)
	g.label("SURYANAGAR    /    CAREER     •     "+str(g.slot),82,40,815,35,19,g.GOLD,true)
	g.label(rank(g)+"    /    "+g.t("Arjun Rana|अर्जुन राणा"),81,71,875,62,43,g.WHITE,true)
	g.btn("Backup|बैकअप",629,52,169,66,transfer.screen.bind(g))
	g.btn("Service book|सेवा रिकॉर्ड",815,52,234,66,book.bind(g))
	g.btn("Back|वापस",1066,52,151,66,g.menu)
	g.label(g.t("%d duties    •    %d XP    •    Trust %d    •    Integrity %d|%d ड्यूटी    •    %d XP    •    भरोसा %d    •    ईमानदारी %d")%[model.total(p),p.xp,p.trust,p.integrity],61,142,929,39,21)
	g.label(active_time(),1010,140,203,40,23,g.GOLD,true,true)
	for i in 6:
		var path=model.paths[i]
		var data=p.jobs[i]
		var x=60+i%3*393
		var y=203+int(i/3)*193
		var mission=model.generate(p,i)
		var b=g.btn("",x,y,371,171,select.bind(g,i))
		b.add_theme_stylebox_override("normal",g.skin("183440" if i==p.branch else "102632",11,path.color if i==p.branch else "284550"))
		g.panel(x+18,y+17,35,4,path.color,2)
		g.label("0"+str(i+1),x+297,y+11,53,38,21,path.color,true,true)
		g.label(path.name,x+18,y+34,341,42,27,g.WHITE,true)
		g.label(mission.title,x+18,y+79,334,38,19,g.FAINT)
		var text="LV %d   •   %03d   /   "%[model.level(data)+1,data.done]+g.t("Resume|जारी" if data.step>0 or data.seconds>0 else "Major case|बड़ा केस" if mission.major else "Start|शुरू")
		g.label(text,x+18,y+119,333,34,19,path.color,true)
	g.label("Switch branches without losing leads. A major assignment follows every five duties in a branch.|शाखा बदलने पर सुराग सुरक्षित रहेंगे। हर शाखा में पाँच ड्यूटी के बाद एक बड़ा केस मिलेगा।",63,599,1133,78,21,g.FAINT)
	if g.last_error!="":g.label(g.last_error,772,14,434,35,19,"ff9775")
func book(g):
	g.sheet("Service book|सेवा रिकॉर्ड","CAREER   /   "+rank(g),roster.bind(g))
	g.label(g.t("Active play   •   |सक्रिय खेल   •   ")+active_time()+"    /    100h",127,183,650,46,25,g.GOLD,true)
	g.panel(127,236,968,10,"213847")
	g.panel(127,236,clampf(968.*p.clock/360000.,0,968),10,g.GREEN)
	var msg=g.t("Highest rank • Keep serving|सबसे ऊँचा पद • ड्यूटी जारी है")
	if p.rank<5:
		msg=g.t("Next rank|अगला पद")+"  /  "+g.t(g.file.season.RANKS[p.rank+1])+"    •    %d/%d XP    •    %d/%d"%[p.xp,model.RANK_XP[p.rank+1],model.total(p),model.RANK_CASES[p.rank+1]]+g.t(" duties| ड्यूटी")
		msg+="\n"+g.t("Trust %d/%d      Integrity %d/%d|भरोसा %d/%d      ईमानदारी %d/%d")%[p.trust,60+p.rank*3,p.integrity,65+p.rank*4]
	g.label(msg,127,255,1002,92,21)
	g.label(g.t("Distinctions • Score 85+     /     Best streak %d|सम्मान • 85+ अंक     /     सबसे लंबी लड़ी %d")%p.best,127,353,996,42,22,g.GREEN,true)
	for i in 6:
		var data=p.jobs[i]
		var tier=model.level(data)
		var txt=g.t(model.paths[i].name)+"    "+str(data.stars)+("/"+str(model.STARS[tier+1]) if tier<5 else " +")
		g.label(txt,128+i%2*508,399+int(i/2)*46,495,46,19)
	g.btn("Last 12 reports|पिछली 12 रिपोर्ट",126,558,401,66,history.bind(g),true)
	g.label("Your service continues after 100h.|100 घंटे के बाद भी सेवा जारी रहेगी।",552,551,578,78,18,g.FAINT)
func history(g):
	g.sheet("Duty reports|ड्यूटी रिपोर्ट","SERVICE    /    12",book.bind(g))
	if p.history.is_empty():g.label("No reports yet.|अभी कोई रिपोर्ट नहीं।",126,192,996,74)
	for i in p.history.size():
		var row=p.history[i]
		var path=model.paths[row[0]]
		g.label(g.t(path.name)+"  #%d    •    %d/100    +%d XP"%[row[1],row[2],row[3]],127+int(i/6)*511,190+i%6*72,501,64,18,path.color)
func load_job(g,b):
	p.branch=b
	w=p.jobs[b]
	q=model.generate(p,b)
	g.district.weather(q.light)
	g.marker=""
	strikes=g.drive.strikes
func select(g,b):
	if b not in range(6):return
	if g.duty:
		g.duty=false
		g.traffic.reset(false)
	load_job(g,b)
	g.playing=true
	g.checkpoint()
	brief(g)
func destination():
	if q.is_empty():return ""
	if q.b==5 and w.step==3 and w.signal!=2:return ""
	return model.destination(q,w)
func title(g):
	var n="  /  %03d"%q.n
	return g.t(model.paths[q.b].name)+n
func text(g):
	if g.duty:return g.t(q.label)
	if q.b==5 and w.signal==2:return g.t("Find traveller|यात्री खोजें")+"  /  "+g.t(g.file.book.places[q.final_site][2])
	if destination()=="":return g.t("Open case file • Review|केस फ़ाइल • जाँचें")
	return ("SUV   /   " if q.b==3 else "")+g.t(g.file.book.places[destination()][2])
func brief(g):
	if q.is_empty():roster(g);return
	var path=model.paths[q.b]
	g.sheet(q.title,title(g)+("    •    "+g.t("MAJOR|विशेष") if q.major else ""),g.hud)
	g.label(path.brief,125,180,1017,100,22)
	var lead=g.t("Dispatch|कंट्रोल")+"   /   "+g.t(q.who)+"     •     "+text(g)
	if q.b==0:lead=g.t(q.label)+"   •   EW %d   /   NS %d"%q.quota
	g.label(lead,126,292,1002,56,20,g.GOLD,true)
	for i in mini(w.step,q.notes.size()):
		g.label("%02d   "%(i+1)+g.t(q.notes[i]),126,354+i*43,1008,42,19,g.WHITE)
	if q.b==5 and w.signal==2:g.label(hall.lead(g),126,485,1008,52,19,g.GREEN)
	if q.b==4 and w.step==2:g.label(g.t("Logged|दर्ज")+"    "+", ".join(w.tags),126,452,993,60,18,g.GREEN)
	g.btn("Branches|शाखाएँ",126,556,238,73,roster.bind(g))
	g.btn(("Hint • free|मुफ़्त मदद" if p.rank>0 and w.tips==0 else "Hint|मदद"),384,556,171,73,hint.bind(g))
	g.btn("Map|नक्शा",575,556,175,73,g.citymap)
	if destination()=="":
		g.btn("Review|जाँचें",772,556,348,73,review.bind(g),true)
	else:g.btn("Continue duty|ड्यूटी पर जाएँ",772,556,348,73,g.hud,true)
func hint(g):
	w.tips=mini(3,w.tips+1)
	g.checkpoint()
	g.message(g.t(q.title)+"    /    %d·3"%w.tips,model.paths[q.b].tips[w.tips-1],brief.bind(g))
func visit(g,id):
	if id!=destination() or id=="" or g.drive.riding or g.player.position.distance_to(g.loc(id))>=3.18:return
	g.marker=""
	if q.b==0:
		g.drive.reset(g)
		strikes=0
		g.duty=true
		g.traffic.reset(true)
		g.player.position=Vector3.ZERO
		g.avatar.rotation.y=0
		g.hud()
		return
	if q.b==3 and g.drive.car.root.position.distance_to(g.loc(id))>12:
		g.message(q.title,"Park the SUV within 12 m and approach on foot. The blue square marks the car.|SUV 12 मीटर के अंदर खड़ी करके पैदल आओ। नक्शे पर नीला चौकोर गाड़ी का है।",g.hud)
		return
	if q.b==4 and w.step==2:
		g.file.season.ops.shed.enter(g,self)
		return
	if q.b==5 and w.step==3:
		hall.enter(g)
		return
	var note=q.notes[w.step]
	w.step+=1
	g.checkpoint()
	g.message(g.file.book.places[id][2],note,brief.bind(g),"Duty file|ड्यूटी फ़ाइल")
func review(g):
	if destination()!="" or q.choices.is_empty():return
	if q.b==1:
		lineup.open(g)
		return
	g.sheet(q.label,title(g),brief.bind(g))
	for j in q.choices.size():
		var cap=g.t(q.choices[j])
		if q.b==5:cap+="     /     "+g.t(g.file.book.places[q.destinations[j]][2])
		g.btn(cap,127,202+j*88,992,73,resolve.bind(g,j,q.n))
	g.btn("Read notes|नोट्स देखें",127,562,412,62,brief.bind(g))
func resolve(g,index,n):
	if q.n!=n or destination()!="" or index not in range(q.choices.size()):return
	if index!=q.solution:
		fail_check(g)
		g.message("Review returned|फिर जाँचें",model.paths[q.b].tips[1],brief.bind(g))
		return
	if q.b==5:
		w.signal=2
		g.checkpoint()
		g.message(q.title,"Visit the stop. In the waiting hall, match the bag, ticket and counter. Ask what help the traveller wants.|सही पड़ाव के प्रतीक्षालय में बैग, टिकट और काउंटर मिलाओ। पूछो कि यात्री को क्या मदद चाहिए।",g.hud)
	else:finish(g)
func current(_s):return {"mode":"warehouse"}
func start(g):brief(g)
func fail_check(g):
	w.errors+=1
	g.checkpoint()
func order(g,axis):
	if q.b==0 and w.signal==0 and axis>=0:
		w.signal=1+axis
		if axis!=q.first:w.errors+=1
		g.checkpoint()
func signal_status(g):
	return g.t(q.label)+"    •    EW %d/%d      NS %d/%d"%[mini(g.traffic.passed[0],q.quota[0]),q.quota[0],mini(g.traffic.passed[1],q.quota[1]),q.quota[1]]
func traffic_complete(g):
	if g.traffic.passed[0]<q.quota[0] or g.traffic.passed[1]<q.quota[1]:return
	g.duty=false
	g.traffic.manual=false
	g.gesture=0
	w.step=1
	finish(g,100-3*maxi(0,g.traffic.stops-2)-maxi(0,int(g.traffic.elapsed)-29))
func finish(g,score=100):
	if q.b==5 and w.step!=4:return
	if q.b==4:
		if w.tags.size()!=q.targets.size():return
		w.step=q.places.size()
	var old=q
	var result=model.close_job(p,q,score)
	if result.is_empty():return
	load_job(g,old.b)
	g.checkpoint()
	g.sheet(old.title,"REPORT   /   %03d"%old.n+"     •     "+rank(g),g.hud)
	g.label("%d / 100      +%d XP"%[result.score,result.xp],127,187,1000,80,43,g.GOLD,true)
	g.label(old.final,127,278,998,108,24)
	var status=g.t("Promotion|पदोन्नति")+"   •   "+rank(g) if result.promoted else g.t("Mastery increased|दक्षता बढ़ी") if result.mastery else g.t("Distinction|सम्मान") if result.star else g.t("Report accepted|रिपोर्ट स्वीकार")
	g.label(status,127,397,970,65,26,g.GREEN,true)
	g.label(g.t("Next|अगली ड्यूटी")+"   •   "+g.t(q.title),127,465,1000,66,22,g.FAINT)
	g.btn("Branches|शाखाएँ",127,552,435,72,roster.bind(g))
	g.btn("Next duty|अगली ड्यूटी",593,552,523,72,brief.bind(g),true)
func activity():idle=0.
func tick(g,dt):
	if suspended or not enabled or q.is_empty() or not g.playing:return
	if g.drive.strikes>strikes:w.strikes+=g.drive.strikes-strikes
	strikes=g.drive.strikes
	if g.page not in ["play","drive","shed","shed_zoom","lineup","hall","statement"]:return
	idle+=dt
	if g.joy.length()>.1 or (g.page=="drive" and absf(g.drive.speed)>.25) or (g.page=="play" and not g.duty and g.player.velocity.length()>.65):idle=0.
	if idle>20.:return
	tick_time+=dt
	if tick_time>=1.0:
		tick_time-=1.
		p.clock+=1
		w.seconds+=1
		since_save+=1
		if since_save>=45:
			since_save=0.
			g.checkpoint()
