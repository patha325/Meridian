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
uniform float passage;
uniform vec3 axis;
uniform bool ocean;
uniform float drift;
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
 // Faint dust lane and two stellar populations.
 float lane=exp(-abs(dot(d,normalize(vec3(.39,.84,.21))))*7.);
 float dust_field=noise2(d.xy*14.+d.z*5.);
 c+=vec3(.066,.081,.134)*lane*(.24+dust_field);
 // Nearby filaments break up the brighter core of the galactic lane.
 if(lane>.035 && transit<.55){
  vec2 field=vec2(dot(d,vec3(.91,-.36,-.21)),dot(d,vec3(.32,.89,.24)));
  float tendril=clouds(field*4.8+dust_field*.58);
  float veil=noise2(field*22.+tendril*4.);
  float grain=noise2(field*83.+veil);
  float depth=smoothstep(.035,.87,lane)*smoothstep(.28,.79,tendril+.12*grain);
  vec3 emission=mix(vec3(.068,.227,.36),vec3(.46,.19,.25),smoothstep(.37,.84,veil));
  c+=emission*depth*(.29+1.6*abs(veil-.52));
  c*=1.-.65*depth*smoothstep(.46,.79,grain*.25+veil*.74);
 }
 vec3 fine=floor(d*870.);
 float dot_star=hash(fine.xy+fine.z*vec2(23.,17.));
 c+=step(.994,dot_star)*mix(vec3(.14,.27,.54),vec3(.48,.36,.19),s);
 c+=sparkle(d,sunward,primary,sun_radius);
 if(system_id==0){
  vec3 binary=normalize(vec3(.57*cos(companion_phase),-.035,1.+.44*sin(companion_phase)));
  c+=sparkle(d,binary,vec3(1.,.57,.28),.002);
 }
 float t=sphere_hit(d,planet,1.);
 float m=sphere_hit(d,moon,giant?.094:.23);
 vec3 tilt=normalize(vec3(.31,1.,-.28));
 float limb=length(cross(d,planet))-1.;
 vec3 scatter=ocean?vec3(.13,.62,1.):mix(albedo,vec3(.55,.79,1.),.48);
 if(dot(d,planet)>0. && limb>0.){
  float arc=clamp(dot(normalize(d*dot(d,planet)-planet),sunward)+.23,.035,1.);
  c+=scatter*arc*(.54*exp(-limb*39.)+.58*exp(-limb*201.));
 }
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
   float belt=lat+.028*(a-.5)+.013*noise2(q*21.);
   float band=sin(72.*belt)+.48*sin(185.*belt+7.*a);
   surface=mix(albedo*.37,vec3(.98,.89,.73),smoothstep(-1.35,1.4,band));
   surface*=.64+.62*a+.12*noise2(q*86.);
   float den=dot(sunward,tilt);
   if(abs(den)>.001){
    float k=-dot(n,tilt)/den;
    float r=length(n+k*sunward);
    if(k>0. && r>1.24 && r<2.08 && abs(r-1.72)>.034) surface*=.56+.12*sin(153.*r);
   }
  }else{
   float terrain=clouds(q*13.+a*2.);
   float land=smoothstep(.57,.593,a*.68+terrain*.32);
   surface=albedo*(.48+.92*a);
   if(ocean){
    vec3 sea=mix(vec3(.012,.098,.225),vec3(.025,.69,.69),smoothstep(.31,.59,a*.68+terrain*.32));
    surface=mix(sea,mix(vec3(.11,.29,.22),vec3(.73,.64,.41),terrain),land);
    surface+=vec3(1.,.92,.76)*(1.-land)*pow(max(0.,dot(reflect(-sunward,n),-d)),84.)*.74;
   }
   vec2 weather=q*6.4+vec2(drift,.09*sin(drift));
   float field=clouds(weather+vec2(a,-terrain)*1.6);
   float cover=smoothstep(.49,.69,field+.076*sin(dot(n,tilt)*27.+a*8.));
   float vapor=cover*(.69+.38*noise2(weather*14.));
   // Project a short shadow away from the star as the sun drops.
   vec3 tangent=sunward-n*lighting;
   vec3 offset=tangent*cos(spin)+cross(tilt,tangent)*sin(spin)+tilt*dot(tilt,tangent)*(1.-cos(spin));
   vec2 shift=vec2(offset.x+.47*offset.z,offset.y+.28*offset.z)*.042/max(.25,lighting);
   float shadow=clouds(weather+shift+vec2(a,-terrain)*1.6);
   float shade=smoothstep(.48,.68,shadow+.076*sin(dot(n,tilt)*27.+a*8.));
   surface=mix(surface*(1.-.36*shade),vec3(.96,.98,1.),min(vapor,1.));
   if(ocean){
    float cities=step(.921,hash(floor(q*315.)))*land*smoothstep(.52,.68,terrain)*(1.-cover);
    surface+=vec3(1.,.62,.21)*cities*4.*(1.-smoothstep(-.23,-.02,lighting));
   }
  }
  float day=smoothstep(-.115,.86,lighting);
  c=surface*(.055+.97*sqrt(day))*mix(primary,vec3(1.),.54);
  float horizon=1.-clamp(dot(n,-d),0.,1.);
  if(ocean){
   float haze=smoothstep(-.16,.5,lighting)*(.038+.47*horizon*horizon);
   c=mix(c,scatter*.79,haze);
  }
  c+=scatter*(rim+.19*horizon*horizon)*(.042+.95*smoothstep(-.25,.78,lighting));
  c+=vec3(.68,.24,.085)*exp(-abs(lighting)*17.)*(.09+.39*rim);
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
  vec3 right=normalize(cross(axis,abs(axis.y)>.99?vec3(1.,0.,0.):vec3(0.,1.,0.)));
  vec2 screen=vec2(dot(d,right),dot(d,cross(right,axis)));
  float theta=atan(screen.y,screen.x);
  float r=length(screen);
  float ray=hash(vec2(floor(theta*310.),7.));
  float streak=fract(ray*17.+sqrt(r)*2.6-passage*5.);
  float veil=smoothstep(0.,.55,transit);
  vec3 speed=vec3(.008,.025,.077)+vec3(.09,.28,.46)*exp(-r*4.);
  speed+=mix(vec3(.14,.44,.98),vec3(.79,.94,1.),ray)*pow(streak,8.)*step(.69,ray)*smoothstep(.04,.41,r);
  speed+=vec3(.037,.135,.22)*pow(.5+.5*cos(theta*27.+r*3.),8.)*r;
  c=mix(c,speed,veil);
  c+=vec3(.22,.37,.45)*exp(-abs(passage-.88)*28.);
 }
 COLOR=c;
}
