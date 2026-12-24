shader_type sky;
uniform vec3 zenith : source_color;
uniform vec3 horizon : source_color;
uniform vec3 cloud : source_color;
float hash(vec2 p){
	vec3 v=fract(p.xyx*.1031);
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise(vec2 uv){
	vec2 p=floor(uv),t=fract(uv);
	t=t*t*(3.-2.*t);
	return mix(mix(hash(p),hash(p+vec2(1,0)),t.x),mix(hash(p+vec2(0,1)),hash(p+vec2(1)),t.x),t.y);
}
void sky(){
	float h=max(EYEDIR.y,0.);
	vec3 tint=mix(horizon,zenith,1.-exp(-3.55*h));
	vec2 p=EYEDIR.xz/(h+.10)*vec2(1.62,2.48);
	float cells=noise(p)*.54+noise(2.3*p)*.29+noise(p*5.1)*.12+noise(p*11.8)*.05;
	float layer=smoothstep(.49,.78,cells)*smoothstep(.045,.26,h);
	COLOR=mix(tint,cloud,layer*.83);
}
