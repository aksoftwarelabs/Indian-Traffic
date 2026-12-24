extends RefCounted
# Reusable exhibit viewer. The inspection table lives above the city and is hidden between visits.
var tag
var table
var seen=0
var angle=0.0
var flip_goal=0.0
var record_btn
var rotate_label
var zoom=false
var slider
var playing=false
var counter
var toggle
var shot
var player_time=0.0
var probe
const EDGES=[
	[0,-.10,.04,-.065,.035,-.08,0],
	[0,-.09,.06,-.16,.05,-.04,0],
	[0,.08,-.07,-.15,-.04,.06,0]]
const ORIGIN=Vector3(0,100,0)

func plate(m,parent,stub,index):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var edge=EDGES[index]
	for i in 6:
		var y=-.62+i*.2066667
		var x=.72+edge[i]
		var x2=.72+edge[i+1]
		var end=1.73 if stub else -1.73
		var a=Vector3(end,y,.044)
		var b=Vector3(x,y,.044)
		var c=Vector3(x2,y+.2066667,.044)
		var d=Vector3(end,y+.2066667,.044)
		for pt in [a,b,c,a,c,d]:st.add_vertex(pt)
		for pt in [b,c,c-Vector3(0,0,.088),b,c-Vector3(0,0,.088),b-Vector3(0,0,.088)]:st.add_vertex(pt)
		for pt in [a,c,b,a,d,c]:st.add_vertex(pt-Vector3(0,0,.088))
	var node=MeshInstance3D.new()
	st.generate_normals()
	node.mesh=st.commit()
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("ea752e")
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	node.material_override=mat
	parent.add_child(node)

func build(g):
	if table:return
	var m=g.district
	table=m.group(g,ORIGIN)
	tag=m.group(table,Vector3(.38,0,0))
	plate(m,tag,false,1)
	for side in [-1,1]:
		m.piece(tag,"b",Vector3(-.56,side*.60,0),Vector3(2.34,.044,.086),"b94c1d")
		m.piece(tag,"b",Vector3(-.57,side*.39,.048),Vector3(1.95,.018,.009),"7f381c")
		m.piece(tag,"b",Vector3(-.57,side*.39,-.048),Vector3(1.95,.018,.009),"7f381c")
	m.piece(tag,"b",Vector3(-1.721,0,0),Vector3(.06,1.24,.087),"b94c1d")
	for side in [-1,1]:
		m.piece(tag,"c",Vector3(-1.36,.03,side*.061),Vector3(.391,.08,.391),"c8b18b",Vector3(PI/2,0,0))
		m.piece(tag,"c",Vector3(-1.36,.03,side*.107),Vector3(.235,.017,.235),"142531",Vector3(PI/2,0,0))
	for k in 27:
		m.piece(tag,"b",Vector3(-.93+.049*k,-.222,.06),Vector3(.012 if k%3 else .034,.153,.009),"562b20")
	for row in [["W4   /   ASSET  CONTROL",-.52,.482,.055,.144,0.0],["BATCH   B6",-.281,.113,.055,.28,0.0],["VOID   IF   BROKEN",-.53,-.492,.055,.133,0.0],["YARD    /    DISPATCH",-.52,.478,-.055,.141,PI],["Y-41",-.287,.024,-.055,.524,PI],["NOT  A  TOW  ORDER",-.531,-.484,-.055,.137,PI]]:
		m.signboard(tag,row[0],Vector3(row[1],row[2],row[3]),row[4],"42221b",row[5])
	m.piece(table,"b",Vector3(0,0,-3),Vector3(40,25,.13),"10252e")
	for i in range(-14,15):
		m.piece(table,"b",Vector3(i*.416,0,-2.9),Vector3(.008,9,.01),"213d4a")
		m.piece(table,"b",Vector3(0,i*.416,-2.9),Vector3(13,.008,.01),"213d4a")
	probe=m.group(table,Vector3(.38,0,0))
	for j in 3:
		var n=m.group(probe)
		plate(m,n,true,j)
		m.piece(n,"b",Vector3(1.314,0,.05),Vector3(.595,.814,.024),"dd6326")
		m.signboard(n,"B6",Vector3(1.32,0,.075),.36,"361e1c")
	var light=OmniLight3D.new()
	table.add_child(light)
	light.position=Vector3(-1,2,2)
	light.light_energy=2
	light.omni_range=7

