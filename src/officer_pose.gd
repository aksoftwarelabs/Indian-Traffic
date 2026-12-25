extends RefCounted
# Quaternius UAL (CC0). One cycle starts on the right foot.
# 32 samples per clip. Distances in 0.1 mm, angles in 0.1 milliradians.
const COUNT=32
const WIDTH=28
static var clips={}
var pose=PackedFloat32Array()
var airborne_time=0.
var recovery=0.
var stop_side=1.
var drive=0.
var weight=0.

func _init():
	if clips.is_empty():
		clips=JSON.parse_string(FileAccess.get_file_as_string("res://data/officer_motion.json"))
	pose.resize(WIDTH)

func mix_clip(key,phase,weight):
	if weight<=.0001:return
	var frames=clips[key]
	var cursor=fposmod(phase,1.)*COUNT
	var i=floori(cursor)
	var a=frames[i]
	var b=frames[(i+1)%COUNT]
	for j in WIDTH:
		pose[j]+=lerpf(a[j],b[j],cursor-i)*weight*.0001

func sample(cycle,clock,strength,run,bend,grounded,dt):
	pose.fill(0.)
	drive=run
	weight=strength*(1.-bend)
	var jog=smoothstep(.0,.62,run)
	var sprint=smoothstep(.62,1.,run)
	var moving=strength*(1.-bend)
	mix_clip("walk",cycle,moving*(1.-jog))
	mix_clip("jog",cycle,moving*jog*(1.-sprint))
	mix_clip("sprint",cycle,moving*sprint)
	mix_clip("low",cycle,bend*strength)
	mix_clip("rest",clock/2.5,(1.-strength)*(1.-bend))
	mix_clip("duck",clock/2.5,(1.-strength)*bend)
	if grounded:
		if airborne_time>.2:recovery=1.
		airborne_time=0.
	else:
		airborne_time+=dt
	recovery=move_toward(recovery,0.,dt*4.)
	if strength>.95:stop_side=1. if fposmod(cycle,1.)<.5 else -1.

func vec(i):
	return Vector3(pose[i],pose[i+1],pose[i+2])

func upper_body(hips,chest,head,lean,air,acceleration,braking):
	var torso=vec(6)
	torso.x+=-.088*acceleration+.075*braking-.112*recovery-.09*air
	# Let the chest counter-rotate into the next footfall. Keep
	# the gaze steadier than the load-bearing shoulder.
	torso.y=torso.y*1.15+.21*lean
	torso.x-=.062*drive
	torso.z+=.19*lean
	chest.basis=hips.basis.transposed()*Basis.from_euler(torso)
	var look=vec(9)
	look.x+=.028*braking-.035*acceleration-.06*recovery
	look.y+=.42*lean
	look.z=look.z*.58+.092*lean
	head.basis=(hips.basis*chest.basis).transposed()*Basis.from_euler(look)

func arm_pose(arm,elbow,side,body,lean,air,lead,braking):
	var k=12 if side<0 else 20
	var lift=sin(clampf(airborne_time/.71,0.,1.)*PI)
	# The upper arm leads. Let the hand trail further behind the belt
	# on the backswing and relax the wrist as the elbow opens.
	var push=weight*(1.-smoothstep(-.9,.22,pose[k]))
	var pitch=lerpf(pose[k]-.095*push,-.15-side*lead*(.55+.42*lift),air)
	var roll=pose[k+1]+side*(.1*braking+.22*air+.08*absf(lean))
	var upper=Basis.from_euler(Vector3(pitch,.11*lean,roll))
	arm.basis=body.transposed()*upper
	var flex=lerpf(pose[k+2]-.16*push-.07*weight*(1.-drive),.76+lift*.54,air)
	var distal=Basis.from_euler(Vector3(pitch+flex,.14*lean,pose[k+3]-side*.09*air))
	elbow.basis=upper.transposed()*distal

# Preserve ground-speed stance from the foot solver. Warp the flight segment
# to the recorded swing, then close the ankle back onto the next contact.
func leg_pose(foot,phase,side,contact,amount,air,lead,run):
	var k=12 if side<0 else 20
	var pos=foot[0]
	var roll=foot[1]
	var t=clampf((phase-contact)/(1.-contact),0.,1.)
	var w=sin(PI*t)
	var swing=w*w*amount*(1.-.78*smoothstep(.59,.89,phase))
	var clearance=pos.y-.09*cos(roll)-maxf(.083*sin(roll),-.203*sin(roll))
	var heel=clampf(pose[k+5]-.105,0.,.43)
	pos.x+=clampf(pose[k+4],-.055,.055)*amount*.43
	pos.x-=side*amount*.018*(1.-run)
	pos.z=lerpf(pos.z,pose[k+6],swing*(.30+.09*run))
	roll=lerpf(roll,clampf(pose[k+7],-1.15,.27),swing*.36)
	var sole=.09*cos(roll)+maxf(.083*sin(roll),-.203*sin(roll))
	pos.y=sole+lerpf(clearance,maxf(0.,heel+.09-sole),swing*lerpf(.27,.36,run))
	if air>.0:
		var extend=smoothstep(.34,.71,airborne_time)
		var windup=smoothstep(0.,.33,airborne_time)
		var front=side==lead
		var raise=(.14+.19*windup if front else .12+.06*windup)*(1.-.86*extend)
		pos.z=lerpf(pos.z,lerpf(-.21 if front else .35,-.24 if front else .12,extend),air)
		pos.y=lerpf(pos.y,sole+raise,air)
	# Uneven relaxed stance rather than snapping both boots together.
	pos.z-=side*stop_side*.084*(1.-amount)*(1.-air)
	return [pos,roll]
