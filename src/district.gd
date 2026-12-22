extends "res://src/models.gd"

const INK="233748"
const TRIM="f3dfbc"
const BRICK="a55339"
const PANE="385465"
var actors={}
var actor_bodies={}
var lights=[]
var heads=[]
var signal_phase=-3
var lamp
var sky
var stroll=[]
var idle={}
const Gait=preload("res://src/locomotion.gd")
const SITES={
	"clinic":[-17,10,"Clinic • Admissions|क्लिनिक • भर्ती"],
	"bus":[34,-8.9,"Bus stop • Route 6|बस स्टॉप • रूट 6"],
	"store":[7,-29,"Warehouse 4|गोदाम 4"],
	"archive":[-34,9,"Land records|ज़मीन के रिकॉर्ड"],
	"rail":[-7,30,"Rail parcel office|रेल पार्सल घर"]
}
func build(book):
	lamp=DirectionalLight3D.new()
	lamp.rotation_degrees=Vector3(-34,-39,0)
	lamp.shadow_enabled=true
	lamp.directional_shadow_max_distance=49
	lamp.light_color=Color("ffdeb0")
	lamp.light_energy=.78
	world.add_child(lamp)
	var env=WorldEnvironment.new()
	sky=Environment.new()
	sky.background_mode=Environment.BG_SKY
	sky.sky=Sky.new()
	var air=ProceduralSkyMaterial.new()
	air.sky_top_color=Color("5384a6")
	air.sky_horizon_color=Color("ffddb1")
	air.sky_curve=.32
	air.ground_horizon_color=Color("e9cfad")
	sky.sky.sky_material=air
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color=Color("d0dded")
	sky.ambient_light_energy=.52
	sky.fog_enabled=true
	sky.fog_light_color=Color("efdcc5")
	sky.fog_density=.008
	env.environment=sky
	world.add_child(env)
	block(Vector3(0,-.18,0),Vector3(160,.32,160),"454a50",true)
	for side in [-1,1]:
		for j in range(-35,36,4):
			if abs(j)>7:
				block(Vector3(j,0,side*.095),Vector3(2,.014,.075),"e4c886")
				block(Vector3(side*.095,0,j),Vector3(.075,.014,2),"e4c886")
		for i in range(-5,6):
			block(Vector3(side*6,.001,i*.91),Vector3(1.92,.015,.38),"c9c5b7")
			block(Vector3(i*.91,.001,side*6),Vector3(.38,.015,1.92),"c9c5b7")
		for d in [-1,1]:
			block(Vector3(side*23.25,-.07,d*23.25),Vector3(35.5,.14,35.5),"9c8c79")
			for j in range(6,42):
				var c="ebc164" if j%2 else "393839"
				if side>0 or d>0 or j<14 or j>27:block(Vector3(side*j,.036,d*5.56),Vector3(.995,.082,.215),c)
				block(Vector3(side*5.56,.036,d*j),Vector3(.215,.082,.995),c)
				if j%2==0:
					block(Vector3(side*j,.003,d*8.2),Vector3(.022,.006,5),"a19282")
			streetlight(side*6.7,d*7.4)
			tree(side*8.3,d*12.7)
			if side>0 or d>0:tree(side*26.8,d*8)
			tree(side*8,d*24)
			for i in 4:
				var x=side*(12+i*8)
				var z=d*(29+(i%2)*4)
				facade(x,z,8,3+(i%3),-d,["b87855","a19783","dfb475","a17c69","d2b99c"][i])
			for i in [16,24]:
				facade(34*side,d*i,10,3,-d,"ad835f")
		wall(Vector3(side*55,1,0),Vector3(.4,4,112))
		wall(Vector3(0,1,side*55),Vector3(112,4,.4))
		for j in [-21,-11,11,21]:
			streetlight(side*6.6,j,false)
		for h in [5.6,5.82,6.07]:
			for i in range(-24,24,3):
				link(Vector3(side*6.6,h+.34*cos(i*.3),i),Vector3(side*6.6,h+.34*cos((i+3)*.3),i+3),.022,"29272b")
	for side in [-1,1]:
		for i in range(-7,8):
			if i==0:continue
			var h=9+posmod(i*17,13)
			block(Vector3(i*8,h/2,side*60),Vector3(7.9,h,6),"a09b93")
			block(Vector3(side*60,h/2,i*8),Vector3(6,h,7.9),"a69789")
			for j in int(h/3):
				block(Vector3(i*8,2+j*3,side*56.96),Vector3(6.6,1.2,.18),"596874")
				block(Vector3(side*56.96,2+j*3,i*8),Vector3(.18,1.2,6.6),"596874")
	station()
	for i in 4:
		var x=11.6+i*5
		facade(x,-15,5,2,1,["cea477","b88066","d3ac83","ad9478"][i])
		var colour=["215851","873c32","a44626","186458"][i]
		block(Vector3(x,3.05,-10.79),Vector3(4.94,.92,.22),colour)
		signboard(world,["KISAN  STORES","17   /   CYCLES","IQBAL   CHAI","MEDICAL   +"][i],Vector3(x,3.07,-10.66),.55)
		for k in 12:
			block(Vector3(x-2.28+k*.415,2.438,-10.387),Vector3(.415,.09,1.45),colour if k%2 else TRIM,false,Vector3(-.188,0,0))
		block(Vector3(x,1.11,-10.953),Vector3(4.51,2.21,.14),"374448")
		for u in 9:
			block(Vector3(x,1+u*.135,-10.85),Vector3(4.32,.023,.081),"7d8884")
	# Steel parking rail with torn numbered tag and a tea counter.
	for x in [15,17]:
		piece(world,"c",Vector3(x,.36,-9.81),Vector3(.066,.72,.066),INK)
	link(Vector3(15,.72,-9.81),Vector3(17,.72,-9.81),.067,INK)
	block(Vector3(16,.59,-9.766),Vector3(.13,.28,.03),"f0772d")
	block(Vector3(22.36,.46,-9.65),Vector3(1.76,.91,.72),"89533d",true)
	for i in 6:
		piece(world,"c",Vector3(21.79+i*.173,1,-9.54),Vector3(.12,.18,.12),TRIM)
	piece(world,"c",Vector3(22.97,1.17,-9.71),Vector3(.38,.54,.38),"b1b8b4")
	block(Vector3(26,2.18,-10.23),Vector3(.36,.29,.6),TRIM,false,Vector3(.32,-.51,0))
	facade(18,15,19,2,-1,"956e54")
	block(Vector3(18,3.44,10.87),Vector3(18.66,1,.17),INK)
	signboard(world,"17    /    VEHICLE DISPATCH     •     PARTS YARD",Vector3(18,3.44,10.743),.724,TRIM,PI)
	for i in 30:
		block(Vector3(18,.06+i*.094,10.945),Vector3(10,.08,.14),"556269")
	facade(-17,16,16,3,-1,"ccba98")
	block(Vector3(-17,3.32,11.86),Vector3(15.96,1,.21),"15655f")
	signboard(world,"+     SURYA   CLINIC     /     24 HOURS",Vector3(-17,3.34,11.73),.771,"ffffff",PI)
	ring_road()
	for key in ["chief","owner","tea","clerk","driver"]:
		var loc=book.places[key]
		var col={"chief":"c8a574","owner":"167c79","tea":"e8c9a1","clerk":"ac4340","driver":"4c6380"}[key]
		var npc=person(world,Vector3(loc[0],0,loc[1]),col,key=="chief")
		npc.rotation.y=PI if loc[1]<0 else 0.0
		actor_bodies[key]=wall(npc.position+Vector3.UP*.83,Vector3(.53,1.66,.48))
		actors[key]=npc
		idle[key]=Gait.new()
		idle[key].phase_time=actors.size()
	for route in [[-6.02,-36,36,1.16,"5b7979"],[6.12,34,-37,1.42,"ac4340"],[-7.03,36,13,1.05,"965744"]]:
		var who=person(world,Vector3(route[0],0,route[1]),route[4])
		stroll.append([who,Gait.new(),route[1],route[2],route[3]])
	for i in [-1,1]:
		block(Vector3(34+2.45*i,1.35,-10),Vector3(.082,2.7,.08),INK,true)
		block(Vector3(34+1.5*i,.25,-9.82),Vector3(.13,.5,.47),INK,true)
	block(Vector3(34,2.75,-9.6),Vector3(5.4,.14,1.68),"24636a")
	block(Vector3(34,1.55,-10),Vector3(5,1.5,.09),INK,true)
	block(Vector3(34,.51,-9.73),Vector3(4,.11,.6),"956e54",true)
	signboard(world,"06    /    CIVIL LINES      •      SECTOR 17",Vector3(34,1.77,-9.92),.31)
	for row in [[-34,11,"LAND   RECORDS"],[-8,30,"PARCELS    /    RAIL"],[8,-29,"04   •   STORAGE"],[-17,11.6,"ADMISSIONS   +"]]:
		var angle=PI if row[0]<-9 else PI*.5
		var n=Vector3(sin(angle),0,cos(angle))
		var c=Vector3(row[0],1.46,row[1])
		block(c,Vector3(2.8,2.92,.24),"314351",true,Vector3(0,angle,0))
		for i in 12:block(c+n*.131+Vector3.UP*(i*.148-1.19),Vector3(2.54,.14,.051),"637678",false,Vector3(0,angle,0))
		signboard(world,row[2],c+n*.18+Vector3.UP*.993,.286,TRIM,angle)
	for i in 3:
		var c=Vector3(6.36,.44,-27.32+i*.02)
		c.z+=i*.88
		block(c,Vector3(.81,.88,.81),"956e54",true)
		for d in [-1,1]:block(c+Vector3(0,d*.31,0),Vector3(.83,.063,.83),INK)
	for i in [-1,1]:
		for x in [20,31]:
			tree(-36 if i<0 and x==31 else i*x,i*9.75 if i<0 else 6.89)
	for x in [-19,18]:
		for z in [-8,8]:
			var l=OmniLight3D.new()
			l.position=Vector3(x,4,z)
			l.omni_range=13
			l.light_color=Color("ffd095")
			l.light_energy=2
			world.add_child(l)
			lights.append(l)
	bake()
	weather(0)
