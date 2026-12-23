extends RefCounted
const HOME=Vector3(-24,0,-7.0)
const FACE=-1.90
var car=preload("res://src/cruiser.gd").new()
var riding=false
var speed=0.
var steering=0.
var alert=false
var headlights=true
var reverse=false
var cam_angle=FACE
var close_view=false
var keys={}
var held={}
var speed_label
var goal
var brake_note
var gear
var lamp
var beacon
var leave
var mini
var tip=""
var tip_time=0.
var safe_km=0.
var strikes=0
var brake_time=0.
var engine
var car_body
var last_contact=0.

func build(g):
	car.build(g.district,g)
	car_body=StaticBody3D.new()
	car.root.add_child(car_body)
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=Vector3(1.95,1.798,4.39)
	shape.position.y=.942
	car_body.add_child(shape)
	engine=g.sound.voices.motor
	reset(g)
func reset(g):
	release()
	riding=false
	car_body.collision_layer=1
	car.root.position=HOME
	car.root.rotation.y=FACE
	car.previous=0
	speed=0
	steering=0
	reverse=false
	close_view=false
	alert=false
	headlights=true
	tip_time=0
	strikes=0
	last_contact=0.
	safe_km=0
	brake_time=0
	car.animate(0,0,.02,false,false,false)
	cam_angle=FACE
func release():
	held.clear()
	keys.clear()
	if engine:engine.stop()
func near(g):
	var p=car.root.to_local(g.player.position)
	return not riding and g.player.position.y<1.0 and absf(p.x)<3.55 and absf(p.z)<3.7
func board(g):
	if not near(g) or g.duty or g.page!="play":return
	riding=true
	car_body.collision_layer=0
	cam_angle=car.root.rotation.y
	g.player.velocity=Vector3.ZERO
	g.player.position=car.root.position
	g.crouch=false
	g.sprint=false
	g.first=false
	g.sound.play("radio")
	g.hud()
func note(text):
	tip=text
	tip_time=2.0
func empty_spot(g,p):
	if maxf(absf(p.x),absf(p.z))>54.5:return false
	var query=PhysicsShapeQueryParameters3D.new()
	query.shape=CapsuleShape3D.new()
	query.shape.radius=.33
	query.shape.height=1.77
	query.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*.94)
	query.exclude=[g.player.get_rid(),car_body.get_rid()]
	if not g.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():return false
	for c in g.traffic.cars:
		var d=p-g.traffic.point(c)
		if absf(d.x if c.lane<2 else d.z)<3.2 and absf(d.z if c.lane<2 else d.x)<1.46:return false
	if g.night.enabled:
		for van in g.night.vans:
			var q=van.to_local(p)
			if absf(q.x)<1.28 and absf(q.z)<2.41:return false
	for walker in g.district.stroll:
		if walker[0].position.distance_to(p)<.7:return false
	return true
func dismount(g):
	if not riding:return false
	if absf(speed)>.2:
		note("Brake before leaving|पहले ब्रेक लगाएँ")
		return false
	for offset in [Vector3(1.75,0,-.27),Vector3(-1.75,0,-.27),Vector3(0,0,3.12)]:
		var p=car.root.to_global(offset)
		if not empty_spot(g,p):continue
		car_body.collision_layer=1
		riding=false
		alert=false
		speed=0
		steering=0
		reverse=false
		car.animate(0,0,.02,false,false,false)
		g.player.position=p+Vector3.UP*.015
		g.yaw=car.root.rotation.y
		var dest=g.target()
		if dest!="":
			var delta=g.loc(dest)-p
			g.yaw=atan2(-delta.x,-delta.z)
		g.avatar.rotation.y=g.yaw
		g.pitch=-.18
		g.hud()
		return true
	note("Both doors blocked • move a little|दोनों तरफ़ रुकावट है • गाड़ी थोड़ा आगे करें")
	return false
func pedal(g,key,label,x,y,w,h):
	if g.side<0:x=1280-x-w
	var box=g.panel(x,y,w,h,"142632ec",16)
	box.add_theme_stylebox_override("panel",g.skin("122532ed",16,"60808a"))
	g.label(label,x,y,w,h,24,g.WHITE,true,true)
	keys[key]=box
func pointer(id,p,down):
	if not down:held.erase(id);return
	for key in keys:
		if keys[key].get_rect().has_point(p):
			held[id]=key
			return
func down(key):
	return key in held.values()
func hud(g):
	g.clear("drive")
	g.avatar.visible=false
	g.playing=true
	g.panel(24,22,560,98,"081720eb")
	g.panel(24,22,5,98,g.GOLD)
	g.label(g.career.title(g) if g.career.enabled else "SURYANAGAR    /    PATROL  42|सूर्यनगर    /    गश्त  42",44,27,526,34,19,g.GOLD,true)
	goal=g.label("",45,58,523,57,20)
	mini=g.MapView.new()
	mini.game=g
	g.put(mini,1084,22,166,166)
	g.btn("Map|नक्शा",1084,190,166,52,g.citymap)
	g.btn("Case file|केस फ़ाइल",620,24,159,57,g.notebook)
	g.btn("View|दृश्य",793,24,121,57,view)
	g.btn("Menu|मेन्यू",925,24,134,57,g.pause_game)
	g.panel(477,592,326,105,"091a25ed",14)
	speed_label=g.label("",484,599,312,53,33,g.WHITE,true,true)
	brake_note=g.label("",485,647,310,44,18,g.GOLD,false,true)
	gear=g.btn("",(50 if g.side>0 else 974),431,256,65,shift)
	lamp=g.btn("",56,350,221,61,lights)
	beacon=g.btn("",1003,350,221,61,warning)
	leave=g.btn("Exit SUV|उतरें",975 if g.side>0 else 49,431,256,65,dismount.bind(g))
	pedal(g,"left","‹   LEFT|‹   बायाँ",49,527,148,154)
	pedal(g,"right","RIGHT   ›|दायाँ   ›",210,527,148,154)
	pedal(g,"stop","BRAKE|ब्रेक",923,528,143,154)
	pedal(g,"go","DRIVE|चलें",1080,528,150,154)
	engine.play()
	camera(g,.02)
	display(g)
