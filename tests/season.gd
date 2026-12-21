extends SceneTree
var failures=0
var checks=0
var g
const SOLUTIONS=["1","2114","CB","1850","5","BAC","2","0","AC","4812","CAB"]
const CITATIONS=["BC","AB","BC","CD","AD","AB","AB","BC","AC","AB","CD"]
func check(ok,what):
	checks+=1
	if not ok:
		printerr("FAIL ",what)
		failures+=1
func _initialize():call_deferred("run")
func press(text):
	for n in g.ui.get_children():
		if n is Button and n.text==text and not n.disabled:
			n.pressed.emit()
			return
	check(false,"missing button "+text)
func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=99319
	var f=g.file
	var model=f.season
	var floor_spots={"chief":[-16,-14.4],"terminal":[-11,-14],"clinic":[-17,9],"rail":[-6.32,30],"store":[6.43,-29],"bus":[34,-8.1],"archive":[-34,9],"tea":[21,-7.63],"owner":[11,-7.36],"stand":[16,-8.41],"clerk":[12,8.68],"camera":[26,-8.8],"driver":[22,8.6]}
	var gait=preload("res://src/locomotion.gd").new()
	for speed in [0,1.96,5.45,1.25]:
		var low=100.0
		var high=-100.0
		var steps=0
		for i in 120:
			if gait.update(g.avatar,speed,1./60,speed==1.25):steps+=1
			var sole=g.avatar.get_node("Hips/Leg1/Knee/Boot").global_position.y-g.player.position.y-.09
			if i>15:
				low=minf(sole,low)
				high=maxf(sole,high)
		print("foot ",speed," ",low," .. ",high," steps ",steps)
		check(low>-.03 and low<.03 and (speed==0 or high>.08 and steps>2),"stride")
	await physics_frame
	f.reset(2)
	f.brief()
	f.clear_road(94)
	f.complaint(true)
	check(f.hint()!=f.hint() and "Iqbal" in f.hint(),"progressive help")
	for i in 8:
		var lead=f.missing()
		check(not lead.is_empty() and f.take(lead[0],lead[1]),"adaptive lead")
	check(f.missing()[1]=="reply" and f.revise("log"),"driver responds to seal log")
	check(f.missing().is_empty(),"all key evidence")
	for p in f.book.proof+f.book.expert:f.link(p[0],p[1])
	check(f.request(0),"permission")
	f.serve()
	check(f.recover(1) and f.bag(),"seizure")
	check(f.submit(1),"chapter one")
	var base=f.s.duplicate(true)
	base.erase("season")
	check(f.valid(base),"legacy checkpoint")
	g.hud()
	press("Chapter 2")
	for i in 11:
		var ep=model.current(f.s)
		check(f.s.season.i==i,"sequence")
		check(not model.next(f.s),"skip refused")
		check(not model.solve(f.s,SOLUTIONS[i]),"no premature answer")
		for lead in ep.leads:
			var key=lead[0]
			g.hud()
			var pos=floor_spots[key]
			g.player.position=Vector3(pos[0],.02,pos[1])
			g.player.velocity=Vector3.ZERO
			for k in 5:await physics_frame
			check(g.nearest()==key and g.player.position.distance_to(g.loc(key))<3.15,"site "+key)
			g.interact()
			if g.page=="interview":
				var lines=ep.interviews[key]
				press(g.t(lines[1+(i%2)*2]))
				check(key not in f.s.season.found,"requires signed statement")
				press("Record statement")
			check(key in f.s.season.found and not model.discover(f.s,key),"collect "+key)
			press("Review leads")
		if i==1:
			for k in 4:model.guide(g)
			check(f.s.season.hints==3,"hints stop at three")
			model.open(g)
			check(not model.solve(f.s,"2124"),"reject wrong clock sign")
		press("Review findings")
		var a=ep.answer
		if typeof(a)==TYPE_ARRAY and typeof(a[0])!=TYPE_STRING:press(g.t(a[int(SOLUTIONS[i])+1]))
		else:
			for ch in SOLUTIONS[i]:press(ch)
			press("Submit")
		check(f.s.season.stage==3,"requires independent support")
		press("Compare exhibits")
		check(f.restore(g.path()) and f.s.season.stage==3,"resume hearing")
		for pair in ["AB","AC","AD","BC","BD","CD"]:
			if pair==CITATIONS[i]:continue
			var trial=f.s.duplicate(true)
			check(not model.cite(trial,pair) and trial.season.stage==3,"wrong exhibits "+pair)
		for ch in CITATIONS[i].reverse():press(ch)
		press("File proof")
		check(f.s.season.reports.size()==i+1,"citation stored")
		check(not model.cite(f.s,CITATIONS[i]),"no duplicate points")
		press("Continue")
		if ep.choice!=null:
			check(f.restore(g.path()) and f.s.season.stage==1,"resume choice")
			press(g.t(ep.choice[int(ep.choice[0])+2]))
		check(f.restore(g.path()) and f.s.season.stage==2,"report saved")
		press("Reports")
		press("Back")
		if i<10:press("Next chapter")
	check(model.complete(f.s) and model.verdict(f.s)==2 and not model.next(f.s),"justice")
	check("ACP" in model.rank(f.s),"rank")
	var broken=f.s.duplicate(true)
	broken.season.reports[1]="BD"
	check(not f.valid(broken),"tampered report")
	for bad in [1,4]:
		var state=base.duplicate(true)
		for i in 11:
			check(model.next(state),"next")
			for key in model.pending(state):model.discover(state,key)
			check(model.solve(state,SOLUTIONS[i]) and model.cite(state,CITATIONS[i]),"proof")
			if state.season.stage==1:
				var safe=int(model.current(state).choice[0])
				model.decide(state,1-safe if state.season.decisions.size()<bad else safe)
		check(model.verdict(state)==(1 if bad==1 else 0),"consequences")
	for ext in ["",".bak"]:DirAccess.remove_absolute(g.path()+ext)
	g.sound.silence()
	var until=Time.get_ticks_msec()+380
	while Time.get_ticks_msec()<until:
		OS.delay_msec(10)
		await process_frame
	g.queue_free()
	await process_frame
	print("STORY ",checks," FAILED ",failures)
	quit(1 if failures else 0)
