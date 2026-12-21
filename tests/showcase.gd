extends SceneTree
var g
var dir=OS.get_environment("CAPTURE_DIR")
func _initialize():
	call_deferred("run")
func snap(key):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(dir+"/"+key+".jpg",.92)
	print(key)
func run():
	if dir=="":quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=8911
	g.clear("photo")
	g.player.position=Vector3(-15,0,-7.7)
	g.avatar.rotation.y=PI
	g.cam.fov=38
	for d in [[.25,1.64,1.18,"face"],[1.1,1.35,3.3,"body"],[1.6,1.28,3.1,"walk"]]:
		if d[3]=="walk":
			for i in 21:g.gait.update(g.avatar,1.62,1.0/60)
		g.cam.position=g.player.position+Vector3(d[0],d[1],d[2])
		g.cam.look_at(g.player.position+Vector3.UP*(1.5 if d[3]=="face" else .92))
		await snap(d[3])
	g.cam.fov=58
	g.menu()
	await snap("title")
	g.spawn()
	g.hud()
	await snap("onfoot")
	g.player.position=Vector3(18,0,-6.6)
	g.yaw=-.73
	await snap("chai")
	for key in ["chief","owner","tea","clerk"]:
		g.portrait(key,g.file.book.complaint if key=="owner" else g.file.book.brief)
		await snap(key)
	g.file.s.phase=6
	var story=g.file.season
	for i in 11:
		story.next(g.file.s)
		var ep=story.current(g.file.s)
		g.district.weather(ep.light)
		if i==1:
			g.hud()
			await snap("night")
		for key in story.pending(g.file.s):story.discover(g.file.s,key)
		if i in [1,8,10]:
			g.hindi=i==8
			story.open(g)
			await snap("review"+str(i))
			g.file.s.season.stage=3
			story.hearing(g,ep.pair)
			await snap("proof"+str(i))
		g.file.s.season.stage=3
		story.cite(g.file.s,ep.pair)
		if ep.choice!=null:story.decide(g.file.s,int(ep.choice[0]))
	story.open(g)
	await snap("end")
	quit()
