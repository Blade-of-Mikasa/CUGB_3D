shader_type spatial;
render_mode diffuse_burley;

uniform vec3 top : source_color;
uniform vec3 jeans : source_color;
uniform vec3 canvas : source_color;
uniform vec3 cycle : source_color;

void fragment(){
	int id = int(COLOR.a * 255. + .5);
	vec3 c = pow(COLOR.rgb,vec3(2.2));
	if (id==3){c*=top;}
	else if(id==4){c*=jeans;}
	else if(id==5){c*=canvas;}
	else if(id==7){c*=cycle;}
	ALBEDO=c;
	ROUGHNESS = id==7 ? .38 : (id==1 ? .63 : .85);
	SPECULAR = id==1 || id==7 ? .27 : .15;
	if(id==1){BACKLIGHT=c*vec3(.28,.13,.07);}
}

