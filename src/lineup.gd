extends RefCounted
# Rebuild the small inspection bay only when the officer enters it.
const ORIGIN=Vector3(-170,0,0)
const COLOURS=["254994","f1e7d7","e7ad29","851f31","a0a9b2","22694f"]
var stage
var cars=[]
var index=0
var angle=.64
var goal=.64
var note
var caption
func build(g):
	var m=g.district
	stage=m.group(g,ORIGIN)
	m.piece(stage,"b",Vector3(0,-.13,0),Vector3(24,.26,24),"4a555e")
	for i in range(-8,9):
		for side in [-1,1]:
			m.piece(stage,"b",Vector3(side*10,2.6,1.2*i),Vector3(.13,5.4,1.19),"34434b")
			m.piece(stage,"b",Vector3(1.2*i,2.6,side*10),Vector3(1.19,5.4,.13),"34434b")
		m.piece(stage,"b",Vector3(i,.003,0),Vector3(.009,.004,17),"334043")
		m.piece(stage,"b",Vector3(0,.003,i),Vector3(17,.004,.009),"334043")
	for side in [-1,1]:
		m.piece(stage,"b",Vector3(0,.62,9.87*side),Vector3(20,1.24,.09),"202c37")
		m.piece(stage,"b",Vector3(0,1.29,9.86*side),Vector3(20,.103,.09),"edb756")
		m.piece(stage,"b",Vector3(9.87*side,.62,0),Vector3(.09,1.24,20),"202c37")
		m.piece(stage,"b",Vector3(9.86*side,1.29,0),Vector3(.09,.103,20),"edb756")
		m.piece(stage,"b",Vector3(1.65*side,.012,0),Vector3(.079,.015,6),"e8b041")
		for z in [-3,3]:
			m.piece(stage,"b",Vector3(1.2*side,.012,z),Vector3(.97,.016,.065),"e8b041")
			m.piece(stage,"b",Vector3(2.73*side,4.74,z),Vector3(.24,.081,2.78),"fff9d1")
			m.piece(stage,"b",Vector3(side*3,2.53,z*3.24),Vector3(.2,5.06,.21),"26323e")
		m.signboard(stage,"SOUTH DEPOT    /    17",Vector3(0,2.12,9.76*side),.68,"e3dbbb",PI if side>0 else 0.)
	m.piece(stage,"b",Vector3(0,5.4,0),Vector3(22,.3,22),"354656")
	m.combine(stage)
	for side in [-1,1]:
		var l=OmniLight3D.new()
		stage.add_child(l)
		l.position=Vector3(2.46*side,3.04,2.1*side)
		l.light_color=Color("fff2da" if side>0 else "cce1ff")
		l.light_energy=3.2
		l.omni_range=8.3
	for row in g.career.q.fleet:
		var car=m.car(stage,COLOURS[row[0]])
		cars.append(car)
		var trim=m.group(car)
		m.signboard(trim,"SN %03d"%row[2],Vector3(0,.424,2.007),.123,"161720")
		for side in [-1,1]:
			for z in [-1.19,1.19]:
				var hub=Vector3(.96*side,.339,z)
				m.piece(trim,"c",hub,Vector3(.324,.023,.324),"40444c",Vector3(0,0,PI/2))
				for j in 5:
					m.piece(trim,"b",hub+Vector3(.019*side,0,0),Vector3(.013,.348,.027),"b3babf",Vector3(PI*j/5.,0,0))
			for z in [-.57,.69]:
				m.piece(trim,"b",Vector3(.878*side,.82,z),Vector3(.024,.038,.167),"222731")
			m.piece(trim,"b",Vector3(.857*side,.579,.181),Vector3(.014,.486,.016),"292c36")
			m.piece(trim,"b",Vector3(.84*side,.312,0),Vector3(.048,.075,1.72),"242931")
			m.piece(trim,"b",Vector3(.958*side,1.023,-.567),Vector3(.14,.078,.018),"9db9c2")
		match row[1]:
			0:
				m.piece(trim,"b",Vector3(.89,.595,.597),Vector3(.023,.312,.472),"df762f",Vector3(.162,0,0))
				for h in [-1,1]:
					for z in [-1,1]:m.piece(trim,"o",Vector3(.909,.595+.103*h,.597+.167*z),Vector3(.023,.029,.029),"383338")
			1:
				for s in [-1,1]:
					m.piece(trim,"b",Vector3(.647*s,1.589,.138),Vector3(.061,.065,1.93),"202329",Vector3(.161 if s==1 else 0.,0,0))
					for z in [-1,1]:
						var h=.16-(z*.11 if s==1 else 0.)
						m.piece(trim,"b",Vector3(.647*s,1.413+h*.5,.138+z*.71),Vector3(.069,h,.082),"303336")
			2:
				for j in 4:m.piece(trim,"b",Vector3(.465+.053*(j%2),.403+.102*j,1.997),Vector3(.049,.15,.03),"18191c",Vector3(0,0,.47*(-1 if j%2==0 else 1)))
			3:m.piece(trim,"b",Vector3(.945,1.022,-.66),Vector3(.216,.157,.204),"101317")
			4:
				m.piece(trim,"c",Vector3(0,.924,2.13),Vector3(.677,.219,.677),"15191c",Vector3(PI/2,0,0))
				m.piece(trim,"c",Vector3(0,.924,2.246),Vector3(.377,.024,.377),"c4c7c9",Vector3(PI/2,0,0))
			5:
				for s in [-1,1]:m.piece(trim,"b",Vector3(.23,1.106,1.439),Vector3(.85,.077,.027),"f2cb68",Vector3(-.66,0,s*.65))
		m.combine(trim)
