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
	g.slot=984312
	g.hindi=false
	g.menu()
	var m=g.file.season
	var ops=m.ops
	m.chapters(g)
	await snap("archive")
	for i in [4,0,5,10,3,1,6]:
		g.hindi=i in [10,3]
		m.practice(g,i)
		var s=g.file.s
		for id in m.pending(s):m.discover(s,id)
		s.season.stage=4
		g.hud()
		var site=ops.site(s)
		g.player.position=g.loc(site)+Vector3(.8,.01,0)
		g.interact()
		if i in [4,0]:
			var h=ops.shed
			await snap("entry"+str(i))
			h.pos.z=.99 if i==0 else 4.8
			h.heading=-1.5
			h.tick(g,0)
			h.inspect(g)
			await snap("view"+str(i))
			if i==4:
				h.verify(g)
				h.tick(g,1)
				await snap("open")
		elif i==1:
			for j in [0,1,3,2]:ops.listen(g,j)
			await snap("wave")
		else:await snap("case"+str(i))
	g.sound.silence()
	quit()
