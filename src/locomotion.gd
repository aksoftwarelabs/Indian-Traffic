extends RefCounted
# The stance foot travels back at walking speed. A two-link solve keeps its sole level.
var cycle=0.0
var strength=0.0
var run=0.0
var bend=0.0
var air=0.0
var lean=0.0
var phase_time=0.0
func update(actor,speed,dt,crouch=false,grounded=true,signal_weight=0.0,axis=-1,turn=0.0):
	var hips=actor.get_node("Hips")
	var upper=hips.get_node("Chest")
	var head=upper.get_node("Head")
	phase_time+=dt
	var last=cycle
	run=move_toward(run,clampf((speed-1.85)/2.0,0,1),dt*5)
	strength=move_toward(strength,clampf(speed/1.2,0,1),dt*8)
	bend=move_toward(bend,1.0 if crouch else 0.0,dt*5)
	air=move_toward(air,0.0 if grounded else 1.0,dt*6)
	lean=lerpf(lean,clampf(turn,-1.0,1.0),minf(1,dt*6))
	var length=lerpf(1.39,2.65,run)-bend*.39+maxf(0,speed-4.1)*.43
	cycle+=dt*speed/length*(1-air*.85)
	var angle=cycle*TAU
	var motion=strength*(1-air)
	var swing=sin(angle)*motion
	var tilt=-cos(angle)*motion
	var height=.963-bend*.206+(.026+.018*run)*(-cos(angle*2))*motion-.037*motion
	hips.position=Vector3(.022*swing,height,0)
	hips.rotation=Vector3(0,-.073*tilt,.035*swing)
	upper.rotation=Vector3(-.052*motion-.142*run-.34*bend+.009*sin(phase_time*3),.21*tilt,-.055*swing-.112*lean)
	head.rotation=Vector3(.019*motion+.076*run+.2*bend,-.097*tilt+sin(phase_time*1.6)*.052+.235*lean,.034*swing)
	for i in [-1,1]:
		var phase=fposmod(cycle+(.5 if i<0 else 0.0),1)
		var contact=lerpf(.56,.29,run)
		var f=clampf((phase-contact)/(1-contact),0,1)
		var travel=clampf(length*contact*.5,.16,.39)
		var back=lerpf(-travel,travel,phase/contact) if f==0 else travel*cos(f*PI)
		var lift=sin(f*PI)*(.124+.225*run)*(1.21-.42*f)
		var y=height-.034-.09-lift*motion-air*(.18+.067*i)
		var z=back*motion+.043*bend+air*i*.19
		var half=acos(clampf(Vector2(y,z).length()/.86,.02,.9999))
		var hip=atan2(-z,y)+half
		var leg=hips.get_node("Leg"+str(i))
		leg.rotation.x=hip
		leg.get_node("Knee").rotation.x=-2*half
		leg.get_node("Knee/Boot").rotation.x=-hip+2*half+(-.51*sin(PI*f)+.172*sin(PI*f)*(-sin(TAU*f)))*motion
		var arm=upper.get_node("Arm"+str(i))
		arm.rotation.x=lerpf(-.126-(.43+.25*run)*(-tilt)*i-.34*run-.12*air,2.58 if axis==-1 else 1.4 if axis==1 else .1,signal_weight)
		arm.rotation.z=i*lerpf(.085+.042*motion+.11*air,1.43 if axis==0 else .28,signal_weight)
		arm.get_node("Elbow").rotation.x=lerpf(.24+.77*run+.13*motion+.15*bend+.105*i*tilt,.12,signal_weight)
	return grounded and int(last*2)!=int(cycle*2)