func desk(g,mode):
	g.clear(mode)
	build(g)
	table.visible=true
	g.cam.fov=41
	g.cam.position=ORIGIN+Vector3(0,0,4.2)
	g.cam.look_at(ORIGIN)
	g.panel(-900,-900,3200,995,"081a25fa",0)
	g.panel(-900,545,3200,1200,"081a25fa",0)
	g.label("17-A     /    01      •      PARKING RAIL|17-A     /    01      •      पार्किंग रेलिंग",49,17,890,55,27,g.GOLD,true)
	tag.rotation.y=0
	probe.visible=mode=="lab"
	g.btn("Back|वापस",1061,16,161,59,g.question.bind("terminal" if mode=="lab" else "stand"))
func inspect(g):
	desk(g,"seal")
	angle=0.0
	flip_goal=0.0
	seen=1
	rotate_label=g.label("",53,560,1158,61,23)
	g.btn("Flip tag|पलटें",53,629,281,65,flip,true)
	g.btn("Zoom|ज़ूम",352,629,191,65,magnify.bind(g))
	record_btn=g.btn("Log both marks|दोनों निशान लिखें",796,629,420,65,transcribe.bind(g),true)
	zoom=false
	spin(g,0)
func flip():
	flip_goal=roundf(flip_goal/PI+1)*PI
func magnify(g):
	zoom=not zoom
	g.cam.fov=31 if zoom else 41
func spin(g,dt):
	angle=move_toward(angle,flip_goal,dt*5.8)
	tag.rotation.y=angle
	var c=cos(angle)
	tag.position.x=.48*c
	if abs(c)>.95:seen=seen|(1 if c>0 else 2)
	record_btn.visible=seen==3
	rotate_label.text=g.t("Drag sideways or flip the seal. Read the batch and the yard number.|सील को खींचकर या पलटकर बैच और यार्ड नंबर पढ़ें।" if seen!=3 else "Both sides inspected. Record the two marks before sealing the bag.|दोनों तरफ़ जाँच हो गई। थैली बंद करने से पहले दोनों निशान लिखें।")
func transcribe(g):
	if seen!=3:return
	g.sheet("Evidence bag 01|सबूत थैली 01","17-A   /   RAIL",inspect.bind(g))
	g.label("Which serial and batch did you see?|कौन सा नंबर और बैच देखा था?",130,192,980,75,26)
	for j in 3:g.btn(["Y-14   /   B6","Y-41   /   B8","Y-41   /   B6"][j],130,289+j*105,975,80,seal_result.bind(g,j))
func seal_result(g,j):
	if j!=2:
		g.message("Read both sides|दोनों तरफ़ पढ़ें","The marks do not match. No evidence has been entered.|निशान नहीं मिलते। सबूत अभी दर्ज नहीं हुआ।",inspect.bind(g))
		return
	g.record_verified("stand","seal")
func compare(g,index=0):
	desk(g,"lab")
	for j in 3:
		probe.get_child(j).visible=j==index
		g.btn("ABC"[j],54+j*113,629,102,65,compare.bind(g,j),index==j)
	tag.position.x=.38
	probe.position.x=.40
	g.label("All three stubs say B6. Compare the gap along the entire torn edge.|तीनों पर B6 है। फटे किनारे की पूरी लंबाई का मिलान करें।",53,557,1158,63,22)
	g.btn("Separate|अलग करें",411,629,234,65,separate.bind(g))
	g.btn("Submit match|मिलान जमा करें",806,629,392,65,lab_result.bind(g,index),true)
func separate(g):
	probe.position.x=.4 if probe.position.x>.5 else .8
func lab_result(g,index):
	if EDGES[index]!=EDGES[1]:
		g.message("Fit rejected|मिलान गलत","An overlap or gap remains. A matching batch alone cannot identify a stub.|कुछ हिस्सा चढ़ा है या जगह खाली है। सिर्फ़ बैच मिलने से टुकड़ा तय नहीं होता।",compare.bind(g,index))
		return
	g.record_verified("terminal","lab")

func close(g):
	if table:table.visible=false
	g.cam.fov=60
	g.camera_follow()
	playing=false

