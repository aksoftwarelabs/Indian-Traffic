shader_type spatial;
uniform float knee_angle=0.;
varying vec3 cloth;
void vertex(){
	cloth=VERTEX;
	// The leg is one continuous garment. Rotate a band of rings around
	// the kneecap and bend the shin fully into the tracked boot.
	float bend=1.-smoothstep(-.526,-.334,VERTEX.y);
	float angle=knee_angle*bend;
	float s=sin(angle);
	float c=cos(angle);
	mat2 rot=mat2(vec2(c,s),vec2(-s,c));
	VERTEX.yz=rot*(VERTEX.yz+vec2(.43,0.))-vec2(.43,0.);
	NORMAL.yz=rot*NORMAL.yz;
}
void fragment(){
	float y=cloth.y;
	float wrinkle=sin(112.*y+cloth.x*21.+cloth.z*18.);
	float bunch=exp(-abs(y+.43)*15.)+.47*exp(-abs(y+.75)*21.);
	float crease=exp(-abs(cloth.x)*240.)*.08;
	float seam=1.-smoothstep(.0,.003,abs(cloth.z-.003));
	float ao=.97-.27*smoothstep(-.23,-.04,y)-.18*exp(-abs(y+.806)*48.);
	ALBEDO=COLOR.rgb*(ao+wrinkle*bunch*.087+crease-.11*seam);
	ROUGHNESS=.92;
	SPECULAR=.15;
}
