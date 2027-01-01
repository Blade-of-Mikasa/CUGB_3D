// Bark Willow 02 by Charlotte Baglioni, Poly Haven. CC0 https://polyhaven.com/a/bark_willow_02
shader_type spatial;
render_mode diffuse_burley;

uniform sampler2D bark : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grain : hint_normal, filter_linear_mipmap, repeat_enable;
varying float height;

void vertex(){
	height = VERTEX.y;
}

void fragment(){
	vec3 wood = texture(bark,UV).rgb;
	float wash = COLOR.b * (1.-smoothstep(1.07,1.09,height + wood.r*.13));
	ALBEDO = mix(wood*vec3(.87,.90,.96), vec3(.59,.58,.53)+wood*.61, wash)*COLOR.r;
	NORMAL_MAP = texture(grain,UV).rgb;
	NORMAL_MAP_DEPTH = mix(.86,.19,smoothstep(14.,44.,-VERTEX.z));
	ROUGHNESS = .92;
	SPECULAR = .16;
}
