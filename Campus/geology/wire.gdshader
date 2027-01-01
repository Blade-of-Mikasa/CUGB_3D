shader_type spatial;
render_mode cull_disabled;
varying vec2 p;
void vertex() {
	vec3 w = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	p = (w.xy * mat2(vec2(.7071,-.7071),vec2(.7071,.7071))) * 16.3;
}
void fragment() {
	vec2 w = max(fwidth(p),vec2(.002));
	vec2 edge = abs(fract(p+.5)-.5);
	vec2 net = (1.-smoothstep(vec2(.016)-w*.46,vec2(.026)+w*.46,edge))*min(vec2(1.),vec2(.236)/w);
	ALBEDO = vec3(.018,.087,.063);
	ROUGHNESS = .49;
	ALPHA = mix(max(net.x,net.y),.091,smoothstep(9.,32.,-VERTEX.z));
}
