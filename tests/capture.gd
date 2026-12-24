extends SceneTree
var g
func _initialize():
	call_deferred("run")
func snap(id):
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	image.save_png(OS.get_environment("CAPTURE_DIR")+"/"+id+".png")
	print("Captured ",id," ",image.get_size()," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
func run():
	if OS.get_environment("CAPTURE_DIR").is_empty():
		quit(1)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=1
	g.menu()
	g.slot=9876
	await snap("menu")
	g.hud()
	await snap("station")
	g.player.position=Vector3(-16,.01,-12)
	await snap("desk")
	g.file.brief()
	g.player.position=Vector3.ZERO
	g.interact()
	g.order(0)
	await snap("junction")
	g.duty=false
	g.gesture=0
	g.file.clear_road(87)
	g.file.complaint(true)
	g.player.position=Vector3(17,.01,-6.56)
	g.yaw=-.65
	g.hud()
	await snap("market")
	for id in ["tea","stand","camera","clerk","driver","tea","terminal"]:
		for a in g.file.book.actions[id]:g.file.take(id,a[1])
	g.player.position=Vector3(-11,0,-14)
	g.file.s.video_copy=true
	g.playback(1)
	await snap("cctv")
	g.file.link("seal","log")
	g.file.link("film","roster")
	g.board("seal")
	await snap("board")
	g.hindi=true
	g.notebook()
	await snap("hindi")
	g.hud()
	g.player.position=Vector3(-16,.01,-7.56)
	g.yaw=0
	await snap("station_hi")
	quit()
