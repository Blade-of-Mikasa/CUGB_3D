shader_type spatial;

// Each array contains six seamless surveys. Packed maps are normal X/Y,
// cavity occlusion, roughness. Projection units are metres, not mesh UVs.
uniform sampler2DArray finish_large : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray relief_large : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray finish_small : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray relief_small : filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D shade_map : filter_linear_mipmap, repeat_disable;
uniform sampler2DArray interiors : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2DArray courtyard : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 glass_grade = vec3(1.);
uniform float rain_water : hint_range(0,1) = 0.;
uniform float twilight : hint_range(0,1) = 0.0;
varying vec3 world;
varying flat vec3 normal_ws;
varying flat vec3 right_ws;
varying flat vec4 tint;
varying flat vec3 origin;
varying flat vec2 size;
varying flat float pane;
varying vec2 face;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y)*q.z);
}

void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	normal_ws = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	right_ws = abs(normal_ws.y) > .96 ? vec3(1,0,0) : normalize(cross(vec3(0,1,0), normal_ws));
	origin = MODEL_MATRIX[3].xyz;
	size = vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz));
	tint = INSTANCE_CUSTOM;
	pane = NORMAL.z;
	face = VERTEX.xy + .5;
}

// Continuous antialiased line, with the half-width in real units.
float line(float d, float radius){
	float aa = max(fwidth(d)*.62,.00015);
	return 1. - smoothstep(radius-aa,radius+aa,abs(d));
}

float joint(vec2 uv, vec2 scale, float width) {
	vec2 q = (fract(uv/scale+.5)-.5)*scale;
	return max(line(q.x,width),line(q.y,width));
}

// Five open hemispheres baked from this world, each containing front, right,
// left, zenith and nadir. Reflections move with the view and window elevation.
vec3 reflected_campus(vec3 r) {
	float location = 4.;
	mat3 frame = mat3(right_ws,vec3(0,1,0),normal_ws);
	vec3 d = transpose(frame)*r;
	float shift = 0.;
	if (world.x>414. && world.x<432. && abs(world.z-4.)<50. && normal_ws.x>.6) {
		location = 0.;
		shift = (4.-world.z)*.012;
	} else if (world.x>230. && world.x<298. && world.z< -149. && world.z> -161. && normal_ws.z>.5) {
		location = 1.;
		d = r;
		shift = (world.x-264.)*.025;
	} else if (world.x>302. && world.x<382. && world.z> -149. && world.z< -120. && normal_ws.z>.6) {
		location = 2.;
		shift = (world.x-341.)*.013;
	} else if (world.z< -117. && world.x<160. && normal_ws.z>.65) {
		location = 3.;
		shift = (world.x-origin.x)*.013;
	}
	d.x += shift;
	d.y += clamp((world.y-6.25)*.017,-.12,.40);
	vec3 v = abs(d);
	vec2 uv;
	float side = 0.;
	if (v.z>=max(v.x,v.y)) {
		uv = -d.xy/v.z;
	} else if (v.x>v.y) {
		uv = vec2(sign(d.x)*d.z,-d.y)/v.x;
		side = d.x>0. ? 1. : 2.;
	} else {
		uv = vec2(-d.x,sign(d.y)*d.z)/v.y;
		side = d.y>0. ? 3. : 4.;
	}
	vec3 coord = vec3(uv*.499+.5,location*5.+side);
	return textureLod(courtyard,coord,clamp(log2(max(.001,length(dFdx(uv)))*370.)+.25,.53,5.)).rgb;
}

