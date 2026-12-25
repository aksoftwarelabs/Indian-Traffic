extends RefCounted
# Distance driven gait. During stance the ankle moves backwards by the distance travelled.
const OfficerPose=preload("res://src/officer_pose.gd")
var clips
var released=false
var anticipation=0.
var last_step=preload("res://src/last_step.gd").new()
var takeoff=0.
var cycle=.25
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
var lead=1.
var pivot_cycle=0.
var pivot_weight=0.
# Track a stable contact patch in world space even while the animation
# changes stride or the body rotates. Never pin a boot during flight.
var planted=[false,false]
var anchors=[Vector3.ZERO,Vector3.ZERO]
var corrections=[Vector3.ZERO,Vector3.ZERO]

func stabilize(frame,foot,i,phase,amount,dt):
	var ankle=foot[0]
	var support=amount>.91 and air==0. and phase<contact*.79 and pivot_weight<.12
	if support:
		if not planted[i]:
			anchors[i]=frame*(ankle+corrections[i])
		var shift=frame.affine_inverse()*anchors[i]-ankle
		shift.y=0.
		# On steps and abrupt corrections, release rather than drag a leg
		# beyond its reach. Keep the vertical sole curve from the solver.
		if shift.length_squared()>.0144:
			support=false
		else:corrections[i]=shift
	if not support:
		corrections[i]=corrections[i].lerp(Vector3.ZERO,1.-exp(-dt*22.))
	planted[i]=support
	foot[0]=ankle+corrections[i]

