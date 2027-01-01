shader_type spatial;
uniform vec3 daylight = vec3(1.);
varying vec3 at;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

float rand2(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031,.1030,.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x+q.y)*q.z);
}

float noise(vec2 p) {
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(rand2(i),rand2(i+vec2(1,0)),f.x),mix(rand2(i+vec2(0,1)),rand2(i+vec2(1,1)),f.x),f.y);
}

vec2 wake(vec2 delta, float tick) {
	float r = length(delta);
	return delta / max(r, .02) * (sin(r*42.-tick*4.)+.28*sin(r*62.-tick*3.3))
		* exp(-1.66*r) * smoothstep(.08,.21,r);
}

void fragment() {
	vec2 p = at.xz;
	float t = mod(TIME,700.);
	vec2 n=vec2(noise(p*vec2(12.,24.)+t*.48),noise(p*vec2(16.,6.)-t*.55))-.5;
	n*=.025;
	n+=.083*(wake(p-vec2(417.,-244.7),t)+wake(p-vec2(418.4,-245.6),t)
		+ wake(p-vec2(416.,-244.5),t)+wake(p-vec2(418.8,-247.28),t)+wake(p-vec2(419.15,-245.6),t));
	vec3 wn = normalize(vec3(n.x,1.,n.y));
	vec3 eye = normalize(CAMERA_POSITION_WORLD-at);
	vec3 reflected=reflect(-eye,wn);
	float fresnel=.05+.62*pow(1.-max(0.,dot(eye,wn)),3.);
	// Broken areas of sky between branches, warped by wind and ripples.
	vec2 sky=reflected.xz*7./max(reflected.y,.16)+p;
	float mask=.56*noise(sky*.43)+.29*noise(sky*1.74)+.15*noise(sky*5.5);
	vec3 reed=mix(vec3(.022,.034,.013),vec3(.095,.146,.048),smoothstep(.23,.51,mask));
	vec3 reflection=mix(reed,vec3(.55,.66,.76),smoothstep(.59,.65,mask));
	float mud=.37*noise(p*.64)+.42*noise(p*2.)+.21*noise(p*25.);
	vec3 bed=mix(vec3(.059,.058,.008),vec3(.18,.145,.018),mud);
	ALBEDO=mix(bed,reed,fresnel);
	EMISSION=reflection*fresnel*daylight;
	ROUGHNESS=.235;
	SPECULAR=.31;
	NORMAL=normalize(mat3(VIEW_MATRIX)*wn);
}