func weather(index):
	var night=index==2
	var dusk=index==1
	lamp.light_color=Color("9cbbea" if night else "ffac72" if dusk else "ffdfbe")
	lamp.rotation_degrees=Vector3(-48 if night else -19 if dusk else -34,-39,0)
	lamp.light_energy=.27 if night else .72 if dusk else .68
	sky.ambient_light_energy=.23 if night else .39 if dusk else .48
	sky.ambient_light_color=Color("95b1d5" if night else "c5d6e6")
	sky.sky.sky_material.sky_top_color=Color("0a152b" if night else "4c6484" if dusk else "5384a6")
	sky.sky.sky_material.sky_horizon_color=Color("34405b" if night else "fc9a60" if dusk else "ffddb1")
	sky.fog_light_color=Color("223149" if night else "f8b184" if dusk else "efdcc5")
	sky.fog_density=.012 if index else .0055
	for l in lights:l.visible=index!=0
	for tint in ["dad1aa","fff9d1","385465"]:
		var m=mat(tint)
		m.emission_enabled=index!=0
		m.emission=Color("a76537" if tint=="385465" else "fff5cb")
		m.emission_energy_multiplier=.65 if tint=="385465" else 2.0
func set_present(key,present):
	actors[key].visible=present
	actor_bodies[key].collision_layer=1 if present else 0
