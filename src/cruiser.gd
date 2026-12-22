extends RefCounted
# The suspension moves the shell relative to four separately steered, rolling wheels.
const WHITE="e4e5dc"
const INK="172731"
const NAVY="163959"
const RED="b12e27"
const GLASS="233b49"
const SILVER="9ca9aa"
var root
var shell
var wheels=[]
var beacons=[]
var lamps=[]
var tails=[]
var beams=[]
var phase=0.0
var km=0.0
var previous=0.0
var pitch=0.0
var bank=0.0
var flash
var steering=0.0
var wheel_angle=0.0

# Horizontal profiles with clipped corners and inset window line.
func section(m,n,profile,col):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev=[]
	for r in profile:
		var y=r[0]
		var x=r[1]
		var a=r[2]
		var b=r[3]
		var c=r[4]
		var layer=[]
		for p in [[-x+c,a],[x-c,a],[x,a+c],[x,b-c],[x-c,b],[-x+c,b],[-x,b-c],[-x,a+c]]:
			layer.append(Vector3(p[0],y,p[1]))
		if not prev.is_empty():
			for i in 8:
				var j=(i+1)%8
				for v in [prev[i],prev[j],layer[j],prev[i],layer[j],layer[i]]:st.add_vertex(v)
		prev=layer
	for i in range(1,7):
		for v in [prev[0],prev[i],prev[i+1]]:st.add_vertex(v)
	st.generate_normals()
	var body=MeshInstance3D.new()
	body.mesh=st.commit()
	body.material_override=m.mat(col)
	n.add_child(body)
func lens(m,p,d,col):
	m.piece(shell,"b",p,d,col)
	var piece=shell.get_child(shell.get_child_count()-1)
	piece.material_override=piece.material_override.duplicate()
	piece.material_override.emission_enabled=true
	piece.material_override.emission=Color(col)
	return piece.material_override
