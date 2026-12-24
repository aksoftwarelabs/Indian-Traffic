extends RefCounted
# A temporary transit hall, independent of the street character's physics.
const ORIGIN=Vector3(0,0,182)
const Gait=preload("res://src/locomotion.gd")
var root
var actors=[]
var idle=[]
var officer
var gait
var velocity=Vector3.ZERO
var near=-1
var action
var elapsed=0.
var reaction=0.
var step=0
var line=""
var db
var shade
var shadow_material
func lead(g):
	var clue=g.career.q.lead
	var data=g.career.model.travellers
	return g.t("Bag • |बैग • ")+g.t(data.bags[clue[0]])+"     /     "+g.t("Ticket • …|टिकट • …")+str(clue[1])+"     /     "+g.t(data.counters[clue[2]])
func shadow(parent,pos,size):
	if shadow_material==null:
		var radial=GradientTexture2D.new()
		radial.gradient=Gradient.new()
		radial.gradient.colors=PackedColorArray([Color(0.04,.028,.015,.65),Color(.04,.028,.015,0)])
		radial.fill=GradientTexture2D.FILL_RADIAL
		radial.fill_from=Vector2(.5,.5)
		radial.fill_to=Vector2(1,.5)
		shadow_material=StandardMaterial3D.new()
		shadow_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		shadow_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		shadow_material.albedo_texture=radial
	var blob=MeshInstance3D.new()
	var surface=PlaneMesh.new()
	surface.size=size
	blob.mesh=surface
	blob.material_override=shadow_material
	blob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blob.position=pos+Vector3.UP*.012
	parent.add_child(blob)
	return blob
func build(g):
	var m=g.district
	root=m.group(g,ORIGIN)
	var hall=m.group(root)
	m.piece(hall,"b",Vector3(0,-.11,0),Vector3(21,.22,23),"b1a798")
	for i in range(-10,11):
		m.piece(hall,"b",Vector3(i,.003,0),Vector3(.009,.004,22),"70675e")
		m.piece(hall,"b",Vector3(0,.003,i),Vector3(20,.004,.009),"70675e")
	m.piece(hall,"b",Vector3(0,5,0),Vector3(21,.18,23),"d7c9b6")
	for s in [-1,1]:
		m.piece(hall,"b",Vector3(9*s,2.4,0),Vector3(.3,5,22),"c4b29c")
		m.piece(hall,"b",Vector3(0,2.4,s*8),Vector3(18,5,.38),"d9c8a8")
		m.piece(hall,"b",Vector3(0,.69,s*7.76),Vector3(18,1.38,.14),"28545b")
		m.piece(hall,"b",Vector3(0,1.39,s*7.75),Vector3(18,.061,.18),"bc692d")
		for i in range(-3,4):
			m.piece(hall,"b",Vector3(s*8.79,2.6,i*2),Vector3(.15,2.3,1.7),"415563")
			for j in range(-3,4):m.piece(hall,"b",Vector3(s*8.688,2.6+j*.28,i*2),Vector3(.084,.042,1.82),"bec2b4")
	for i in range(-2,3):
		var x=i*3.57
		m.piece(hall,"b",Vector3(x,2.15,-7.67),Vector3(2.78,1.43,.19),"36454b")
		for k in range(-6,7):m.piece(hall,"b",Vector3(x+.204*k,2.15,-7.54),Vector3(.029,1.45,.041),"968672")
		m.piece(hall,"b",Vector3(x,1.43,-7.47),Vector3(3,.11,.6),"604632")
		m.piece(hall,"b",Vector3(x,3.28,-7.58),Vector3(3.48,.68,.25),"173948")
		m.signboard(hall,["ENQUIRY","PARCELS","SURYANAGAR","TICKETS","EXIT  >"][i+2],Vector3(x,3.28,-7.44),.39)
		m.piece(hall,"b",Vector3(x,4.68,-2),Vector3(2.32,.072,.18),"fff9d1")
	for i in 3:
		var x=float(i-1)*4.25
		var bench=m.group(hall,Vector3(x,0,-3.77))
		for j in [-1,1]:
			m.piece(bench,"b",Vector3(j*1.12,.23,0),Vector3(.083,.46,.49),"263d48")
			m.piece(bench,"b",Vector3(j*1.12,.63,-.22),Vector3(.083,.89,.065),"263d48")
		for k in 4:
			m.piece(bench,"b",Vector3(0,.49,k*.141-.19),Vector3(3,.08,.126),"8f542b")
			m.piece(bench,"b",Vector3(0,.636+k*.137,-.183),Vector3(3,.113,.077),"99562a")
		var bag=m.group(hall,Vector3(x+.61,0,-2.25))
		var col=db.colours[g.career.q.people[i][0]]
		m.loft(bag,[[.055,.235,.127,0],[.124,.282,.148,0],[.67,.282,.148,0],[.738,.225,.12,0],[.742,0,0,0]],col)
		for s in [-1,1]:
			m.piece(bag,"c",Vector3(s*.14,.86,0),Vector3(.023,.31,.023),"a7a99a")
			m.piece(bag,"b",Vector3(s*.113,.397,.135),Vector3(.035,.57,.024),"302d29")
			m.piece(bag,"o",Vector3(s*.166,.065,0),Vector3(.095,.121,.11),"29282d")
		m.piece(bag,"b",Vector3(0,1,0),Vector3(.33,.056,.04),"21242a")
		m.piece(bag,"b",Vector3(.038,.53,.154),Vector3(.139,.09,.012),"f5e6c9",Vector3(0,0,-.25))
		var lamp=OmniLight3D.new()
		root.add_child(lamp)
		lamp.position=Vector3(x+.82,3.49,.12)
		lamp.omni_range=7.4
		lamp.light_energy=2.37
		lamp.light_color=Color("ffe5c4")
		var actor=m.person(root,Vector3(x,0,-2.28),g.career.q.shirts[i])
		actor.rotation.y=PI
		shadow(root,actor.position,Vector2(1.36,.92))
		shadow(root,bag.position,Vector2(1.09,.74))
		shadow(root,bench.position,Vector2(4.,1.38))
		actors.append(actor)
		var anim=Gait.new()
		anim.phase_time=i*1.34
		idle.append(anim)
	m.combine(hall)
	officer=m.person(root,Vector3(0,0,3.8),"c4a26e",true)
	shade=shadow(root,officer.position,Vector2(1.13,1.27))
	gait=Gait.new()
	gait.update(officer,0,.01)
