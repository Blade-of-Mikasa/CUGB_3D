shader_type spatial;

// Local coordinates are measured in metres. Keeping the markings on each
// playing surface avoids overlapping geometry at the spectator stand.
uniform sampler2DArray finish : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray relief : filter_linear_mipmap_anisotropic, repeat_enable;
uniform int court;
varying vec2 point;

void vertex() {
	point = VERTEX.xz;
}

float stripe(float d, float width, float aa) {
	float radius = width * .5;
	return (1. - smoothstep(max(0.,radius-aa),radius+aa,abs(d))) * min(1.,radius/aa);
}

float box_dist(vec2 p, vec2 r) {
	vec2 q = abs(p)-r;
	return max(q.x,q.y);
}

// One half of one half-field, mirrored around the centre spot.
float football(vec2 p, float scale, float aa) {
	vec2 size = scale < 1. ? vec2(12.,20.) : vec2(33.,52.5);
	float from_end = size.y - p.y;
	float l = min(abs(box_dist(p,size)),abs(length(p)-9.15*scale));
	if (from_end>0. && p.x<size.x) {
		l = min(l,min(p.y,abs(length(size-p)-scale)));
		if (p.x<20.16*scale+aa) {
			l = min(l,abs(max(from_end-16.5*scale,p.x-20.16*scale)));
			l = min(l,abs(max(from_end-5.5*scale,p.x-9.16*scale)));
		}
		vec2 spot = vec2(p.x,from_end-11.*scale);
		if (from_end>16.5*scale) l = min(l,abs(length(spot)-9.15*scale));
		l = min(l,max(0.,min(length(p),length(spot))-.055));
	}
	return stripe(l,.105,aa);
}

// 84.39 m straight, 36.5 m curb radius, 8 lanes at 1.22 m.
vec3 stadium(vec2 v, float aa, inout float grass) {
	vec2 p = abs(v);
	float ring = length(vec2(p.x,max(0.,p.y-42.195)))-36.5;
	vec3 rubber = vec3(.321,.059,.039);
	vec3 paint = vec3(.83,.781,.692);
	float line = 0.;
	bool sprint = v.x<0. && p.y<62.5 && p.x>36.35;
	if (sprint || (ring>=-.15 && ring<=9.91)) {
		line = stripe(mod(ring+.61,1.22)-.61,.055,aa);
		if (sprint) {
			float d = mod(p.x-36.5+.61,1.22)-.61;
			if (p.x<46.3) {
				line = max(line,stripe(d,.055,aa));
				line = max(line,stripe(abs(v.y-7.805)-50.,.063,aa));
			} else line=0.;
		}
		if (ring<9.82) {
			line = max(line,stripe(p.y-42.195,.065,aa));
			// Staggered starts and exchange ticks.
			float lane = floor(ring/1.22);
			if (v.y>42.195 && v.x<0. && lane>=1.) {
				float arc = atan(v.y-42.195,-v.x) * (37.11+1.22*lane);
				line=max(line,stripe(arc-6.283185*(1.22*lane-.10),.056,aa));
			}
			if (abs(mod(ring+.61,1.22)-.61)<.25 && abs(p.y-26.)<.035) rubber=vec3(.16,.33,.54);
			rubber *= .95+.06*fract(.312*lane);
		}
	}
	if (ring<-.36 && p.x<34.6 && p.y<55.3) {
		grass = 1.;
		return mix(vec3(.047,.163,.036),paint,football(p,1.,aa));
	}
	float curb = stripe(ring,.103,aa);
	if (abs(ring+.215)<.022 && abs(mod(v.y,.19)-.095)<.048 && p.y<42.195) rubber *= .26;
	return mix(rubber,paint,max(line,curb));
}

