extends SceneTree
var g
var dir=OS.get_environment("CAPTURE_DIR")
func _initialize():call_deferred("run")
func run():
	if dir=="":quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=88622
	g.hindi=true
	g.spawn()
	g.file.s.phase=3
	g.file.s.cards=["bike","rumour"]
	g.player.position=Vector3(9,0,-7.1)
	g.yaw=-PI/2
	g.avatar.rotation.y=g.yaw
	g.hud()
	g.camera_follow()
	g.joy=Vector2.UP
	for i in 252:
		match i:
			42:g.exhibits.inspect(g)
			54:g.exhibits.flip()
			86:g.file.s.phase=3;g.file.s.video_copy=true;g.player.position=Vector3(-11,0,-14);g.exhibits.footage(g);g.exhibits.scrub(4.2,g);g.exhibits.play(g)
			112:g.exhibits.magnify_film(g)
			121:g.exhibits.play(g)
			133:
				g.file.s.cards=["bike","rumour","film"]
				g.present("tea")
			155:g.confront("tea","film")
			190:
				g.file.s.phase=5
				g.hud()
				g.yard.inspect(g,1)
			208:g.yard.inspect(g,1,1)
			225:
				g.file.s.recovered=true
				g.yard.inspect(g)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(dir+"/%04d.jpg"%i,.93)
		if i%30==0:print(i)
	quit()