# Excerpts are separated by a documented gap. We never depict an unrecorded loading event.
func footage(g):
	if not g.pc.ready(g):
		g.pc.route(g)
		return
	g.clear("cctv")
	g.avatar.visible=false
	for c in g.traffic.cars:c.model.visible=false
	for npc in g.district.actors.values():npc.visible=false
	for row in g.district.stroll:row[0].visible=false
	g.panel(-900,-900,3200,983,"071721fc",0)
	g.panel(-900,523,3200,1200,"071721fc",0)
	counter=g.label("",49,16,644,52,26,g.WHITE,true)
	g.btn("Zoom|ज़ूम",820,12,174,58,magnify_film.bind(g))
	g.btn("Back|वापस",1015,12,191,58,g.pc.open.bind(g))
	slider=HSlider.new()
	slider.min_value=0
	slider.max_value=12
	slider.step=.02
	g.put(slider,73,526,1121,57)
	slider.value_changed.connect(scrub.bind(g))
	toggle=g.btn("Play|चलाएँ",58,630,181,66,play.bind(g))
	for j in 3:g.btn(["06:14","06:15","06:16"][j],254+j*158,630,145,66,scrub.bind([0,5,10][j],g))
	shot=g.btn("Tag frame|फ़्रेम चुनें",855,630,343,66,identify.bind(g),true)
	g.label("Three clips with gaps   •   Pause where the bike and truck ID appear together.|बीच में अंतर वाले तीन क्लिप   •   बाइक और ट्रक का नंबर साथ दिखने पर रोकें।",58,578,1162,44,19,g.FAINT)
	zoom=false
	scrub(0,g)
func magnify_film(g):
	zoom=not zoom
	frame(g)
func play(g):
	if player_time>=12:player_time=0
	playing=not playing
	frame(g)
func scrub(t,g):
	player_time=t
	playing=false
	frame(g)
func tick(g,dt):
	if g.page=="seal":spin(g,dt)
	elif g.page=="recovery":g.yard.animate(dt)
	elif g.page=="cctv" and playing:
		player_time=minf(12,player_time+dt)
		if player_time>=12:playing=false
		frame(g)
func frame(g):
	var part=0 if player_time<4 else 1 if player_time<9 else 2
	var second=[50,8,0][part]+int(player_time-[0,4,9][part])
	counter.text="CAM 03     /     14 MAY     •     06:%02d:%02d    /   %d"%[14+part,second,part+1]
	slider.set_value_no_signal(player_time)
	toggle.text=g.t("Pause|रोकें" if playing else "Play|चलाएँ")
	shot.visible=not playing
	g.cam.fov=26 if zoom else 41
	g.cam.position=Vector3(20.8,4.25,-9.42)
	g.truck.visible=part!=0
	g.truck.rotation.y=PI/2
	var t=maxf(0,player_time-5.5)
	var dx=.235*t*t if part!=2 else 5.3+(player_time-9)*2
	g.truck.position=Vector3(16-dx,0,-3.85)
	g.motorcycle.position=Vector3(16,0,-8.61) if part==0 else g.truck.position+Vector3(.75,.895,0)
	g.motorcycle.rotation.y=PI/2
	g.motorcycle.visible=true
	g.cam.look_at(Vector3(16,.74,-8.61) if part==0 else Vector3(15.6,.79,-3.85))
func identify(g):
	if playing:return
	if player_time<4 or player_time>=9:
		g.message("Frame too weak|फ़्रेम साफ़ नहीं","Select a closer view showing both the vehicle mark and the load.|ऐसा नज़दीकी दृश्य चुनें जिसमें वाहन का निशान और लदा सामान दोनों दिखें।",footage.bind(g))
		return
	g.sheet("What does this frame establish?|फ़्रेम से क्या पता चला?",counter.text,footage.bind(g))
	for j in 3:g.btn(["A rider in a red jacket left on SN-618|लाल जैकेट वाला बाइक चला कर गया","T-9 carried a blue bike with a silver moon|T-9 पर चाँद वाली नीली बाइक थी","The driver’s face identifies Dev|चालक के चेहरे से देव की पहचान हुई"][j],126,221+j*104,1002,79,frame_result.bind(g,j))
func frame_result(g,j):
	if not g.pc.ready(g):return
	if j==1:g.record_verified("camera","film")
	else:g.message("Keep observing|दोबारा देखें","A frame can establish only what is visible. Check the mirror and the load.|जो दिखता है वही दर्ज करें। शीशा और लदा सामान देखें।",footage.bind(g))
