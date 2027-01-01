shader_type sky;

uniform sampler2D panorama : filter_linear, repeat_enable;
uniform float bearing;
uniform float source_x = .59497;
uniform vec3 horizon = vec3(.68,.813,.93);
uniform vec3 grade = vec3(1.43,1.51,1.59);
uniform float haze = .115;
uniform float scatter = 0.;

void sky(){
	float longitude = atan(EYEDIR.x, EYEDIR.z) - bearing;
	vec2 uv = vec2(source_x+longitude/TAU, acos(clamp(EYEDIR.y,-.99999,.99999))/PI);
	vec3 hdr = textureLod(panorama,uv,0.).rgb;
	// Keep direct light out of the irradiance convolution, preserving the visible disc.
	vec3 sky = min(hdr,vec3(AT_CUBEMAP_PASS ? 2.1 : 27.))*grade;
	vec3 glow = vec3(.81,.329,.089)*pow(max(0.,cos(longitude)),9.)*scatter;
	sky = mix(horizon*grade+glow,sky,smoothstep(.0,haze,abs(EYEDIR.y)));
	if (EYEDIR.y<0.) {
		sky = mix((horizon+glow)*grade,vec3(.205,.20,.184)*grade,smoothstep(.0,.17,-EYEDIR.y));
	}
	COLOR = sky;
}
