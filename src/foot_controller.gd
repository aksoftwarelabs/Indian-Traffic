extends RefCounted

# On foot only. Keep stick distance independent of the normalised direction.
const WALK=1.78
const JOG=3.38
const SPRINT=6.05
var reach=0.
var facing=0.
var anticipation=0.
var lean=0.
var swivel=0.
var arm_length=0.
var height=1.50
var landed=0.
var falling=false
var last_direction=1.

func pace(magnitude,fast,low,keys,slow):
	if low:return magnitude*1.25
	if fast:return magnitude*SPRINT
	if keys:return magnitude*(WALK if slow else JOG)
	if reach<=0.:return magnitude*WALK
	if reach<=9.:return 0.
	var pace_up=smoothstep(58.,88.,reach)
	var burst=smoothstep(93.,121.,reach)
	return lerpf(lerpf(minf(1.,(reach-9.)/47.)*WALK,JOG,pace_up),SPRINT,burst)

func steer(dt,current,angle,direction,speed,in_air,first):
	var moving=direction.length_squared()>.000001
	var aim=atan2(-direction.x,-direction.y) if moving else angle
	var error=angle_difference(angle,aim)
	# Stick noise at the antipode must not alternate between turning left and right.
	if absf(error)>PI-.055:error=absf(error)*last_direction
	elif absf(error)>.12:last_direction=signf(error)
	# Read the requested direction before the feet are able to turn. Let
	# the eyes lead during a braking pivot, then catch up without twisting.
	var intent=clampf(error/1.8,-1.,1.) if moving and not in_air and not first else 0.
	anticipation=lerpf(anticipation,intent,1.-exp(-dt*15.))
	facing=angle
	lean=0.
	swivel=0.
	var v=current.length()
	if in_air:
		# Conserve launch momentum. The stick only trims the trajectory in flight.
		facing+=clampf(error,-dt*2.6,dt*2.6) if moving and v<1. else 0.
		return current.move_toward(direction*speed,dt*2.3) if moving else current
	if first:
		facing=aim
		return current.move_toward(direction*speed,dt*20.)
	if not moving:return current.move_toward(Vector2.ZERO,dt*18.5)
	var sharp=absf(error)
	var reversing=sharp>2.12
	var running=smoothstep(1.5,SPRINT,v)
	# Load the front leg before a U-turn. Ordinary turns follow an arc, so
	# velocity stays along the body axis even at maximum stick deflection.
	if reversing and v>1.25:
		lean=signf(error)*.48
		return current.move_toward(Vector2.ZERO,dt*29.)
	var angular=lerpf(9.9,4.95,running)
	var step=clampf(error,-dt*angular,dt*angular)
	facing+=step
	lean=clampf(step/(dt*6.),-1.,1.)*lerpf(.45,1.,running)
	swivel=step*(1.-smoothstep(.3,2.,v))
	var remaining=absf(error-step)
	var cap=lerpf(speed,minf(2.7,speed),smoothstep(.23,1.56,remaining))
	var goal=cap*smoothstep(-.14,.85,cos(remaining))
	var power=lerpf(17.2,10.6,running) if goal>v else 22.
	v=move_toward(v,goal,dt*power)
	return Vector2.UP.rotated(-facing)*v

func camera_height(dt,low,vertical,on_floor):
	var target=1.16 if low else 1.48
	if dt<=0.:
		height=target
		return height
	if falling and on_floor:landed=.075
	falling=vertical< -2. and not on_floor
	landed=move_toward(landed,0.,dt*.32)
	var lift=clampf(vertical*.037,-.12,.16) if not on_floor else 0.
	height=lerpf(height,target-lift-landed,1.-exp(-dt*12.))
	return height

func boom(dt,clearance):
	# Slide in instantly at an obstruction, then ease back out.
	if dt<=0. or arm_length<=0.:arm_length=clearance
	else:arm_length=minf(clearance,lerpf(arm_length,clearance,1.-exp(-dt*7.8)))
	return arm_length

# The view can orbit without feeding a fresh direction into a held stick.
# A new touch uses the current view. A look drag has priority over pursuit.
var orbit=0.
var hold_time=0.
var manual_delay=0.
var previous_stick=Vector2.ZERO

func reset_view():
	orbit=0.
	hold_time=0.
	manual_delay=0.
	previous_stick=Vector2.ZERO

func course(stick,yaw):
	if stick.length_squared()<.0001:
		previous_stick=Vector2.ZERO
		orbit=0.
		hold_time=0.
		return Vector2.ZERO
	var axis=stick.normalized()
	if previous_stick!=Vector2.ZERO:
		# Fold a change of thumb direction back into the new camera frame.
		var delta=absf(previous_stick.angle_to(axis))
		# Do not accumulate the absolute value of tiny thumb tremors. That
		# would slowly rotate a straight run whenever the camera is offset.
		if delta<.085:return axis.rotated(orbit-yaw)
		orbit*=maxf(0.,1.-delta*.84)
		if delta>.35:hold_time=0.
	previous_stick=axis
	return axis.rotated(orbit-yaw)

func follow(dt,yaw,heading,speed,manual):
	if manual:manual_delay=1.15
	manual_delay=maxf(0.,manual_delay-dt)
	if previous_stick==Vector2.ZERO or speed<2.35 or manual_delay>0.:
		hold_time=0.
		return yaw
	hold_time+=dt
	var delta=angle_difference(yaw,heading)
	if absf(delta)>PI-.04:delta=last_direction*absf(delta)
	var ramp=smoothstep(.16,.52,hold_time)
	var step=clampf(delta*(1.-exp(-dt*4.3)),-dt*3.62,dt*3.62)*ramp
	orbit=wrapf(orbit+step,-PI,PI)
	return wrapf(yaw+step,-PI,PI)

var offset=.44
func shoulder(dt,pace,turn):
	# A controlled sideways drift anticipates bends without rolling the horizon.
	var target=.44-.26*pace-clampf(turn,-1.,1.)*.23*pace
	offset=target if dt<=0. else lerpf(offset,target,1.-exp(-dt*6.4))
	return offset
