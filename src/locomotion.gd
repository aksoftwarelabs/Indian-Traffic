extends RefCounted
# Distance driven gait. During stance the ankle moves backwards by the distance travelled.
var cycle=0.0
var strength=0.0
var run=0.0
var bend=0.0
var air=0.0
var lean=0.0
var phase_time=0.0
var impact=0.0
var contact=.56
var stride=1.3
var acceleration=0.0
var previous_speed=0.0
var settle=0.
var braking=0.
func update(actor,speed,dt,crouch=false,grounded=true,signal_weight=0.0,axis=-1,turn=0.0):
	var hips=actor.get_node("Hips")
	var upper=hips.get_node("Chest")
	var head=upper.get_node("Head")
	speed=clampf(speed/maxf(.7,actor.scale.y),0.,6.5)
	phase_time+=dt
	var last=cycle
	var old_air=air
	run=move_toward(run,smoothstep(1.96,4.7,speed),dt*5)
	strength=move_toward(strength,clampf(speed/.85,0.,1.),dt*7)
	bend=move_toward(bend,1. if crouch else 0.,dt*5)
	air=move_toward(air,0. if grounded else 1.,dt*7)
	lean=lerpf(lean,clampf(turn,-1.,1.),1-exp(-dt*7.))
	acceleration=lerpf(acceleration,clampf((speed-previous_speed)/maxf(dt,.001)/18.,-1.,1.),1-exp(-dt*7.))
	# Ease the shoulders back on braking and let the last swing foot settle.
	braking=lerpf(braking,clampf((previous_speed-speed)/maxf(.001,dt*20.),0.,1.),1-exp(-dt*15.))
	if previous_speed>.15 and speed<=.15:settle=1.
	settle=move_toward(settle,0.,dt*3.7)
	previous_speed=speed
	impact=move_toward(impact,0.,dt*4.6)
	if grounded and old_air>=.95:impact=1.
	stride=lerpf(clampf(.74+.38*speed,.78,1.48)-.18*bend,clampf(1.17+speed*.354,2.32,3.42),run)
	contact=minf(.785/stride,lerpf(.562,.243,run))
	cycle+=dt*speed/stride*(1-.87*air)
	var a=TAU*cycle
	var movement=strength*(1-air)
	var swaying=sin(a+.03)*movement
	var swing=cos(a+.18-.31*run)*movement
	var walk_height=.918-.030*cos(2*a-.21)
	var running_height=.907-.046*cos(2*a-contact*TAU)
	var breath=sin(phase_time*2.83)*(1.-movement)
	var height=.004*breath-.023*sin(settle*PI)+lerpf(.968,lerpf(walk_height,running_height,run),movement)-.201*bend-.073*impact
	hips.position=Vector3(.024*swaying*(1-.65*run),height,.052*bend)
	hips.rotation=Vector3(0,.109*swing,.033*swaying)
	upper.rotation=Vector3(-.053*movement-.164*run-.33*bend+.009*sin(phase_time*2.83)-.075*acceleration+.068*braking-.08*impact,-.233*swing+.07*lean,-.06*swaying-.147*lean)
	head.rotation=Vector3(.034*movement+.119*run+.23*bend+.055*acceleration,.102*swing+sin(phase_time*1.47)*.046+.218*lean,.027*swaying+.06*lean)
	# The head mesh shares shirt coordinates. Rotate around the neck joint.
	var neck=Vector3(0,.556,.004)
	head.position=neck-head.basis*neck
	if head.has_node("Blink"):
		var blink=fposmod(phase_time,4.21)
		var lids=head.get_node("Blink")
		lids.visible=blink>1.7 and blink<1.87
		if lids.visible:lids.scale.y=maxf(.01,sin((blink-1.7)*PI/.17))
	for side in [-1,1]:
		var phase=fposmod(cycle+(.5 if side<0 else 0.),1.)
		var u=clampf((phase-contact)/(1.-contact),0.,1.)
		var travel=stride*contact*.5
		var back=phase*stride-travel
		if phase>contact:
			# Allow the heel to trail the hip before the knee drives forward.
			back=travel*cos(PI*u)+(.042+.098*run)*sin(TAU*u)
		var lift=(.115+.247*run)*sin(PI*u)*(1.19-.41*u)
		var toe=sin(PI*u)*(-.45-.37*run-.19*sin(TAU*u))
		var rise=(lift+maxf(0,-toe)*.052)*movement+air*(.203+.078*side)
		var ankle=Vector3(side*(.091-.022*run),.09+rise,back*movement+air*side*.19)
		var leg=hips.get_node("Leg"+str(side))
		var knee=leg.get_node("Knee")
		var boot=knee.get_node("Boot")
		var segment=ankle-hips.position-hips.basis*leg.position
		var half=acos(clampf(segment.length()/.86,.01,.99999))
		var flex=atan2(-segment.z,Vector2(segment.x,segment.y).length())+half
		var out=atan2(segment.x,-segment.y)
		leg.basis=hips.basis.transposed()*Basis(Vector3.BACK,out)*Basis(Vector3.RIGHT,flex)
		knee.rotation.x=-2.*half
		boot.basis=(hips.basis*leg.basis*knee.basis).transposed()*Basis(Vector3.UP,-.066*side)*Basis(Vector3.RIGHT,toe*movement-.26*air)
		var arm=upper.get_node("Arm"+str(side))
		var counter=side*cos(a-.072-.17*run)*movement+.043*breath
		arm.rotation.x=lerpf(-.151-(.426+.301*run)*counter-.273*run-.16*air,2.58 if axis==-1 else 1.4 if axis==1 else .1,signal_weight)
		arm.rotation.y=-side*(.045+.186*run)*(1-signal_weight)
		arm.rotation.z=side*lerpf(.094+.043*movement+.18*air+.027*counter+.09*braking,1.43 if axis==0 else .28,signal_weight)
		var elbow=arm.get_node("Elbow")
		elbow.rotation.x=lerpf(.27+.91*run+.134*movement+.14*bend-.111*counter,.12,signal_weight)
		elbow.rotation.z=-side*(.049+.13*run)*(1-signal_weight)
	return grounded and int(last*2)!=int(cycle*2)
