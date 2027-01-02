shader_type sky;
uniform int system_id = 2;
float hash(vec2 p){
 vec3 a=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
 a+=dot(a,a.yzx+33.33);
 return fract((a.x+a.y)*a.z);
}
float noise2(vec2 p){
 vec2 a=floor(p), t=fract(p);
 t=t*t*(3.-2.*t);
 return mix(mix(hash(a),hash(a+vec2(1,0)),t.x),mix(hash(a+vec2(0,1)),hash(a+vec2(1,1)),t.x),t.y);
}
float clouds(vec2 p){
 float s=0.,w=.52;
 for(int i=0;i<6;i++){
  s+=noise2(p)*w;
  p=mat2(vec2(1.7,-1.2),vec2(1.2,1.7))*p+2.6;
  w*=.5;
 }
 return s;
}
void sky(){
 vec3 d=EYEDIR;
 if(system_id==0){ d=vec3(d.x,d.y,-d.z); }
 if(system_id==1){ d=vec3(-d.x,d.y,-d.z); }
 // Sample a fixed sky in all flight directions. Project the planet only
 // once, with the stereographic pole behind the viewer at bridge start.
 vec3 cell=floor(d*480.);
 float s=hash(cell.xy+cell.z*vec2(17.,31.));
 vec3 c=vec3(.003,.011,.029)+vec3(.005,.033,.052)*noise2((d.xy+d.z*.5)*7.)+step(.998,s)*vec3(.65);
 if(d.z<.8){
 vec2 p=2.*d.xy/(1.-d.z);
 vec2 m=(p-vec2(.445,.132))/.043;
 if(length(m)<1.){
  float lit=dot(vec3(m,sqrt(1.-dot(m,m))),normalize(vec3(-.84,.5,-.4)));
  c=vec3(.009,.02,.036)+vec3(.73,.85,.98)*max(lit,0.)*(.65+.35*noise2(m*19.));
 }
 vec2 v=p-vec2(-.28,-2.3);
 float h=length(v)-2.36;
 if(h<0.){
  vec2 q=vec2(p.x*5.+TIME*.008,sqrt(-h)*9.);
  float a=clouds(q),b=clouds(q*3.1+vec2(3.*a,a));
  c=mix(vec3(.005,.048,.12),vec3(.018,.45,.53),smoothstep(.26,.67,a));
  c=mix(c,vec3(.85,.96,1.),smoothstep(.53,.73,b+.07*sin(q.y+6.*a)));
  c*=clamp(.84-.57*p.x,.14,1.);
 }
 c+=vec3(.21,.76,1.)*exp(-abs(h)*73.)+vec3(.045,.15,.23)*exp(-abs(h)*20.);
 }
 if(system_id==1){ c=c.bgr*vec3(1.,.86,.66); }
 if(system_id==0){ c=vec3(c.r*.91+c.b*.26,c.g*.79,c.b*1.1); }
 COLOR=c;
}
