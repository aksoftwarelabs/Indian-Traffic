extends SceneTree
var g
var checks=0
var failed=0
func test(ok,what):
	checks+=1
	if not ok:
		printerr("FAIL ",what)
		failed+=1
func press(prefix):
	for node in g.ui.get_children():
		if node is Button and node.visible and not node.disabled and node.text.begins_with(prefix):
			node.pressed.emit()
			return
	test(false,"button "+prefix)
func _initialize():call_deferred("run")
func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=952275
	g.prefs_path="user://qa_ops_prefs.cfg"
	g.hindi=true
	g.side=-1
	g.music=true
	g.menu()
	var m=g.file.season
	var ops=m.ops
	test(ops.rows.size()==m.episodes.size(),"operation for each chapter")
	test(g.score.stream.get_length()==16.0 and g.score.stream.loop_end==192000,"music length")
	g.score.play()
	test(g.score.playing,"play theme")
	g.score.stop()
	var old=FileAccess.file_exists(g.path())
	var start_nodes=get_node_count()
	for i in 11:
		press("अध्याय चुनें")
		press("%02d    "%(i+2))
		var s=g.file.s
		test(s.season.i==i and s.season.stage==0 and g.practice,"chapter "+str(i+2))
		var op=ops.current(s)
		for text in [op.title,op.brief,op.hint]:
			test(text.split("|").size()==2 and text.split("|")[1]!="","bilingual prompt")
		for id in m.pending(s):m.discover(s,id)
		s.season.stage=4
		m.open(g)
		press("मदद")
		test(s.season.hints==1,"field help")
		press("आगे")
		press("इलाके में जाएँ")
		var missing=i in [5,6]
		test(g.district.actors.chief.visible!=missing and bool(g.district.actor_bodies.chief.collision_layer)!=missing,"Malik availability")
		var key=op.site
		g.player.position=Vector3(52.,.02,52.)
		ops.enter(g,key)
		test(g.page=="play","remote interaction blocked")
		g.player.position=g.loc(key)+Vector3(0,.02,1)
		g.interact()
		match op.mode:
			"witness":
				for j in op.rounds.size():
					var row=op.rounds[j]
					test(g.page=="hearing" and ops.hearing.person.visible,"speaker")
					for k in [0,2,3,4,5]:test(row[k].split("|").size()==2,"localized response")
					press(g.t(row[int(row[1])+2]))
				test(s.season.stage==3,"Hindi interview")
			"desk":
				press(g.t(op.rows[0][0]))
				press(g.t(op.rows[1][1]))
				press("मूल रिकॉर्ड")
				test(s.season.stage==4 and s.season.mistakes==1,"bad match blocked")
				press("आगे")
				for side in 2:press(g.t(op.rows[side][int(op.answer[side])]))
				press("मूल रिकॉर्ड")
				test(s.season.stage==3,"correct match")
			"audio":
				press("डिपो")
				press("C")
				press("क्लिप रखें")
				test(s.season.stage==4,"reject third clip")
				press("आगे")
				press("B")
				press("क्लिप रखें")
				test(s.season.stage==3 and not ops.chimes.player.playing,"clip submitted")
			"escort":
				g.hud()
				g.drive.car.root.position=Vector3(-2.55,0,30)
				g.interact()
				var trust=s.trust
				ops.beacon(g)
				ops.beacon(g)
				test(ops.valid(s.season) and s.trust==trust-6,"single route penalty")
				s.season.steps=["seen"]
				test(not ops.valid(s.season),"no escort skipping")
			"warehouse","bike":
				var h=ops.shed
				test(g.ring.position.x>640,"mirrored stick")
				g.touch(99,Vector2(1100,520),true)
				g.drag(99,Vector2(1100,412),Vector2(0,-108))
				for tick in 425:h.tick(g,.016)
				g.touch(99,Vector2.ZERO,false)
				test(h.pos.z>=-8.54 and h.pos.z< -8.5,"aisle bounds")
				if op.mode=="bike":
					for j in [2,1,0]:
						h.pos.z=h.props[j].position.z
						h.heading=-PI/2 if j%2==0 else PI/2
						h.tick(g,.01)
						press("जाँचें")
						if j!=0:press("वापस जाएँ")
					press("यही फ्रेम")
					test(s.season.mistakes==1 and s.season.stage==4,"wrong brake")
				else:
					s.season.steps=["W7-731"]
					test(not ops.valid(s.season),"outsider seal rejected")
		g.hud()
		if i==0:
			g.pause_game()
			press("संगीत चालू")
			test(not g.music and not g.score.enabled,"mute")
			g.music=true
			g.nav.load_prefs(g)
			test(not g.music,"mute persisted")
		g.exit_game()
		await process_frame
		await process_frame
		test(g.page=="menu" and get_node_count()<=start_nodes+1,"scene cleanup")
	test(FileAccess.file_exists(g.path())==old,"no practice save")
	DirAccess.remove_absolute(g.prefs_path)
	g.sound.silence()
	for j in 25:
		OS.delay_msec(15)
		await process_frame
	g.queue_free()
	await process_frame
	print("OPERATIONS ",checks," FAILED ",failed)
	quit(int(failed>0))
