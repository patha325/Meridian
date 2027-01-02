shader_type spatial;
render_mode unshaded;
uniform float station;
uniform bool alarm;
void fragment(){
 vec2 p=UV*vec2(3.6,1.);
 vec3 c=vec3(.004,.023,.047);
 vec3 cold=alarm ? vec3(1.,.14,.043) : vec3(.08,.81,1.);
 vec3 hot=vec3(1.,.58,.22);
 float t=TIME+station;
 vec2 grid=fract(p*vec2(12.,8.));
 c+=.07*cold*step(.96,max(grid.x,grid.y));
 vec2 a=p-vec2(1.72,.5);
 float d=length(a);
 if(d<.45){
  c+=cold*.64*step(.89,fract(d*9.));
  c+=cold*.32*pow(max(0.,cos(atan(a.y,a.x)-t)),14.);
  c+=hot*step(length(a-.25*vec2(cos(t),sin(t*1.4))),.034);
 }
 if(p.x<1.17 && p.y>.30){
  float n=floor(p.y*10.);
  c+=mix(cold,hot,step(7.,n))*step(.42,fract(p.y*10.))*step(p.x,.69+.39*sin(n*12.+.8*t))*.76;
 }
 if(p.x>2.26 && p.x<3.51){
  float v=.41+.15*sin(11.*p.x+t)+.095*cos(23.*p.x-t*3.);
  c+=cold*step(abs(p.y-v),.029);
  c+=hot*step(.79,p.y)*step(.3,fract(p.x*11.+floor(t)));
 }
 ALBEDO=c;
}