// One interior exposure per use type. The floor and window orientation determine
// where to sample the view behind the glass. Keep the atrium continuous across mullions.
vec4 room_behind_glass(float id, vec2 offset, float facing) {
	vec2 q = (face-.5)*size;
	float slice = floor(hash(floor(origin.xz)+origin.y*1.345)*3.99);
	float lit = smoothstep(.29,.51,id);
	float warm = hash(floor(origin.xz*.61)+floor(origin.y*.35));
	vec2 dim = vec2(5.478,3.731);
	float perspective = .184;
	if (world.x<145. || (world.x<240. && world.z< -273.)) {
		slice = 4.+floor(warm*3.99);
		if (slice==6. && world.x<145.) slice = 5.;
		dim.x=4.7;
	}
	if (world.x< -38. && world.x> -96. && world.z< -160. && world.z> -222.) slice=10.;
	if(world.x>176. && world.x<218. && world.z> -195. && world.z< -126.) slice=3.;
	if(world.x>230. && world.x<298. && world.z< -148. && world.z> -210.) {
		slice = 11.;
		if (abs(world.x-263.88)<11.75 && world.z> -159. && normal_ws.z>.61) {
			float level = max(0.,floor((world.y-3.38)/4.));
			slice = level<2. ? 8. : 9.;
			q = vec2((world.x-263.88)*.765,world.y-7.31);
			dim = vec2(17.,8.713);
			if(level>1.) {
				q.y=world.y-15.23;
				dim.x=18.43;
			}
			perspective=.064;
			warm=.522;
			lit=.937;
		}
	}
	vec2 uv = .5 + q/dim + clamp(offset*perspective,vec2(-.326),vec2(.326));
	uv.y=1.-uv.y;
	vec2 fade = smoothstep(vec2(.474),vec2(.603),abs(uv-.5));
	vec3 room = textureLod(interiors,vec3(clamp(uv,vec2(.015),vec2(.985)),slice),
		clamp(log2(max(.001,length(dFdx(uv)))*472.)+.29,.33,5.)).rgb;
	vec3 lamp = mix(vec3(1.051,.956,.813),vec3(1.53,.828,.347),warm);
	room = mix(room,vec3(.18,.175,.15),max(fade.x,fade.y));
	float factor = smoothstep(.037,.926,facing);
	return vec4(mix(vec3(.151),room,factor)*lamp,lit);
}

