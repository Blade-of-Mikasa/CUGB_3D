shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

varying float strength;
varying vec2 shape;

void vertex(){
	shape = INSTANCE_CUSTOM.xy;
	float d = distance(MODEL_MATRIX[3].xyz,CAMERA_POSITION_WORLD);
	strength = 1.0 - smoothstep(15.0,31.0,d);
}

void fragment(){
	vec2 p = (UV-.5) * vec2(1.22,2.24);
	vec2 wheel = (abs(p)-vec2(0.,shape.x)) * vec2(11.5,7.3);
	vec2 bed = p * vec2(shape.y,1.41);
	ALBEDO = vec3(0.014,0.012,0.010);
	ALPHA = (0.54*exp(-dot(wheel,wheel)) + 0.27*exp(-dot(bed,bed))) * strength;
}
