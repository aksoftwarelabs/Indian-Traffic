extends RefCounted
const Shed=preload("res://src/shed.gd")
const Interview=preload("res://src/hearing.gd")
const Rhythm=preload("res://src/chimes.gd")
var rows=JSON.parse_string(FileAccess.get_file_as_string("res://data/operations.json"))
var shed=Shed.new()
var hearing=Interview.new()
var chimes=Rhythm.new()
var picked=[-1,-1]
var selected=-1
var listened=[]
func current(s):return rows[s.season.i]
func active(s):
	return not s.season.is_empty() and s.season.stage==4
func site(s):
	if current(s).mode=="escort" and "aboard" in s.season.steps:return "clinic"
	return current(s).site
func valid(v):
	if not v.has("steps"):v.steps=[]
	if typeof(v.steps)!=TYPE_ARRAY:return false
	if v.stage!=4:return v.steps.is_empty()
	var row=rows[v.i]
	var t=v.steps
	match row.mode:
		"warehouse":
			if t.size()>=5:return false
			for key in t:
				if typeof(key)!=TYPE_STRING or key not in Shed.TARGET or t.count(key)!=1:return false
			return true
		"escort":return t.is_empty() or t==["aboard"] or t==["aboard","seen"]
		"witness":
			if t.size()>=row.rounds.size():return false
			for i in t.size():
				if t[i]!=str(i):return false
			return true
	return t.is_empty()
func start(g):
	var s=g.file.s
	if not active(s):return
	var op=current(s)
	var dest=site(s)
	var note=op.brief
	if dest=="clinic":
		if op.mode=="escort":note="Om is aboard. Stop near Admissions, get out and sign the handover. Keep the beacon off.|ओम गाड़ी में है। भर्ती कक्ष के पास रुको, उतरकर सुपुर्दगी दो। बीकन बंद रखो।"
	g.sheet(op.title,"FIELD   /   %02d    •    "%(s.season.i+2)+g.t("Station desk|थाना डेस्क" if dest=="chief" else g.file.book.places[dest][2]),g.hud)
	g.label(note,128,196,987,163,25)
	g.label("The fourth record stays sealed until this assignment is complete.|काम पूरा होने तक चौथा रिकॉर्ड सीलबंद रहेगा।",128,376,985,78,21,g.GOLD)
	g.btn("Go to district|इलाके में जाएँ",128,515,380,75,g.set_route.bind(""),true)
	g.btn("Hint|मदद",536,515,231,75,hint.bind(g))
	g.btn("Map|नक्शा",798,515,303,75,g.citymap)
func hint(g):
	var s=g.file.s
	if not active(s):return
	s.season.hints=mini(3,s.season.hints+1)
	g.checkpoint()
	g.message("Field guidance|सुझाव",current(s).hint,start.bind(g))
func enter(g,key):
	var s=g.file.s
	if not active(s) or key!=site(s) or g.drive.riding or g.player.position.distance_to(g.loc(key))>=3.18:return
	var op=current(s)
	match op.mode:
		"witness":hearing.ask(g,self)
		"bike","warehouse":shed.enter(g,self)
		"escort":escort(g,key)
		"desk":
			picked=[-1,-1]
			desk(g)
		"audio":
			selected=-1
			listened=[]
			audio(g)
func fail_check(g):
	var s=g.file.s
	s.season.mistakes+=1
	s.faults+=1
	s.accuracy=maxi(0,s.accuracy-3)
	g.checkpoint()
func finish(g):
	var s=g.file.s
	if not active(s):return
	s.season.stage=3
	s.season.steps=[]
	g.marker=""
	g.checkpoint()
	var ep=g.file.season.current(s)
	g.sound.play("radio")
	g.message(ep.source,ep.record,g.file.season.open.bind(g),"Compare exhibits|सबूत मिलाएँ")