func life(dt,pos,unit=null,traffic=null):
	for key in actors:
		var who=actors[key]
		var d=pos-who.position
		if d.length_squared()<196 and who.visible:
			idle[key].update(who,0,dt)
			var face=atan2(-d.x,-d.z) if d.length_squared()<13 else PI if who.position.z<0 else 0.0
			who.rotation.y=lerp_angle(who.rotation.y,face,minf(1,dt*4))
	for row in stroll:
		var walker=row[0]
		var step=sign(row[3]-row[2])
		var gap=pos-walker.position
		var pace=row[4] if not (abs(gap.x)<.65 and gap.z*step>0 and gap.z*step<1.1) else 0.0
		if unit!=null and unit.position.distance_squared_to(walker.position)<12:
			var future=unit.to_local(walker.position+Vector3(0,0,step*.41))
			if absf(future.x)<1.38 and absf(future.z)<2.76:pace=0.0
		if traffic!=null and absf(walker.position.z)<5:
			for c in traffic.cars:
				if c.lane>=2:continue
				var rel=traffic.point(c)-walker.position
				if rel.z*step>0 and rel.z*step<1.62 and absf(rel.x)<2.68+c.v*.49:pace=0.0
		walker.position.z+=step*pace*dt
		walker.rotation.y=lerp_angle(walker.rotation.y,PI if step>0 else 0.0,minf(1,dt*8))
		if step*(walker.position.z-row[3])>=0:
			var end=row[2]
			row[2]=row[3]
			row[3]=end
		if gap.length_squared()<1156:row[1].update(walker,pace,dt)
