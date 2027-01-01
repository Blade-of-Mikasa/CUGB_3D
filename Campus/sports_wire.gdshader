shader_type spatial;
render_mode cull_disabled;

// UV is the number of cells along actual net edges. UV2.x selects the wire.
void fragment() {
	vec2 p=UV;
	vec3 paint=vec3(.014,.076,.05);
	float alpha=.074;
	float radius=.024;
	if (UV2.x<.5) {
		p = mat2(vec2(.707107,-.707107),vec2(.707107,.707107))*p;
	} else if (UV2.x<1.5) {
		paint=vec3(.832,.849,.79);
		alpha=.057;
		radius=.018;
	} else {
		paint=vec3(.018,.022,.021);
		alpha=.215;
		radius=.045;
	}
	vec2 d=max(fwidth(p),vec2(.002));
	vec2 edge=abs(fract(p+.5)-.5);
	vec2 wires=(1.-smoothstep(vec2(radius)-d*.48,vec2(radius)+d*.48,edge))*min(vec2(1.),vec2(.24)/d);
	ALBEDO=paint;
	ALPHA=mix(max(wires.x,wires.y),alpha,smoothstep(.23,.88,max(d.x,d.y)));
	ROUGHNESS=.51;
	if (UV2.x>2.5) {
		vec3 reflected=reflect(-VIEW,NORMAL);
		ALBEDO=mix(vec3(.075,.14,.16),vec3(.72,.86,.90),smoothstep(-.32,.68,reflected.y));
		ALPHA=.24;
		ROUGHNESS=.149;
		SPECULAR=.74;
	}
}

