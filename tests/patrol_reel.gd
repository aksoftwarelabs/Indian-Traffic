extends SceneTree
# Staged camera and input for the field-test preview. Run with isolated XDG_DATA_HOME.
var g
var dir=OS.get_environment("CAPTURE_DIR")
var frame=0
func _initialize():call_deferred("run")
func snap(hold=1):
	await RenderingServer.frame_post_draw
	var photo=root.get_texture().get_image()
	for j in hold:
		photo.save_jpg(dir+"/%04d.jpg"%frame,.94)
		frame+=1
func run():
	if dir=="":quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=984324
	g.hindi=false
	g.menu()
	g.night.begin(g,false)
	var d=g.drive
	var car=d.car.root
	g.clear("photo")
	g.avatar.visible=false
	var pickup=OS.get_environment("PICKUP")=="1"
	for i in (0 if pickup else 30):
		var u=i/29.
		d.car.animate(0,0,1./16,true,true,true)
		g.cam.position=car.to_global(Vector3(4.56-3.31*u,1.41+.57*u,-4.59-1.57*u))
		g.cam.fov=48
		g.cam.look_at(car.position+Vector3.UP)
		await snap()
	car.position=Vector3(43.8,0,-36.3)
	car.rotation.y=PI
	d.cam_angle=PI
	d.speed=5.3
	d.alert=true
	g.player.position=car.position
	g.hud()
	d.held[0]="go"
	if pickup:
		frame=78
		d.held.clear()
		d.speed=0
		car.position=Vector3(43.8,0,-19.54688)
		g.player.position=car.position
	for i in (0 if pickup else 48):
		if i==22:d.held[0]="stop"
		await snap()
	print("park ",car.position, " speed ",d.speed)
	d.dismount(g)
	for i in 22:
		g.joy=Vector2.UP if i<14 and g.player.position.distance_to(g.loc("eastgate"))>1.15 else Vector2.ZERO
		await snap()
	print("on foot ",g.player.position," ",g.nearest())
	g.interact()
	await process_frame
	await snap(41)
	g.file.s.night.seen=["eastgate","northtoll","westbay"]
	for j in [0,1,2]:
		g.night.inspect(g,j)
		await process_frame
		await snap(17)
	g.night.inspect(g,2,true)
	await process_frame
	await snap(21)
	g.night.proof(g,2,"")
	await process_frame
	await snap(28)
	print("frames ",frame)
	quit()
