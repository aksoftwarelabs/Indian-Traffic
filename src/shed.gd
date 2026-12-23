extends RefCounted
# Local first-person survey. The narrow aisle separates two rows of locked property.
const ORIGIN=Vector3(172,0,0)
const TARGET=["W4-731","W4-732","W4-733","W4-734","W4-735"]
const SEALS=["W4-734","W7-731","W4-735","W4-731","W4-730","W4-733","W4-732","W4-736"]
const BIKES=["618","681","618"]
var root
var seals=SEALS
var targets=TARGET
var recorded=[]
var mandate=""
var props=[]
var covers=[]
var light
var pos
var heading
var pitch
var phase=0.
var bike=false
var inspect_button
var index=-1
var dial
var ops
var reveal=false
var seen=[]
var aim
var back_button
var confirm_button
var pace=0.
func piece(g,p,d,col,rot=Vector3.ZERO):
	g.district.piece(root,"b",p,d,col,rot)
func build(g):
	var m=g.district
	root=m.group(g,ORIGIN)
	piece(g,Vector3(0,-.1,0),Vector3(12,.2,20),"4c5357")
	piece(g,Vector3(0,5.2,0),Vector3(12,.22,20),"272e38")
	for i in range(-9,10):
		piece(g,Vector3(0,.001,i),Vector3(11,.003,.013),"33363b")
	for side in [-1,1]:
		piece(g,Vector3(0,2.6,side*9.85),Vector3(12,5.2,.17),"68564b")
		piece(g,Vector3(5.65*side,2.6,0),Vector3(.21,5.2,20),"6d726d")
		piece(g,Vector3(5.51*side,.58,0),Vector3(.152,1.16,20),"354651")
		piece(g,Vector3(1.29*side,.008,0),Vector3(.066,.01,19.1),"d9a336")
		for k in range(-4,5):
			piece(g,Vector3(0,4.98,k*2.2),Vector3(11,.28,.15),"262b33")
			piece(g,Vector3(side*5.18,2.49,k*2.2),Vector3(.21,5,.18),"303943")
			for h in 4:
				piece(g,Vector3(5.42*side,3.38+h*.31,k*2.2),Vector3(.065,.257,1.77),"385465")
			for j in [-1,1]:
				piece(g,Vector3(.66*side,.009,k*2.2+j*.165),Vector3(.09,.011,.59),"d3c5a1",Vector3(0,side*.67,0))
		for j in 3:
			piece(g,Vector3(3.95*side,1.71,-4+j*5),Vector3(1.37,3.42,3.7),"403c36")
			for k in 6:
				piece(g,Vector3(3.255*side,.31+k*.56,-4+j*5),Vector3(.07,.48,3.58),"895c3d" if k%2 else "765237")
			for k in [-1,0,1]:
				piece(g,Vector3(3.18*side,1.72,-4+j*5+k*1.64),Vector3(.085,3.52,.087),"242934")
	for i in 32:
		piece(g,Vector3(0,.08+i*.127,-9.7),Vector3(5,.117,.09),"4e6065")
	piece(g,Vector3(0,3.07,-9.59),Vector3(4.62,1.05,.12),"18262f")
	m.signboard(root,"17    /    IMPOUND" if bike else "04    /    RAIL FREIGHT",Vector3(0,3.07,-9.51),.43,"ffc365")
	for z in [-6,0,6]:
		piece(g,Vector3(0,4.64,z),Vector3(2.3,.115,.29),"fff9d1")
		var lamp=OmniLight3D.new()
		root.add_child(lamp)
		lamp.position=Vector3(.32,4.14,z)
		lamp.light_color=Color("ffc081" if z==0 else "b2dcff")
		lamp.light_energy=2.25
		lamp.omni_range=8.
	m.combine(root)
	for i in (3 if bike else seals.size()):
		var side=1 if i%2==0 else -1
		var rack=m.group(root,Vector3(side*2.35,0,4.8-int(i/2)*3.76))
		rack.rotation.y=-side*PI/2
		props.append(rack)
		if bike:
			var model=m.bike(rack,"23619b",true)
			model.rotation.y=-PI/2
			for end in [-1,1]:
				m.piece(rack,"b",Vector3(end*.71,.09,0),Vector3(.44,.18,.35),"23262d")
			var disc=i!=0
			m.piece(rack,"c",Vector3(.695,.34,.087),Vector3(.355 if disc else .236,.046,.355 if disc else .236),"dce0db" if disc else "484c4d",Vector3(PI/2,0,0))
			if disc:
				for k in 12:
					var a=k*PI/6
					m.piece(rack,"c",Vector3(.695+.139*sin(a),.34+.139*cos(a),.115),Vector3(.033,.01,.033),"303031",Vector3(PI/2,0,0))
			m.piece(rack,"b",Vector3(-.505,.519,.257),Vector3(.406,.158,.034),"eddbac")
			m.signboard(rack,"SN "+BIKES[i],Vector3(-.505,.519,.277),.124,"0a1e23")
		else:crate(m,rack,i)
	light=SpotLight3D.new()
	root.add_child(light)
	light.spot_range=9
	light.spot_angle=24
	light.spot_attenuation=1.74
	light.light_color=Color("ffefd7")
	light.light_energy=6.7
