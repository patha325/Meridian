shader_type spatial;
uniform vec3 dye : source_color;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 vec2 cloth=vec2(local.x+.6*local.z,local.y);
 vec2 thread=vec2(cloth.x+cloth.y,cloth.y-cloth.x)*920.;
 float weave=sin(thread.x)*sin(thread.y)*(1.-smoothstep(.6,3.,length(fwidth(thread))));
 ALBEDO=dye*(.98+.105*weave);
 ROUGHNESS=.74+.08*weave;
 METALLIC=0.;
 SPECULAR=.24;
 RIM=.16;
 RIM_TINT=.55;
}