func shift():
	if absf(speed)>.2:
		note("Stop before shifting|पहले गाड़ी रोकें")
		return
	speed=0
	reverse=not reverse
func lights():headlights=not headlights
func warning():alert=not alert
func view():close_view=not close_view
func display(g):
	speed_label.text=("R" if reverse else "D")+"     %02d   km/h"%roundi(absf(speed)*3.6)
	brake_note.text=g.t(tip) if tip_time>0 else g.t("Hold pedals to drive|चलाने के लिए दबाए रखें")
	gear.text=g.t("Select drive|आगे चलें" if reverse else "Select reverse|रिवर्स लें")
	lamp.text=g.t("Lights on|लाइट चालू" if headlights else "Lights off|लाइट बंद")
	beacon.text=g.t("Beacon on|बीकन चालू" if alert else "Beacon off|बीकन बंद")
	goal.text=g.drive_goal()
	mini.queue_redraw()
	for k in keys:keys[k].modulate=Color("ffaa48") if down(k) else Color.WHITE
func paved(p):
	var a=absf(p.x)
	var b=absf(p.z)
	var rim=maxf(a,b)
	if rim>52.92:return false
	if rim>=41.08 or minf(a,b)<5.44:return true
	return p.z> -9.02 and p.z<0 and p.x> -27.42 and p.x< -13.8
func allowed(g,p,heading):
	var pose=Transform3D(Basis(Vector3.UP,heading),p)
	for x in [-.98,.98]:
		for z in [-2.22,0,2.22]:
			if not paved(pose*Vector3(x,0,z)):return 1
	var inv=pose.affine_inverse()
	for row in g.district.stroll:
		var person=inv*row[0].position
		if absf(person.x)<1.36 and absf(person.z)<2.725:return 2
	for c in g.traffic.cars:
		var delta=g.traffic.point(c)-p
		if delta.length_squared()>26:continue
		var f=2.09 if c.lane<2 else .983
		var w=.983 if c.lane<2 else 2.09
		var cos_y=absf(cos(heading))
		var sin_y=absf(sin(heading))
		if absf(delta.x)>f+.973*cos_y+2.219*sin_y or absf(delta.z)>w+.973*sin_y+2.219*cos_y:continue
		var local=inv.basis*delta
		if absf(local.x)<.973+f*cos_y+w*sin_y and absf(local.z)<2.219+f*sin_y+w*cos_y:return 2
	return 0
func step(g,dt,throttle,brake,direction):
	var v=absf(speed)
	var limit=5.1 if reverse else 14.8
	v=move_toward(v,limit if throttle and not brake else 0.0,dt*(10.6 if brake else 4.15 if throttle else 2.62))
	steering=move_toward(steering,direction*lerpf(.623,.314,v/14.8),dt*(2.2 if direction!=0 else 3.2))
	speed=-v if reverse else v
	var diff=speed*dt*tan(steering)/2.734
	var heading=car.root.rotation.y
	var next=car.root.position+Vector3.FORWARD.rotated(Vector3.UP,heading+diff*.5)*speed*dt
	var blocked=allowed(g,next,heading+diff) if v>.001 else 0
	if blocked:
		if v>3.8 and last_contact<=0.0:
			strikes+=1
			last_contact=1.7
			g.sound.play("horn")
		note("Kerb • steer away|किनारा • गाड़ी मोड़ें" if blocked==1 else "Traffic • auto brake|ट्रैफ़िक • ऑटो ब्रेक")
		speed=0
	else:
		car.root.position=next
		car.root.rotation.y+=diff
		safe_km+=absf(speed)*dt*.001
	tip_time=maxf(0,tip_time-dt)
	last_contact=maxf(0,last_contact-dt)
	car.animate(speed,steering,dt,brake or blocked!=0,headlights,alert)
	engine.pitch_scale=.77+absf(speed)*.092
	g.player.position=car.root.position
func tick(g,dt):
	var turn=int(down("left") or Input.is_key_pressed(KEY_A))-int(down("right") or Input.is_key_pressed(KEY_D))
	step(g,dt,down("go") or Input.is_key_pressed(KEY_W),down("stop") or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_SPACE),turn)
	camera(g,dt)
	display(g)
func camera(g,dt):
	var dest=car.root.rotation.y+(PI if reverse else 0.0)
	cam_angle=lerp_angle(cam_angle,dest,minf(1,dt*8.3))
	g.yaw=cam_angle
	var pivot=car.root.position+Vector3.UP*1.24
	var eye=pivot+Vector3(0,2.85 if not close_view else 1.82,6.96 if not close_view else 5.21).rotated(Vector3.UP,cam_angle)
	var query=PhysicsRayQueryParameters3D.create(pivot,eye,1,[g.player.get_rid(),car_body.get_rid()])
	var hit=g.get_world_3d().direct_space_state.intersect_ray(query)
	if hit:
		var distance=pivot.distance_to(hit.position)
		eye=pivot.move_toward(eye,maxf(.5,distance-.21))
		eye.y+=maxf(0,5.5-distance)
	g.cam.position=eye
	g.cam.fov=62
	g.cam.look_at(pivot+Vector3.FORWARD.rotated(Vector3.UP,cam_angle)*2.18)
