extends SceneTree
var count=0
var failed=0
var g
func _initialize():call_deferred("run")
func test(ok,title):
	count+=1
	if not ok:
		failed+=1
		printerr("FAIL ",title)
func press(prefix):
	for n in g.ui.get_children():
		if n is Button and n.text.begins_with(prefix):
			n.pressed.emit()
			return
	test(false,"button "+prefix)
func run():
	var f=preload("res://src/case.gd").new()
	var job=f.relief
	var all_unique=true
	var all_solvable=true
	var coverage={}
	var solutions={}
	for n in 1000:
		f.reset(0)
		f.s.phase=6
		job.start(f.s,917*n)
		var r=f.s.relief
		var m=job.manifest(r)
		var solution=-1
		var correct=0
		var time_only=0
		var mark_only=0
		for j in 3:
			var row=m.rows[j]
			if row[0]==m.mark:mark_only+=1
			if row[1]==m.minute:time_only+=1
			if row[0]==m.mark and row[1]==m.minute:
				correct+=1
				solution=j
		if correct!=1 or time_only!=2 or mark_only!=2 or m.bags.count(m.seal)!=1:all_unique=false
		coverage[solution]=true
		solutions[m.bags.find(m.seal)]=true
		if job.select(f.s,solution) or job.start(f.s,n+1):all_solvable=false
		for id in ["camera","terminal","archive"]:
			if not job.visit(r,id) or job.visit(r,id):all_solvable=false
		if job.select(f.s,(solution+1)%3) or not job.select(f.s,solution):all_solvable=false
		if not job.visit(r,job.data.routes[solution]) or not job.select(f.s,m.bags.find(m.seal)):all_solvable=false
		if r.stage!=3 or not job.valid(r) or job.select(f.s,0):all_solvable=false
		var xp=f.s.xp
		job.start(f.s,n)
		r=f.s.relief
		m=job.manifest(r)
		for key in job.data.sites:job.visit(r,key)
		job.select(f.s,job.data.routes.find(job.destination(r)))
		job.visit(r,job.destination(r))
		job.select(f.s,m.bags.find(m.seal))
		if f.s.xp!=xp or r.stage!=3:all_solvable=false
	test(all_unique,"1000 exclusive two-clue solutions")
	test(all_solvable,"1000 route, recovery and no replay XP")
	test(coverage.size()==3 and solutions.size()==3,"all route and bag positions")
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=884012
	g.hindi=false
	g.spawn()
	f=g.file
	job=f.relief
	f.reset(1)
	f.brief()
	f.clear_road(83)
	f.complaint(true)
	for i in 7:
		var lead=f.missing()
		f.take(lead[0],lead[1])
	f.revise("roster")
	for pair in f.book.proof:f.link(pair[0],pair[1])
	f.request(0)
	f.serve()
	f.recover(1)
	f.bag()
	f.submit(1)
	test(f.s.phase==6,"episode unlocked")
	f.season.next(f.s)
	f.season.discover(f.s,"owner")
	var before=f.s.season.duplicate(true)
	g.hud()
	press("Radio")
	press("17-C")
	press("Accept")
	test(job.active(f.s) and not g.on_story(),"radio temporarily supersedes active story")
	var points={"camera":[26,-8.7],"terminal":[-11,-14],"archive":[-34,9],"rail":[-6.3,30],"store":[6.3,-29],"bus":[34,-8.1]}
	for key in ["archive","camera","terminal"]:
		var p=points["terminal" if key=="camera" else key]
		g.player.position=Vector3(p[0],.02,p[1])
		await physics_frame
		test(g.nearest()==key,"approach "+key)
		g.interact()
		if key=="camera":
			test(g.page=="computer" and key not in f.s.relief.seen,"scan at PC")
			press("Open record")
		test(key in f.s.relief.seen,"recorded "+key)
		press("Go to district")
	test(g.target()=="","no solution waypoint before deduction")
	press("Radio")
	press("Hint")
	press("Continue")
	var r=f.s.relief
	var answer=job.data.routes.find(job.destination(r))
	press(g.t(job.data.routeNames[(answer+1)%3]))
	test(r.errors==1 and r.stage==0,"wrong dispatch")
	press("Continue")
	press(g.t(job.data.routeNames[answer]))
	press("Go to district")
	test(f.restore(g.path()) and f.s.relief.stage==1,"resume after route selection")
	r=f.s.relief
	var p=points[g.target()]
	g.player.position=Vector3(p[0],.02,p[1])
	await physics_frame
	g.interact()
	test(r.stage==2,"at delivery desk")
	var m=job.manifest(r)
	press("R-%d"%(m.seal+10))
	test(r.stage==2,"incorrect packet withheld")
	press("Continue")
	press("R-%d"%m.seal)
	test(r.stage==3 and f.s.season==before and g.on_story(),"original story restored")
	var broken=f.s.duplicate(true)
	broken.relief.seen.append("terminal")
	test(not f.valid(broken),"duplicate site refused")
	for ext in ["",".bak"]:DirAccess.remove_absolute(g.path()+ext)
	g.sound.silence()
	var until=Time.get_ticks_msec()+380
	while Time.get_ticks_msec()<until:
		OS.delay_msec(10)
		await process_frame
	g.queue_free()
	await process_frame
	print("RELIEF ",count," FAILED ",failed)
	quit(1 if failed else 0)
