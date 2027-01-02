shader_type spatial;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 vec2 plane=local.xz;
 float r=length(plane);
 float sector=atan(plane.y,plane.x)*.15915494+.5;
 float row=floor(r*42.);
 vec2 id=vec2(floor(sector*max(8.,row*5.)),row);
 float tile=fract(sin(dot(id,vec2(12.9898,78.233)))*43758.);
 vec3 hull=mix(vec3(.64,.69,.74),vec3(.91,.91,.86),tile);
 float seam=smoothstep(.41,.5,abs(fract(r*22.)-.5));
 float spoke=smoothstep(.46,.5,abs(fract(sector*32.)-.5));
 hull*=1.-.19*seam-.20*spoke;
 if(r>.455 && r<.469) hull=vec3(.36,.43,.48);
 if(r>.476 && r<.48) hull=vec3(.71,.49,.21);
 if(abs(local.y)<.076){
  hull=vec3(.05,.095,.15);
  if(fract(sector*138.)>.46 && abs(local.y)<.042 && fract(sector*23.)>.1){
   EMISSION=vec3(.96,.75,.45);
  }
 }
 ALBEDO=hull;
 ROUGHNESS=.43;
 METALLIC=.23;
}
