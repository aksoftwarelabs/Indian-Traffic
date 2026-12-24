shader_type spatial;
varying vec3 local;
void vertex(){
	local=VERTEX;
}
void fragment(){
	// Small pigment variation and creases follow the moving rigid sections.
	float fold=sin(88.*local.y+2.3*sin(local.x*24.)+local.z*13.);
	float seam=smoothstep(.58,.98,fold)*(1.-smoothstep(.03,.10,abs(local.y-.12)));
	vec2 p=vec2(local.x+local.z,local.y);
	float fade=1.-smoothstep(.0008,.005,length(fwidth(p)));
	float weave=sin(p.x*1240.)*sin(p.y*996.);
	float shade=.915+.021*fold-.071*seam+.052*weave*fade;
	ALBEDO=COLOR.rgb*shade;
	SPECULAR=.18;
	ROUGHNESS=.94;
}
