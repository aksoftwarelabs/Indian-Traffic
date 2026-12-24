shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 base : source_color;
uniform float kind=0.;
varying vec3 world_pos;
varying vec3 world_n;
float hash(vec2 uv){
	vec3 p=fract(uv.xyx*.1031);
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float noise(vec2 uv){
	vec2 q=floor(uv),f=fract(uv);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(q),hash(q+vec2(1,0)),f.x),mix(hash(q+vec2(0,1)),hash(q+vec2(1)),f.x),f.y);
}
void vertex(){
	world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	world_n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec2 p=abs(world_n.y)>.5?world_pos.xz:vec2(abs(world_n.z)>.5?world_pos.x:world_pos.z,world_pos.y);
	float grit=noise(p*89.);
	float stains=noise(p*.86)*.64+noise(p*5.7)*.26+grit*.1;
	vec3 col=base*(.84+.28*stains+.18*(grit-.5));
	float rough=.89;
	if(kind<.5){
		float lane=min(min(abs(p.x),abs(p.y)),abs(max(abs(p.x),abs(p.y))-47.));
		float edge=1.-smoothstep(.4,5.,lane);
		float wheel=abs(abs(lane-2.55)-.86);
		col*=.83+.22*grit+.09*edge-.11*(1.-smoothstep(.07,.42,wheel));
		rough=mix(.51,.92,smoothstep(.27,.53,stains));
		col*=.91+.23*smoothstep(4.45,5.7,lane)+.11*noise(p*11.);
	}else if(kind<1.5){
		p*=vec2(1.32,2.65);
		p.x+=.5*mod(floor(p.y),2.);
		vec2 line=min(fract(p),1.-fract(p));
		float joint=1.-smoothstep(.004,.029,min(line.x,line.y));
		col*=.74+hash(floor(p))*.25-.35*joint;
		col*=.78+.22*smoothstep(5.49,5.92,min(abs(world_pos.x),abs(world_pos.z)));
	}else{
		col*=.77+.26*stains+.07*noise(p*vec2(8.,.34));
		col*=.74+.26*smoothstep(.0,1.3,world_pos.y);
	}
	ALBEDO=col;
	ROUGHNESS=rough;
}
