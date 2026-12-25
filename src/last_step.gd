extends RefCounted
# Once the remaining stopping distance fits in a step, load one leg and
# carry the other boot to rest. All coordinates are local to the officer.
var time=0.
var duration=.3
var weight=0.
var support=0
var start=[]
var landed=false
var travel=0.
var ends=[0.,0.]

func update(feet,dt,speed,released,grounded,low):
	var ready=released and grounded and not low and speed<2.65
	if not ready:
		weight=move_toward(weight,0.,dt*9.)
		if weight==0.:start.clear()
	if start.is_empty():
		if not ready or speed<.35:return false
		time=0.
		travel=0.
		landed=false
		start=feet.duplicate(true)
		duration=.24+speed*.037
		# Predict where the support foot will be after horizontal braking.
		var rest=speed*speed/(2.*18.5)
		var a=start[0][0]
		var b=start[1][0]
		support=0 if a.y+absf(a.z+rest)*.45<b.y+absf(b.z+rest)*.45 else 1
		ends[support]=clampf(start[support][0].z+rest,-.19,.19)
		ends[1-support]=ends[support]-(.185 if ends[support]>0. else -.185)
	else:
		travel+=speed*dt
	if ready:weight=move_toward(weight,1.,dt*24.)
	time=minf(time+dt,duration)
	var step=time/duration
	for i in 2:
		var base=start[i][0]
		var planted=i==support
		var t=smoothstep(0.,.39 if planted else 1.,step)
		var z=lerpf(base.z+travel,ends[i],t)
		var lift=0. if planted else sin(PI*step)*.083
		var pitch=start[i][1]*(1.-t)-lift*2.6
		var sole=.09*cos(pitch)+maxf(.083*sin(pitch),-.203*sin(pitch))
		var y=maxf(sole,lerpf(base.y,.09,t)+lift)
		var target=Vector3(lerpf(base.x,(i*2-1)*.096,t),y,z)
		feet[i][0]=feet[i][0].lerp(target,weight)
		feet[i][1]=lerpf(feet[i][1],pitch,weight)
	var impact=not landed and step>=.96 and ready
	landed=landed or impact
	return impact
