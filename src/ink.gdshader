shader_type canvas_item;
render_mode unshaded;
uniform sampler2D ink : filter_linear, repeat_disable;
uniform vec3 sunlight = vec3(1.);
uniform float lamp;
uniform float wet;
uniform float contrast=1.;
varying vec4 tint;
void vertex(){
    tint=COLOR;
}
void fragment(){
    vec4 cell=texture(TEXTURE,UV);
    float id=floor(cell.a*255.+.5)-1.;
    if(id<0.) discard;
    vec2 p=fract(UV/TEXTURE_PIXEL_SIZE);
    vec2 origin=vec2(mod(id,16.),floor(id/16.));
    float stamp=texture(ink,(origin+clamp(p,vec2(.035),vec2(.965)))/vec2(16.,6.)).r;
    vec3 paint=mix(vec3(dot(cell.rgb,vec3(.27,.58,.15))),cell.rgb,.86);
    vec2 delta=(SCREEN_UV-vec2(.51,.48))*vec2(1.6,1.);
    float r=dot(delta,delta);
    vec3 light=sunlight+lamp*vec3(1.,.66,.31)*max(0.,1.-r*3.1);
    light*=1.-min(r*.48,.44);
    float value=mix(.57,1.76,stamp);
    vec3 color=paint*mix(1.,value,contrast)*light*tint.rgb;
    COLOR=vec4(color,tint.a);
}