func facade(x,z,w,floors,dir,col):
	var front=z+dir*4
	var h=floors*3.36
	block(Vector3(x,h/2,z),Vector3(w,h,8),col,true)
	block(Vector3(x,h,z),Vector3(w+.16,.28,8.36),TRIM)
	piece(world,"c",Vector3(x+.96,h+.89,z),Vector3(1.89,1.68,1.89),"3e4141")
	for j in range(1,floors):
		var base=j*3.36
		block(Vector3(x,base,front),Vector3(w,.18,1.41),TRIM)
		for k in int(w/2.3):
			var xx=x-w*.5+1.32+k*2.32
			block(Vector3(xx,base+1.46,front),Vector3(1.48,1.91,.12),PANE)
			block(Vector3(xx,base+1.46,front),Vector3(.063,1.94,.16),TRIM)
			block(Vector3(xx,base+2.51,front),Vector3(1.89,.15,.86),"e3b681")
			for rail in 3:
				block(Vector3(xx,base+.29+rail*.324,front+dir*.62),Vector3(2.32,.044,.05),INK)
			block(Vector3(xx,base+.55,front+dir*.63),Vector3(.041,1,.044),INK)
func station():
	block(Vector3(-16,1.96,-21),Vector3(14,3.92,.33),"cbb491",true)
	for s in [-1,1]:
		block(Vector3(-16+s*6.95,1.96,-16),Vector3(.29,3.92,10),"cfb999",true)
		var x=-16+s*4.16
		block(Vector3(x,1.93,-11),Vector3(5.64,3.86,.42),"e0c497",true)
		block(Vector3(x,.49,-10.76),Vector3(5.63,.98,.08),BRICK)
		block(Vector3(x,1.94,-10.74),Vector3(3.3,1.67,.12),PANE)
		for j in 9:
			block(Vector3(x-1.53+j*.38,1.94,-10.64),Vector3(.04,1.68,.05),INK)
		block(Vector3(-16+s*1.61,1.6,-10),Vector3(.39,3.2,.42),TRIM,true)
		block(Vector3(-16+s*1.61,.46,-10),Vector3(.425,.92,.46),BRICK)
		block(Vector3(x,1,-19.8),Vector3(3.9,2,1.28),"565d56",true)
		for j in 6:
			block(Vector3(x-1.63+j*.65,1,-19.11),Vector3(.595,1.86,.1),"788179")
			block(Vector3(x-1.63+j*.65,1,-19.03),Vector3(.21,.08,.084),INK)
	block(Vector3(-16,4,-16),Vector3(14.5,.37,10.7),TRIM,true)
	block(Vector3(-16,3.26,-10.67),Vector3(14.68,.19,2.52),BRICK)
	block(Vector3(-16,4.01,-10.09),Vector3(14.24,1.32,.28),INK)
	signboard(world,"POLICE STATION    /    SECTOR 17",Vector3(-16,3.83,-9.931),.74)
	signboard(world,"थाना  सूर्यनगर",Vector3(-16,4.385,-9.93),.345,"ffca70",0,true)
	block(Vector3(-16,2.12,-20.795),Vector3(4.7,2.55,.15),INK)
	signboard(world,"SURYANAGAR\nDUTY   OFFICE",Vector3(-16,2.24,-20.69),.56)
	for x in [-16,-11]:
		block(Vector3(x,.422,-15.45),Vector3(3,.845,1.04),"714932",true)
		block(Vector3(x,.895,-15.45),Vector3(3.16,.1,1.22),"ab7548")
		block(Vector3(x-.64,.97,-15.3),Vector3(.56,.035,.4),TRIM)
	block(Vector3(-11,1.265,-15.44),Vector3(.96,.65,.106),INK)
	block(Vector3(-11,1.265,-15.38),Vector3(.88,.56,.03),"467d81")
	signboard(world,"RECORDS",Vector3(-11,1.27,-15.357),.161)
	signboard(world,"DUTY  DESK",Vector3(-16,.6,-14.91),.249)
	for x in [-12,-19]:
		block(Vector3(x,3.74,-16),Vector3(2,.08,.23),"fff9d1")
		var fill=OmniLight3D.new()
		world.add_child(fill)
		fill.position=Vector3(x,3.21,-16)
		fill.omni_range=8
		fill.light_energy=1.03
