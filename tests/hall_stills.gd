extends SceneTree
var dir=OS.get_environment("CAPTURE_DIR")
func _initialize():call_deferred("run")
func snap(s):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(dir+"/"+s+".jpg",.95)
	print(s)
func run():
	if dir=="":quit(1);return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=913358
	g.hindi=false
	g.menu()
	var c=g.career
	var h=c.hall
	c.enter(g)
	c.p.seed=921
	c.select(g,5)
	c.w.step=3
	c.resolve(g,c.q.solution,1)
	g.hud()
	g.player.position=g.loc(c.destination())+Vector3.RIGHT
	g.interact()
	await snap("hall")
	for i in 3:
		h.officer.position=Vector3((i-1)*4.25,0,-.87)
		h.tick(g,.02)
		h.talk(g)
		h.ask(g,1)
		h.ask(g,2)
		for j in 25:h.tick(g,.025)
		await snap("talk"+str(i))
		h.confirm(g)
		if h.step==1:
			await snap("story")
			g.hindi=true
			h.request(g)
			await snap("choice")
			g.hindi=false
		h.walk(g)
	g.hud()
	g.sound.silence()
	quit()
