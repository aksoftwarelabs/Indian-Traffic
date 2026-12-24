extends SceneTree
var g
func _initialize():
	call_deferred("run")
func snap(id,eye,aim,fov=48):
	g.cam.fov=fov
	g.cam.position=eye
	g.cam.look_at(aim)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(OS.get_environment("STILLS_DIR")+"/"+id+".jpg",.86)
	print(id)
func run():
	if OS.get_environment("STILLS_DIR").is_empty():
		quit(1)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.ui.visible=false
	for c in g.traffic.cars:c.model.visible=false
	g.clear("pose")
	g.avatar.visible=false
	await snap("station",Vector3(-6,2.24,-2.3),Vector3(-16,2,-11))
	await snap("chief",Vector3(-15.7,1.48,-14.23),Vector3(-16,1.32,-16.65),37)
	for c in g.traffic.cars:c.model.visible=true
	await snap("cross",Vector3(3,10,10),Vector3(-3,0,0),64)
	await snap("owner",Vector3(10.25,1.55,-6.28),Vector3(11,1.31,-8.5),40)
	await snap("stand",Vector3(17.1,1.16,-8.02),Vector3(16,.565,-9.8))
	await snap("tea",Vector3(20,1.48,-6.85),Vector3(21.24,1.26,-9),43)
	await snap("clerk",Vector3(13.21,1.63,7.7),Vector3(12,1.32,10),42)
	await snap("driver",Vector3(20.6,1.62,7.8),Vector3(22,1.35,10),40)
	await snap("terminal",Vector3(-11.75,1.53,-14),Vector3(-11,1.14,-15.4))
	for i in 3:
		g.player.position=Vector3(-11,0,-14)
		g.file.s.video_copy=true
		g.file.s.phase=3
		g.playback(i)
		await snap("film"+str(i),Vector3(21,4.56,-10.1),Vector3(15,.73,-5.63),56)
	quit()
