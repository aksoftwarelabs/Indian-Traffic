extends SceneTree
# Staged cuts between live gameplay sequences. Run only with an isolated user directory.
var dir=OS.get_environment("CAPTURE_DIR")
var frame=0
var g
var follow=false
func _initialize():call_deferred("run")
func _process(_dt):
	if follow:
		g.cam.position=g.player.position+Vector3(1.33,1.17,2.94)
		g.cam.fov=41.
		g.cam.look_at(g.player.position+Vector3.UP*.96)
	return false
func snap(n=1):
	await RenderingServer.frame_post_draw
	var shot=root.get_texture().get_image()
	for j in n:
		shot.save_jpg(dir+"/%04d.jpg"%frame,.95)
		frame+=1
func still(n):
	await process_frame
	await snap(n)
func run():
	if dir=="":quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=1
	g.hindi=false
	g.menu()
	await still(20)
	var c=g.career
	var h=c.hall
	c.enter(g)
	c.p.seed=921
	c.roster(g)
	await still(26)
	c.select(g,5)
	g.district.weather(0)
	g.player.position=Vector3(8.93,.01,-7.07)
	g.avatar.rotation.y=-PI/2
	g.yaw=-PI/2
	g.hud()
	follow=true
	g.joy=Vector2.UP
	for i in 76:
		if i==38:g.toggle_sprint()
		await snap()
	follow=false
	g.cam.fov=60.
	for i in 30:
		if i==23:g.joy=Vector2.ZERO
		await snap()
	print("Street ",g.player.position," frame ",frame)
	for id in c.q.places:
		g.player.position=g.loc(id)+Vector3.RIGHT
		g.hud()
		g.interact()
	c.brief(g)
	await still(57)
	c.review(g)
	await still(45)
	c.resolve(g,c.q.solution,1)
	await still(42)
	g.player.position=g.loc(c.destination())+Vector3.RIGHT
	g.hud()
	g.interact()
	await still(19)
	g.joy=Vector2.UP
	for i in 49:
		if i==45:g.joy=Vector2.ZERO
		await snap()
	print("Hall ",h.near," frame ",frame)
	if h.near!=c.q.people.find(c.q.lead):quit(2);return
	h.talk(g)
	for i in 21:await snap()
	h.ask(g,1)
	for i in 12:await snap()
	await snap(21)
	h.ask(g,2)
	for i in 12:await snap()
	await snap(21)
	h.confirm(g)
	for i in 23:await snap()
	await snap(35)
	g.hindi=true
	h.request(g)
	for i in 23:await snap()
	await snap(36)
	h.report(g,c.q.consent)
	await still(40)
	print("Report ",c.p.history," frame ",frame)
	g.sound.silence()
	quit()