func crate(m,rack,i):
	for j in range(-4,5):
		m.piece(rack,"b",Vector3(j*.301,.748,0),Vector3(.296,1.29,1.34),"835338" if j%2 else "93623f")
	for y in [.17,1.32]:
		m.piece(rack,"b",Vector3(0,y,.699),Vector3(2.78,.15,.099),"bb845a")
	for x in [-1.22,-.63,.63,1.22]:
		m.piece(rack,"b",Vector3(x,.73,.762),Vector3(.092,1.41,.04),"34454b")
		for y in [.18,1.32]:m.piece(rack,"o",Vector3(x,y,.79),Vector3(.041,.041,.026),"c6c0a4")
	m.piece(rack,"b",Vector3(0,.788,.694),Vector3(1,.512,.031),"e4dfc9")
	m.signboard(rack,seals[i],Vector3(0,.835,.721),.243,"191e28")
	m.signboard(rack,"YARD   •   12 MAY",Vector3(0,.639,.721),.09,"41382f")
	m.piece(rack,"b",Vector3(.45,1.237,.781),Vector3(.151,.262,.076),"a52b1b")
	m.combine(rack)
	var lid=m.group(rack,Vector3(0,1.413,-.671))
	covers.append(lid)
	for k in 7:m.piece(lid,"b",Vector3(0,0,.104+.196*k),Vector3(2.764,.115,.192),"af7b4d" if k%2 else "a06b42")
	m.combine(lid)
func enter(g,engine):
	ops=weakref(engine)
	if g.career.enabled:
		seals=engine.q.seals
		targets=engine.q.targets
		recorded=engine.w.tags
		mandate=engine.q.label
	else:
		seals=SEALS
		targets=TARGET
		recorded=g.file.s.season.steps
		mandate=g.t("Order 6B   •   W4-731 to W4-735|आदेश 6B   •   W4-731 से W4-735")
	bike=engine.current(g.file.s).mode=="bike"
	pos=Vector3(0,1.57,7.32)
	heading=0.
	pitch=-.22
	phase=0.
	seen=[]
	build(g)
	walk(g)
