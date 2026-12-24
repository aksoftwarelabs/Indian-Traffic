shader_type spatial;
uniform sampler2D portraits : source_color, filter_linear_mipmap, repeat_disable;
uniform float person = 0.;
varying vec3 local;

void vertex(){
	local=VERTEX;
}

void fragment(){
	// Project only the facial oval. Keep vertex pigment on ears, hair and scalp.
	vec2 uv=vec2(.50-local.x*5.05,(person==1.? .38:.365)+(.687-local.y)*4.92);
	float mask=smoothstep(.023,.075,-local.z)*(1.-smoothstep(.059,.083,abs(local.x)));
	mask*=smoothstep(.55,.572,local.y)*(1.-smoothstep(.733,.765,local.y));
	vec2 cell=vec2(mod(person,2.),floor(person*.5));
	vec3 portrait=texture(portraits,(clamp(uv,.009,.991)+cell)*.5).rgb;
	ALBEDO=mix(COLOR.rgb,portrait*vec3(.91,.87,.84),mask);
	ROUGHNESS=.82;
	SPECULAR=.22;
}
