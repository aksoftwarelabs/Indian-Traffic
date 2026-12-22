extends SceneTree
var g
var dir=OS.get_environment("CAPTURE_DIR")
func _initialize():call_deferred("run")
func snap(key):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(dir+"/"+key+".jpg",.95)
	print(key)
func run():
	if dir=="":quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=984321
	g.menu()
	await snap("menu")
	g.night.title(g)
	await snap("nightfile")
	g.night.begin(g,false)
	await snap("drive")
	g.clear("photo")
	g.avatar.visible=false
	var car=g.drive.car.root
	g.drive.car.animate(0,0,.18,true,true,true)
	g.cam.position=car.to_global(Vector3(3.9,1.48,-5.05))
	g.cam.fov=50
	g.cam.look_at(car.position+Vector3.UP)
	await snap("front")
	car.position=Vector3(47,0,-12)
	car.rotation.y=0
	g.drive.cam_angle=0
	g.hud()
	await snap("ring")
	g.drive.dismount(g)
	g.citymap()
	await snap("map")
	g.file.s.night.seen=["eastgate","northtoll","westbay"]
	for i in 3:
		g.night.inspect(g,i)
		await snap("van"+str(i))
		g.night.inspect(g,i,true)
		await snap("roof"+str(i))
	g.menu()
	g.hindi=true
	g.night.begin(g,false)
	await snap("hi")
	quit()