func escort(g,key):
	var s=g.file.s
	if g.drive.car.root.position.distance_to(g.loc(key))>12:
		g.message("SUV required|SUV चाहिए","Bring the blue SUV marker within 12 m of this stop. The vehicle is parked at the station after a reload. You can also use Reset SUV from Menu.|नीला SUV निशान यहाँ से 12 मीटर के अंदर लाओ। सेव खोलने पर SUV थाने में मिलेगी। मेन्यू से गाड़ी वापस भी बुला सकते हो।",g.hud)
		return
	if key=="rail":
		s.season.steps.append("aboard")
		g.marker=""
		g.checkpoint()
		g.message("Om • Rail parcels|ओम • रेल पार्सल","‘Tell my daughter I made the bus.’ The medic helps him into the back seat. Take him to Admissions. Using the beacon will expose the journey.|‘बेटी को बताना बस मिल गई थी।’ डॉक्टर ने ओम को पीछे बिठाया। क्लिनिक ले जाओ। बीकन से पहचान खुल सकती है।",g.hud)
	else:finish(g)
func beacon(g):
	var s=g.file.s
	if not active(s) or not g.on_story() or current(s).mode!="escort" or s.season.steps!=["aboard"]:return
	s.season.steps.append("seen")
	s.trust=maxi(0,s.trust-6)
	g.drive.note("Route exposed • Trust −6|रास्ता खुला • भरोसा −6")
	fail_check(g)
func desk(g):
	var op=current(g.file.s)
	g.sheet(op.title,"RECORDS   /   17    •    "+g.t("Match two entries|दो प्रविष्टियाँ मिलाओ"),g.hud)
	g.label(op.brief,126,171,1016,87,20)
	for side in 2:
		var x=127+side*512
		g.panel(x,272,487,270,"e4d7b7",3)
		g.panel(x+5,280,3,251,"bb6955")
		g.label(op.heads[side],x+22,274,410,43,23,g.INK,true)
		for j in 4:
			var y=319+j*54
			var b=g.btn(op.rows[side][j],x+18,y,454,49,select_row.bind(g,side,j),false,20)
			for state in ["normal","hover","pressed"]:
				b.add_theme_stylebox_override(state,g.skin(g.GOLD if picked[side]==j else "f3e7cd" if state=="normal" else "d4e2d7",2))
			for state in ["font_color","font_hover_color","font_pressed_color"]:b.add_theme_color_override(state,Color(g.INK))
	g.btn("Hint|मदद",128,566,200,64,hint.bind(g))
	if -1 not in picked:g.btn("Attach originals|मूल रिकॉर्ड जोड़ें",640,566,475,64,join.bind(g),true)
func select_row(g,side,j):
	picked[side]=j
	desk(g)
func join(g):
	var op=current(g.file.s)
	if picked[0]==int(op.answer[0]) and picked[1]==int(op.answer[1]):finish(g)
	else:
		fail_check(g)
		g.message("Unverified pair|मिलान अधूरा",op.miss,desk.bind(g))
func audio(g):
	var op=current(g.file.s)
	g.sheet(op.title,"AUDIO   /   06     •     "+g.t("Chime comparison|घंटी मिलान"),g.hud)
	g.label(op.brief,126,169,1010,87,20)
	for i in 4:
		var y=271+i*70
		g.btn(["Depot|डिपो","A","B","C"][i],127,y,222,59,listen.bind(g,i),i==selected)
		g.panel(365,y,757,59,"122f3b")
		if i not in listened:
			g.label("Tap to play|सुनने के लिए दबाएँ",390,y,675,59,19,g.FAINT)
		else:
			for j in 48:
				var h=3+int(chimes.energy(i,j/24.)*43)
				g.panel(389+j*15,y+(59-h)/2.,9,h,g.GOLD if i==selected else g.GREEN,2)
	if selected>0 and 0 in listened:g.btn("Keep clip|क्लिप रखें",688,565,430,66,submit_audio.bind(g),true)
	g.btn("Hint|मदद",128,565,200,66,hint.bind(g))
func listen(g,i):
	if i not in listened:listened.append(i)
	selected=i
	audio(g)
	chimes.play(g,i)
func submit_audio(g):
	if selected<=0 or 0 not in listened:return
	if chimes.pulses[selected]==chimes.pulses[0]:finish(g)
	else:
		fail_check(g)
		g.message("Different bell|अलग घंटी","The spacing or pitch differs. Compare each peak with the depot bell.|सुर या अंतर अलग है। डिपो की घंटी के हर संकेत को मिलाओ।",audio.bind(g))