func enter(g):
	db=g.career.model.travellers
	elapsed=0.
	velocity=Vector3.ZERO
	build(g)
	walk(g)
func walk(g):
	officer.visible=true
	shade.visible=true
	g.clear("hall")
	g.avatar.visible=false
	g.cam.fov=54
	g.panel(-800,-700,3000,811,"071923ee",0)
	g.label(g.t("WAITING HALL    /    |प्रतीक्षालय    /    ")+g.t(g.career.q.title),48,12,934,43,26,g.GOLD,true)
	g.label(lead(g),49,52,1010,46,23)
	g.btn("Leave|बाहर",1066,23,172,65,g.hud)
	g.ring=g.panel(60 if g.side>0 else 1042,474,178,178,"10202bd1",89)
	g.knob=g.panel(0,0,70,70,"f9efce91",35)
	g.panel(268,606,744,76,"071923e8",12)
	g.label("Walk up to a traveller. Match all three details.|यात्री के पास जाओ। तीनों बातें मिलाओ।",278,609,724,68,21,g.WHITE,false,true)
	action=g.btn("Talk|बात करें",895 if g.side>0 else 64,483,317,82,talk.bind(g),true)
	tick(g,0)
func update_camera(g):
	g.cam.position=ORIGIN+officer.position+Vector3(.45,2.19,3.24)
	g.cam.look_at(ORIGIN+officer.position+Vector3(0,1.13,-1.04))
func tick(g,dt):
	elapsed+=dt
	if g.page=="hall":
		var input=g.joy+Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
		var dir=Vector3(input.x,0,input.y).limit_length()
		velocity=velocity.move_toward(dir*2.05,dt*13.)
		var before=officer.position
		officer.position=(before+velocity*dt).clamp(Vector3(-5.52,0,-1.24),Vector3(5.52,0,3.84))
		shade.position=officer.position+Vector3.UP*.012
		var turn=0.
		if velocity.length()>.08:
			turn=angle_difference(officer.rotation.y,atan2(-velocity.x,-velocity.z))
			officer.rotation.y+=turn*(1.-exp(-dt*14.))
		if gait.update(officer,before.distance_to(officer.position)/maxf(.0001,dt),dt,false,true,0.,-1,turn):g.sound.play("step")
		near=-1
		for i in 3:
			if officer.position.distance_to(actors[i].position)<2.13:near=i
		action.visible=near>=0
		if near>=0:action.text=g.t("Talk|बात करें")+"   /   "+g.t(db.bags[g.career.q.people[near][0]])
		g.knob.position=g.ring.position+Vector2(54,54)+g.joy*56
		update_camera(g)
	else:reaction=maxf(0.,reaction-dt)
	for i in 3:
		var person=actors[i]
		var gap=officer.position-person.position
		var aim=atan2(-gap.x,-gap.z) if gap.length()<3.5 else PI+.14*sin(elapsed+i)
		if g.page=="statement" and i==near:aim=PI+.16
		person.rotation.y=lerp_angle(person.rotation.y,aim,1.-exp(-dt*5.))
		idle[i].update(person,0,dt)
		var face=person.get_node("Hips/Chest/Head/Face")
		var weight=0.
		if g.page=="statement" and i==near:
			weight=smoothstep(0.,.21,reaction)*clampf(.44+.4*sin(elapsed*19)+.26*sin(elapsed*31),0.,1.)
		face.set_blend_shape_value(0,weight)
		if g.page=="statement" and i==near:
			var beat=sin(PI*minf(1.,reaction/2.4))
			var upper=person.get_node("Hips/Chest")
			upper.rotation.x-=.045*beat
			upper.get_node("Arm1/Elbow").rotation.x+=beat*(.89+.21*sin(elapsed*6))
			upper.get_node("Arm1").rotation.z+=beat*.19
			upper.get_node("Arm-1/Elbow").rotation.x+=beat*.32
