extends RefCounted
var sun
var light_level=0.
var room
var person
var clock=0.
var focus
var mode=0
var gait=preload("res://src/locomotion.gd").new()
const ROOM=Vector3(-150,0,0)
const PARTIES=[
	["Iqbal|इकबाल","My address stayed off the board. I can still open the shop in the morning.|पता बाहर नहीं गया। सुबह दुकान खोल सकूँगा।","After you posted my address I moved my children out of the city.|पता चिपकाया तो बच्चों को शहर से बाहर भेजना पड़ा।","e8c9a1"],
	["Kunal|कुणाल","Your escort got me to the clinic. I signed this page after reading it.|आपने क्लिनिक पहुँचाया। इस बार पढ़कर ही दस्तखत किए।","They knew the route before we set out. I cannot come to the panel.|निकलने से पहले सबको रास्ता मालूम था। मैं पेशी पर नहीं आ सकता।","476275"],
	["Om|ओम","I got a quiet night. This morning my daughter walked me here herself.|एक रात चैन से मिली। आज बेटी खुद मुझे यहाँ लाई।","They heard that radio call. My daughter still sleeps with the light on.|उन्होंने रेडियो सुन लिया। बेटी अब भी बत्ती जलाकर सोती है।","315452"],
	["Rafiq|रफ़ीक","The doctor read the chart aloud. My daughter heard them clear my name.|डॉक्टर ने चार्ट पढ़ा। बेटी ने खुद सुना कि मैं बेकसूर हूँ।","You had my hospital chart. My girl still thinks I drove that truck.|चार्ट आपके पास था। बेटी अब भी समझती है कि ट्रक मैंने चलाया।","8b5141"]]
func stage(g,shirt,officer=false):
	var m=g.district
	sun=m.lamp
	light_level=sun.light_energy
	sun.light_energy=.12
	room=m.group(g,ROOM)
	m.piece(room,"b",Vector3(0,1.89,-3.23),Vector3(11,4,.19),"ad957c")
	m.piece(room,"b",Vector3(0,-.1,0),Vector3(11,.2,9),"65523d")
	m.piece(room,"b",Vector3(0,3.8,0),Vector3(11,.2,9),"938877")
	for k in 22:
		m.piece(room,"b",Vector3(-5+k*.48,.61,-3.07),Vector3(.466,1.22,.085),"5f4236")
	m.piece(room,"b",Vector3(-1.33,2.01,-3.035),Vector3(2.15,1.45,.085),"364e62")
	for k in 12:
		m.piece(room,"b",Vector3(-1.33,1.36+k*.12,-2.951),Vector3(2.18,.063,.15),"7c786b",Vector3(-.36,0,0))
	for k in 3:
		var x=.63+k*.734
		m.piece(room,"b",Vector3(x,1.09,-2.534),Vector3(.72,2.18,.826),"34454b")
		for j in 4:
			var y=.311+j*.516
			m.piece(room,"b",Vector3(x,y,-2.093),Vector3(.68,.48,.09),"4c5e63")
			m.piece(room,"b",Vector3(x,y+.034,-2.034),Vector3(.222,.058,.043),"1c282e")
			m.piece(room,"b",Vector3(x,y+.133,-2.04),Vector3(.181,.062,.02),"f0dfc3")
	m.piece(room,"b",Vector3(-.141,2.49,-2.65),Vector3(1.51,.355,.096),"192631")
	m.signboard(room,"REVIEW   /   17",Vector3(-.141,2.49,-2.58),.223)
	m.piece(room,"b",Vector3(.0,.91,.91),Vector3(3.43,.106,1.04),"815237")
	for j in 9:
		m.piece(room,"b",Vector3(-.39,.973+j*.018,.88),Vector3(.56,.017,.353),"d4bf94" if j%3 else "b08645",Vector3(0,.04*j,0))
	m.combine(room)
	person=m.person(room,Vector3.ZERO,shirt,officer)
	person.rotation.y=PI+.1
	var head=person.get_node("Hips/Chest/Head")
	if shirt=="b3986d":
		head.scale=Vector3(1.09,1.008,1.04)
		for i in [-1,1]:
			var frame=TorusMesh.new()
			frame.inner_radius=.022
			frame.outer_radius=.0255
			frame.rings=18
			frame.ring_segments=6
			m.shapes["specs"]=frame
			m.piece(head,"specs",Vector3(.035*i,.681,-.111),Vector3(1,.94,.85),"493929",Vector3(PI/2,0,0))
			m.piece(head,"b",Vector3(.068*i,.684,-.051),Vector3(.003,.005,.124),"372a21",Vector3(.11,-i*.15,0))
		m.piece(head,"b",Vector3(0,.687,-.112),Vector3(.025,.004,.004),"634d36")
	if shirt=="8b5141":
		m.piece(head,"o",Vector3(0,.608,-.069),Vector3(.118,.087,.105),"392b26")
	if shirt=="476275":person.scale=Vector3(.95,1.04,.95)
	if shirt=="496853":person.scale=Vector3(.88,.967,.91)
	if shirt=="8b5141":person.scale=Vector3(.95,.93,.98)
	# Narrow lids briefly cover the eyes at staggered intervals in portrait view.
	for i in [-1,1]:
		m.piece(head,"o",Vector3(i*.034,.686,-.095),Vector3(.038,.023,.019),"985f42")
		var lid=head.get_child(-1)
		lid.name="Lid"+str(i)
		lid.visible=false
	for side in [-1,1]:
		var lamp=OmniLight3D.new()
		room.add_child(lamp)
		lamp.position=Vector3(.96*side,2.1,-.96 if side>0 else 1.21)
		lamp.omni_range=4.4
		lamp.light_color=Color("87c8fa" if side>0 else "ffdea8")
		lamp.light_energy=2.18 if side>0 else 1.67
	clock=0.
	focus=1.60*person.scale.y
	g.avatar.visible=false
	g.cam.fov=35
	tick(g,.01)
