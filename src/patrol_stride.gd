extends RefCounted
# Authored local tracks. Each row spans a full cycle starting at right
# heel contact. Positions are in metres, angles in radians. The opposite
# arm samples half a cycle later. Arm angles are absolute in actor space.
# Shoulder pitch, forearm pitch, shoulder spread, forearm cross-body yaw.
const WALK=[
	[-.58,-.30,.11,.01],[-.48,-.40,.14,.01],[-.12,-.02,.12,.02],
	[.25,.53,.11,.12],[.38,.79,.10,.22],[.24,.77,.11,.26],
	[-.03,.48,.14,.18],[-.38,.06,.13,.05]]
const JOG=[
	[-.79,.24,.22,.08],[-.52,.58,.19,.13],[-.12,1.04,.16,.23],
	[.17,1.61,.14,.31],[.29,1.91,.15,.37],[.12,1.75,.18,.42],
	[-.32,1.29,.21,.34],[-.73,.63,.23,.14]]
const SPRINT=[
	[-1.29,-.36,.28,.08],[-.94,.01,.25,.12],[-.24,.96,.18,.17],
	[.45,2.06,.12,.32],[.74,2.66,.13,.39],[.42,2.33,.19,.47],
	[-.47,1.14,.24,.36],[-1.15,.08,.29,.15]]

# Swing after toe-off. Longitudinal travel is measured from the centre
# of stance in half-steps. Clearance is measured above the rolled sole.
# Third column controls boot pitch. The endpoint tangents in the first
# column are matched to ground speed in swing().
const WALK_FOOT=[
	[1.,0.,-.55],[1.12,.021,-.87],[1.02,.056,-.98],[.69,.052,-.78],
	[.17,.032,-.46],[-.44,.026,-.04],[-.88,.041,.23],[-1.066,.019,.34],[-1.,0.,.33]]
const JOG_FOOT=[
	[1.,0.,-.61],[1.30,.04,-.88],[1.29,.126,-1.12],[.98,.173,-1.09],
	[.4,.18,-.84],[-.24,.151,-.47],[-.78,.093,-.14],[-1.118,.038,.14],[-1.,0.,.16]]
const SPRINT_FOOT=[
	[1.,0.,-.67],[1.409,.103,-1.06],[1.215,.272,-1.33],[.77,.387,-1.31],
	[.07,.379,-1.04],[-.55,.262,-.66],[-.978,.195,-.24],[-1.233,.089,.07],[-1.,0.,.073]]

var jog=0.
var sprint=0.
var phase=0.
var load=0.

func sample(cycle,drive,amount):
	phase=fposmod(cycle,1.)
	jog=smoothstep(.0,.62,drive)
	sprint=smoothstep(.62,1.,drive)
	load=amount

func blend(a,b,c):
	return lerpf(lerpf(a,b,jog),c,sprint)

func channel(w,j,s,i,k):
	return blend(w[i][k],j[i][k],s[i][k])

func spline(w,j,s,u,k,loop,ground_rate=0.):
	var f=clampf(u,0.,1.)*8.
	var i=mini(7,int(f))
	var t=f-i
	var a=channel(w,j,s,i,k)
	var b=channel(w,j,s,(i+1)%8 if loop else i+1,k)
	var ma=ground_rate if not loop and i==0 else .5*(b-channel(w,j,s,posmod(i-1,8),k))
	var mb=ground_rate if not loop and i==7 else .5*(channel(w,j,s,(i+2)%8 if loop else i+2,k)-a)
	return a+(ma+t*(3.*(b-a)-2.*ma-mb+t*(2.*(a-b)+ma+mb)))*t

func swing(t,contact):
	var rate=(1.-contact)/(4.*contact)
	return Vector3(spline(WALK_FOOT,JOG_FOOT,SPRINT_FOOT,t,0,false,rate),
		maxf(0.,spline(WALK_FOOT,JOG_FOOT,SPRINT_FOOT,t,1,false)),
		spline(WALK_FOOT,JOG_FOOT,SPRINT_FOOT,t,2,false))

func arm(side):
	var u=fposmod(phase+(.5 if side<0 else 0.),1.)
	return Vector4(spline(WALK,JOG,SPRINT,u,0,true),spline(WALK,JOG,SPRINT,u,1,true),
		side*spline(WALK,JOG,SPRINT,u,2,true),side*spline(WALK,JOG,SPRINT,u,3,true))

func body(track):
	# Translate onto the weight bearing leg. Pelvis leads the swing thigh,
	# shoulders oppose it. Head stays level as the trunk pitches forward.
	var a=phase*TAU
	var hip=cos(a+blend(.06,.51,.76))
	var shoulder=cos(a-.2+blend(0.,.46,.63))
	var sway=sin(a+blend(.08,.56,.86))
	var dip=cos(2.*a-blend(.76,1.7,1.36))
	var offsets=[
		blend(.036,.022,.014)*sway,0.,-.009*dip,
		-.023,blend(.165,.113,.159)*hip,blend(.055,.076,.069)*sway,
		blend(-.022,-.138,-.382)+dip*blend(.017,.024,.04),
		-blend(.163,.204,.285)*shoulder,-blend(.042,.069,.093)*sway,
		-.019-.054*sprint+.008*dip,-.024*shoulder,-.018*sway]
	for i in 12:track[i]+=offsets[i]*load

func pelvis():
	var a=phase*TAU*2.
	# Upright passage on foot, compression over a support leg when running.
	return blend(.951-.025*cos(a-.8),.917-.037*cos(a-1.78),.912-.036*cos(a-1.23))