func tree(x,z):
	piece(world,"c",Vector3(x,2.2,z),Vector3(.33,4.4,.33),"624a38")
	wall(Vector3(x,1.6,z),Vector3(.37,3.2,.37))
	for j in 9:
		var top=Vector3(x+sin(j*13.3)*1.35,4.56+.86*cos(j*3.31),z+cos(j*13.3)*1.35)
		link(Vector3(x,2.37,z),top,.107,"624a38")
		piece(world,"o",top,Vector3(3.06,2.31,2.78),["546037","737940","414e30"][j%3])
func streetlight(x,z,signal_head=true):
	piece(world,"c",Vector3(x,3,z),Vector3(.133,6,.133),INK)
	link(Vector3(x,6,z),Vector3(x-sign(x)*2,6.3,z),.11,INK)
	block(Vector3(x-sign(x)*2,6.27,z),Vector3(.81,.145,.37),"dad1aa")
	if signal_head:
		var axis=0 if x*z<0 else 1
		var box=group(world,Vector3(x,3.54,z))
		box.rotation.y=PI/2*sign(x) if axis==0 else 0 if z>0 else PI
		piece(box,"b",Vector3.ZERO,Vector3(.61,1.67,.48),"1c272e")
		var lenses=[]
		for i in 3:
			var point=Vector3(0,.51-i*.51,.239)
			piece(box,"b",point+Vector3(0,.212,.131),Vector3(.487,.041,.284),"172229")
			piece(box,"o",point,Vector3(.39,.39,.147),"21282c")
			var bulb=box.get_child(box.get_child_count()-1)
			var colour=["fc392d","ffb92b","31ed8b"][i]
			var bright=mat(colour)
			bright.emission_enabled=true
			bright.emission=Color(colour)
			bright.emission_energy_multiplier=2
			lenses.append([bulb,bright])
		heads.append([axis,lenses])
func signals(active,manual):
	var phase=-2 if manual else active
	if phase==signal_phase:return
	signal_phase=phase
	for head in heads:
		var lit=-1 if manual else 2 if active==head[0] else 0
		for i in 3:
			var pair=head[1][i]
			pair[0].material_override=pair[1] if i==lit else mat("21282c")