func talk(g):
	if near<0 or g.page!="hall":return
	velocity=Vector3.ZERO
	step=0
	line="Yes, I have a moment. What would you like to know?|हाँ, मेरे पास थोड़ा वक्त है। क्या जानना है?"
	dialogue(g)
func dialogue(g):
	g.clear("statement")
	g.avatar.visible=false
	officer.visible=false
	shade.visible=false
	var who=actors[near]
	var target=ORIGIN+who.position+Vector3.UP*(1.52*who.scale.y)
	g.cam.position=target+Vector3(.19,.024,1.41)
	g.cam.fov=39
	g.cam.look_at(target+Vector3(.527,0,0))
	reaction=2.4
	g.panel(522,-530,1600,1850,"081823f6",0)
	g.panel(521,43,6,620,g.GOLD,2)
	g.label(g.t("WELFARE CHECK   /   |कुशलता जाँच   /   ")+str(near+1),558,49,632,50,27,g.GOLD,true)
	g.label(lead(g),557,101,669,76,20,g.FAINT)
	g.label(line,557,177,675,154,23)
	g.btn("‹   Hall|‹   प्रतीक्षालय",53,607,340,69,walk.bind(g))
	var record=g.career.q.people[near]
	g.panel(43,494,436,83,"071923e8")
	g.label(g.t("Bag    /    |बैग    /    ")+g.t(db.bags[record[0]]),58,500,405,69,24,g.WHITE,true,true)
	if step==2:
		for i in 3:g.btn(db.actions[i],558,350+103*i,658,83,report.bind(g,i))
	elif step==1:
		g.btn("How can I help?|क्या मदद करूँ?",558,399,658,85,request.bind(g),true)
	else:
		var seen=heard(g)
		var ticket=g.t("Check ticket|टिकट जाँचें")
		var origin=g.t("Where did you book?|टिकट कहाँ लिया?")
		if seen&1:ticket+="    /    …"+str(record[1])
		if seen&2:origin+="    /    "+g.t(db.counters[record[2]])
		g.btn(ticket,558,349,658,78,ask.bind(g,1))
		g.btn(origin,558,444,658,78,ask.bind(g,2))
		if seen==3:g.btn("Confirm match|पहचान की पुष्टि करें",558,539,658,83,confirm.bind(g),true)
		else:g.label("Check both answers before confirming.|पुष्टि से पहले दोनों जवाब जाँचें।",560,552,672,76,21,g.FAINT)
func heard(g):return (int(g.career.w.get("interviews",0))>>(near*2))&3
func ask(g,bit):
	if g.page!="statement" or step!=0 or bit not in [1,2]:return
	var row=g.career.q.people[near]
	g.career.w.interviews=int(g.career.w.get("interviews",0)) | (bit<<(2*near))
	line=("Here is the stub. It ends in %02d.|ये टिकट है। आखिरी अंक %02d हैं।"%[row[1],row[1]]) if bit==1 else ("I booked at %s.|टिकट %s से लिया था।"%[db.counters[row[2]].split("|")[0],db.counters[row[2]].split("|")[1]])
	g.checkpoint()
	dialogue(g)
func confirm(g):
	if g.page!="statement" or step!=0 or heard(g)!=3:return
	if g.career.q.people[near]!=g.career.q.lead:
		g.career.fail_check(g)
		line="The records disagree. Check the family note again. Score −9.|बयान और रिकॉर्ड अलग हैं। परिवार की जानकारी फिर पढ़ो। अंक −9।"
	else:
		step=1
		line=db.accounts[g.career.q.account]
	dialogue(g)
func request(g):
	if g.page!="statement" or step!=1:return
	step=2
	line=db.requests[g.career.q.consent]
	dialogue(g)
func report(g,i):
	if g.page!="statement" or step!=2 or i not in [0,1,2]:return
	var c=g.career
	if i!=c.q.consent:
		c.fail_check(g)
		line=g.t("Hold the message. Score −9.   |संदेश रोको। अंक −9।   ")+g.t(db.requests[c.q.consent])
		dialogue(g)
		return
	c.q.final=db.outcomes[i]
	c.w.step=4
	c.finish(g)
func close():
	if is_instance_valid(root):root.queue_free()
	actors.clear()
	idle.clear()
	near=-1
