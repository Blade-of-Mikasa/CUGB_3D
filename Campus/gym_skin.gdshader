shader_type spatial;
void fragment(){
	vec2 gap = abs(mod(UV+vec2(1.68,.49),vec2(3.36,.98))-vec2(1.68,.49));
	vec2 delta = max(fwidth(UV),vec2(.001));
	vec2 j=(1.-smoothstep(vec2(.005)-delta*.5,vec2(.008)+delta*.5,gap))*min(vec2(1.),.012/delta);
	float patina = .963+.026*sin(UV.x*3.42+UV.y)+.016*cos(UV.y*7.02);
	ALBEDO=vec3(.572,.603,.616)*(patina-.54*max(j.x,j.y));
	METALLIC=.31;
	ROUGHNESS=.479;
	SPECULAR=.425;
}