func walk(g):
	g.clear("shed")
	g.avatar.visible=false
	reveal=false
	g.panel(28,26,766,104,"0a1825ea")
	g.label("IMPOUND   /   SN 618|यार्ड   /   SN 618" if bike else "RAIL FREIGHT   /   04|रेल माल   /   04",48,32,717,34,23,g.GOLD,true)
	g.label("Find stamp 618 with a perforated disc. Check all three.|618 के साथ छेद वाली डिस्क ढूँढो। तीनों देखो।" if bike else mandate+"    %d/%d"%[recorded.size(),targets.size()],48,66,728,54,20)
	g.btn("Torch|टॉर्च",818,28,186,61,toggle)
	g.btn("Leave|बाहर",1024,28,203,61,g.hud)
	g.ring=g.panel(63 if g.side>0 else 1039,466,178,178,"123647b5",89)
	g.knob=g.panel(0,0,70,70,"ffd987a8",35)
	g.label("Walk down the aisle • drag to look|बीच से चलो • घुमाकर देखो",305,604,636,56,20,g.WHITE,true,true)
	inspect_button=g.btn("Inspect|जाँचें",918 if g.side>0 else 61,483,301,79,inspect.bind(g),true)
	g.cam.fov=68
	tick(g,0)
func toggle():light.visible=not light.visible
func tick(g,dt):
	if g.page=="shed_zoom":
		if reveal:
			covers[index].rotation.x=move_toward(covers[index].rotation.x,-1.52,dt*2.3)
			aim.visible=covers[index].rotation.x< -1.37
		return
	var vec=g.joy+Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	heading-=Input.get_axis("ui_left","ui_right")*dt*2.2
	var v=vec.limit_length()
	var d=Vector3(v.x,0,v.y).rotated(Vector3.UP,heading)*dt*2.85
	pos.x=clampf(pos.x+d.x,-1.21,1.21)
	pos.z=clampf(pos.z+d.z,-8.54,8.51)
	phase+=d.length()*4.2
	if int(phase/PI)>int(pace/PI):g.sound.play("step")
	pace=phase
	g.cam.position=ORIGIN+pos+Vector3.UP*.02*sin(phase)
	g.cam.rotation=Vector3(pitch,heading,0)
	light.position=pos
	light.rotation=g.cam.rotation
	g.knob.position=g.ring.position+Vector2(54,54)+g.joy*56
	var best=2.83
	index=-1
	for i in props.size():
		var diff=props[i].position-pos
		diff.y=0
		var distance=diff.length()
		if distance>2.85:continue
		var facing=diff.normalized().dot(Vector3.FORWARD.rotated(Vector3.UP,heading))
		if facing< -.1:continue
		var score=distance-.78*facing
		if score<best:
			best=score
			index=i
	inspect_button.visible=index>=0
	if index>=0:
		inspect_button.text=g.t("Inspect|जाँचें")+"   %02d"%(index+1)
func inspect(g):
	if index<0 or g.page!="shed":return
	g.clear("shed_zoom")
	g.avatar.visible=false
	var n=props[index]
	if index not in seen:seen.append(index)
	g.cam.position=n.to_global(Vector3(.094,1.03,2.29))
	g.cam.look_at(n.to_global(Vector3(0,.457 if bike else .68,.08 if bike else .72)))
	g.cam.fov=47 if bike else 39
	light.position=g.cam.position-ORIGIN
	light.rotation=g.cam.rotation
	g.panel(-800,-800,3000,881,"081824fa",0)
	g.panel(-800,528,3000,1200,"081824fa",0)
	g.label(g.t("INSPECTION   /   |जाँच   /   ")+"%02d"%(index+1),50,16,619,47,26,g.GOLD,true)
	back_button=g.btn("Back to aisle|वापस जाएँ",50,614,354,68,walk.bind(g))
	if bike:
		g.label(g.t("Look at the front wheel and read the tag.   •   |आगे का पहिया और टैग मिलाओ।   •   ")+str(seen.size())+"/3",51,539,1165,64,22)
		if seen.size()==3:g.btn("Flag this frame|यही फ्रेम चुनें",763,614,456,68,verify.bind(g),true)
	else:
		var taken=seals[index] in recorded
		g.label("Seal already recorded|सील दर्ज है" if taken else mandate,51,539,1146,64,24)
		if not taken:confirm_button=g.btn("Check authority|आदेश मिलाएँ",752,614,461,68,verify.bind(g),true)
