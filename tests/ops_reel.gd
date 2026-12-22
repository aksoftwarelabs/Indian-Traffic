extends SceneTree
# Edited footage, using isolated practice cases and scripted positions for short cuts.
var g
var dir=OS.get_environment("CAPTURE_DIR")
var frame=0
func _initialize():call_deferred("run")
func snap(repeats=1):
	await RenderingServer.frame_post_draw
	var photo=root.get_texture().get_image()
	for j in repeats:
		photo.save_jpg(dir+"/%04d.jpg"%frame,.96)
		frame+=1
func scene(i):
	var m=g.file.season
	m.practice(g,i)
	var s=g.file.s
	for id in m.pending(s):m.discover(s,id)
	s.season.stage=4
	g.hud()
	g.player.position=g.loc(m.ops.site(s))+Vector3(.8,.01,0)
	g.interact()
func run():
	if dir=="":quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=952048
	g.hindi=false
	g.menu()
	var m=g.file.season
	var h=m.ops.shed
	g.score.stream.save_to_wav(dir+"/score.wav")
	m.chapters(g)
	await process_frame
	await snap(25)
	scene(4)
	g.joy=Vector2.UP
	for j in 14:await snap()
	g.joy=Vector2.ZERO
	for j in 14:
		h.heading=-1.55*smoothstep(0.,13.,j)
		await snap()
	h.inspect(g)
	await process_frame
	await snap(19)
	h.verify(g)
	for j in 14:await snap()
	await snap(10)
	scene(0)
	h.pos.z=4.8
	h.heading=-1.5
	h.tick(g,0)
	h.inspect(g)
	await process_frame
	await snap(18)
	h.walk(g)
	h.pos.z=1.04
	h.heading=-1.5
	h.tick(g,0)
	h.inspect(g)
	await process_frame
	await snap(19)
	scene(1)
	for j in [0,1,3,2]:
		m.ops.listen(g,j)
		await process_frame
		await snap(8)
	scene(3)
	m.ops.select_row(g,0,2)
	await process_frame
	await snap(24)
	g.hindi=true
	scene(5)
	for j in 25:await snap()
	await snap(10)
	scene(10)
	for j in 23:await snap()
	await snap(9)
	print("frames ",frame)
	g.score.stop()
	g.sound.silence()
	var until=Time.get_ticks_msec()+400
	while Time.get_ticks_msec()<until:OS.delay_msec(10)
	quit()
