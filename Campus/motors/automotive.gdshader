shader_type spatial;
render_mode diffuse_burley;

varying flat vec4 lacquer;
varying float floor_shade;

void vertex(){
	lacquer = INSTANCE_CUSTOM;
	floor_shade = smoothstep(0.,.72,VERTEX.y);
}

void fragment(){
	int id = int(COLOR.a*255. + .5);
	vec3 c = pow(COLOR.rgb,vec3(2.2));
	float rough = 0.68;
	float metallic = 0.;
	float spec = .38;
	if(id==1){ rough=.36; metallic=.56; }
	else if(id==2){ rough=.79; spec=.16; }
	else if(id==3){
		c *= lacquer.rgb;
		rough = .27;
		metallic = .39;
		CLEARCOAT = .69;
		CLEARCOAT_ROUGHNESS = .29;
	}
	else if(id==4){ rough=.21; metallic=.84; }
	else if(id==5){ rough=.18; metallic=.27; }
	else if(id==6){
		float glint = pow(1.-max(0.,dot(NORMAL,VIEW)),4.);
		c *= mix(vec3(.77,.91,.99),vec3(1.32,1.53,1.78),glint);
		rough=.12;
		metallic=.52;
		spec=.71;
	}
	else if(id==7){ rough=.16; metallic=.23; }
	else if(id==8){
		if(lacquer.a<.25) c=vec3(.081,.381,.237);
		rough=.39; metallic=.15;
	}
	else if(id==9){ rough=.32; metallic=.23; }
	ALBEDO = mix(c*.54+vec3(.003,.0024,.0019),c,floor_shade);
	METALLIC = metallic;
	ROUGHNESS = rough;
	SPECULAR = spec;
}