func verify(g):
	if g.page!="shed_zoom" or reveal:return
	var engine=ops.get_ref()
	if bike and seen.size()<3:return
	if (bike and (BIKES[index]!="618" or index==0)) or (not bike and seals[index] not in targets):
		engine.fail_check(g)
		g.message("Check withheld|जाँच रोकी गई","The stamp and brake must agree. Accuracy −3.|ठप्पा और ब्रेक दोनों मिलाओ। सटीकता −3।" if bike else "Outside the order. Duty score −9.|आदेश में शामिल नहीं है। अंक −9।" if g.career.enabled else "Outside the order. The crate stays shut. Accuracy −3.|आदेश में शामिल नहीं है। पेटी बंद रहेगी। सटीकता −3।",engine.start.bind(g))
		return
	if bike:
		engine.finish(g)
		return
	var s=g.file.s
	if seals[index] in recorded:return
	reveal=true
	confirm_button.visible=false
	back_button.visible=false
	var rack=props[index]
	var m=g.district
	var tray=m.group(rack,Vector3(0,1.419,0))
	m.piece(tray,"b",Vector3.ZERO,Vector3(2.55,.04,1.24),"1b2328")
	var tyre=TorusMesh.new()
	tyre.inner_radius=.259
	tyre.outer_radius=.355
	tyre.rings=30
	tyre.ring_segments=9
	m.shapes["tyre"]=tyre
	for j in [-1,1]:
		var hub=Vector3(j*.812,.095,0)
		m.piece(tray,"tyre",hub,Vector3.ONE,"151b21")
		m.piece(tray,"c",hub,Vector3(.541,.073,.541),"74736c")
		m.piece(tray,"c",hub+Vector3.UP*.01,Vector3(.482,.077,.482),"21252a")
		m.piece(tray,"c",hub+Vector3.UP*.03,Vector3(.167,.12,.167),"848681")
		m.piece(tray,"c",hub+Vector3.UP*.06,Vector3(.064,.13,.064),"323432")
		for k in 6:
			m.piece(tray,"b",hub+Vector3.UP*.052,Vector3(.502,.019,.023),"adada1",Vector3(0,k*PI/6,0))
		for k in [-1,1]:
			m.piece(tray,"b",Vector3(.15*j,.125,.168*k),Vector3(.038,.036,.449),"b73a21",Vector3(0,j*k*.69,0))
		m.piece(tray,"c",Vector3(.179*j,.087,.01),Vector3(.094,.158,.094),"af3e25")
		m.piece(tray,"c",Vector3(.179*j,.15,.01),Vector3(.053,.043,.053),"262324")
		m.piece(tray,"b",Vector3(0,.118,.365*j),Vector3(1.273,.047,.056),"963821")
		for y in [0,.04]:
			m.piece(tray,"c",Vector3(.022,.102+y,.062*j),Vector3(.043,1.03,.043),"a5a69f",Vector3(0,0,PI/2))
	m.piece(tray,"b",Vector3(0,.185,.02),Vector3(.282,.017,.134),"f7d691")
	var tag=m.signboard(tray,"FR   •   %03d"%(639+index),Vector3(0,.201,.018),.074,"162331")
	tag.rotation.x=-PI/2
	m.combine(tray)
	g.cam.position=rack.to_global(Vector3(0,4.11,1.36))
	g.cam.look_at(rack.to_global(Vector3(0,1.45,0)))
	g.cam.fov=45
	light.position=g.cam.position-ORIGIN
	light.rotation=g.cam.rotation
	aim=g.btn("Log recovered frame|फ्रेम दर्ज करें",751,612,464,73,record.bind(g),true)
	aim.visible=false
func record(g):
	if not reveal or not aim.visible:return
	var s=g.file.s
	if seals[index] in recorded:return
	recorded.append(seals[index])
	if recorded.size()==targets.size():ops.get_ref().finish(g)
	else:
		g.checkpoint()
		walk(g)
func close():
	if is_instance_valid(root):root.queue_free()
	props.clear()
	covers.clear()
	index=-1
	reveal=false
