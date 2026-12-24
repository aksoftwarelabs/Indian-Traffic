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
			var pos=floor_spots["terminal" if ep.get("video","")==key else key]
			g.player.position=Vector3(pos[0],.02,pos[1])
			g.player.velocity=Vector3.ZERO
			for k in 5:await physics_frame
			check(g.nearest()==key and g.player.position.distance_to(g.loc(key))<3.15,"site "+key)
			g.interact()
			if ep.get("video","")==key:
				check(g.page=="computer" and key not in f.s.season.found,"video lead requires PC")
				press("Open record")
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
		check(f.s.season.stage==4,"fourth exhibit locked")
		operation(i,f,model,floor_spots)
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
			check(model.solve(state,SOLUTIONS[i]) and state.season.stage==4,"operation unlocked")
			# Isolate the judgement branch using an already verified field record.
			state.season.stage=3
			check(model.cite(state,CITATIONS[i]),"proof")
			if state.season.stage==1:
				var safe=int(model.current(state).choice[0])
				model.decide(state,1-safe if state.season.decisions.size()<bad else safe)
		check(model.verdict(state)==(1 if bad==1 else 0),"consequences")
	press("After the review")
	for j in 5:
		check(g.page=="hearing","closing scene")
		press("Continue")
	check(g.page=="sheet","credits and outcome")
	press("Title screen")
	var saved=FileAccess.get_file_as_string(g.path())
	press("Chapter select")
	press("06    The Silent Warehouse")
	check(g.practice and f.s.season.i==4,"replay")
	g.checkpoint()
	g.exit_game()
	check(g.page=="menu" and not g.practice and FileAccess.get_file_as_string(g.path())==saved,"replay isolation")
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
func operation(i,f,model,floor_spots):
	var ops=model.ops
	var op=ops.current(f.s)
	var key=op.site
	test_site(g,key,floor_spots)
	check(f.restore(g.path()) and f.s.season.stage==4,"field checkpoint")
	check(not model.discover(f.s,key) and not model.cite(f.s,CITATIONS[i]),"no auto record")
	var s=f.s
	g.hud()
	g.interact()
	match op.mode:
		"bike","warehouse":
			var h=ops.shed
			check(g.page=="shed" and h.root.visible,"interior active")
			press("Torch")
			check(not h.light.visible,"torch")
			press("Torch")
			g.touch(12,Vector2(116,510),true)
			g.drag(12,Vector2(116,425),Vector2(0,-85))
			for j in 21:h.tick(g,1./60)
			g.touch(12,Vector2.ZERO,false)
			check(h.pos.z<6.55 and g.joy==Vector2.ZERO,"walk inside")
			g.touch(14,Vector2(865,418),true)
			g.drag(14,Vector2(1102,365),Vector2(237,-53))
			g.touch(14,Vector2.ZERO,false)
			check(h.heading<-.55,"look inside")
			for j in ([0,1,2] if i==0 else [0,2,3,5,6]):
				h.pos.z=h.props[j].position.z
				h.heading=-PI/2 if j%2==0 else PI/2
				h.tick(g,.02)
				check(h.index==j and h.inspect_button.visible,"reachable seal "+str(j))
				h.inspect_button.pressed.emit()
				check(g.page=="shed_zoom","inspect")
				if i==0:
					if j==2:press("Flag this frame")
					else:press("Back to aisle")
				else:
					press("Check authority")
					check(h.reveal and not h.aim.visible,"wait for lid")
					h.tick(g,1)
					press("Log recovered frame")
					if j==0:
						g.hud()
						check(f.restore(g.path()) and f.s.season.steps==["W4-734"],"cargo recovery saved")
						var bad=f.s.duplicate(true)
						bad.season.steps.append("W4-734")
						check(not f.valid(bad),"repeated crate rejected")
						g.interact()
						h.pos.z=h.props[1].position.z
						h.heading=PI/2
						h.tick(g,.02)
						h.inspect_button.pressed.emit()
						press("Check authority")
						check(g.page=="sheet" and f.s.season.steps.size()==1,"no seizure outside mandate")
						g.hud()
						g.interact()
		"witness":
			for j in op.rounds.size():
				var row=op.rounds[j]
				check(g.page=="hearing","interview")
				if i==10 and j==0:
					press(g.t(row[2]))
					check(s.season.steps.is_empty() and g.page=="sheet","reject irrelevant question")
					press("Continue")
				press(g.t(row[2+int(row[1])]))
				if j==0:
					check(f.restore(g.path()) and f.s.season.steps==["0"],"record answer")
					g.hud()
					g.interact()
		"desk":
			check(g.page=="sheet","desk")
			for side in 2:press(g.t(op.rows[side][int(op.answer[side])]))
			press("Attach originals")
		"audio":
			press("Depot")
			press("A")
			press("Keep clip")
			check(s.season.stage==4 and ops.chimes.pulses[0]!=ops.chimes.pulses[1],"reject wrong pattern")
			press("Continue")
			press("B")
			check(ops.chimes.player.playing and ops.chimes.player.stream.data.size()==88200,"sound replay")
			press("Keep clip")
		"escort":
			check(s.season.steps.is_empty(),"vehicle needed")
			g.hud()
			g.drive.car.root.position=Vector3(-2.5,0,30)
			g.interact()
			check(s.season.steps==["aboard"] and g.target()=="clinic","pickup")
			check(f.restore(g.path()) and f.s.season.steps==["aboard"],"transport persists")
			g.hud()
			g.player.position=Vector3(-2.5,.01,31.8)
			g.drive.board(g)
			check(g.drive.riding,"escort car")
			g.drive.car.root.position=Vector3(-17,0,3)
			g.drive.car.root.rotation.y=PI/2
			g.player.position=g.drive.car.root.position
			check(g.drive.dismount(g),"delivery")
			test_site(g,"clinic",floor_spots)
			g.interact()
	check(f.s.season.stage==3 and f.s.season.steps.is_empty(),"secured exhibit "+str(i))
func test_site(game,key,spots):
	var pos=spots[key]
	game.player.position=Vector3(pos[0],.02,pos[1])
	game.player.velocity=Vector3.ZERO
	check(game.nearest()==key,"assigned "+key)
