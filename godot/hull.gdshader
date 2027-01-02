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
 vec3 hull=mix(vec3(.46,.52,.62),vec3(.79,.81,.82),tile);
 float seam=smoothstep(.41,.5,abs(fract(r*22.)-.5));
 float spoke=smoothstep(.46,.5,abs(fract(sector*32.)-.5));
 float aa=1.-smoothstep(.005,.037,fwidth(r));
 hull*=1.-aa*(.24*seam+.22*spoke);
 // Stagger the plate joints and fade their contrast at distance.
 float columns=max(12.,row*5.);
 float joint=abs(fract(sector*columns+.5*mod(row,2.))-.5);
 float edging=smoothstep(.43,.49,joint);
 float resolution=1.-smoothstep(.08,.57,fwidth(sector)*columns+fwidth(r)*42.);
 hull=mix(vec3(.64,.678,.726),hull,resolution+.25*(1.-resolution));
 hull*=1.-.24*edging*resolution;
 float port=fract(sector*48.);
 if(r>.389 && r<.405 && port>.21 && port<.79){
  hull=vec3(.055,.085,.12);
  float slit=step(.24,fract(port*7.));
  EMISSION=mix(vec3(.97,.72,.44),vec3(.33,.73,1.),step(.5,fract(sector*12.)))*slit*.76;
 }
 float bays=fract(sector*24.);
 if(r>.327 && r<.353 && bays>.17 && bays<.74){
  hull=mix(hull,vec3(.082,.137,.19),.82);
  if(bays<.63 && fract(bays*8.)>.43) EMISSION=vec3(.28,.65,.95);
 }
 if(r>.455 && r<.469) hull=vec3(.36,.43,.48);
 if(r>.476 && r<.48) hull=vec3(.71,.49,.21);
 if(abs(local.y)<.076){
  hull=vec3(.05,.095,.15);
  if(fract(sector*138.)>.46 && abs(local.y)<.042 && fract(sector*23.)>.1){
   EMISSION=vec3(.96,.75,.45);
  }
 }
 ALBEDO=hull;
 ROUGHNESS=.34+.21*tile;
 METALLIC=.23;
}
