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
uniform vec3 planet;
uniform vec3 moon;
uniform vec3 sunward;
uniform vec3 primary;
uniform vec3 albedo;
uniform float spin;
uniform float sun_radius;
uniform float companion_phase;
uniform float transit;
uniform bool flight;
uniform bool giant;

float sphere_hit(vec3 d,vec3 p,float r){
 float z=dot(d,p);
 vec3 closest=p-z*d;
 float h=r*r-dot(closest,closest);
 if(h<=0.0||z<0.) return 1e5;
 return z-sqrt(h);
}
vec3 sparkle(vec3 d,vec3 dir,vec3 tint,float r){
 float dist=length(d-dir);
 return tint*(1.9*(1.-smoothstep(r,r+.0018,dist))+.22*exp(-dist*26.)+.6*exp(-dist*150.));
}
void sky(){
 vec3 d=EYEDIR;
 if(!flight){d.xz=-d.xz;}
 vec3 cell=floor(d*480.);
 float s=hash(cell.xy+cell.z*vec2(17.,31.));
 vec3 c=vec3(.003,.011,.029)+vec3(.005,.033,.052)*noise2((d.xy+d.z*.5)*7.)+step(.998,s)*vec3(.65);
 c+=sparkle(d,sunward,primary,sun_radius);
 if(system_id==0){
  vec3 binary=normalize(vec3(.57*cos(companion_phase),-.035,1.+.44*sin(companion_phase)));
  c+=sparkle(d,binary,vec3(1.,.57,.28),.002);
 }
 float t=sphere_hit(d,planet,1.);
 float m=sphere_hit(d,moon,giant?.094:.23);
 vec3 tilt=normalize(vec3(.31,1.,-.28));
 float limb=length(cross(d,planet))-1.;
 if(dot(d,planet)>0.) c+=mix(albedo,vec3(.7,.92,1.),.43)*.45*exp(-abs(limb)*72.);
 if(t<1e4){
  vec3 n=normalize(d*t-planet);
  float lighting=dot(n,sunward);
  float rim=pow(1.-max(0.,dot(n,-d)),3.);
  vec3 u=n*cos(spin)+cross(tilt,n)*sin(spin)+tilt*dot(tilt,n)*(1.-cos(spin));
  vec2 q=vec2(u.x+.47*u.z,u.y+.28*u.z);
  float a=clouds(q*4.);
  vec3 surface;
  if(giant){
   float lat=dot(n,tilt);
   float band=sin(72.*lat+5.*a)+.43*sin(183.*lat+8.*a);
   surface=mix(albedo*.37,vec3(.98,.89,.73),smoothstep(-1.35,1.4,band));
   surface*=.74+.4*a;
  }else{
   float b=clouds(q*15.+a*2.);
   surface=albedo*(.48+.92*a);
   surface=mix(surface,vec3(.87,.94,.98),smoothstep(.46,.69,b+.15*sin(a*12.)));
  }
  c=surface*(.045+.97*smoothstep(-.09,.92,lighting))*primary;
  c+=mix(albedo,vec3(.66,.88,1.),.52)*rim*(.25+.8*max(0.,lighting));
 }
 if(m<t && m<1e4){
  vec3 n=normalize(m*d-moon);
  c=vec3(.78,.74,.66)*(.05+.9*max(0.,dot(n,sunward)))*(.4+clouds(n.xy*9.));
 }
 if(giant && abs(dot(d,tilt))>.0001){
  float k=dot(planet,tilt)/dot(d,tilt);
  float r=length(d*k-planet);
  if(k>0. && k<min(t,m) && r>1.24 && r<2.08 && abs(r-1.72)>.034){
   float shadow=sphere_hit(sunward,planet-d*k,1.)<1e4?.2:1.;
   float dust=.51+.19*sin(153.*r)+.13*sin(54.*r)+.1*sin(321.*r);
   c=mix(c,vec3(.88,.77,.61)*shadow,dust);
  }
 }
 if(transit>0.){
  float a=atan(d.y,d.x);
  float ray=hash(vec2(floor(a*360.),7.));
  float pulse=fract(ray*17.+length(d.xy)*1.6-transit*2.);
  c=mix(c,vec3(.012,.065,.16)+vec3(.28,.65,.95)*pow(pulse,9.)*step(.76,ray),smoothstep(0.,.42,transit));
 }
 COLOR=c;
}