func open(g):
	g.clear("lineup")
	g.avatar.visible=false
	build(g)
	g.panel(-800,-600,3000,717,"071822f2",0)
	g.panel(-800,550,3000,990,"071822f2",0)
	caption=g.label("",55,14,932,47,29,g.GOLD,true)
	var notes=[]
	for i in g.career.q.notes.size()-1:notes.append(g.t(g.career.q.notes[i]))
	g.label(g.t("Witness log|गवाह का बयान")+"    /    "+"   •   ".join(notes),56,61,1001,44,23)
	g.btn("File|फ़ाइल",1082,26,145,63,g.career.brief.bind(g))
	note=g.label("",54,556,1162,58,22,g.GREEN,true,true)
	g.btn("‹  Previous|‹  पिछली",48,625,204,69,choose.bind(g,-1))
	g.btn("Next  ›|अगली  ›",268,625,173,69,choose.bind(g,1))
	g.btn("Turn|घुमाओ",457,625,162,69,rotate)
	g.btn("Details|विवरण",635,625,194,69,details.bind(g))
	g.btn("Flag vehicle|गाड़ी चुनें",845,625,387,69,submit.bind(g),true)
	index=0
	choose(g,0)
	angle=goal
	g.cam.fov=41.
	tick(g,0)
func choose(g,delta):
	index=posmod(index+delta,cars.size())
	for j in cars.size():cars[j].visible=j==index
	note.text=g.t("Turn to inspect the bodywork. Details reads the condition report.|घुमाकर गाड़ी देखो। विवरण में गाड़ी की हालत पढ़ो।")
	goal=.75
	var row=g.career.q.fleet[index]
	caption.text=g.t("SOUTH DEPOT   /   Vehicle %d of %d   •   Bay %d|दक्षिणी डिपो   /   गाड़ी %d / %d   •   बे %d")%[index+1,cars.size(),row[2]]
func rotate():goal+=PI*.5
func details(g):note.text=g.t(g.career.q.choices[index])
func submit(g):g.career.resolve(g,index,g.career.q.n)
func tick(g,dt):
	angle=lerp_angle(angle,goal,1-exp(-dt*7.))
	g.cam.position=ORIGIN+Vector3(sin(angle)*6.35,2.20,cos(angle)*6.35)
	g.cam.look_at(ORIGIN+Vector3.UP*.59)
func close():
	if is_instance_valid(stage):stage.queue_free()
	cars.clear()
