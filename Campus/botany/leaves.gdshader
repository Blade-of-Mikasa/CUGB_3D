shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;

uniform sampler2D sprigs : source_color, filter_linear_mipmap, repeat_disable;
varying float variation;

void vertex(){
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	variation = fract(sin(dot(MODEL_MATRIX[3].xz,vec2(2.97,0.94))) * 308.41);
	float gust = dot(world.xz,vec2(.61,.39)) + TIME * 1.57;
	float flutter = sin(3.25*gust+world.y*4.52) * .26 + sin(gust) * .69;
	VERTEX.xz += vec2(1.,.42) * (COLOR.b*flutter*.068);
	VERTEX.y += COLOR.b * .018 * sin(3.7*gust + world.y);
}

void fragment(){
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	vec2 dx = dFdx(UV), dy = dFdy(UV);
	float footprint = max(dot(dx,dx), dot(dy,dy));
	float bias = min(.65, .011 * inversesqrt(max(footprint,1e-10)));
	vec4 tex = textureGrad(sprigs, UV, dx * bias, dy * bias);
	if(COLOR.g < .5){
		tex = vec4(mix(vec3(.115,.181,.037),vec3(.249,.30,.068),COLOR.g*2.5),1.);
	}
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = COLOR.a * mix(.49,.315,smoothstep(12.,115.,-VERTEX.z)) + .37*smoothstep(.0005,.004,footprint);
	vec3 tint = vec3(.86+.26*variation, .94+.09*variation, 1.03-.18*variation);
	vec3 c = tex.rgb * tint * (COLOR.r * 1.28);
	ALBEDO = c;
	BACKLIGHT = c * vec3(.79,.75,.39);
	EMISSION = c * .072;
	ROUGHNESS = .86;
}
