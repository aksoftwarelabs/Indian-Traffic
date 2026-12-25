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

func verify_clips():
	var pose=preload("res://src/officer_pose.gd").new()
	for key in ["rest","walk","jog","sprint","duck","low"]:
		var frames=pose.clips[key]
		var complete=frames.size()==32
		for row in frames:
			complete=complete and row.size()==28
		check(complete and frames[0]!=frames[7],"complete motion data "+key)
		pose.pose.fill(0.)
		pose.mix_clip(key,.99999,1.)
		var before=pose.pose.duplicate()
		pose.pose.fill(0.)
		pose.mix_clip(key,0.,1.)
		var delta=0.
		for i in pose.WIDTH:delta=maxf(delta,absf(before[i]-pose.pose[i]))
		check(delta<.001,"continuous loop "+key)
	var gait=preload("res://src/locomotion.gd").new()
	var elbow=g.avatar.get_node("Hips/Chest/Arm1/Elbow")
	var knee=g.avatar.get_node("Hips/Leg1/Knee")
	var cloth=knee.get_parent().get_node("Trousers").material_override
	var poses=[]
	for speed in [0.,1.78,3.38,6.05,1.25]:
		for i in 100:gait.update(g.avatar,speed,1./60.,speed==1.25)
		check(gait.clips!=null and is_equal_approx(cloth.get_shader_parameter("knee_angle"),knee.rotation.x),"connected trousers")
		poses.append(elbow.get_node("Hand").get_blend_shape_value(0))
	check(poses[0]<poses[1] and poses[1]<poses[2] and poses[2]<poses[3] and poses[4]<poses[3],"hand grip follows gait")
	gait.update(g.avatar,0.,1./60.,false,true,1.,0)
	check(elbow.get_node("Hand").get_blend_shape_value(0)==0.,"open palm during traffic duty")
func verify_chase():
	for hz in [30,60,120]:
		var c=preload("res://src/foot_controller.gd").new()
		var yaw=0.
		var error=0.
		for i in hz*2:
			var dir=c.course(Vector2.RIGHT,yaw)
			error=maxf(error,dir.distance_to(Vector2.RIGHT))
			yaw=c.follow(1./hz,yaw,-PI/2,5.,false)
		check(error<.001 and absf(yaw+PI/2)<.02,"follow without circular path "+str(hz))
		for i in hz*2:
			var noisy=Vector2.RIGHT.rotated(.022 if i%2==0 else -.022)
			var actual=c.course(noisy,yaw)
			error=maxf(error,actual.distance_to(Vector2.RIGHT))
			yaw=c.follow(1./hz,yaw,-PI/2,5.,false)
		check(error<.025,"thumb jitter does not spin course "+str(hz))
		c.course(Vector2.ZERO,yaw)
		check(c.course(Vector2.UP,yaw).distance_to(Vector2.RIGHT)<.02,"new stick uses view "+str(hz))
		for i in hz:yaw=c.follow(1./hz,yaw,.7,5.,true)
		check(absf(yaw+PI/2)<.02,"manual view holds "+str(hz))
func contact_drift():
	# Measure the actual boot, including the IK and every parent transform,
	# while the simulated thumb accelerates through the three gait bands.
	var previous=[null,null]
	var peak=0.
	var n=0
	var center=g.pad_home
	tap(0,center,true)
	for tick in 110:
		drag(0,center+Vector2.UP*minf(135.,51.+tick),Vector2.ZERO)
		await physics_frame
		for i in 2:
			var boot=g.avatar.get_node("Hips/Leg"+str(2*i-1)+"/Knee/Boot")
			if g.gait.planted[i]:
				if previous[i]!=null:
					var change=boot.global_position-previous[i]
					peak=maxf(peak,Vector2(change.x,change.z).length())
					n+=1
				previous[i]=boot.global_position
			else:previous[i]=null
	tap(0,center,false)
	print("Support samples ",n," peak horizontal drift (m) ",peak)
	check(n>32 and peak<.001,"anchor through changes of pace")
	for tick in 24:await physics_frame

