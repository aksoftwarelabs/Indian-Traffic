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
var patrol=preload("res://src/patrol_stride.gd").new()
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
	weight=strength*(1.-bend)
	patrol.sample(cycle,run,weight)
	patrol.body(pose)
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

func upper_body(hips,chest,head,lean,air,acceleration,braking,launch,anticipation):
	var torso=vec(6)
	torso.x+=-.19*maxf(acceleration,0.)+.143*braking-.16*launch-.112*recovery-.09*air
	# Let the chest counter-rotate into the next footfall. Keep
	# the gaze steadier than the load-bearing shoulder.
	torso.y+=.14*lean+.26*anticipation
	torso.z+=.19*lean
	chest.basis=hips.basis.transposed()*Basis.from_euler(torso)
	var look=vec(9)
	look.x+=.028*braking-.035*acceleration-.06*recovery
	look.y+=.18*lean+.81*anticipation
	look.z=look.z*.58+.092*lean
	head.basis=(hips.basis*chest.basis).transposed()*Basis.from_euler(look)

func arm_pose(arm,elbow,side,body,lean,air,lead,braking):
	var k=12 if side<0 else 20
	var lift=sin(clampf(airborne_time/.71,0.,1.)*PI)
	var track=patrol.arm(side)
	var pitch=lerpf(pose[k]+weight*track.x,-.15-side*lead*(.55+.42*lift),air)
	var roll=pose[k+1]+weight*track.z+side*(.15*braking+.22*air+.12*absf(lean))
	var upper=Basis.from_euler(Vector3(pitch,.14*lean,roll))
	arm.basis=body.transposed()*upper
	var forearm=lerpf(pose[k]+pose[k+2]+weight*track.y+.27*braking,pitch+.76+lift*.54,air)
	var across=weight*track.w*(1.-air)+.14*lean
	var distal=Basis.from_euler(Vector3(forearm,across,pose[k+3]-side*.09*air))
	elbow.basis=upper.transposed()*distal

# In flight, lift the leading knee and extend before landing.
func leg_pose(foot,side,amount,air,lead):
	var pos=foot[0]
	var roll=foot[1]
	var sole=.09*cos(roll)+maxf(.083*sin(roll),-.203*sin(roll))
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
