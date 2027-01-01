shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
void vertex(){
    VERTEX.y-=.026*(1.-pow(abs(UV.x-.5)*2.,2.));
}
void fragment(){
    vec2 p=UV*vec2(336.,42.);
    vec2 w=max(fwidth(p),vec2(.0001));
    vec2 line=abs(fract(p+.5)-.5);
    vec2 grid=1.-smoothstep(vec2(.034)-.5*min(w,vec2(1.)),vec2(.034)+.5*min(w,vec2(1.)),line);
    grid=mix(grid,vec2(.068),smoothstep(.4,1.,w));
    ALBEDO=vec3(.047,.034,.024);
    ALPHA=1.-(1.-grid.x)*(1.-grid.y);
    ROUGHNESS=.74;
}
