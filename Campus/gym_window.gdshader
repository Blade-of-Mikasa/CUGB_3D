shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2DArray courtyard : source_color, filter_linear_mipmap, repeat_disable;
uniform float twilight = 0.;
varying vec3 world;
varying vec3 inward;
void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    inward=MODEL_NORMAL_MATRIX*NORMAL;
}
// Cloudy high windows. Reuse the campus environment map with the lens facing out.
vec3 yard(vec3 ray){
    vec3 axis=cross(vec3(0,1,0),inward);
    vec3 d=vec3(dot(axis,ray),ray.y,-dot(inward,ray));
    d.x+=clamp(dot(world,axis)*.004,-.34,.34);
    d.y+=clamp((world.y-3.45)*.025,-.081,.4);
    vec3 v=abs(d);
    vec2 uv;
    float side=0.;
    if(v.z>=max(v.x,v.y)){
        uv=-d.xy/v.z;
    }else if(v.x>v.y){
        uv=vec2(sign(d.x)*d.z,-d.y)/v.x;
        side=d.x>0.?1.:2.;
    }else{
        uv=vec2(-d.x,sign(d.y)*d.z)/v.y;
        side=d.y>0.?3.:4.;
    }
    return textureLod(courtyard,vec3(uv*.499+.5,20.+side),2.03).rgb;
}
void fragment(){
    vec3 ray=normalize(world-CAMERA_POSITION_WORLD);
    vec3 street=yard(ray);
    vec3 haze=vec3(.46,.617,.72);
    float Fresnel=pow(clamp(1.-abs(dot(ray,inward)),0.,1.),2.);
    float border=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
    float stain=mix(.85,1.,smoothstep(.0,.062,border));
    vec3 daylight=(street*2.57+haze*(.611+Fresnel*.24))*stain;
    ALBEDO=mix(daylight,vec3(.027,.057,.093)+street*.113,twilight);
}
