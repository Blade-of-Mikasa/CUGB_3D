shader_type spatial;
render_mode diffuse_burley;

varying flat vec3 enamel;
varying float ground;

void vertex(){
	enamel = INSTANCE_CUSTOM.rgb;
	ground = smoothstep(0.0,0.47,VERTEX.y);
}

void fragment(){
	int surface = int(COLOR.a*255.0 + 0.5);
	vec3 c = pow(COLOR.rgb,vec3(2.2));
	float rough = 0.64;
	float metal = 0.;
	if(surface==1){ rough = 0.43; metal = 0.52; }
	if(surface==2){ rough = 0.83; }
	if(surface==3){ c *= enamel; rough = 0.31; metal = 0.29; }
	if(surface==4){ rough = 0.24; metal = 0.78; }
	if(surface==5){ rough = 0.19; metal = 0.14; }
	ALBEDO = mix(c * .73 + vec3(.004,.003,.002), c, ground);
	METALLIC = metal;
	ROUGHNESS = rough;
	SPECULAR = (surface==2) ? 0.18 : 0.43;
}

