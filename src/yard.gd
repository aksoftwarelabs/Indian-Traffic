extends RefCounted
var bikes=[]
var selected=0
var lid
var slip
var ready_button
var lift=false
const KEY="recovery"
func create(g):
	var m=g.district
	var data=g.file.book.recovery
	g.file.book.places[KEY]=[17.5,9.05,"Seized vehicles|ज़ब्त वाहन"]
	for i in 3:
		var bike=m.bike(g,data.colours[i],data.marks[i])
		bike.position=Vector3(15+i*2.5,0,9.28)
		bike.rotation.y=-.34
		var plate=m.group(bike,Vector3(0,.98,-.749))
		m.piece(plate,"b",Vector3.ZERO,Vector3(.399,.108,.019),"f4eddd")
		m.signboard(plate,data.plates[i],Vector3(0,0,-.011),.094,"12202a",PI)
		m.piece(bike,"b",Vector3(.188,.562,.019),Vector3(.02,.112,.364),"ecd3a1")
		m.signboard(bike,data.frames[i],Vector3(.201,.562,.019),.088,"201914",PI/2)
		if i==data.correct:
			lid=bike.get_node("Seat")
			slip=m.group(bike,Vector3(0,.708,.557))
			m.piece(slip,"b",Vector3.ZERO,Vector3(.218,.011,.302),"f7dda2")
			for j in 7:m.piece(slip,"b",Vector3(0,.009,j*.032-.102),Vector3(.145 if j in [0,2,5] else .186,.003,.01),"694332")
			m.piece(slip,"b",Vector3(.048,.011,.072),Vector3(.056,.004,.051),"af281b")
		bike.visible=false
		bikes.append(bike)
func active(g):
	return g.file.s.phase==5 and not g.file.s.bagged and not bikes.is_empty()
func refresh(g):
	for bike in bikes:bike.visible=active(g)
	if lid:
		lid.rotation.x=0
		slip.visible=false
func inspect(g,index=0,view=0):
	if not active(g):return
	var r=g.file.book.recovery
	selected=int(r.correct) if g.file.s.recovered else index
	g.clear("recovery")
	g.avatar.visible=false
	var bike=bikes[selected]
	lift=g.file.s.recovered
	var eyes=[Vector3(1.12,1.32,-2.42),Vector3(1.22,.678,.092),Vector3(.864,1.53,.743)]
	var focus=[Vector3(0,.705,0),Vector3(.17,.575,0),Vector3(0,.711,.54)]
	if lift:view=2
	g.cam.position=bike.to_global(eyes[view])
	g.cam.fov=38 if view==0 else 29
	g.cam.look_at(bike.to_global(focus[view]))
	g.panel(-800,-850,3000,930,"071720fa",0)
	g.panel(-800,510,3000,1210,"081721fc",0)
	g.label(g.t("DISPATCH   /   BAY |डिस्पैच   /   बे ")+str(selected+1),56,15,717,53,27,g.GOLD,true)
	g.btn("Back|वापस",1056,12,167,57,g.hud)
	if lift:
		slip.visible=true
		g.label("Dev’s key fits. A folded slip is wedged under the seat.|देव की चाबी लग गई। सीट के नीचे मुड़ी हुई पर्ची फँसी है।",56,526,1158,77,24)
		ready_button=g.btn("Bag the slip|पर्ची सीलबंद करें",58,611,540,72,seal.bind(g),true)
		ready_button.visible=lid.rotation.x<-.85
	else:
		g.label("Naina’s warranty • SN 618   /   M-0837   /   silver moon. Verify the frame before releasing a bike.|नैना की वारंटी • SN 618   /   M-0837   /   चाँदी का चाँद। बाइक देने से पहले फ्रेम जाँचें।",56,522,1169,82,22)
		for j in 3:g.btn(str(j+1),58+j*96,614,83,69,inspect.bind(g,j,0),j==selected)
		g.btn("View bike|बाइक देखें" if view else "Frame number|फ्रेम नंबर",366,614,348,69,inspect.bind(g,selected,1-view))
		if view==1:g.btn("Check key|चाबी जाँचें",756,614,451,69,verify.bind(g,selected),true)
func verify(g,index):
	if g.file.recover(index):inspect(g)
	else:g.message("Key rejected|चाबी नहीं लगी","The registration and frame must both match the warranty. Accuracy −4.|नंबर और फ्रेम दोनों वारंटी से मिलाएँ। सटीकता −4।",inspect.bind(g,index))
func animate(dt):
	if lift:
		lid.rotation.x=move_toward(lid.rotation.x,-1.36,dt*1.3)
		ready_button.visible=lid.rotation.x<-.85
func seal(g):
	if not g.file.bag():return
	refresh(g)
	g.message("Bag 02   /   W4|थैली 02   /   W4","Dated 13 May. Eleven collections, badge 17-M. The slip predates the complaint. A printed badge alone cannot identify who approved it. File your findings at the station.|13 मई। ग्यारह वाहन, बैज 17-M। पर्ची शिकायत से पहले की है। छपे बैज से आदेश देने वाले का पता नहीं लगता। थाने में रिपोर्ट दें।",g.hud)
