extends SceneTree
const Case=preload("res://src/case.gd")
const Traffic=preload("res://src/traffic.gd")
var checks=0
var failed=0
func check(ok,what):
	checks+=1
	if not ok:
		printerr("FAIL ",what)
		failed+=1
func _initialize():
	call_deferred("run")
func run():
	var c=Case.new()
	for level in 3:
		c.reset(level)
		c.serve()
		check(c.s.phase==0 and not c.take("tea","rumour"),"premature")
		c.brief()
		c.clear_road(85)
		c.complaint(true)
		check(not c.take("tea","amend"),"locked question")
		check(not c.take("clerk","roster"),"unknown vehicle")
		for key in ["tea","stand","camera","clerk","tea","driver","terminal"]:
			for a in c.book.actions[key]:
				if a[1] not in c.s.cards and c.has_all(a[2]):check(c.take(key,a[1]),"action "+a[1])
		check(c.s.cards.size()==c.book.evidence.size(),"exhaustion")
		check(not c.request(0),"unsupported")
		c.link("seal","bike")
		check(not c.proof_ok(),"irrelevant")
		c.link("bike","seal")
		check(c.s.links.is_empty(),"undirected unlink")
		var proof=c.book.casual if level==0 else c.book.proof.duplicate()
		if level==2:proof+=c.book.expert
		for pair in proof:
			check(not c.proof_ok(),"missing link")
			c.link(pair[1],pair[0])
		c.link("bike","amend")
		check(not c.proof_ok(),"reject blanket linking")
		c.link("bike","amend")
		check(c.proof_ok()==(level==0),"driver correction gate")
		check(not c.revise("rumour") and c.revise("film") and not c.revise("roster"),"specific evidence required")
		check(not c.request(2) and c.s.integrity==90,"wrong suspect")
		for _i in 4:c.hint()
		check(c.s.hints==3,"hint cost capped")
		check(c.request(0),"authorization")
		c.link("film","roster")
		c.serve()
		check(c.s.phase==5,"custody gate")
		check(not c.submit(1) and not c.bag(),"no report before seizure")
		check(not c.recover(0) and not c.recover(2) and c.recover(1),"frame comparison")
		check(not c.submit(1) and c.bag() and not c.bag(),"one sealed slip")
		check(not c.submit(0),"wrong finding")
		check(c.submit(1),"review")
		var xp=c.s.xp
		check(not c.submit(1) and c.s.xp==xp,"replay")
		var path="user://regression.json"
		check(c.save_to(path) and c.save_to(path),"save rotation")
		var checkpoint=c.s.duplicate(true)
		var stream=FileAccess.open(path,FileAccess.WRITE)
		stream.store_string("{")
		stream.close()
		var restored=Case.new()
		check(restored.restore(path) and restored.s==checkpoint,"recover backup")
		var legacy=c.s.duplicate(true)
		legacy.version=1
		for k in ["reply","bagged","recovered","relief"]:legacy.erase(k)
		check(c.valid(legacy) and legacy.version==2 and legacy.bagged,"v1 checkpoint migration")
		var partial=c.s.duplicate(true)
		partial.recovered=false
		check(not c.valid(partial),"slip without bike")
		partial=c.s.duplicate(true)
		partial.reply="rumour"
		check(not c.valid(partial),"invalid reply")
		partial=c.s.duplicate(true)
		partial.cards.append("bike")
		check(not c.valid(partial),"duplicate evidence")
		var broken=c.s.duplicate(true)
		broken.links=[]
		check(not c.valid(broken),"missing authorization")
		broken.version=999
		check(not c.valid(broken),"unknown version")
		for ext in ["",".bak"]:DirAccess.remove_absolute(path+ext)
	print("Case checks ",checks)
	var sim=Traffic.new()
	for step in [1.0/30,1.0/60]:
		sim.reset(true)
		var safe=true
		var spacing=true
		for i in int(120/step):
			sim.order(int(i*step/6.0)%2)
			sim.tick(step)
			for a in sim.cars:
				for b in sim.cars:
					if a==b:continue
					if a.lane==b.lane and abs(a.u-b.u)<5.15:spacing=false
					if int(a.lane/2.0)!=int(b.lane/2.0):
						var diff=sim.point(a)-sim.point(b)
						if abs(diff.x)<2.94 and abs(diff.z)<2.94:safe=false
		check(safe,"junction clearance")
		check(spacing,"queue spacing")
		check(sim.done() and sim.passed.min()>20,"throughput")
		print("Traffic ",step," crossings ",sim.passed)
	sim.reset(true)
	sim.order(0)
	for i in 480:sim.tick(1.0/60,Vector3(-3,0,-2.55))
	check(sim.cars[0].u<=-5.82,"pedestrian stop")
	for i in 480:sim.tick(1.0/60)
	check(sim.emergency,"clear after walk")
	var prop=preload("res://src/property.gd").new()
	var generated=true
	for seed_id in 500:
		var r=prop.create(seed_id)
		if not prop.valid(r):generated=false
		var state={"property":r,"xp":0,"trust":70}
		prop.visit(r,r.spot)
		for k in prop.data.people:prop.visit(r,k)
		var answer=r.claims.find(r.proof)
		if prop.resolve(state,(answer+1)%3) or not prop.resolve(state,answer) or prop.resolve(state,answer):generated=false
		if state.xp!=10 or state.trust!=67:generated=false
	check(generated,"500 lost property seeds")
	print("TOTAL ",checks," FAILED ",failed)
	quit(1 if failed else 0)
