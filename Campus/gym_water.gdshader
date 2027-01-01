shader_type spatial;
render_mode unshaded, cull_back;

// Analytic pool. A finite 50 m basin masks the flat campus terrain below the plane.
varying vec3 at;
varying vec3 eye;
void vertex(){
    at=VERTEX;
    eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.0)).xyz;
}
float mark(float distance_to_line, float radius, float aa){
    return 1.-smoothstep(radius-aa,radius+aa,abs(distance_to_line));
}
float gap(float x, float period){
    return abs(fract(x/period+.5)-.5)*period;
}
vec2 waves(vec2 uv){
    float a = uv.x*3.5 + uv.y*2.06 + TIME*.85;
    float b = uv.x*1.91 - uv.y*4.28 - TIME*1.09;
    float c = uv.x*8.2 + uv.y*9.46 + TIME*1.77;
    float d = uv.x*14.2 - uv.y*11. - TIME*2.27;
    return .0089*vec2(sin(a+sin(b))+sin(d)*.53+sin(c+b)*.62,
                      cos(b+cos(a))+sin(d)*.26+cos(c)*.57);
}
void fragment(){
    vec3 ray=normalize(at-eye);
    vec2 p=at.xz;
    vec2 n=waves(p);
    vec3 norm=normalize(vec3(n.x,1.,n.y));
    vec3 transmission=refract(ray,norm,.75019);
    vec3 reflection=reflect(ray,norm);
    float depth=1.6+.016*p.x;
    vec2 bottom=p+transmission.xz*depth/max(.15,-transmission.y);
    // T-shaped lane markers and ceramic pool tiles.
    vec2 q=abs(bottom);
    float edge=max(q.x-25.,q.y-12.5);
    float side=step(.0,edge);
    vec2 tile=min(q,vec2(25.,12.5));
    float aa=min(.135,.53*length(fwidth(tile)));
    float lane=abs(mod(tile.y,2.5)-1.25);
    float stripe=mark(lane,.12,aa)*step(tile.x,23.01);
    stripe=max(stripe,mark(tile.x-22.88,.121,aa)*step(lane,.495));
    float cross=mark(lane,.113,aa)*side;
    float joint=mark(min(gap(tile.x,.15),gap(tile.y,.15)),.0034,min(aa,.039));
    vec3 color=mix(vec3(.047,.478,.547),vec3(.17,.693,.718),joint*.71);
    color=mix(color,vec3(.021,.144,.191),max(stripe,cross));
    float c=sin(bottom.x*7.72+sin(TIME*.617+bottom.y*4.75)+bottom.y*1.42);
    float caustic=abs(c+cos(bottom.y*7.1+bottom.x*1.07+sin(bottom.x*4.3-TIME*.534)));
    color*=.905+.296*pow(clamp(1.-caustic,0.,1.),4.);
    color*=1.-.27*smoothstep(-.54,.05,edge);
    // Approximate the reflection of the light banks, beams and windows.
    float zhit=(12.5+4.95-sign(reflection.z)*p.y)/max(.001,abs(reflection.z));
    float xhit=(25.+2.21-sign(reflection.x)*p.x)/max(.001,abs(reflection.x));
    float top=7.83/max(.036,reflection.y);
    float wall=min(zhit,xhit);
    vec3 mirror=vec3(.12,.43,.507);
    if(top<wall){
        vec2 pos=p+top*reflection.xz;
        float weight=mark(gap(pos.x,3.6),.229,.13);
        float lights=mark(gap(pos.x,3.60),.43,.21)*mark(gap(pos.y,5.42),.164,.162);
        mirror+=vec3(.29,.32,.325)*weight+vec3(1.8,1.66,1.54)*lights;
    }else{
        float wx=xhit<zhit?p.y+reflection.z*xhit:p.x+reflection.x*zhit;
        float wy=wall*reflection.y;
        float trim=mark(gap(wx,1.32),.079,.073);
        float window=mark(wy-3.05,1.905,.133)*(1.-trim);
        float room=(xhit<zhit && reflection.x<0.)||(xhit>=zhit && reflection.z>0.)?1.:.22;
        mirror=mix(vec3(.046,.219,.331),vec3(1.56,1.79,1.92),room*window);
        mirror+=1.31*mark(wy-6.56,.14,.111)*mark(gap(wx,2.3),.51,.114);
    }
    float fresnel=.136+.682*pow(max(.0,1.-dot(norm,-ray)),3.72);
    color=mix(color,mirror,fresnel);
    color+=.59*pow(max(dot(reflection,normalize(vec3(-.37,.71,.42))),.0),173.);
    ALBEDO=color;
}
