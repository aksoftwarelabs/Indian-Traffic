extends SceneTree
var g
var c
var checks=0
var failed=0
func test(ok,what):
	checks+=1
	if not ok:
		if failed<12:printerr("FAIL ",what)
		failed+=1
func en(s):return s.split("|")[0]
func number(s):return en(s).split("₹")[1].split(" ")[0].to_int()
func minutes(s):
	var parts=s.split(":")
	return parts[0].to_int()*60+parts[1].to_int()
# Independent answer check from the text available to a player.
func solve(q):
	var result=[]
	match q.b:
		0:return q.first in [0,1] and q.quota.min()>=3 and q.quota.max()<=6
		1:
			for s in q.choices:
				var match_all=true
				for note in q.notes.slice(0,-1):
					if en(note) not in en(s):match_all=false
				if match_all:result.append(s)
				var row=q.fleet[q.choices.find(s)]
				if en(c.model.PAINT[row[0]]) not in en(s) or en(c.model.MARK[row[1]]) not in en(s):return false
				if q.has_bay and not en(s).ends_with(str(row[2])):return false
		2:
			var amount=number(q.notes[0])
			for note in q.notes.slice(2):amount-=number(note)
			for s in q.choices:
				if s.split(" ")[0]==en(q.notes[0]).split(" ")[-1] and number(s)==amount:result.append(s)
		3:
			for s in q.choices:
				if en(q.notes[0]).ends_with(s):result.append(s)
		4:
			var bounds=en(q.notes[0]).split(" ")
			var prefix=en(q.notes[1]).split(" ")[-1]
			for s in q.seals:
				var n=s.split("-")[1].to_int()
				if s.begins_with(prefix+"-") and n>=int(bounds[1]) and n<=int(bounds[3]):result.append(s)
			result.sort()
			return q.seals.size()==8 and result==q.targets
		5:
			if q.people.count(q.lead)!=1 or q.people.size()!=3 or q.consent not in range(3):return false
			if q.people.filter(func(a):return a[0]==q.lead[0]).size()!=2:return false
			if q.people.filter(func(a):return a[1]==q.lead[1]).size()!=2:return false
			if q.people.filter(func(a):return a[2]==q.lead[2]).size()!=2:return false
			var t=minutes(en(q.notes[0]).split(" ")[-1])
			t+=en(q.notes[1]).to_int()*(-1 if "fast" in q.notes[1] else 1)
			t-=en(q.notes[2]).to_int()
			for s in q.choices:
				if minutes(s)==t:result.append(s)
			if q.destinations[q.solution]!=q.final_site:return false
	return result.size()==1 and q.choices[q.solution]==result[0]
func soak():
	var m=c.model
	var p=m.profile(78247)
	var ok=true
	for i in 12000:
		var b=i%6
		p.branch=b
		var q=m.generate(p,b)
		if not solve(q) or q.major!=(q.n%6==0):
			printerr(q)
			ok=false
			break
		for id in q.places:
			if not g.file.book.places.has(id) or q.places.count(id)!=1:ok=false
		var w=p.jobs[b]
		w.step=m.limit(q)
		if m.close_job(p,q).is_empty() or not m.close_job(p,q).is_empty():ok=false
		if i%300==0 and not m.valid(p.duplicate(true)):ok=false
	test(ok and m.total(p)==12000,"12000 solved dispatches, no duplicate payout")
	test(p.rank==5 and p.history.size()==12,"beyond highest rank")
	test(m.valid(JSON.parse_string(JSON.stringify(p))),"round trip")
	for w in p.jobs:test(m.level(w)==5,"path mastery")
	var bad=p.duplicate(true)
	bad.jobs[4].tags=["W4-123"]
	test(not m.valid(bad),"forged cargo")
	bad=p.duplicate(true)
	bad.jobs[5].signal=2
	test(not m.valid(bad),"skip welfare check")
	p=m.profile(55)
	p.branch=1
	for i in 8:
		var q=m.generate(p,1)
		p.jobs[1].step=m.limit(q)
		p.jobs[1].errors=5
		m.close_job(p,q)
	test(p.rank==0 and p.xp>=400,"ethics gate")