func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.slot=947091
	g.hindi=false
	g.side=1
	g.menu()
	verify_clips()
	verify_chase()
	verify_patrol_motion()
	trace(1.78)
	trace(1.96)
	trace(3.38)
	trace(5.45)
	trace(6.05)
	g.spawn()
	g.hud()
	for i in 55:await physics_frame
	var idle_fov=g.cam.fov
	check(absf(idle_fov-52.)<.1,"resting lens")
	var center=g.ring.position+g.ring.size*.5
	var outside=Vector2(345,412)
	tap(2,outside,true)
	check(g.ring.position+g.ring.size*.5==outside and g.joy==Vector2.ZERO,"floating stick begins at thumb")
	drag(2,outside+Vector2.UP*72,Vector2.UP*72)
	check(g.joy==Vector2.UP,"floating stick uses new anchor")
	tap(2,outside,false)
	check(g.ring.position+g.ring.size*.5==center and g.joy==Vector2.ZERO,"floating stick release")
	var housing=g.district.world.get_node("SectorBalconies")
	check(housing.mesh.get_surface_count()==1 and housing.material_override.albedo_texture.get_width()>1024,"batched apartment atlas")
	g.pitch=.42
	g.camera_follow()
	check(g.cam.position.y>=g.player.position.y+.23,"lens above ground at upward limit")
	g.pitch=-.19
	tap(0,center,true)
	drag(0,center+Vector2(4,-6),Vector2(4,-6))
	check(g.stick_id==0 and g.joy==Vector2.ZERO,"neutral pad")
	drag(0,center+Vector2(0,-72),Vector2(0,-66))
	check(g.joy==Vector2.UP and not g.boost,"full input without sprint")
	var toggle=g.sprint_button.position+g.sprint_button.size*.5
	tap(1,toggle,true)
	tap(1,toggle,false)
	check(g.sprint_button.get_node("Glyph").active,"lit sprint action")
	check(g.sprint and g.stick_id==0 and g.joy==Vector2.UP,"second finger sprint")
	tap(1,toggle,true)
	tap(1,toggle,false)
	check(not g.sprint,"second tap returns to automatic pace")
	drag(0,center+Vector2(0,-129),Vector2(0,-57))
	check(g.boost,"push to sprint")
	drag(0,center+Vector2(0,-103),Vector2(0,26))
	check(g.boost,"sprint hysteresis")
	for i in 26:await physics_frame
	print("Sprint ",g.player.velocity.z," camera ",idle_fov," to ",g.cam.fov)
	check(g.player.velocity.z< -5. and g.cam.fov>idle_fov+2.5,"actual acceleration and lens expansion")
	drag(0,center+Vector2(0,78),Vector2(0,181))
	check(not g.boost,"return to jog band")
	var backslide=0.
	for i in 36:
		await physics_frame
		var v=g.player.get_real_velocity()
		backslide=maxf(backslide,v.dot(g.avatar.basis.z))
	check(backslide<.55 and g.player.velocity.z>2.85,"turn before accelerating backwards")
	tap(0,center,false)
	for i in 14:await physics_frame
	check(g.joy==Vector2.ZERO and absf(g.player.velocity.z)<.01 and not g.boost,"brake and release")
	# Run the same touch on an unobstructed stretch with no camera script.
	g.player.position=Vector3(10.,0.,-7.1)
	g.yaw=-PI/2
	g.avatar.rotation.y=g.yaw
	tap(0,center,true)
	var previous=0.
	for pair in [[56,1.78,"WALK"],[88,3.38,"JOG"],[132,6.05,"SPRINT"]]:
		drag(0,center+Vector2.UP*pair[0],Vector2.ZERO)
		for i in 25:await physics_frame
		check(absf(g.player.velocity.x-pair[1])<.05 and g.pad_label.text==pair[2],"stride "+pair[2])
		check(g.cam.fov>previous,"speed lens "+pair[2])
		previous=g.cam.fov
	g.jump()
	drag(0,center+Vector2.DOWN*132,Vector2.ZERO)
	for i in 29:await physics_frame
	check(not g.player.is_on_floor() and g.player.velocity.x>4.6,"retain horizontal momentum through jump apex")
	check(not g.avatar.get_node("ContactShadow").visible,"no airborne contact patch")
	tap(0,center,false)
	for i in 44:await physics_frame
	check(g.player.is_on_floor() and absf(g.player.velocity.x)<.01,"land and brake")
	check(g.avatar.get_node("ContactShadow").visible,"ground contact patch returns")
	g.player.position=Vector3(12.,0.,-7.64)
	g.avatar.rotation.y=g.yaw
	tap(0,center,true)
	drag(0,center+Vector2.UP*132,Vector2.ZERO)
	for i in 39:await physics_frame
	drag(0,center+Vector2.RIGHT*132,Vector2.ZERO)
	var slip=0.
	var rotation_peak=0.
	var heading=g.avatar.rotation.y
	for i in 19:
		await physics_frame
		slip=maxf(slip,absf(g.player.get_real_velocity().dot(g.avatar.basis.x)))
		rotation_peak=maxf(rotation_peak,absf(angle_difference(heading,g.avatar.rotation.y)))
		heading=g.avatar.rotation.y
	print("90 degree turn lateral ",slip," peak rotation ",rad_to_deg(rotation_peak))
	check(slip<.02 and rad_to_deg(rotation_peak)<10.,"corner without lateral slide")
	check(g.player.velocity.z>4. and absf(g.player.velocity.x)<.1,"round the corner")
	tap(0,center,false)
	var controller=preload("res://src/foot_controller.gd").new()
	for hz in [30,60,120]:
		var velocity=Vector2.UP*6.05
		var angle=0.
		var mismatch=0.
		for tick in hz:
			velocity=controller.steer(1./hz,velocity,angle,Vector2.DOWN,6.05,false,false)
			angle=controller.facing
			mismatch=maxf(mismatch,velocity.dot(Vector2.DOWN.rotated(-angle)))
		check(mismatch<.01 and velocity.y>6.,"reverse without backslide at "+str(hz))
	controller.boom(0.,3.5)
	check(is_equal_approx(controller.boom(1./60.,1.2),1.2),"instant camera obstruction")
	var easing=controller.boom(1./60.,3.5)
	check(easing>1.2 and easing<1.6,"gradual camera clearance")
	check(controller.pace(1.,false,false,true,false)==controller.JOG and controller.pace(1.,false,false,true,true)==controller.WALK,"desktop paces")
	g.player.position=Vector3(10,0,-7.15)
	g.avatar.rotation.y=-PI/2
	g.yaw=-PI/2
	g.hud()
	await contact_drift()
	g.side=-1
	g.hud()
	center=g.ring.position+g.ring.size*.5
	tap(2,center+Vector2(0,-70),true)
	check(g.joy==Vector2.UP,"mirrored pad accepts edge press")
	for b in [g.crouch_button,g.sprint_button,g.view_button,g.jump_button]:
		check(b.position.x<640 and b.size.x>=96 and b.size.y>=96,"mirror action "+b.text)
		for other in [g.crouch_button,g.sprint_button,g.view_button,g.jump_button,g.action,g.entry]:
			if b!=other:check(not b.get_rect().intersects(other.get_rect()),"separate action "+b.text+" and "+other.text)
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