void fragment(){
	vec3 c = tint.rgb;
	int material = int(tint.a+.5);
	float dist = length(VERTEX);
	vec3 up_ws = cross(normal_ws,right_ws);
	vec2 p = vec2(dot(world,right_ws),-dot(world,up_ws));
	float near_detail = 1.-smoothstep(20.,95.,dist);
	float occlusion = 1.;
	float rough = .85;
	float metal = 0.;
	float spec = .35;
	vec3 emit = vec3(0.);
	if (material == 5 || material == 17) {
		vec3 ray = normalize(world-CAMERA_POSITION_WORLD);
		vec3 reflected = reflect(ray,normal_ws);
		float id = hash(floor(origin.xz*1.31)+origin.y);
		float facing = abs(dot(normal_ws,ray));
		float haze = smoothstep(-.10,.46,reflected.y);
		// Shadow in the reveal, reflected horizon and blinds behind the glass.
		vec2 pos = face*size;
		vec2 gap = min(pos,size-pos);
		float rim = min(gap.x,gap.y);
		vec2 offset = vec2(dot(ray,right_ws),ray.y) / max(.24,facing);
		vec2 rear = face + .43*offset/size;
		float curtain = step(.66,id)*smoothstep(.19,.22,abs(rear.x-.48));
		curtain *= (.72+.28*pow(.5+.5*sin(rear.x*68.),2.));
		vec3 lining = mix(vec3(.17,.19,.187),vec3(.35,.306,.215),id);
		vec3 inside = vec3(.011,.015,.018)*(.53+id*.86) + lining*curtain*.37;
		float blinds = step(.91,id)*step(.64,rear.y);
		inside += blinds*(.043+.018*cos(rear.y*206.));
		float fresnel = .08+.76*pow(1.-facing,4.);
		c = (inside + c*(.035+haze*.115)) * (.46+.54*smoothstep(.0,.14,rim));
		spec = .31;
		rough = .125+.095*id;
		metal = .083;
		vec3 street = reflected_campus(reflected);
		float reflection = (material==17 ? .385 : .247) + fresnel*.54;
		emit = street * glass_grade * reflection * vec3(.78,1.,1.12) * (1.-.915*twilight);
		emit += vec3(.005,.014,.024) * (1.-.7*twilight);
		vec4 view = room_behind_glass(id,offset,facing);
		vec3 behind = view.rgb * (1.-curtain*.5) + vec3(.139,.100,.06)*curtain;
		float reveal = (.586+.414*smoothstep(.05,.238,rim))*(1.-fresnel*.79);
		emit += behind * reveal * (.053+twilight*view.a*1.16)
			* (.91+.11*blinds)*(1.-.08*cos(17.*origin.y));
		if (material == 5) {
			float post = min(line((face.x-.5)*size.x,.027),step(1.16,size.x));
			if(size.x > 2.12) post = line((abs(face.x-.5)-.166667)*size.x,.026);
			float bar = line((face.y-.737)*size.y,.03);
			float frame = max(max(bar,post),1.-smoothstep(.037,.055,rim));
			float seam = line(rim-.059,.011);
			c = mix(c*.90*(1.-.57*seam),vec3(.365,.38,.372),frame);
			rough = mix(rough,.48,frame);
			emit *= 1.-frame;
		}
	} else if (material == 22) {
		rough = .43;
		emit = c*vec3(1.0,.76,.48)*twilight*7.;
	} else if (material == 6) {
		emit = c * 2.75;
	} else if (material == 7 && abs(normal_ws.y)<.1) {
		vec2 layers = p/vec2(3.9,3.5);
		vec2 frame = abs(fract(layers)-.5);
		float corner = max(frame.x*1.85,frame.y*1.67);
		float window_on=step(.69,hash(floor(layers)));
		emit=vec3(.48,.336,.175)*twilight*window_on*(1.-smoothstep(.44,.53,corner));
		c = mix(c*vec3(.22,.33,.43)*(.64+.7*hash(floor(layers))),c,smoothstep(.44,.54,corner));
	} else if (material == 23 || material==24 || material==25) {
		// Floor and ceiling share a slab. The tile joints use world dimensions.
		if (normal_ws.y < -.8 || material==24) {
			float gap = joint(p,vec2(.6,.6),.004);
			float rim = joint(p,vec2(.6,.6),.011);
			float grain = texture(finish_small,vec3(p*.73,0.)).r;
			c = vec3(.802,.799,.748)*(.944+.11*grain-gap*.46+rim*.073);
			rough = .847;
		} else if (material==25) {
			float lint = texture(finish_small,vec3(p*2.63,1.)).g;
			vec2 cell = floor(p/.67);
			c *= (.62+lint*.92+.08*hash(cell));
			c *= 1.-.11*joint(p,vec2(.67),.0032);
			rough = .913;
		} else {
			vec2 square = vec2(.8,.8);
			vec2 cell = floor(p/square+.5);
			vec2 q = (fract(p/square+.5)-.5)*square;
			float edge = joint(p,square,.0023);
			float polish = joint(p,square,.006);
			vec3 marble = texture(finish_small,vec3((p+hash(cell))*.46,2.)).rgb;
			c *= vec3(.896+.054*hash(cell)) + marble*.29;
			c *= 1.-.49*edge;
			c += vec3(.033)*polish;
			rough = .206+marble.g*.126 + edge*.27;
			spec = .58;
			vec2 d = sign(q)*(1.-smoothstep(vec2(0.),vec2(.005),abs(q)));
			vec3 n = normalize(normal_ws + right_ws*d.x*.072 + up_ws*d.y*.072);
			NORMAL = normalize(mat3(VIEW_MATRIX) * n);
		}
	} else if(material==26) {
		// Perforations in laminated bentwood backs.
		c *= (.918+texture(finish_small,vec3(p*vec2(.49,1.26),3.)).r*.42);
		vec2 q = (face-.5)*size;
		float dotgrid = length((fract(q/.018+.5)-.5)*.018);
		if(abs(q.x)<.176 && q.y>-.073 && q.y<.031){
			c*=1.-.77*(1.-smoothstep(.002,.0048,dotgrid))*near_detail;
		}
		rough=.437;
	} else if(material==27){
		float wave = .5+.5*sin(dot(p,vec2(0.,435.)));
		c *= .839+.138*wave*near_detail + texture(finish_small,vec3(p,0.)).r*.129;
		rough=.74;
	} else if(material==28){
		float wipe = texture(finish_small,vec3(p*vec2(.41,1.5),1.)).r;
		c *= .97+.75*wipe;
		c += .032*wipe;
		rough = .61;
	} else if(material==29) {
		float fibers = texture(finish_small,vec3(p*3.2,0.)).r;
		c *= .82+.37*fibers;
		rough = .943;
	} else if (material==31){
		float layer = floor(hash(floor(origin.xz)+origin.y*3.)*4.99)*5.;
		vec2 uv = vec2(1.-face.x,.5-(face.y-.5)*.627);
		vec3 courtyard_photo = texture(courtyard,vec3(uv,layer)).rgb;
		float gray=dot(courtyard_photo,vec3(.24,.682,.078));
		c=vec3(.044,.033,.023)+vec3(1.,.907,.743)*pow(gray,.81);
		emit=c*.21;
		rough=.438;
	} else if (material==30) {
		vec2 tile=vec2(.098,.053);
		float seam=joint(p,tile,.0017);
		vec2 cell=floor(p/tile+.5);
		float fade=1.-smoothstep(8.,42.,dist);
		c *= 1.-(.41*seam+.083*hash(cell))*fade;
		c *= .889+.255*texture(finish_small,vec3(p*.253,1.)).r;
		rough=.385+.307*seam;
		spec=.52;
	} else if (material == 15) {
		rough = .325;
		metal = .61;
		spec = .68;
	} else if (material == 18 && pane>.95) {
		vec2 uv = (face-.5)*size;
		uv.x += size.x*.129;
		float r = length(uv);
		float grille = max(line(fract(uv.x/.022)-.5,.083),line(fract(uv.y/.022)-.5,.083));
		c *= .78;
		if (r < size.y*.43) {
			float blade = .5+.5*sin(atan(uv.x,uv.y)*5.+r*7.);
			c *= mix(.09+blade*.12,.69,grille*.83);
			c += .17*step(r,.052);
		}
		c *= 1.-.68*line(uv.x-size.x*.458,.007);
		rough = .43;
	} else {
		int index = 6;
		float span = 1.8;
		float height = .071;
		float strength = .083;
		vec3 base = vec3(.431,.427,.412);
		if(material == 1){
			index = 0; span = 1.80; height = .73; strength = .87;
			base = vec3(.218,.178,.136);
			c *= .63;
		} else if (material == 2 || material == 19) {
			index = 1; span = 2.1; height = .98; strength = .95;
			base = vec3(.06);
			if(material == 2) c = c*.29+vec3(.017);
		} else if (material == 3 || material == 20){
			index = 2; span = 2.51; height = 1.22; strength = 1.;
			base = vec3(.159,.12,.046);
			c *= material == 20 ? vec3(.64,.54,.38) : vec3(.44,.49,.37);
		} else if (material == 4){
			index = 3; span = 1.4; height = .82; strength = .92;
			base = vec3(.28,.139,.083);
			c *= .81;
		} else if (material == 8 || material == 21){
			index = 4; span = 1.802; height = .65; strength = .85;
			base = vec3(.134,.108,.087);
			c *= .84;
		} else if (material == 9 || material == 16){
			strength = .595; height = .3;
		} else if (material == 10){
			index = 7; span = 1.42; height = .66; strength = .52;
			base = vec3(.282,.231,.159);
		} else if (material == 11){
			index = 8; span = 2.; height = .97; strength = .82;
			base = vec3(.255,.158,.10);
			c *= .82;
		} else if (material == 12){
			index = 9; span = 1.04; height = .11; strength = .133;
			base = vec3(.132,.051,.019);
		} else if (material == 13){
			index = 10; span = 2.01; height = .88; strength = .86;
			base = vec3(.365,.239,.169);
			c *= .93;
		} else if (material == 14){
			index = 11; span = 2.; height = .86; strength = .81;
			base = vec3(.081,.068,.055);
			c *= .71;
		}
		vec3 color;
		vec4 detail;
		if (index<6) {
			vec3 uv = vec3(p/span,float(index));
			color = texture(finish_large,uv).rgb;
			detail = texture(relief_large,uv);
		} else {
			vec3 uv = vec3(p/span,float(index-6));
			color = texture(finish_small,uv).rgb;
			detail = texture(relief_small,uv);
		}
		vec3 variation = color / base;
		if (material == 12) {
			float grain = p.y*235. + .9*sin(p.x*5.35+p.y*11.1)+.66*sin(p.x*12.3+p.y*3.0);
			variation = vec3(clamp(variation.r,.31,1.91));
			c *= 1.+near_detail*(sin(grain)*.029+sin(grain*2.143)*.017);
		}
		if(material==0){
			variation = clamp(variation, vec3(.41), vec3(1.78));
			detail.b = mix(1.,detail.b,.32);
		}
		if (material == 4 || material == 13) {
			// Keep the pale mortar from taking on the brick colour.
			c = mix(c,vec3(dot(c,vec3(.34))) * 1.28,smoothstep(.01,.93,variation.b-.92));
		}
		c *= mix(vec3(1.),min(variation,vec3(2.24)),strength);
		rough = clamp(detail.a,.43,.98);
		if(material==0) rough=.7;
		if (material == 11 || material == 12 || material == 21) rough = rough*.46;
		if (material == 16 || material==21) {
			float seam = joint(p,material==16 ? vec2(1.2,.58) : vec2(.9,.64),.0045);
			c *= 1.-seam*.57*near_detail;
		}
		if(index<6 || material==14 || material==16){
			float weather = texture(finish_small,vec3(p*.083,1.)).g;
			float mix_weight = smoothstep(.105,.35,weather);
			c *= mix(.86,1.07,mix_weight);
			if(material == 3) {
				c *= mix(vec3(1.21,.77,.52),vec3(.70,1.17,.92),mix_weight);
			}
			if(material == 2) {
				vec3 worn = vec3(p/3.0,5.);
				float amount = .045+smoothstep(.26,.375,weather)*.53;
				c *= mix(1.,texture(finish_large,worn).g*8.8,amount);
				detail = mix(detail,texture(relief_large,worn),amount);
			}
		}
		vec2 perturb = (detail.rg*2.-1.) * height;
		vec3 n = normalize(normal_ws + right_ws * perturb.x + up_ws * perturb.y);
		NORMAL = normalize(mat3(VIEW_MATRIX) * n);
		occlusion = clamp(detail.b,.37,1.);
		if(abs(normal_ws.y)<.2) {
			c *= .74+.26*smoothstep(.0,.68,world.y);
		}
	}
	// The same survey drives all ground and facade pieces. Narrow objects
	// contact the ground, trees obscure low sky, tall blocks block the horizon.
	if(world.y < 36. && material != 6 && material != 22){
		vec2 uv = world.xz / vec2(1200.,800.) + .5;
		vec3 form = texture(shade_map, uv).rgb;
		float edge = 1.-smoothstep(.468,.499,max(abs(uv.x-.5),abs(uv.y-.5)));
		form *= edge;
		float canopy = form.r*(1.-smoothstep(.6,11.4,world.y));
		float court = form.g*(1.-smoothstep(1.,35.,world.y));
		float foot = form.b*(1.-smoothstep(.05,.97,world.y));
		float shadow = min(.86,canopy*.55+court*.42+foot*.97);
		occlusion *= 1.-shadow*(1.-.29*twilight);
		c *= vec3(1.)-vec3(.088,.072,.092)*canopy-vec3(.15,.15,.16)*foot;
		// Lower dirt and road margins, strongest at small surface contact.
		if(material==2 || material==14 || material==1 || material==3){
			float dust = texture(finish_small,vec3(p*.328,1.)).r;
			c *= mix(vec3(1.),vec3(.88,.818,.725),smoothstep(.05,.878,foot+dust*.35));
		}
		if(material==5 || material==17)emit*=1.-shadow*.297*(1.-twilight);
	}
	// An optional after-rain state for exterior hardscape only. A large-scale
	// basin field and fine relief create shallow pools with a feathered meniscus.
	if(rain_water>.01 && world.y<.168 && normal_ws.y>.95 &&
			(material==1 || material==2 || material==14 || material==8 || material==19)){
		vec2 q = world.xz;
		float broad = texture(finish_small,vec3(q*.086,1.)).g;
		float grain = texture(finish_small,vec3(q*.252,1.)).g;
		float relief = texture(finish_large,vec3(q*.476,1.)).r;
		float basin = broad*.758 + grain*.242 + .31*(relief-.069);
		float water = smoothstep(.176,.229,basin)*rain_water;
		float margin = smoothstep(.112,.203,basin);
		vec3 n = normalize(mat3(VIEW_MATRIX) * normal_ws);
		NORMAL = normalize(mix(NORMAL,n,.23+water*.749));
		c *= mix(vec3(1.),vec3(.42,.463,.506),.73+margin*.258);
		rough = mix(min(rough,.378),.072+.067*grain,water);
		spec = .542+.242*water;
		vec3 r = reflect(normalize(world-CAMERA_POSITION_WORLD),normal_ws);
		float rim = pow(1.-clamp(r.y,0.,1.),3.);
		float highlight = texture(finish_small,vec3(q*.432,1.)).r;
		emit += glass_grade * vec3(.023,.034,.044) * water*rim*(.96+.36*highlight)*(1.-twilight);
	}
	METALLIC = metal;
	SPECULAR = spec;
	ROUGHNESS = rough;
	AO = occlusion;
	AO_LIGHT_AFFECT = .264;
	ALBEDO = clamp(c,vec3(.001),vec3(.94));
	EMISSION = emit;
}
