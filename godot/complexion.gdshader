shader_type spatial;
uniform vec3 pigment : source_color;
uniform bool hair;
varying vec3 p;
void vertex(){ p=VERTEX; }
float patch_weight(vec2 delta,vec2 size){
 vec2 uv=delta/size;
 return exp(-dot(uv,uv));
}
void fragment(){
 vec2 uv=vec2(abs(p.x),p.y);
 float front=1.-smoothstep(-.105,-.035,p.z);
 if(hair){
  float strand=atan(p.x,-p.z)*59.+p.y*41.+sin(p.y*44.+p.x*16.)*1.6;
  float fiber=sin(strand)*.16+sin(strand*3.1)*.08;
  ALBEDO=pigment*(.88+fiber*(1.-smoothstep(.4,2.,fwidth(strand))));
  ROUGHNESS=.52;
  SPECULAR=.22;
  RIM=.19;
 }else{
  float cheek=patch_weight(uv-vec2(.079,-.04),vec2(.039,.025));
  float socket=patch_weight(uv-vec2(.056,.006),vec2(.042,.022));
  float chin=patch_weight(uv-vec2(0.,-.109),vec2(.044,.009));
  float nose=patch_weight(uv-vec2(0.,-.044),vec2(.029,.013));
  vec3 blush=vec3(.11,-.095,-.08)*(cheek+.7*nose);
  ALBEDO=pigment*(vec3(1.)+front*(blush-.26*socket-.17*chin));
  ROUGHNESS=.68-.14*nose;
  SPECULAR=.26;
  RIM=.105;
 }
 RIM_TINT=.72;
}
