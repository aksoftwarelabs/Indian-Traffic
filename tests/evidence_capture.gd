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
	g.slot=8891
	g.spawn()
	g.file.s.phase=3
	g.file.s.cards=["bike","rumour"]
	g.file.s.phase=5
	g.hud()
	for j in 3:
		g.yard.inspect(g,j)
		await snap("bay"+str(j))
		g.yard.inspect(g,j,1)
		await snap("frame"+str(j))
	g.file.s.recovered=true
	g.yard.inspect(g)
	g.yard.animate(2)
	await snap("slip")
	g.file.s.phase=3
	g.hud()
	g.exhibits.inspect(g)
	await snap("front")
	g.exhibits.flip()
	g.exhibits.spin(g,1)
	await snap("back")
	for j in 3:
		g.exhibits.compare(g,j)
		await snap("stub"+str(j))
	g.file.s.phase=3;g.file.s.video_copy=true;g.player.position=Vector3(-11,0,-14);g.exhibits.footage(g)
	await snap("park")
	g.exhibits.scrub(5,g)
	await snap("film")
	g.exhibits.magnify_film(g)
	await snap("zoom")
	g.exhibits.scrub(10,g)
	await snap("away")
	g.file.s.cards=["bike","denial","film","lab","seal","log","roster","rumour","amend","alibi"]
	g.hindi=true
	g.present("driver")
	await snap("question")
	g.confront("driver","roster")
	await snap("response")
	quit()