func ring_road():
	# Continuous asphalt link beyond the four original arms. Kerbs separate the centre blocks.
	for side in [-1,1]:
		for i in range(-51,52):
			if abs(i)>6:
				var c="d8ccae" if i%2 else "2a353b"
				block(Vector3(side*53,.043,i),Vector3(.207,.126,.987),c)
				block(Vector3(i,.043,side*53),Vector3(.987,.126,.207),c)
				if abs(i)<41:
					block(Vector3(side*41,.036,i),Vector3(.18,.096,.985),c)
					block(Vector3(i,.036,side*41),Vector3(.985,.096,.18),c)
					if i%4==0:
						block(Vector3(side*47,-.006,i),Vector3(.109,.017,2),"f9da8a")
						block(Vector3(i,-.006,side*47),Vector3(2,.017,.109),"f9da8a")
		for i in [-46,-30,-14,14,30,46]:
			for flip in [false,true]:
				var p=Vector3(side*53.63,0,i) if not flip else Vector3(i,0,side*53.63)
				var v=Vector3(-side,0,0) if not flip else Vector3(0,0,-side)
				piece(world,"c",p+Vector3.UP*3.1,Vector3(.14,6.2,.14),INK)
				link(p+Vector3.UP*6.18,p+Vector3.UP*6.45+v*2,.103,INK)
				block(p+Vector3.UP*6.42+v*2,Vector3(.67,.144,.55),"dad1aa")
				if abs(i)==30 or abs(i)==46:
					var light=OmniLight3D.new()
					world.add_child(light)
					light.position=p+Vector3.UP*6+v*3
					light.light_color=Color("ffd3a3")
					light.light_energy=2.45
					light.omni_range=15
					light.distance_fade_enabled=true
					light.distance_fade_begin=22
					light.distance_fade_length=12
					lights.append(light)
		for i in [-35,-20,20,35]:
			tree(side*54.52,i)
			tree(i,side*54.52)
	for x in [-27.48,-20.4]:
		block(Vector3(x,.013,-7.42),Vector3(.095,.018,3.49),"faf2d2")
	block(Vector3(-23.94,.012,-9.162),Vector3(7.18,.023,.086),"faf2d2")
	for entry in [[39.95,-18.2,"EAST   /   CARGO  02",1.570796],[-24.5,-39.7,"NORTH   /   TOLL   LOG",3.141593],[-39.96,18.6,"WEST   /   BAY  3",-1.570796],[23,39.7,"SOUTH   /   DEPOT",0.]]:
		var base=Vector3(entry[0],0,entry[1])
		var rot=Vector3(0,entry[3],0)
		var normal=Vector3.BACK.rotated(Vector3.UP,rot.y)
		var tangent=Vector3.RIGHT.rotated(Vector3.UP,rot.y)
		var pos=base-normal*1.75
		block(pos+Vector3.UP*1.63,Vector3(5.18,3.26,2.4),"ad835f",true,rot)
		block(pos+Vector3.UP*1.83+normal*1.22,Vector3(4.67,1.44,.12),PANE,false,rot)
		block(pos+Vector3.UP*3.12+normal*1.28,Vector3(5.61,1,.28),INK,false,rot)
		block(pos+Vector3.UP*3.71,Vector3(5.89,.19,4.18),BRICK,false,rot)
		signboard(world,entry[2],pos+Vector3.UP*3.13+normal*1.431,.462,"fff6cc",rot.y)
		for k in [-1,0,1]:
			block(pos+normal*1.31+tangent*1.52*k+Vector3.UP*1.82,Vector3(.075,1.511,.117),TRIM,false,rot)
		block(pos+normal*1.53+Vector3.UP*1.05,Vector3(4.76,.092,.619),TRIM,false,rot)
		block(pos+normal*1.504+Vector3.UP*1.103,Vector3(.49,.052,.334),"fff8dc",false,rot)
		var l=OmniLight3D.new()
		world.add_child(l)
		l.position=base+normal*1.23+Vector3.UP*2.8
		l.omni_range=7
		l.light_color=Color("f8dfbf")
		l.light_energy=2
		lights.append(l)