func build(m,g):
	root=m.group(g)
	shell=m.group(root)
	section(m,shell,[[.273,.81,-2.01,2.06,.17],[.39,.91,-2.18,2.19,.147],[.53,.93,-2.2,2.22,.126]],INK)
	section(m,shell,[[.504,.899,-2.14,2.16,.155],[.846,.939,-2.17,2.16,.15],[1.015,.888,-2.021,2.10,.136],[1.089,.88,-1.245,2.08,.125]],WHITE)
	section(m,shell,[[1.06,.882,-1.28,2.098,.126],[1.134,.876,-1.186,2.087,.13],[1.772,.742,-.612,1.94,.118]],GLASS)
	section(m,shell,[[1.761,.762,-.66,1.974,.112],[1.84,.755,-.62,1.94,.14],[1.873,.693,-.53,1.835,.128]],WHITE)
	m.piece(shell,"b",Vector3(0,1.752,1.995),Vector3(1.458,.072,.233),WHITE)
	m.piece(shell,"b",Vector3(0,1.7,2.032),Vector3(.52,.054,.057),RED)
	m.piece(shell,"b",Vector3(0,.828,2.167),Vector3(1.559,.258,.035),NAVY)
	m.signboard(shell,"P O L I C E",Vector3(0,.825,2.19),.231,"fff5dc")
	m.signboard(shell,"सूर्यनगर",Vector3(0,1.426,2.044),.197,"f9ead6",0,true)
	m.piece(shell,"b",Vector3(0,.702,-2.168),Vector3(.995,.346,.054),INK)
	for y in 4:m.piece(shell,"b",Vector3(0,.59+y*.069,-2.203),Vector3(.936,.023,.014),SILVER)
	for end in [-1,1]:
		m.piece(shell,"b",Vector3(0,.471,2.225*end),Vector3(.631,.147,.026),"f7dd96")
		m.signboard(shell,"SN  17  P  042",Vector3(0,.475,2.243*end),.113,"14252e",0 if end>0 else PI)
	for side in [-1,1]:
		for end in [-1,1]:
			var mount=m.group(root,Vector3(.832*side,.374,end*1.367))
			var wheel=m.group(mount)
			m.piece(wheel,"c",Vector3.ZERO,Vector3(.756,.261,.756),"171b1e",Vector3(0,0,PI/2))
			m.piece(wheel,"c",Vector3(.134*side,0,0),Vector3(.505,.025,.505),SILVER,Vector3(0,0,PI/2))
			m.piece(wheel,"c",Vector3(.154*side,0,0),Vector3(.412,.02,.412),INK,Vector3(0,0,PI/2))
			for j in 6:
				var a=j*PI/3
				m.piece(wheel,"b",Vector3(.171*side,cos(a)*.134,sin(a)*.134),Vector3(.019,.17,.046),SILVER,Vector3(a,0,0))
			m.piece(wheel,"c",Vector3(.181*side,0,0),Vector3(.156,.044,.156),"808c92",Vector3(0,0,PI/2))
			m.combine(wheel)
			wheels.append([mount,wheel,end])
			for k in 11:
				var a=-.18+(PI+.36)*k/10
				m.piece(shell,"b",Vector3(side*.935,.379+sin(a)*.432,end*1.367+cos(a)*.433),Vector3(.082,.065,.166),"242e33",Vector3(a,0,0))
		for data in [[-.89,.67],[.225,0],[1.26,0],[1.891,-.182]]:
			m.piece(shell,"b",Vector3(.819*side,1.436,data[0]),Vector3(.059,.736,.104 if data[0]<1.8 else .213),INK if data[0]<1.8 else WHITE,Vector3(data[1],0,side*.19))
		m.piece(shell,"b",Vector3(.894*side,.458,.019),Vector3(.172,.092,1.719),INK)
		m.piece(shell,"b",Vector3(.937*side,.844,0),Vector3(.038,.158,4.04),NAVY)
		m.piece(shell,"b",Vector3(.929*side,.951,0),Vector3(.027,.046,3.987),RED)
		m.piece(shell,"b",Vector3(.935*side,.71,-.228),Vector3(.027,.331,1.10),NAVY)
		m.signboard(shell,"POLICE",Vector3(.963*side,.765,-.225),.248,"fff8de",side*PI/2)
		for z in [.032,1.013]:m.piece(shell,"b",Vector3(.905*side,1.002,z),Vector3(.04,.044,.188),INK)
		m.piece(shell,"b",Vector3(.985*side,1.198,-.806),Vector3(.222,.146,.223),INK)
		m.piece(shell,"b",Vector3(.561*side,1.902,.638),Vector3(.055,.082,2.081),INK)
		m.piece(shell,"b",Vector3(.653*side,.765,-2.165),Vector3(.338,.213,.059),INK)
		m.piece(shell,"b",Vector3(.682*side,.80,2.157),Vector3(.223,.443,.058),INK)
	m.piece(shell,"b",Vector3(0,1.965,.05),Vector3(1.319,.078,.308),INK)
	m.piece(shell,"c",Vector3(-.62,2.111,1.387),Vector3(.019,.576,.019),INK,Vector3(.213,0,0))
	m.combine(shell)
	for side in [-1,1]:
		beacons.append(lens(m,Vector3(.338*side,2.063,.05),Vector3(.59,.134,.249),"196bff" if side<0 else "e63030"))
		lamps.append(lens(m,Vector3(side*.648,.77,-2.198),Vector3(.291,.147,.015),"fff3cc"))
		tails.append(lens(m,Vector3(side*.679,.822,2.199),Vector3(.181,.338,.019),"c1291e"))
		var b=SpotLight3D.new()
		shell.add_child(b)
		b.position=Vector3(.63*side,.783,-2.212)
		b.rotation.x=-.121
		b.spot_angle=25
		b.spot_range=15
		b.light_energy=3.6
		b.light_color=Color("fff0bf")
		beams.append(b)
	flash=OmniLight3D.new()
	shell.add_child(flash)
	flash.position=Vector3(0,2.286,.03)
	flash.omni_range=6
	flash.light_energy=1.9
	animate(0,0,.017,false,false,false)
func animate(speed,steer,dt,brake,lit,alert):
	phase+=dt
	var accel=clampf((speed-previous)/dt,-9,6)
	previous=speed
	km+=absf(speed)*dt
	wheel_angle-=speed*dt/.375
	for row in wheels:
		row[0].rotation.y=steer if row[2]<0 else 0.0
		row[1].rotation.x=wheel_angle
	var settle=minf(1,dt*6.8)
	pitch=lerpf(pitch,.0045*accel,settle)
	bank=lerpf(bank,-.0015*steer*speed*absf(speed),settle)
	shell.rotation=Vector3(pitch,0,clampf(bank,-.055,.055))
	shell.position.y=sin(km*1.53)*minf(.012,absf(speed)*.002)
	var index=int(phase*3)%2
	flash.visible=alert
	flash.light_color=Color("356eff" if index==0 else "ff2a13")
	for i in 2:
		beacons[i].emission_energy_multiplier=3.2 if alert and i==index else .09
		beams[i].visible=lit
		lamps[i].emission_energy_multiplier=2.4 if lit else 0.0
		tails[i].emission_energy_multiplier=2.35 if brake else .47 if lit else .0
