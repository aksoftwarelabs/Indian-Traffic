extends SceneTree
# Edited in-engine cuts. Only run with a disposable user data directory.
var dir=OS.get_environment("CAPTURE_DIR")
var frame=0
var g
func _initialize():call_deferred("run")
func snap(count=1):
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	for j in count:
		img.save_jpg(dir+"/%04d.jpg"%frame,.95)
		frame+=1
func run():
	if dir=="":quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.hindi=false
	g.slot=1
	g.menu()
	var c=g.career
	g.score.stream.save_to_wav(dir+"/score.wav")
	c.enter(g)
	c.p.seed=867532
	c.roster(g)
	await process_frame
	await snap(30)
	c.select(g,1)
	g.clear("motion")
	g.district.weather(0)
	g.player.position=Vector3(15,0,-7.16)
	g.avatar.rotation.y=PI/2
	for i in 112:
		var speed=0. if i<18 else 1.96 if i<64 else 5.45
		g.player.position.x-=speed*.05
		g.gait.update(g.avatar,speed,.05)
		var blend=smoothstep(0.,25.,i)
		g.cam.position=g.player.position+Vector3(-1.36-.38*blend,1.55-.53*blend,.79+1.91*blend)
		g.cam.fov=37+4*blend
		g.cam.look_at(g.player.position+Vector3.UP*(1.54-.58*blend))
		await snap()
	g.spawn()
	g.player.position=Vector3(8,.01,-7.1)
	g.yaw=-PI/2
	g.avatar.rotation.y=g.yaw
	g.hud()
	g.toggle_sprint()
	g.joy=Vector2.UP
	for i in 42:await snap()
	g.joy=Vector2.ZERO
	c.w.step=c.q.places.size()
	c.review(g)
	await process_frame
	await snap(12)
	c.lineup.rotate()
	for i in 15:await snap()
	c.lineup.choose(g,1)
	for i in 14:await snap()
	c.lineup.choose(g,1)
	c.lineup.details(g)
	await process_frame
	await snap(19)
	c.select(g,4)
	c.w.step=2
	g.player.position=g.loc("rail")+Vector3(.8,.01,0)
	g.hud()
	g.interact()
	var h=g.file.season.ops.shed
	var id=c.q.seals.find(c.q.targets[0])
	h.pos.z=h.props[id].position.z
	for i in 18:
		h.heading=(-PI/2 if id%2==0 else PI/2)*smoothstep(0.,17.,i)
		await snap()
	h.inspect(g)
	await process_frame
	await snap(18)
	h.verify(g)
	for i in 18:await snap()
	await snap(9)
	h.record(g)
	c.select(g,2)
	c.w.step=c.q.notes.size()
	c.brief(g)
	await process_frame
	await snap(31)
	c.review(g)
	await process_frame
	await snap(21)
	c.resolve(g,c.q.solution,c.q.n)
	await process_frame
	await snap(21)
	print(frame)
	g.sound.silence()
	quit()
