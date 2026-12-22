extends SceneTree
var count=0
var fails=0
var g
var d
func _initialize():call_deferred("run")
func test(ok,name):
	count+=1
	if not ok:
		printerr("FAIL ",name)
		fails+=1
func press(prefix):
	for n in g.ui.get_children():
		if n is Button and n.visible and n.text.begins_with(prefix):
			n.pressed.emit()
			test(true,prefix)
			return
	test(false,"button "+prefix)
func wait_ticks(n):
	for i in n:await physics_frame
func finger(id,key,pressed):
	var e=InputEventScreenTouch.new()
	e.index=id
	e.position=d.keys[key].get_rect().get_center()+g.ui.global_position
	e.pressed=pressed
	g._input(e)
func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=89219
	g.hindi=false
	g.side=1
	g.menu()
	d=g.drive
	var main_path=g.path()
	press("Night patrol")
	press("New patrol")
	await wait_ticks(3)
	var path=g.path()
	test(g.night.enabled and d.riding and g.page=="drive" and path!=main_path,"independent slot")
	test(not g.avatar.visible and d.engine.playing,"motor and driver")
	finger(1,"go",true)
	await wait_ticks(36)
	test(d.speed>1.7 and d.car.wheel_angle!=0,"engine movement")
	test(not d.dismount(g) and d.riding,"no unsafe exit")
	finger(2,"left",true)
	await wait_ticks(10)
	test(d.steering>0 and d.down("go"),"multi-touch steering")
	finger(1,"go",false)
	finger(2,"left",false)
	finger(3,"stop",true)
	await wait_ticks(35)
	finger(3,"stop",false)
	test(is_zero_approx(d.speed),"brake")
	press("Select reverse")
	finger(1,"go",true)
	await wait_ticks(14)
	test(d.speed<0,"reverse")
	press("Menu")
	test(d.held.is_empty() and not d.engine.playing,"menu pauses motor")
	press("Resume")
	press("Lights")
	press("Beacon")
	await wait_ticks(5)
	test(not d.car.beams[0].visible and d.car.flash.visible,"warning and light switches")
	press("Map")
	press("West repair bay")
	test(g.route()=="westbay","night waypoint")
	press("Map")
	press("Follow current case")
	test(g.route()=="eastgate","return to lead")
	finger(1,"go",true)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	test(g.page!="drive" and d.held.is_empty() and not d.engine.playing,"background suspends driving")
	press("Resume")
	test(d.riding and g.page=="drive","map restores controls")
	d.speed=0
	press("Exit SUV")
	test(g.page=="play" and not d.riding and d.near(g),"safe exit")
	g.hud()
	press("Enter SUV")
	test(d.riding,"remount")
	d.car.root.position=Vector3(47,0,13)
	d.car.root.rotation.y=0
	d.reverse=false
	for i in 60:d.step(g,1./60,true,false,0)
	test(d.car.root.position.z<11.1 and d.speed>4,"road motion")
	d.car.root.position=Vector3(51,0,15)
	d.car.root.rotation.y=-PI/2
	d.speed=10
	for i in 50:d.step(g,1./60,true,false,0)
	test(d.car.root.position.x<51.1 and d.speed==0,"outer edge")
	var saved=g.traffic.cars[0].u
	g.traffic.cars[0].u=-21
	d.car.root.position=Vector3(-26,0,-2.55)
	d.speed=8
	for i in 60:d.step(g,1./60,true,false,0)
	test(d.car.root.position.x< -25 and d.speed==0,"traffic contact guard")
	g.traffic.cars[0].u=saved
	test(not d.paved(Vector3(-15,0,-15)) and d.paved(Vector3(-15,0,47)),"pavement")
	# Follow the entire loop using the real bicycle model without traffic at the crossings.
	var traffic=g.traffic.cars
	g.traffic.cars=[]
	d.reset(g)
	for i in 155:d.step(g,1./60,true,false,0)
	test(d.car.root.position.x> -13.6 and d.speed>6,"drive out of bay straight")
	d.riding=true
	d.car_body.collision_layer=0
	d.car.root.position=Vector3(47,0,0)
	d.car.root.rotation.y=0
	d.speed=0
	d.steering=0
	var goals=[Vector3(47,0,-41),Vector3(44,0,-45),Vector3(40,0,-47)]
	for side in [1,2,3]:
		for i in 3:goals.append(goals[i].rotated(Vector3.UP,side*PI/2))
	goals.append(Vector3(47,0,0))
	for target in goals:
		for tick in 1500:
			var delta=target-d.car.root.position
			if delta.length()<2.5:break
			var error=angle_difference(d.car.root.rotation.y,atan2(-delta.x,-delta.z))
			d.step(g,1./60,d.speed<4.5,false,clampf(error*2.3,-1,1))
		test(d.car.root.position.distance_to(target)<2.52,"loop "+str(target)+" at "+str(d.car.root.position))
	g.traffic.cars=traffic
	d.speed=0
	d.dismount(g)
	d.car.root.position=Vector3(43.8,0,-19.54688)
	d.car.root.rotation.y=PI
	g.pitch=-.18
	g.yaw=2.05
	for step in 8:
		g.player.position=Vector3(42.05-.15*step,0,-19.28+.076*step)
		g.camera_follow()
		test(g.cam.position.x<42.7,"parked roof clears walking camera")
	g.player.position=Vector3(40.8,0,-18.2)
	g.player.velocity=Vector3.ZERO
	await wait_ticks(4)
	test(g.nearest()=="eastgate","first booth")
	g.interact()
	press("Continue patrol")
	press("Menu")
	press("Save and exit")
	press("Night patrol")
	press("Resume patrol")
	test(d.riding and g.target()=="northtoll","restore checkpoint")
	d.dismount(g)
	for key in ["northtoll","westbay","depot"]:
		g.player.position=g.loc(key)+g.loc(key).normalized()*.84
		g.player.velocity=Vector3.ZERO
		await wait_ticks(3)
		test(g.nearest()==key,"site "+key)
		g.interact()
		if key!="depot":press("Continue patrol")
	press("Roof")
	press("02")
	press("03")
	var s=g.file.s.night
	test(s.seen.size()==3 and s.views.size()==3 and not s.proved,"inspect all")
	g.night.review(g,s.variant,"01")
	test(not s.proved and s.errors==1,"plate alone invalid")
	g.night.review(g,(s.variant+1)%3,"12")
	test(not s.proved and s.errors==2,"wrong van")
	g.night.review(g,s.variant,"21")
	test(s.proved,"joint corroboration")
	press("Secure boxes")
	test(s.choice==1 and g.target()=="" and g.file.s.xp>0,"night conclusion")
	var score=g.file.s.xp
	g.night.finish(g,0)
	test(score==g.file.s.xp and s.choice==1,"no replay")
	test(g.file.restore(path) and g.file.s.night.choice==1,"saved verdict")
	s=g.file.s.night
	var bad=s.duplicate(true)
	bad.seen=["northtoll","northtoll","westbay"]
	test(not g.night.valid(bad),"corrupt evidence")
	for variant in 3:
		g.night.arrange(variant)
		for j in 3:
			for pair in ["01","02","12","21"]:
				test(g.night.supported(j,pair)==(j==variant and pair in ["12","21"]),"unique physical match")
	g.night.arrange(s.variant)
	s.choice=-1
	s.proved=false
	g.night.inspect(g,s.variant)
	press("Check this van")
	press("Toll photo")
	press("Salim")
	press("Submit")
	press("Hold the registered")
	test(s.choice==0 and g.file.s.xp==score-38,"unjust detention costs rating")
	for suffix in ["",".bak"]:DirAccess.remove_absolute(path+suffix)
	g.sound.silence()
	var stop=Time.get_ticks_msec()+400
	while Time.get_ticks_msec()<stop:
		OS.delay_msec(10)
		await process_frame
	g.queue_free()
	await process_frame
	print("PATROL ",count," FAILED ",fails)
	quit(int(fails>0))
