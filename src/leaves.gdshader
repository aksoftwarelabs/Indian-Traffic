shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D spray : source_color, filter_linear_mipmap, repeat_disable;
void vertex(){
	VERTEX.x+=.032*sin(TIME*1.6+VERTEX.z*2.4+MODEL_MATRIX[3].x+VERTEX.y);
}
void fragment(){
	vec4 s=texture(spray,UV);
	ALPHA=s.a;
	ALPHA_SCISSOR_THRESHOLD=.37;
	ALBEDO=s.rgb*COLOR.rgb;
	ROUGHNESS=1.;
	NORMAL=normalize(mix(NORMAL,VIEW_MATRIX[1].xyz,.52));
}
