shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled;
uniform vec3 strike;
uniform float age=0.;
uniform float breach=0.;
varying vec3 shell;
void vertex(){shell=normalize(VERTEX);}
void fragment(){
 float dist=length(shell-strike);
 float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
 float pulse=exp(-abs(dist-age*1.85)*18.);
 float inner=exp(-dist*3.6)*(1.-age);
 float wave=exp(-abs(dist-age*1.23)*30.);
 vec3 cells=abs(fract(shell*13.)-.5);
 float mesh=smoothstep(.43,.50,max(cells.x,max(cells.y,cells.z)));
 vec3 tone=mix(vec3(.045,.55,1.),vec3(1.,.26,.04),breach);
 ALBEDO=tone+vec3(.55,.45,.32)*(pulse+inner);
 ALPHA=(1.-smoothstep(.15,1.,age))*clamp(.17*edge+.53*pulse+.27*wave+inner*(1.55+mesh)+.082*mesh,0.,.94);
}