func steps():
	var gait=preload("res://src/locomotion.gd").new()
	for v in [1.78,1.96,3.38,5.45,6.05]:
		var last=0.
		var slip=0.
		var count=0
		var boot=g.avatar.get_node("Hips/Leg1/Knee/Boot")
		var peak=0.
		var stretch=0.
		var neck=Vector3(0,.556,.004)
		# At sprint speed only a few frames per step are in mid-stance.
		# Sample six seconds and require both coverage and a low slip error.
		for j in 360:
			gait.update(g.avatar,v,1./60.)
			stretch=maxf(stretch,neck.distance_to(g.avatar.get_node("Hips/Chest/Head").transform*neck))
			var phase=fposmod(gait.cycle,1.)
			var pos=g.avatar.to_local(boot.global_position)
			if j>30 and phase>.055 and phase<gait.contact-.025:
				slip=maxf(slip,absf(pos.z-last-v/60./g.avatar.scale.y))
				count+=1
			peak=maxf(peak,pos.y)
			last=pos.z
		print("speed ",v," m/s • mid-stance frames ",count," • peak ",peak," • peak stance error ",slip)
		test(stretch<.0001,"neck anchor")
		test(count>24 and count>=(gait.contact-.08)*.72*329 and slip<.009,"grounded stride")
		test(peak>.42 if v>4 else (.29<peak and peak<.42) if v>3 else peak<.29,"knee clearance")
func at_site():
	var id=c.destination()
	g.hud()
	g.player.position=g.loc(id)+Vector3(.8,.02,0)
	g.interact()
	if g.page=="computer":
		test(c.q.b==5 and c.w.step==0 and g.pc.at_desk(g),"boarding image at PC")
		g.pc.read_record(g,c.destination())
func inspect(id):
	var h=g.file.season.ops.shed
	h.pos.z=h.props[id].position.z
	h.heading=-PI/2 if id%2==0 else PI/2
	h.tick(g,.02)
	test(h.index==id,"shelf")
	h.inspect(g)
	h.verify(g)
func approach(i):
	var hall=c.hall
	hall.officer.position=Vector3((i-1)*4.25,0,-.75)
	hall.tick(g,.01)
	test(hall.near==i,"near passenger")
	hall.talk(g)
func interview(q):
	var hall=c.hall
	test(g.page=="hall" and hall.actors.size()==3,"arrive in waiting hall")
	hall.talk(g)
	test(g.page=="hall" and hall.near==-1,"no distant talk")
	g.touch(4,Vector2(120 if g.side>0 else 1150,590),true)
	g.drag(4,g.origin+Vector2(0,-100),Vector2(0,-100))
	for i in 138:hall.tick(g,1./60.)
	test(hall.near==1 and hall.action.visible,"joystick approach")
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	test(g.joy==Vector2.ZERO and g.stick_id==-1,"release controls in background")
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	var right=q.people.find(q.lead)
	var wrong=(right+1)%3
	approach(wrong)
	hall.ask(g,1)
	hall.confirm(g)
	test(hall.step==0 and c.w.errors==1,"no one-clue ID")
	hall.ask(g,2)
	hall.confirm(g)
	test(hall.step==0 and c.w.errors==2,"wrong match held")
	hall.walk(g)
	approach(right)
	test(hall.heard(g)==0,"answers isolated by person")
	hall.ask(g,2)
	var bad=c.p.duplicate(true)
	bad.jobs[5].interviews=64
	test(not c.model.valid(bad),"bad interview data")
	g.exit_game()
	test(hall.actors.is_empty(),"clean up hall")
	c.enter(g)
	c.select(g,5)
	test(c.q==q,"identical interviews on reload")
	at_site()
	approach(right)
	test(hall.heard(g)==2,"checkpoint mid-conversation")
	var code=c.transfer.encode(c.p)
	test(c.transfer.decode(c.model,code)==c.p,"transfer includes active conversation")
	test(c.transfer.decode(c.model,code.left(-6)).is_empty(),"reject incomplete transfer")
	test(c.transfer.decode(c.model,c.transfer.encode(bad)).is_empty(),"reject invalid answers")
	hall.ask(g,1)
	hall.confirm(g)
	test(hall.step==1 and c.w.done==0,"identity alone is insufficient")
	hall.report(g,q.consent)
	test(c.w.done==0,"must hear request")
	hall.request(g)
	hall.report(g,(q.consent+1)%3)
	test(c.w.errors==3 and c.w.done==0,"respect privacy")
	hall.report(g,q.consent)
	hall.report(g,q.consent)
	test(g.page=="sheet" and c.w.done==1 and c.p.history[0][2]==73,"single welfare outcome")
