extends "res://src/models.gd"

const INK="233748"
const TRIM="f3dfbc"
const BRICK="a55339"
const PANE="385465"
var actors={}
var lights=[]
var lamp
var sky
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
			block(Vector3(side*42.75,-.07,d*42.75),Vector3(74.5,.14,74.5),"9c8c79")
			for j in range(6,42):
				var c="ebc164" if j%2 else "393839"
				block(Vector3(side*j,.036,d*5.56),Vector3(.995,.082,.215),c)
				block(Vector3(side*5.56,.036,d*j),Vector3(.215,.082,.995),c)
				if j%2==0:
					block(Vector3(side*j,.003,d*8.2),Vector3(.022,.006,5),"a19282")
			streetlight(side*6.7,d*7.4)
			tree(side*8.3,d*12.7)
			tree(side*26.8,d*8)
			tree(side*8,d*24)
			for i in 5:
				var x=side*(12+i*8)
				var z=d*(29+(i%2)*4)
				facade(x,z,8,3+(i%3),-d,["b87855","a19783","dfb475","a17c69","d2b99c"][i])
			for i in [16,24]:
				facade(34*side,d*i,10,3,-d,"ad835f")
		wall(Vector3(side*30,1,0),Vector3(.4,4,66))
		wall(Vector3(0,1,side*26),Vector3(66,4,.4))
		for j in [-21,-11,11,21]:
			streetlight(side*6.6,j,false)
		for h in [5.6,5.82,6.07]:
			for i in range(-24,24,3):
				link(Vector3(side*6.6,h+.34*cos(i*.3),i),Vector3(side*6.6,h+.34*cos((i+3)*.3),i+3),.022,"29272b")
	for side in [-1,1]:
		for i in range(-5,6):
			var h=9+posmod(i*17,13)
			block(Vector3(i*8,h/2,side*49),Vector3(7.9,h,6),"a09b93")
			block(Vector3(side*49,h/2,i*8),Vector3(6,h,7.9),"a69789")
			for j in int(h/3):
				block(Vector3(i*8,2+j*3,side*45.96),Vector3(6.6,1.2,.18),"596874")
				block(Vector3(side*45.96,2+j*3,i*8),Vector3(.18,1.2,6.6),"596874")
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
	var parked=car(world,"e9e5d6")
	parked.position=Vector3(-24,0,-9)
	parked.rotation.y=PI/2
	block(Vector3(-24,1.5,-9),Vector3(.21,.16,.73),"ac322d")
	block(Vector3(-24,1.5,-8.45),Vector3(.21,.16,.37),"284d85")
	wall(Vector3(-24,.75,-9),Vector3(4,1.5,1.86))
	for key in ["chief","owner","tea","clerk","driver"]:
		var loc=book.places[key]
		var col={"chief":"c8a574","owner":"167c79","tea":"e8c9a1","clerk":"ac4340","driver":"4c6380"}[key]
		var npc=person(world,Vector3(loc[0],0,loc[1]),col,key=="chief")
		npc.rotation.y=PI if loc[1]<0 else 0.0
		wall(npc.position+Vector3.UP*.83,Vector3(.53,1.66,.48))
		actors[key]=npc
	bake()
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
		block(Vector3(x,3.54,z),Vector3(.61,1.67,.48),"1c272e")
		for i in 3:
			piece(world,"o",Vector3(x,4.05-i*.51,z),Vector3(.39,.39,.57),["6b3833","846a38","34594c"][i])
