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
	lamp.directional_shadow_max_distance=37
	lamp.shadow_bias=.037
	lamp.shadow_normal_bias=.84
	lamp.light_color=Color("ffdeb0")
	lamp.light_energy=.78
	world.add_child(lamp)
	var env=WorldEnvironment.new()
	sky=Environment.new()
	sky.background_mode=Environment.BG_SKY
	sky.sky=Sky.new()
	var air=ShaderMaterial.new()
	air.shader=preload("res://src/sky.gdshader")
	sky.sky.sky_material=air
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color=Color("d0dded")
	sky.ambient_light_energy=.52
	sky.fog_enabled=true
	sky.fog_sky_affect=.12
	sky.fog_light_color=Color("bad3db")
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
		for panel in [-1,1]:
			var tint="596874" if panel==1 else "ad9478"
			var mid=panel*3.99
			var h=7.6 if panel==1 else 9.1
			block(Vector3(mid,h*.5,side*74),Vector3(8.,h,5.),tint)
			block(Vector3(side*74,h*.5,mid),Vector3(5.,h,8.),tint)
			for j in 3:
				for dx in [-2.32,0,2.32]:
					block(Vector3(mid+dx,1.8+2.44*j,side*71.41),Vector3(1.61,1.28,.24),INK)
					block(Vector3(side*71.41,1.8+2.44*j,mid+dx),Vector3(.24,1.28,1.61),INK)
		for i in [-9,0,9]:
			tree(i,side*56.39)
			tree(side*56.39,i)
		for i in range(-7,8):
			if i==0:continue
			var h=9+posmod(i*17,13)
			block(Vector3(i*8,h/2,side*60),Vector3(7.9,h,6),"a09b93")
			block(Vector3(side*60,h/2,i*8),Vector3(6,h,7.9),"a69789")
			for dx in [-2.38,-.8,.8,2.38]:
				block(Vector3(i*8+dx,h*.5,side*56.89),Vector3(.22,h,.31),"a09b93")
				block(Vector3(side*56.89,h*.5,i*8+dx),Vector3(.31,h,.22),"a69789")
			for y in [h-.25,3.74]:
				block(Vector3(i*8,y,side*56.76),Vector3(8.,.33,.74),"a69789")
				block(Vector3(side*56.76,y,i*8),Vector3(.74,.33,8.),"a09b93")
			for j in int(h/3):
				block(Vector3(i*8,2+j*3,side*56.96),Vector3(6.6,1.2,.18),"596874")
				block(Vector3(side*56.96,2+j*3,i*8),Vector3(.18,1.2,6.6),"596874")
	station()
	for i in 4:
		var x=11.6+i*5
		facade(x,-15,5,2,1,["cea477","b88066","d3ac83","ad9478"][i])
		var colour=["215851","873c32","a44626","186458"][i]
		block(Vector3(x,3.05,-10.79),Vector3(4.94,.92,.22),colour)
		signboard(world,["KISAN  STORES","17   /   CYCLES","IQBAL   CHAI","MEDICAL   +"][i],Vector3(x,2.899,-10.66),.397)
		signboard(world,["किसान किराना","साइकिल मरम्मत","इक़बाल चाय","दवाइयाँ"][i],Vector3(x,3.171,-10.64),.222,"ffe5a0",0,true)
		for k in 12:
			block(Vector3(x-2.28+k*.415,2.438,-10.387),Vector3(.415,.09,1.45),colour if k%2 else TRIM,false,Vector3(-.188,0,0))
		storefront(i,x,colour)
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
			tree(-36 if i<0 and x==31 else -23.89 if i<0 else i*x,-10.07 if i<0 else 6.89)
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
	lamp.light_color=Color("9cbbea" if night else "ffac72" if dusk else "ffe6c6")
	lamp.rotation_degrees=Vector3(-48 if night else -19 if dusk else -38,-39,0)
	lamp.light_energy=.27 if night else .72 if dusk else .79
	sky.ambient_light_energy=.23 if night else .39 if dusk else .42
	sky.ambient_light_color=Color("95b1d5" if night else "c5d6e6")
	var air=sky.sky.sky_material
	air.set_shader_parameter("zenith",Color("060f24" if night else "33486b" if dusk else "1c64af"))
	air.set_shader_parameter("horizon",Color("263352" if night else "ffab6f" if dusk else "b8d4e4"))
	air.set_shader_parameter("cloud",Color("49516a" if night else "ffcf93" if dusk else "fff9f4"))
	sky.fog_light_color=Color("223149" if night else "f8b184" if dusk else "bad3db")
	sky.fog_density=.006 if night else .004 if dusk else .0026
	for shop in shop_lights:shop.emission_energy_multiplier=.78 if night else .58 if dusk else .41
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
		block(Vector3(x,1.039,-10.68),Vector3(3.66,.137,.48),TRIM)
		block(Vector3(x,2.89,-10.58),Vector3(3.87,.149,.89),BRICK)
		for y in [1.47,2.47]:block(Vector3(x,y,-10.647),Vector3(3.33,.056,.044),INK)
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
	for y in [3.397,4.625]:
		block(Vector3(-16,y,-9.923),Vector3(14.28,.034,.046),"e4bf76")
	for dx in [-6.38,6.38]:
		for d in [-1,1]:
			block(Vector3(-16+dx,4.019+d*.168,-9.927),Vector3(.46,.337,.049),"b23731" if d>0 else "315789")
	block(Vector3(-16,4.01,-10.09),Vector3(14.24,1.32,.28),INK)
	signboard(world,"POLICE STATION    /    SECTOR 17",Vector3(-16,3.83,-9.931),.74)
	signboard(world,"थाना  सूर्यनगर",Vector3(-16,4.385,-9.93),.345,"ffca70",0,true)
	block(Vector3(-16,2.12,-20.795),Vector3(4.7,2.55,.15),INK)
	signboard(world,"SURYANAGAR\nDUTY   OFFICE",Vector3(-16,2.24,-20.69),.56)
	for x in [-16,-11]:
		block(Vector3(x,.422,-15.45),Vector3(3,.845,1.04),"714932",true)
		block(Vector3(x,.895,-15.45),Vector3(3.16,.1,1.22),"ab7548")
		block(Vector3(x-.64,.97,-15.3),Vector3(.56,.035,.4),TRIM)
	# Records desk faces the public side of the counter.
	block(Vector3(-11,1.302,-15.44),Vector3(1.039,.657,.089),"131c25")
	block(Vector3(-11,1.317,-15.389),Vector3(.98,.563,.017),"102738")
	block(Vector3(-11,1.527,-15.375),Vector3(.98,.107,.009),"23455c")
	block(Vector3(-11,1.243,-15.372),Vector3(.69,.002,.009),"517280")
	signboard(world,"SECTOR   17     /     RECORDS",Vector3(-11,1.527,-15.365),.054)
	signboard(world,"C C T V",Vector3(-11,1.347,-15.354),.139,"ffca70")
	signboard(world,"ARCHIVE    •    LOCAL",Vector3(-11,1.164,-15.354),.047,"85ede4")
	block(Vector3(-10.556,1.004,-15.384),Vector3(.026,.009,.011),"31ed8b")
	block(Vector3(-11,.961,-15.451),Vector3(.423,.039,.243),INK)
	block(Vector3(-11,.961,-15.089),Vector3(.628,.029,.187),"19242e")
	for row in 4:
		for col in 15:
			if row==3 and col in range(4,11):continue
			block(Vector3(-11.278+col*.039,.981,-15.151+row*.042),Vector3(.033,.012,.031),"42525c")
	block(Vector3(-11.005,.98,-15.025),Vector3(.267,.012,.031),"42525c")
	block(Vector3(-10.506,.95,-15.134),Vector3(.227,.008,.264),"263445")
	piece(world,"o",Vector3(-10.508,.964,-15.131),Vector3(.085,.052,.129),"151c21")
	block(Vector3(-11.804,1.178,-15.442),Vector3(.238,.464,.46),"263445")
	for j in 7:block(Vector3(-11.804,1.015+j*.025,-15.206),Vector3(.17,.011,.014),"151a22")
	signboard(world,"CCTV    /    RECORDS",Vector3(-11,.62,-14.91),.169)
	signboard(world,"DUTY  DESK",Vector3(-16,.6,-14.91),.249)
	for x in [-12,-19]:
		block(Vector3(x,3.74,-16),Vector3(2,.08,.23),"fff9d1")
		var fill=OmniLight3D.new()
		world.add_child(fill)
		fill.position=Vector3(x,3.21,-16)
		fill.omni_range=8
		fill.light_energy=1.03