func verify_patrol_motion():
	# Inspect the final joint transforms, not just the animation tables.
	var actor=g.avatar
	var hips=actor.get_node("Hips")
	var leg=hips.get_node("Leg1/Knee")
	var boot=leg.get_node("Boot")
	var wrist=hips.get_node("Chest/Arm1/Elbow")
	var bounds=[]
	for hz in [30,60,120]:
		var samples=[]
		for velocity in [1.78,3.38,6.05]:
			var gait=preload("res://src/locomotion.gd").new()
			var heel=0.
			var hand=0.
			var knee=180.
			var floor_y=1.
			var lean=0.
			for tick in hz*3:
				gait.update(actor,velocity,1./hz)
				if tick<hz:continue
				var local=actor.global_transform.affine_inverse()*boot.global_transform
				var sole=minf((local*Vector3(0,-.087,-.203)).y,(local*Vector3(0,-.087,.083)).y)
				floor_y=minf(floor_y,sole)
				heel=maxf(heel,local.origin.y)
				hand=maxf(hand,actor.to_local(wrist.to_global(Vector3(0,-.256,0))).y)
				knee=minf(knee,-rad_to_deg(leg.rotation.x))
				lean=maxf(lean,-rad_to_deg((hips.basis*hips.get_node("Chest").basis).get_euler().x))
			check(floor_y>-.003 and floor_y<.009,"support sole at %d Hz and %.2f m/s"%[hz,velocity])
			samples.append(Vector4(heel,hand,knee,lean))
		print("Patrol ",hz," Hz • ankle, wrist, knee bend, forward lean ",samples)
		check(samples[0].z>5. and samples[0].z<18.,"walking extension without knee lock")
		check(samples[1].x-samples[0].x>.09 and samples[2].x-samples[1].x>.17,"distinct heel recovery")
		check(samples[1].y-samples[0].y>.15 and samples[2].y-samples[1].y>.12,"distinct arm drive")
		check(samples[0].w<5. and samples[1].w<12. and samples[2].w>20.,"sprint torso pitch")
		bounds.append(samples)
	for i in 3:
		check(absf(bounds[0][i].x-bounds[2][i].x)<.012,"stable arc across update rates")
	var tracker=preload("res://src/foot_controller.gd").new()
	var heading=Vector2.UP*6.
	for i in 6:
		heading=tracker.steer(1./60.,heading,0.,Vector2.DOWN,6.,false,false)
	check(absf(tracker.anticipation)>.6 and tracker.facing==0.,"look into turn before committing feet")
	var brake=preload("res://src/last_step.gd").new()
	var sounds=0
	for i in 35:
		var stance=[[Vector3(-.09,.09,-.22),0.],[Vector3(.09,.14,.24),-.18]]
		if brake.update(stance,1./60.,maxf(0.,2.4-i*.3083),true,true,false):sounds+=1
		if i==11:check(stance[1][0].y>.15 and stance[0][0].y<.1,"free foot steps in under braking")
		if i==34:check(absf(stance[0][0].z-stance[1][0].z)>.16 and stance[1][0].y<.1,"rest in staggered stance")
	check(sounds==1,"one landing during final step")
	for i in 9:brake.update([[Vector3.ZERO,0.],[Vector3.ZERO,0.]],1./60.,3.5,false,true,false)
	check(brake.weight==0. and brake.start.is_empty(),"restart cancels the final step")
