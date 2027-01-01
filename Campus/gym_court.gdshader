shader_type spatial;
render_mode cull_back;
uniform bool badminton=false;

// The plane spans 26 x 40 m. Paint and timber share the same finish.
float hash(vec2 p) {
    vec3 p3 = fract(p.xyx*vec3(.1031,.1030,.0973));
    p3 += dot(p3, p3.yzx+33.33);
    return fract((p3.x+p3.y)*p3.z);
}
float stripe(float d, float width, float aa) {
    return 1.-smoothstep(width-aa,width+aa,abs(d));
}
float below(float n, float v,float aa) {
    return 1.-smoothstep(v-aa,v+aa,n);
}

vec3 badminton_floor(vec2 point){
    vec2 relative=vec2(mod(point.x+5.225,10.45)-5.225,abs(point.y)-8.896);
    vec2 p=abs(relative);
    vec2 aa=max(vec2(.0001),fwidth(point)*.49);
    float closed=below(abs(point.x),25.9,aa.x);
    float l=max(stripe(p.x-3.05,.02,aa.x),stripe(p.x-2.59,.02,aa.x));
    l=max(l,stripe(p.x,.02,aa.x)*(1.-below(p.y,1.98,aa.y)));
    l=l*below(p.y,6.72,aa.y);
    float w=max(max(stripe(p.y-5.94,.02,aa.y),stripe(p.y-6.70,.02,aa.y)),stripe(p.y-1.98,.02,aa.y));
    float paint=max(l,w*below(p.x,3.07,aa.x));
    float seam=stripe(abs(fract(point.x/1.784)-.5),.002,min(.006,aa.x));
    float speck=hash(floor(point*155.));
    vec3 base=vec3(.115,.319,.219)*(.977+.062*speck-.133*seam);
    base*=.83+.17*below(max(abs(point.x)-25.32,abs(point.y)-16.45),.17,1.6);
    return mix(base,vec3(.928,.89,.764),paint*closed);
}

void fragment(){
    if(badminton){
        ALBEDO=badminton_floor((UV-.5)*vec2(55.126,36.76)+vec2(.174,.403));
        ROUGHNESS=.563;
        SPECULAR=.245;
    }else{
    vec2 pos=(UV-.5)*vec2(26.,40.);
    vec2 p=abs(pos);
    float aa=max(.0001,max(fwidth(pos.x),fwidth(pos.y))*.59);
    vec2 boards=pos/vec2(.129,1.86);
    boards.y+=hash(vec2(14.,floor(boards.x)));
    vec2 cell=floor(boards);
    float seed=hash(cell);
    vec2 f=fract(boards);
    float micro=sin(pos.y*2.8+seed*117.)*.087+sin(pos.y*8.28+seed*15.)*.064;
    float grain = sin(f.x*17.5+micro*22.+sin(f.x*7.+seed*9.));
    float detail=sin(f.x*80.+micro*51.+grain*1.45);
    vec2 delta=min(f,1.-f)*vec2(.129,1.86);
    float seam=stripe(min(delta.x,delta.y),.00146,min(.005,aa));
    float light=.936+.109*seed+(.036*grain+.021*detail-.117*seam)*(1.-smoothstep(.006,.051,aa));
    vec3 color=vec3(.636,.408,.234)*light;

    vec2 base=p-vec2(7.5,14.);
    float outer=max(base.x,base.y);
    vec2 hoop=p-vec2(0.,12.425);
    float three=length(hoop)-6.75;
    if(hoop.y>0.) three=p.x-6.75;
    float paint=max(p.x-2.45,8.2-p.y);
    vec3 blue=vec3(.014,.036,.165);
    vec3 red=vec3(.377,.013,.025);
    float arc=length(p-vec2(0.,8.2))-1.8;
    color=mix(color,red,below(arc,0.,aa));
    color=mix(color,blue,below(paint,0.,aa)*below(p.y,14.,aa));
    color=mix(color,blue,stripe(outer-.925,.925,aa));
    float line=stripe(outer,.025,aa);
    float inner=max(stripe(three,.025,aa),stripe(paint,.025,aa));
    inner=max(inner,stripe(p.y,.025,aa));
    inner=max(inner,stripe(arc,.025,aa)*max(step(p.y,8.2),step(0.,sin(20.*atan(p.x,p.y-8.2)))));
    float d=length(pos);
    inner=max(inner,stripe(d-1.8,.025,aa));
    inner=max(inner,stripe(length(hoop)-1.25,.025,aa)*below(hoop.y,0.,aa));
    inner=max(inner,stripe(p.x-1.25,.025,aa)*below(abs(hoop.y-.1825),.1825,aa));
    inner=max(inner,stripe(p.x-2.28,.14,aa)*stripe(p.y-8.21,.023,aa));
    inner=max(inner,stripe(p.x-2.595,.14,aa)*stripe(fract((p.y-8.52)/1.19)-.5,.024,aa)*below(p.y,12.88,aa)*(1.-below(p.y,8.52,aa)));
    line=max(line,inner*below(outer,0.,aa));
    color=mix(color,vec3(.961,.922,.864),line);
    float edge=length(vec2(max(0.,pos.x+.10),p.y));
    float badge=max(max(-pos.x-1.28,p.y-1.423),edge-1.422);
    color=mix(color,vec3(.021,.179,.371),below(badge,.015,aa));
    float enamel=max(stripe(badge+.119,.026,aa),stripe(badge+.224,.023,aa));
    enamel=max(enamel,stripe(d-.81,.037,aa));
    enamel=max(enamel,stripe(d-.661,.022,aa));
    enamel=max(enamel,stripe(max(.879*p.y-.36-pos.x,pos.x-.378),.047,aa)*below(p.y,.68,aa));
    enamel=max(enamel,stripe(p.y,.043,aa)*below(p.x,.773,aa));
    enamel=max(enamel,stripe(p.x,.038,aa)*below(p.y,.737,aa));
    color=mix(color,vec3(.838,.885,.843),enamel);
    float occlusion=1.-.137*smoothstep(8.52,10.9,p.x)-.123*smoothstep(16.24,19.9,p.y);
    ALBEDO=color*occlusion;
    ROUGHNESS=.365+.045*seed;
    SPECULAR=.36;
    }
}