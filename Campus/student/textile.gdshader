shader_type spatial;
render_mode diffuse_burley;

float hash(vec2 p) {
	vec3 v = fract(p.xyx*vec3(.1143,.1037,.1029));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

float grain(vec2 p) {
	vec2 s=floor(p);
	vec2 q=fract(p);
	q=q*q*(3.-2.*q);
	return mix(mix(hash(s),hash(s+vec2(1.,0.)),q.x),mix(hash(s+vec2(0.,1.)),hash(s+1.),q.x),q.y);
}

void fragment() {
	vec3 dye = pow(COLOR.rgb,vec3(2.2));
	int kind = int(COLOR.a*255.+.5);
	float rough=.67, metal=0., gloss=.23;
	vec2 uv=UV*1000.;
	float fibre=grain(uv*.52);
	float mottling=grain(uv*.083)-.5;
	if (kind==1){
		rough=.61;
		dye *= 1.+mottling*.048+(fibre-.5)*.054;
		BACKLIGHT=dye*vec3(.35,.16,.08);
	} else if (kind==2){
		float strands=grain(vec2(uv.x*.037,uv.y*1.77));
		dye*=.73+strands*.56;
		EMISSION=dye*.11;
		rough=.54+.16*fibre;
		gloss=.175;
	} else if ((kind>=3 && kind<=6) || kind==8) {
		float ridges = kind==4 ? uv.x + uv.y*.78 : uv.x;
		float threads=sin(ridges*3.8)*sin(uv.y*3.5);
		float mask=1.-smoothstep(.67,2.4,length(fwidth(uv)));
		float nap = kind==5 ? .26 : .16;
		dye *= 1. + .093*mottling + mask*(.14*threads+nap*(fibre-.5));
		rough=.8+fibre*.12;
		gloss=.16;
	} else if (kind==7){
		rough=.28;
		metal=.56;
		gloss=.42;
	} else if (kind==10){
		rough=.23;
		gloss=.4;
	}
	ALBEDO=dye;
	ROUGHNESS=rough;
	METALLIC=metal;
	SPECULAR=gloss;
}