func tick(g,dt):
	clock+=dt
	gait.update(person,0,dt)
	var chest=person.get_node("Hips/Chest")
	var head=chest.get_node("Head")
	var blink=fposmod(clock+mode*.54,3.39)
	for i in [-1,1]:
		var lid=head.get_node("Lid"+str(i))
		lid.visible=blink>1.32 and blink<1.49
		lid.scale.y=.001+.025*maxf(0,sin((blink-1.32)*PI/.17))
	head.rotation.x=.034*sin(clock*3)+.038
	chest.get_node("Head").rotation.y+=.09*cos(clock*1.6)
	chest.get_node("Arm1/Elbow").rotation.x=.39+.67*maxf(0,sin(clock*2.1))
	var ease=1-exp(-.65*clock)
	var side=-1 if mode%2 else 1
	g.cam.position=ROOM+Vector3(side*(.26-.13*ease),focus+.024,1.81-.33*ease)
	g.cam.look_at(ROOM+Vector3(-.032,focus-.224,0))
func ask(g,ops):
	var s=g.file.s
	var op=ops.current(s)
	var j=s.season.steps.size()
	var row=op.rounds[j]
	g.clear("hearing")
	mode=j
	stage(g,op.shirt)
	g.panel(-900,-850,3200,926,"06131df6",0)
	g.panel(-900,403,3200,1400,"07151ffb",0)
	g.label(op.name,54,10,715,56,28,g.GOLD,true)
	g.btn("Hint|मदद",866,12,156,52,ops.hint.bind(g))
	g.btn("Back|वापस",1041,12,166,52,g.hud)
	g.label(row[0],54,411,1174,92,23)
	for i in 3:
		var b=g.btn(row[i+2],54+397*i,521,379,132,answer.bind(g,ops,j,i),false,20)
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	g.label("%02d   /   %02d"%[j+1,op.rounds.size()],54,664,942,38,17,g.FAINT)
func answer(g,ops,j,i):
	var s=g.file.s
	if not ops.active(s) or s.season.steps.size()!=j:return
	var op=ops.current(s)
	var row=op.rounds[j]
	if i!=int(row[1]):
		ops.fail_check(g)
		g.message(op.name,row[5],ask.bind(g,ops))
		return
	s.season.steps.append(str(j))
	if s.season.steps.size()==op.rounds.size():ops.finish(g)
	else:
		g.checkpoint()
		ask(g,ops)
func epilogue(g,j=0):
	var s=g.file.s
	if not g.file.season.complete(s):return
	if j>=5:
		g.sheet("City of Secrets|रहस्यों का शहर","AK SOFTWARE LABS     •     "+g.t("SEASON ONE|पहला सीज़न"),g.file.season.open.bind(g))
		var result=g.file.season.verdict(s)
		g.label(g.file.season.VERDICTS[result],127,186,991,69,37,g.GOLD,true)
		g.label(g.file.season.OUTCOMES[result],127,265,995,165,25)
		g.label(g.stats(),127,434,995,94,22,g.FAINT)
		g.btn("Return to sector|सेक्टर में लौटें",127,552,435,70,g.hud,true)
		g.btn("Title screen|मुख्य मेन्यू",604,552,463,70,g.menu)
		return
	g.clear("hearing")
	mode=j
	var final=j==4
	var row=PARTIES[j] if not final else ["Meera Malik|मीरा मलिक","The file is closed, Rana. Those twelve people still have to live in this city. Remember their names.|फ़ाइल बंद है राणा। उन बारह लोगों को इसी शहर में जीना है। उनके नाम याद रखना।","","c8a574"]
	stage(g,row[3],final)
	g.panel(-900,-850,3200,934,"06131df6",0)
	g.panel(-900,462,3200,1400,"07151ffb",0)
	g.label("AFTER THE REVIEW   /   19 MAY|समीक्षा के बाद   /   19 मई",53,15,881,53,23,g.GOLD,true)
	g.label(row[0],54,474,894,54,29,g.GOLD,true)
	g.label(row[1 if final or s.season.decisions[j] else 2],54,530,817,139,24)
	g.btn("Continue|आगे",921,560,288,85,epilogue.bind(g,j+1),true)
func close():
	if is_instance_valid(room):room.queue_free()
	if is_instance_valid(sun):sun.light_energy=light_level