# Only grounded world playback has an absolute frame. In-place motion
# previews and cutscenes retain the ground-speed relative stride.
func update(actor,speed,dt,crouch=false,grounded=true,signal_weight=0.0,axis=-1,turn=0.0,swivel=0.,frame=null):
	var hips=actor.get_node("Hips")
	if clips==null and actor.has_meta("officer_motion"):clips=OfficerPose.new()
	var upper=hips.get_node("Chest")
	var head=upper.get_node("Head")
	speed=clampf(speed/maxf(.7,actor.scale.y),0.,6.5)
	phase_time+=dt
	var last=cycle
	var old_air=air
	# Jog has its own short flight phase and softer arm drive.
	var effort=.62*smoothstep(1.86,3.38,speed)+.38*smoothstep(3.38,5.76,speed)
	run=move_toward(run,effort,dt*(4.4 if speed>2 else 6.))
	if not grounded and air==0.:lead=1. if cos(TAU*cycle)>0 else -1.
	if absf(swivel)>.002:
		pivot_cycle+=absf(swivel)*.32
	pivot_weight=move_toward(pivot_weight,clampf(absf(swivel)/maxf(.001,dt*7.),0.,1.),dt*10.)
	strength=move_toward(strength,smoothstep(.0,.63,speed),dt*6.)
	bend=move_toward(bend,1. if crouch else 0.,dt*5)
	air=move_toward(air,0. if grounded else 1.,dt*(10. if grounded else 6.5))
	lean=lerpf(lean,clampf(turn,-1.,1.),1-exp(-dt*7.))
	acceleration=lerpf(acceleration,clampf((speed-previous_speed)/maxf(dt,.001)/18.,-1.,1.),1-exp(-dt*7.))
	# Ease the shoulders back on braking and let the last swing foot settle.
	braking=lerpf(braking,clampf((previous_speed-speed)/maxf(.001,dt*20.),0.,1.),1-exp(-dt*15.))
	if previous_speed>.15 and speed<=.15:settle=1.
	settle=move_toward(settle,0.,dt*3.7)
	if clips!=null and previous_speed<=.05 and speed>.05 and grounded:
		takeoff=1.
		if strength<.05:cycle=floor(cycle)+(.23 if clips.stop_side>0 else .73)
	takeoff=move_toward(takeoff,0.,dt*3.7)
	previous_speed=speed
	impact=move_toward(impact,0.,dt*4.6)
	if grounded and old_air>=.95:impact=1.
	# At low analog input shorten the step first. Keep a steady cadence at a jog.
	var pace=smoothstep(.08,1.96,speed)
	var walk_stride=lerpf(.41,1.51,sqrt(pace))-.19*bend
	stride=lerpf(walk_stride,clampf(1.44+speed*.365,2.28,3.64),run)
	contact=lerpf(.575,.211,run)
	contact=minf(contact,.718/stride)
	if clips!=null:
		var chase=smoothstep(.62,1.,run)
		var jog=smoothstep(0.,.62,run)
		var patrol=lerpf(.43,1.59,sqrt(pace))
		var length=lerpf(lerpf(patrol,2.265,jog),clampf(1.79+.341*speed,2.36,3.86),chase)
		stride=lerpf(length,stride,bend)
		contact=lerpf(minf(.59,lerpf(.78,.728,chase)/stride),contact,bend)
	cycle+=dt*speed/stride*(1.-.92*air)
	var a=TAU*cycle
	var movement=strength*(1-air)
	var swaying=sin(a+.08)*movement
	var swing=cos(a+.08+.55*run)*movement+lead*.63*air
	var walk_height=.933-.021*cos(2*a-.53)
	var running_height=.899-.032*cos(2*a-contact*TAU)
	var breath=sin(phase_time*2.83)*(1.-movement)
	var height=.003*breath-.018*sin(settle*PI)+lerpf(.962,lerpf(walk_height,running_height,run),movement)-.201*bend-.083*impact-.045*pivot_weight-.045*braking
	if clips!=null:
		clips.sample(cycle,phase_time,strength,run,bend,grounded,dt)
		height+=(clips.patrol.pelvis()-lerpf(walk_height,running_height,run))*movement*(1.-bend)
		height+=clips.pose[1]*.32*(1.-air)
	var launch=sin(PI*takeoff)*(1.-bend)
	height-=.052*launch
	var feet=[]
	for side in [-1,1]:
		var phase=fposmod(cycle+(.5 if side<0 else 0.),1.)
		var foot=step_pose(phase,side,movement)
		if clips!=null:foot=clips.leg_pose(foot,side,movement,air,lead)
		if clips!=null and frame!=null:stabilize(frame,foot,feet.size(),phase,movement,dt)
		feet.append(foot)
	var contact_sound=false
	if clips!=null and frame!=null:
		contact_sound=last_step.update(feet,dt,speed,released,grounded,crouch)
	# Limit pelvis height using both ankle targets. Keep the knee slightly bent
	# through contact instead of snapping between a straight leg and deep flex.
	hips.rotation=Vector3(0,.111*swing-.075*lean,-.039*swaying*(1.-run*.55)+.035*lean)
	hips.position=Vector3(.028*swaying*(1-.71*run)-.054*lean,height,.049*bend+.038*braking)
	if clips!=null:
		hips.position.x=clips.pose[0]-.055*lean
		hips.position.z+=clips.pose[2]-.044*launch
		if last_step.weight>0.:
			var shift=sin(PI*last_step.time/last_step.duration)*last_step.weight
			hips.position.x+=(last_step.support*2-1)*.044*shift
			height-=.025*shift
		hips.rotation=clips.vec(3)+Vector3(0,-.054*lean,.05*lean)
	for i in 2:
		var socket=hips.basis*Vector3(.092*(i*2-1),-.034,0)
		var d=feet[i][0]-hips.position-socket
		var reach=lerpf(.857,.848,run) if clips!=null else .849
		var ceiling=feet[i][0].y-socket.y+sqrt(maxf(.01,reach*reach-d.x*d.x-d.z*d.z))
		var cushion=lerpf(.043,.088,run) if clips!=null else .025
		var overlap=maxf(.0,cushion-absf(height-ceiling))
		height=minf(height,ceiling)-overlap*overlap/(4.*cushion)
	hips.position.y=height
	upper.rotation=Vector3(-.031*movement-.212*run-.12*air-.33*bend+.008*sin(phase_time*2.83)-.066*acceleration+.051*braking-.068*impact,-.238*swing+.245*lean,-.037*swaying+.165*lean)
	head.rotation=Vector3(.028*movement+.182*run+.078*air+.23*bend+.05*acceleration,.086*swing+.03*sin(phase_time*1.47)+.236*lean,.022*swaying-.097*lean)
	if clips!=null:clips.upper_body(hips,upper,head,lean,air,acceleration,braking,launch,anticipation)
	# The head mesh shares shirt coordinates. Rotate around the neck joint.
	var neck=Vector3(0,.556,.004)
	head.position=neck-head.basis*neck
	if head.has_node("Blink"):
		var blink=fposmod(phase_time,4.21)
		var lids=head.get_node("Blink")
		lids.visible=blink>1.7 and blink<1.87
		if lids.visible:lids.scale.y=maxf(.01,sin((blink-1.7)*PI/.17))
	for side in [-1,1]:
		var foot=feet[0 if side<0 else 1]
		var ankle=foot[0]
		var leg=hips.get_node("Leg"+str(side))
		var knee=leg.get_node("Knee")
		var boot=knee.get_node("Boot")
		var segment=ankle-hips.position-hips.basis*leg.position
		var half=acos(clampf(segment.length()/.86,.01,.99999))
		var flex=atan2(-segment.z,Vector2(segment.x,segment.y).length())+half
		var out=atan2(segment.x,-segment.y)
		leg.basis=hips.basis.transposed()*Basis(Vector3.BACK,out)*Basis(Vector3.RIGHT,flex)
		knee.rotation.x=-2.*half
		boot.basis=(hips.basis*leg.basis*knee.basis).transposed()*Basis(Vector3.UP,-.066*side)*Basis(Vector3.RIGHT,foot[1])
		if clips!=null:
			leg.get_node("Trousers").material_override.set_shader_parameter("knee_angle",knee.rotation.x)
			upper.get_node("Arm"+str(side)+"/Elbow/Hand").set_blend_shape_value(0,(.15+.68*run+.12*movement)*(1.-signal_weight))
		var arm=upper.get_node("Arm"+str(side))
		if clips!=null and signal_weight==0.:
			clips.arm_pose(arm,arm.get_node("Elbow"),side,hips.basis*upper.basis,lean,air,lead,braking)
			continue
		# The shoulder leads the forearm. At speed flex the recovering elbow,
		# open the trailing elbow and drive the forearm across the chest.
		var counter=side*cos(a-.07+.74*run)*movement+.035*breath
		var pump=side*cos(a-.32+.68*run)*movement
		var shoulder=-.08-(.36+.44*run)*counter-.063*run
		shoulder=lerpf(shoulder,-.08-side*lead*.83,air)
		arm.rotation.x=lerpf(shoulder,2.58 if axis==-1 else 1.4 if axis==1 else .1,signal_weight)
		arm.rotation.y=side*(.045+.153*run)*(1.-signal_weight)
		arm.rotation.z=side*lerpf(.113+.035*movement+.17*air+.04*counter+.074*braking,1.43 if axis==0 else .28,signal_weight)
		var elbow=arm.get_node("Elbow")
		elbow.rotation.y=0.
		elbow.rotation.x=lerpf(.23+1.04*run+.14*movement+.14*bend-(.10+.24*run)*pump+.17*air,.12,signal_weight)
		elbow.rotation.z=-side*(.046+.072*run)*(1.-signal_weight)
	return contact_sound or (grounded and last_step.weight==0. and movement>.12 and int(last*2)!=int(cycle*2))

