shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
varying vec3 contact;
varying float density;
void vertex(){
	contact = INSTANCE_CUSTOM.xyz;
	density = 1. - smoothstep(50.,86.,distance(CAMERA_POSITION_WORLD,MODEL_MATRIX[3].xyz));
}
void fragment(){
	vec2 p=(UV-.5)*2.;
	vec2 q=abs(p);
	vec2 wheel=(q-contact.xy)*vec2(12.,16.);
	vec2 bed=max(q-vec2(.32,.43),vec2(.0))*vec2(3.95,4.67);
	ALBEDO=vec3(.014,.012,.009);
	ALPHA=(.62*exp(-dot(wheel,wheel)) + .71*exp(-dot(bed,bed)))*density;
}
