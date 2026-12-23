extends SceneTree
var g
var dir=OS.get_environment("CAPTURE_DIR")
func _initialize():call_deferred("run")
func snap(key):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(dir+"/"+key+".jpg",.96)
	print(key)
func run():
	if dir=="":quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=9432
	g.hindi=false
	g.menu()
	await snap("menu")
	var c=g.career
	c.enter(g)
	await snap("roster")
	g.hindi=true
	c.roster(g)
	await snap("hindi")
	g.hindi=false
	c.select(g,1)
	await snap("brief")
	c.w.step=c.q.places.size()
	c.review(g)
	await snap("verify")
	for i in 2:
		c.lineup.choose(g,1)
		c.lineup.details(g)
		await snap("view"+str(i))
	g.hindi=true
	c.p.jobs[1].done=5
	c.select(g,1)
	c.w.step=c.q.places.size()
	c.review(g)
	c.lineup.details(g)
	await snap("bayhi")
	g.hindi=false
	g.hud()
	await snap("hud")
	c.book(g)
	await snap("book")
	g.clear("motion")
	g.district.weather(0)
	g.player.position=Vector3(15,0,-7.16)
	g.avatar.rotation.y=PI/2
	g.cam.position=g.player.position+Vector3(-1.85,1.04,2.63)
	g.cam.fov=39
	g.cam.look_at(g.player.position+Vector3.UP*.95)
	for i in 56:
		g.gait.update(g.avatar,1.96 if i<25 else 5.45,1./24)
		if i in [16,20,35,39,43,47]:await snap("step"+str(i))
	g.sound.silence()
	quit()