# Stance translates at ground speed. Hermite swing starts and ends at that
# same velocity, with the trailing heel recovering before the knee extends.
func step_pose(phase,side,movement):
	var distance=stride*contact
	var t=clampf((phase-contact)/(1.-contact),0.,1.)
	var back=phase*stride-.5*distance
	var heel=lerpf(.184,.078,run)
	var push=lerpf(.31,.54,run)
	var pitch=heel*(1.-smoothstep(0.,.054,phase))-push*smoothstep(contact*.76,contact,phase)
	var clearance=0.
	if phase>contact:
		var fall=1.-t
		var path=t*t*(3.-2.*t)
		back=.5*distance-distance*path+stride*(1.-contact)*t*fall*(1.-2.*t)/(1.+(2.+8.*run)*t*fall)
		# Heel recovers higher and earlier when running. Dorsiflex before landing.
		pitch=-push-(.14+.33*run)*smoothstep(0.,.25,t)
		pitch=lerpf(pitch,heel,smoothstep(.235,.96,t))
		var wave=sin(PI*t)
		clearance=(.067+.197*run)*wave*wave*(1.46-.97*t)
	if clips!=null and bend<1.:
		var profile=clips.patrol
		var heel_strike=profile.blend(.33,.16,.073)
		var push_off=profile.blend(.55,.61,.67)
		var tilt=heel_strike*(1.-smoothstep(0.,contact*.26,phase))-push_off*smoothstep(contact*.62,contact,phase)
		var step=phase*stride-.5*distance
		var lift_y=0.
		if phase>contact:
			var curve=profile.swing(t,contact)
			step=curve.x*.5*distance
			lift_y=curve.y
			tilt=curve.z
		pitch=lerpf(tilt,pitch,bend)
		clearance=lerpf(lift_y,clearance,bend)
		back=lerpf(step,back,bend)
	# In a planted turn the inside foot bears weight while the other clears.
	var lift=maxf(0.,side*sin(TAU*pivot_cycle))*pivot_weight
	var forward=lead*side>0
	var roll=pitch*movement+(-.17 if forward else -.88)*air-.14*lift
	# Rotate about the heel at landing and the ball at toe-off.
	var sole=.09*cos(roll)+maxf(.083*sin(roll),-.203*sin(roll))
	var rise=clearance*movement+air*(.26 if forward else .145)+.095*lift
	var travel=(back+.022+.043*run)*movement+air*(-.194 if forward else .342)
	travel+=.093*lift-.027*braking
	var width=.091-.023*run
	if clips!=null:width-=movement*(1.-bend)*(.022+.019*run)
	var ankle=Vector3(side*width+lean*.027*movement,sole+rise,travel)
	return [ankle,roll]