func clean(path):
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(path+suffix)
func _initialize():call_deferred("run")
func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	c=g.career
	g.slot=945129
	g.hindi=false
	g.menu()
	var story=g.path()
	var path="user://career_945129.json"
	clean(path)
	var legacy=g.file.s.duplicate(true)
	legacy.erase("career")
	test(g.file.valid(legacy),"legacy")
	soak()
	steps()
	c.enter(g)
	test(g.path()==path and g.path()!=story,"separate slot")
	c.select(g,1)
	at_site()
	var saved=c.q
	c.roster(g)
	c.select(g,2)
	c.hint(g)
	g.exit_game()
	c.enter(g)
	test(c.w.tips==1,"persist hints")
	c.select(g,1)
	test(c.q==saved and c.w.step==1,"resume same clue")
	c.p.clock=359999
	g.hud()
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	c.tick(g,1.)
	test(c.p.clock==359999,"pause")
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	g.hud()
	c.tick(g,1.)
	c.tick(g,1.)
	test(c.p.clock==360001,"continued service")
	c.idle=21.
	c.tick(g,1.)
	test(c.p.clock==360001,"idle time")
	c.activity()
	for b in [1,2,3,5]:
		g.hindi=b%2==1
		c.select(g,b)
		var q=c.q
		for i in range(c.w.step,q.places.size()):
			if b==3:
				g.drive.car.root.position=Vector3(50,0,50)
				at_site()
				test(c.w.step==i,"no distant SUV")
				g.drive.car.root.position=g.loc(c.destination())+Vector3(5,0,0)
			at_site()
			test(c.w.step==i+1,"collect "+str(b))
		c.review(g)
		if b==1:
			test(g.page=="lineup" and c.lineup.cars.size()==q.choices.size(),"physical lineup")
			c.lineup.choose(g,q.solution+1)
			c.lineup.rotate()
			c.lineup.tick(g,.3)
			c.lineup.details(g)
			c.lineup.submit(g)
			test(c.lineup.cars.is_empty(),"close bay")
		else:c.resolve(g,(q.solution+1)%q.choices.size(),1)
		test(c.w.errors==1 and c.w.done==0,"reject")
		c.review(g)
		if b==1:
			c.lineup.choose(g,q.solution)
			c.lineup.submit(g)
		else:c.resolve(g,q.solution,1)
		if b==5:
			test(c.destination()==q.final_site and c.w.done==0,"required visit")
			at_site()
			interview(q)
		test(c.w.done==1 and c.p.history[0][2]<=91,"complete")
		await process_frame
	c.select(g,4)
	for j in 3:at_site()
	var h=g.file.season.ops.shed
	for id in 8:
		if c.q.seals[id] not in c.q.targets:
			inspect(id)
			test(c.w.errors==1 and c.w.tags.is_empty(),"outside order")
			break
	at_site()
	var targets=c.q.targets.duplicate()
	for tag in targets:
		inspect(c.q.seals.find(tag))
		h.tick(g,1)
		h.record(g)
		if tag==targets[0]:
			g.exit_game()
			c.enter(g)
			c.select(g,4)
			test(c.w.tags==[tag],"resume recorded seal")
			at_site()
	test(c.w.done==1,"authorized recovery")
	c.select(g,0)
	at_site()
	test(g.duty,"manual traffic")
	for axis in [c.q.first,1-c.q.first]:
		g.order(axis)
		for i in 1500:
			g.traffic.tick(1./60.,Vector3.ZERO,g.drive.car.root)
			if g.traffic.passed[axis]>=c.q.quota[axis]:break
	c.traffic_complete(g)
	test(c.w.done==1 and c.model.total(c.p)==6,"all six paths")
	c.book(g)
	c.history(g)
	g.checkpoint()
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string("{")
	f.close()
	g.menu()
	c.enter(g)
	test(c.model.total(c.p)==6,"backup recovery")
	var original=c.p.duplicate(true)
	test(not c.transfer.restore(g,original,path),"no overwrite of active slot")
	g.menu()
	g.slot=945130
	var import_path="user://career_945130.json"
	clean(import_path)
	c.enter(g)
	test(c.transfer.vacant(import_path),"unopened branch keeps slot free")
	c.transfer.screen(g)
	test(not c.transfer.restore(g,original,path),"reject cross-slot destination")
	test(c.transfer.restore(g,original,import_path),"restore into new slot")
	test(c.p==original and c.model.total(c.p)==6,"all branches restored")
	test(not c.transfer.restore(g,original,import_path),"one use of confirmation")
	clean(import_path)
	clean(path)
	g.sound.silence()
	for j in 25:
		OS.delay_msec(15)
		await process_frame
	g.queue_free()
	await process_frame
	print("CAREER ",checks," FAILED ",failed)
	quit(int(failed>0))
