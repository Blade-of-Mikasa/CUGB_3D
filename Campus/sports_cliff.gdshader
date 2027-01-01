shader_type spatial;
render_mode cull_disabled;

void fragment() {
	vec2 a = max(fwidth(UV),vec2(.0001));
	vec2 tile = abs(mod(UV+.61,1.22)-.61);
	vec2 seam = (1.-smoothstep(vec2(.002)-a*.47,vec2(.003)+a*.47,tile))*min(vec2(1.),.012/a);
	float joint = max(seam.x,seam.y);
	float r = length(mod(UV+.122,.1525)-.07625);
	float aa=max(a.x,a.y);
	float anchor = (1.-smoothstep(.004-aa,.009+aa,r))*min(.019/aa,1.);
	float patina = .979+.015*sin(UV.x*6.4+sin(UV.y))+.029*sin(UV.y*.832);
	ALBEDO=COLOR.rgb*(patina-.45*joint-.9*anchor);
	ROUGHNESS=.782;
	SPECULAR=.185;
}