vec3 basket(vec2 p, float aa) {
	float h = 14.-p.y;
	float d = box_dist(p,vec2(7.5,14.));
	vec3 color = vec3(.115,.335,.221);
	if (d>aa) return color;
	vec2 offset = vec2(p.x,h-5.8);
	float top = length(offset)-1.8;
	float key = max(p.x-2.45,h-5.8);
	float mid = length(p)-1.8;
	float l = min(abs(d),abs(mid));
	l = min(l,min(abs(top),min(abs(key),p.y)));
	float three = length(vec2(p.x,max(0.,h-1.575)))-6.75;
	l = min(l,abs(three));
	if (key < 0. || mid<0.) color=vec3(.574,.166,.095);
	if (h>1.575) l=min(l,abs(length(vec2(p.x,h-1.575))-1.25));
	if (abs(p.x-2.53)<.11 && abs(mod(h-.07,.91)-.31)<.028 && h<5.45) l=0.;
	return mix(color,vec3(.824,.817,.762),stripe(l,.06,aa));
}

vec3 net_court(vec2 p, float aa, int mode) {
	vec2 size = mode==4 ? vec2(4.5,9.) : (mode==5 ? vec2(5.485,11.885) : vec2(3.05,6.7));
	float edge = box_dist(p,size);
	vec3 rubber = vec3(.068,.282,.188);
	if (edge>aa) return rubber;
	float l = min(abs(edge),p.y);
	if (mode==4) {
		rubber = vec3(.61,.231,.101);
		l=min(l,abs(p.y-3.));
	} else if (mode==5) {
		rubber = vec3(.036,.179,.345);
		l=min(l,abs(p.x-4.115));
		if (p.x<4.115) l=min(l,abs(p.y-6.4));
		if (p.y<6.4) l=min(l,p.x);
	} else {
		l=min(l,min(abs(p.y-1.98),abs(p.y-5.94)));
		l=min(l,abs(p.x-2.59));
		if (p.y>1.98) l=min(l,p.x);
	}
	return mix(rubber,vec3(.85),stripe(l,.06,aa));
}

void fragment() {
	vec2 p=abs(point);
	vec2 dx=dFdx(point),dy=dFdy(point);
	float aa=max(.001,.54*sqrt(abs(dx.x*dy.y-dx.y*dy.x)));
	vec3 c=vec3(0.);
	float turf=0.;
	if (court==0) {
		c=stadium(point,aa,turf);
	} else if (court<=2) {
		turf=1.;
		c=mix(vec3(.038,.166,.042),vec3(.862),football(p,court==1 ? 1. : .435,aa));
	} else if (court==3) {
		c=basket(p,aa);
	} else if (court<=6) {
		c=net_court(p,aa,court);
	} else {
		float line = stripe(mod(point.x+.61,1.22)-.61,.054,aa);
		line = max(line,stripe(p.y-50.,.055,aa));
		c=mix(vec3(.324,.063,.043),vec3(.87,.81,.75),line);
	}
	float stretch=mix(.69,.44,turf);
	vec3 uv=vec3(point*stretch,1.+turf);
	vec4 detail = textureGrad(relief,uv,dx*stretch,dy*stretch);
	float v=textureGrad(finish,uv,dx*stretch,dy*stretch).g;
	float worn=texture(finish,vec3(point*.057,5.)).r;
	float grain = mix(1.,clamp(v/mix(.06,.12,turf),.29,2.09),.65);
	float grit = texture(finish,vec3(point*1.72,1.)).r;
	grain *= mix(1.,clamp(grit/.061,.38,1.9),.33);
	float stripe_noise = mod(floor(point.y/7.5),2.)*.068;
	c*=grain*(.926+.105*smoothstep(.0,.28,worn)+stripe_noise*turf);
	ALBEDO=c;
	ROUGHNESS=mix(.84,.97,turf);
	vec2 bump=(detail.rg-.5)*mix(1.28,1.65,turf);
	NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(bump.x,1.,bump.y));
	SPECULAR=.235;
	AO=mix(1.,detail.b,.42);
}
