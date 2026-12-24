extends SceneTree
var g
var checks=0
var failed=0
func check(ok,reason):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",reason)
func _initialize():call_deferred("run")

func tap(id,p,down):
	var e=InputEventScreenTouch.new()
	e.index=id
	e.position=g.ui.global_position+p
	e.pressed=down
	root.push_input(e,true)

func drag(id,p,d):
	var e=InputEventScreenDrag.new()
	e.index=id
	e.position=g.ui.global_position+p
	e.relative=d
	root.push_input(e,true)

func trace(speed):
	var gait=preload("res://src/locomotion.gd").new()
	var boot=g.avatar.get_node("Hips/Leg1/Knee/Boot")
	var last_angle=0.
	var peak=0.
	var low=1.
	var count=0
	var high=0.
	for k in 360:
		var step=gait.update(g.avatar,speed,1./60.)
		var pose=g.avatar.global_transform.affine_inverse()*boot.global_transform
		var knee=boot.get_parent().rotation.x
		if k>=60:
			if step:count+=1
			peak=maxf(peak,absf(knee-last_angle))
			var ground=minf((pose*Vector3(0,-.087,-.203)).y,(pose*Vector3(0,-.087,.083)).y)
			low=minf(ground,low)
			high=maxf(high,ground)
		last_angle=knee
	print("Motion ",speed," m/s  peak knee change ",rad_to_deg(peak),"  steps/min ",count*12)
	check(rad_to_deg(peak)<18. if speed>3. else rad_to_deg(peak)<13.,"knee change limit")
	check(low>=-.003 and low<.01 and high>.055,"heel and toe contact")
	check(count in range(12,15) if speed<3. else count in range(15,18),"cadence")

func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=947091
	g.hindi=false
	g.side=1
	g.menu()
	trace(1.96)
	trace(5.45)
	g.spawn()
	g.hud()
	await physics_frame
	var center=g.ring.position+g.ring.size*.5
	tap(0,center,true)
	drag(0,center+Vector2(4,-6),Vector2(4,-6))
	check(g.stick_id==0 and g.joy==Vector2.ZERO,"neutral pad")
	drag(0,center+Vector2(0,-72),Vector2(0,-66))
	check(g.joy==Vector2.UP and not g.boost,"full walk")
	var toggle=g.sprint_button.position+g.sprint_button.size*.5
	tap(1,toggle,true)
	tap(1,toggle,false)
	check(g.sprint and g.stick_id==0 and g.joy==Vector2.UP,"second finger sprint")
	tap(1,toggle,true)
	tap(1,toggle,false)
	check(not g.sprint,"second tap returns to walk")
	drag(0,center+Vector2(0,-129),Vector2(0,-57))
	check(g.boost,"push to sprint")
	drag(0,center+Vector2(0,-103),Vector2(0,26))
	check(g.boost,"sprint hysteresis")
	for i in 26:await physics_frame
	check(g.player.velocity.z< -5. and g.cam.fov>60.5,"actual acceleration")
	drag(0,center+Vector2(0,78),Vector2(0,181))
	check(not g.boost,"return to walking band")
	var backslide=0.
	for i in 36:
		await physics_frame
		var v=g.player.get_real_velocity()
		backslide=maxf(backslide,v.dot(g.avatar.basis.z))
	check(backslide<.55 and g.player.velocity.z>1.8,"turn before accelerating backwards")
	tap(0,center,false)
	for i in 14:await physics_frame
	check(g.joy==Vector2.ZERO and absf(g.player.velocity.z)<.01 and not g.boost,"brake and release")
	g.side=-1
	g.hud()
	center=g.ring.position+g.ring.size*.5
	tap(2,center+Vector2(0,-70),true)
	check(g.joy==Vector2.UP,"mirrored pad accepts edge press")
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(g.joy==Vector2.ZERO and g.stick_id==-1 and g.page=="sheet","background pause")
	var old=g.file.s.duplicate(true)
	old.erase("video_copy")
	check(g.file.valid(old) and not old.video_copy,"legacy checkpoint")
	old.phase=3
	old.cards=["bike","film"]
	old.erase("video_copy")
	check(g.file.valid(old) and old.video_copy,"legacy observation restores copy")
	old.video_copy=2
	check(not g.file.valid(old),"reject invalid copy flag")
	g.sound.silence()
	var end=Time.get_ticks_msec()+350
	while Time.get_ticks_msec()<end:
		OS.delay_msec(10)
		await process_frame
	g.queue_free()
	await process_frame
	await process_frame
	print("MOTION ",checks," FAILED ",failed)
	quit(int(failed>0))
