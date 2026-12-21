# Offline capture of the game rig and an unmodified third-person gameplay shot.
extends SceneTree
var g
var dir=OS.get_environment("CAPTURE_DIR")
func _initialize():
	call_deferred("run")
func run():
	if dir=="":quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=8911
	g.clear("capture")
	g.cam.fov=39
	for i in 204:
		if i==0:
			g.player.position=Vector3(-16,0,-7.61)
			g.avatar.rotation.y=PI-.34
		if i<44:
			g.gait.update(g.avatar,0,1./24)
			g.cam.position=g.player.position+Vector3(-.84+i*.014,1.62,1.46+i*.009)
			g.cam.look_at(g.player.position+Vector3.UP*1.4)
		elif i<122:
			if i==44:
				g.avatar.rotation.y=PI/2
				g.player.position=Vector3(-12.1,0,-7.06)
			g.player.position.x-=1.96/24
			g.gait.update(g.avatar,1.96,1./24)
			g.cam.position=g.player.position+Vector3(-2.73+(i-44)*.044,1.25,2.56+(i-44)*.009)
			g.cam.look_at(g.player.position+Vector3.UP*.936)
		else:
			if i==122:
				g.spawn()
				g.player.position=Vector3(9,0,-7.21)
				g.yaw=-PI/2
				g.avatar.rotation.y=g.yaw
				g.file.s.phase=2
				g.hud()
				g.joy=Vector2.UP
				g.camera_follow()
			if i==143:g.toggle_sprint();g.joy=Vector2.UP
			if i==198:g.joy=Vector2.ZERO
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(dir+"/%04d.jpg"%i,.95)
		if i%24==0:print(i)
	quit()
