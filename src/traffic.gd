extends RefCounted
var cars=[]
var active=-1
var request=-1
var elapsed=0.0
var passed=[0,0]
var emergency=false
var late=false
var stops=0
var manual=false
var clear_time=0.0
func _init():
	for lane in 4:
		for index in 3:
			cars.append({"lane":lane,"u":0.0,"v":0.0,"model":null})
	reset(false)
func reset(control):
	manual=control
	elapsed=0.0
	emergency=false
	late=false
	stops=0
	passed=[0,0]
	active=-1
	request=-1
	clear_time=0.0
	for i in cars.size():
		cars[i].u=-9.5-9*(i%3)
		cars[i].v=0.0
func order(axis):
	if request!=axis:
		stops+=1
	request=axis
func point(c):
	var side=1 if c.lane%2==0 else -1
	return Vector3(c.u,0,-2.55)*side if c.lane<2 else Vector3(2.55,0,c.u)*side
func score():
	return clampi(100-maxi(0,stops-2)*3-(15 if late else 0)-maxi(0,int(elapsed)-25),15,100)
func done():
	return emergency and passed[0]>=3 and passed[1]>=3
func tick(dt,officer=Vector3(90,0,90),unit=null):
	elapsed+=dt
	if not manual:request=int(elapsed/8.0)%2
	if not emergency and elapsed>12:late=true
	if active!=request:
		active=-1
		var clear=true
		for c in cars:
			if c.u> -9 and c.u<8.6:clear=false
		clear_time=clear_time+dt if clear else 0.0
		if clear_time>.52:
			active=request
			clear_time=0
	for c in cars:
		var axis=int(c.lane/2.0)
		var gap=100.0
		if active!=axis and c.u<=-9:gap=-9-c.u
		for ahead in cars:
			if c.lane==ahead.lane:
				var dist=fposmod(ahead.u-c.u,122)
				if dist>0:gap=minf(gap,dist-5.2)
		var rel=officer-point(c)
		var forward=(rel.x if axis==0 else rel.z)*(1 if c.lane%2==0 else -1)
		if forward>0 and abs(rel.z if axis==0 else rel.x)<1.43:gap=minf(gap,forward-2.83)
		if unit!=null:
			var delta=unit.position-point(c)
			var depth=absf(unit.basis.z.x if axis==0 else unit.basis.z.z)
			var width=absf(unit.basis.x.x if axis==0 else unit.basis.x.z)
			var along=(delta.x if axis==0 else delta.z)*(1 if c.lane%2==0 else -1)
			if along>0 and absf(delta.z if axis==0 else delta.x)<1.022+2.26*width+1.02*depth:
				gap=minf(gap,along-(2.69+2.26*depth+1.02*width))
		var desired=minf(8.2,sqrt(maxf(0,gap)*9.0))
		c.v=move_toward(c.v,desired,(3.9 if desired>c.v else 7.0)*dt)
		var past=c.u
		c.u+=minf(c.v*dt,maxf(0,gap))
		if past<8.6 and c.u>=8.6:
			passed[axis]+=1
			if c==cars[0]:emergency=true
		if c.u>61:c.u-=122
		if c.model:c.model.position=point(c)