var canopy=preload("res://src/canopy.gd").new()
func tree(x,z):
	wall(Vector3(x,1.6,z),Vector3(.37,3.2,.37))
	canopy.plant(self,x,z)
func streetlight(x,z,signal_head=true):
	# Include poles in the camera ray without adding obstacles to walking paths.
	var pole=wall(Vector3(x,3,z),Vector3(.39,6,.39))
	pole.collision_layer=8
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

var shop_lights=[]
func storefront(i,x,colour):
	var front=MeshInstance3D.new()
	var quad=QuadMesh.new()
	quad.size=Vector2(4.63,2.46)
	front.mesh=quad
	front.position=Vector3(x,1.265,-10.975)
	front.name="Storefront"+str(i)
	var finish=StandardMaterial3D.new()
	finish.albedo_texture=preload("res://art/shops.jpg")
	finish.uv1_scale=Vector3(.49,.485,1)
	finish.uv1_offset=Vector3(.005+(i%2)*.5,.0075+floor(i*.5)*.5,0)
	finish.emission_enabled=true
	finish.emission_texture=finish.albedo_texture
	finish.emission=Color.BLACK
	finish.albedo_color=Color(.56,.56,.56)
	finish.roughness=.96
	front.material_override=finish
	shop_lights.append(finish)
	var glow=OmniLight3D.new()
	glow.position=Vector3(x,2.07,-9.89)
	glow.omni_range=4.16
	glow.light_color=Color(["ffcc79","bfebff","ffac4d","c0fff3"][i])
	glow.light_energy=1.58
	glow.distance_fade_enabled=true
	glow.distance_fade_begin=15
	glow.distance_fade_length=7
	world.add_child(glow)
	lights.append(glow)
	world.add_child(front)
	block(Vector3(x,.064,-10.77),Vector3(4.64,.128,.61),"786954")
	block(Vector3(x,2.422,-10.73),Vector3(4.63,.176,.52),"292e31")
	block(Vector3(x,2.356,-10.44),Vector3(2.75,.049,.042),"fff9d1")
	for j in 12:
		block(Vector3(x-2.28+j*.415,2.244,-9.675),Vector3(.414,.176,.04),colour if j%2 else TRIM)
	for side in [-1,1]:
		block(Vector3(x+side*2.31,1.27,-10.84),Vector3(.189,2.54,.37),"504538")
		block(Vector3(x+side*2.26,1.27,-10.63),Vector3(.055,2.48,.05),"a89b85")
		link(Vector3(x+side*2.31,1.92,-10.69),Vector3(x+side*2.31,2.25,-9.77),.042,INK)
		for j in 3:
			block(Vector3(x+side*2.34,1.62-j*.24,-10.637),Vector3(.117,.181,.013),["cbac87","e7b04d","b24735"][j])
	# Timber crates, stacked produce, and a stand of spare cycle rims.
	if i==0:
		for j in 3:
			var mid=Vector3(x-1.82+.76*j,0,-10.31)
			block(mid+Vector3.UP*.23,Vector3(.72,.46,.6),"735132",true)
			for k in 3:
				block(mid+Vector3.UP*(.112+k*.148),Vector3(.756,.088,.639),"ba8856")
			for k in 20:
				var pos=Vector3(k%5*.136-.272,.474+.034*sin(k*3.74),floor(k*.2)*.135-.21)
				piece(world,"o",mid+pos,Vector3(.144,.14,.132),["c74925","dda230","8caa43"][j])
	elif i==1:
		var rim=TorusMesh.new()
		rim.rings=24
		rim.ring_segments=8
		rim.inner_radius=.294
		rim.outer_radius=.342
		shapes["t"]=rim
		for j in 3:
			piece(world,"t",Vector3(x+1.35+.19*j,.374,-10.48),Vector3.ONE,"202528",Vector3(1.48,.94,0))
	elif i==2:
		block(Vector3(22.36,.924,-9.65),Vector3(1.82,.063,.75),"b69565")
		signboard(world,"चाय    •    लस्सी",Vector3(22.36,.531,-9.274),.231,"ffdda0",0,true)
		for j in 8:
			piece(world,"c",Vector3(x-1.77,1.383+j*.111,-10.47),Vector3(.085,.12,.085),"d07839" if j%2 else "fff9d1")
	else:
		block(Vector3(x+1.88,2.92,-10.53),Vector3(.155,.625,.081),"fff9d1")
		block(Vector3(x+1.88,2.92,-10.52),Vector3(.615,.155,.081),"fff9d1")
	# Floor above each shop. Brackets and rails project out from the plaster.
	for j in 10:
		block(Vector3(x-2.25+j*.5,4,-10.38),Vector3(.027,1.04,.036),INK)
	for j in 2:
		var window=x-1.18+j*2.32
		block(Vector3(window,5.26,-10.91),Vector3(1.49,.044,.08),TRIM)
		for side in [-1,1]:
			block(Vector3(window+.765*side,4.82,-10.96),Vector3(.061,1.935,.18),TRIM)
	block(Vector3(x+2.408,5.19,-10.89),Vector3(.081,3.68,.097),"776857")
	if i%2==0:
		block(Vector3(x-1.3,4.09,-10.314),Vector3(.933,.69,.362),"c6c1af")
		for j in 8:
			block(Vector3(x-1.063,3.89+j*.054,-10.126),Vector3(.327,.026,.015),INK)
		for r in [.51,.392,.268]:
			piece(world,"c",Vector3(x-1.457,4.09,-10.123+r*.012),Vector3(r,.036,r),INK if r!=.392 else "84796d",Vector3(PI/2,0,0))
	else:
		for j in 3:
			var dy=.052*sin(j*3.7)
			block(Vector3(x-.95+j*.67,4.01+dy,-10.315),Vector3(.603,.756,.074),["ab4936","c6ac80","206557"][j])
			for stripe in 2:
				block(Vector3(x-.95+j*.67,3.69+dy+.07*stripe,-10.27),Vector3(.61,.036,.025),TRIM)
