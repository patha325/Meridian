shader_type spatial;
varying vec3 surface_pos;
void vertex(){ surface_pos=VERTEX; }
void fragment(){
 vec2 p=surface_pos.xz;
 float r=length(p);
 float angle=atan(p.y,p.x)*.15915494+.5;
 float panel=floor(r*.82);
 float segment=angle*(8.+panel*4.)+.5*mod(panel,2.);
 float brush=sin(r*550.)*sin(r*213.);
 vec2 cuts=abs(fract(vec2(segment,r*.82))-.5);
 vec2 width=max(fwidth(vec2(segment,r*.82)),vec2(.0001));
 vec2 groove=smoothstep(vec2(.493)-width,vec2(.498),cuts);
 float join=max(groove.x,groove.y);
 float inlay=1.-smoothstep(.0,.02,abs(fract(r*.82)-.04));
 vec3 base=mix(vec3(.12,.176,.24),vec3(.19,.254,.32),mod(floor(segment)+panel,2.)*.33);
 base+=vec3(.013*brush*(1.-smoothstep(.005,.03,fwidth(r))));
 if(abs(p.x)<.84 && p.y>2.) base*=.69;
 ALBEDO=base*(1.-.52*join)+inlay*vec3(.064,.077,.083);
 METALLIC=.32;
 ROUGHNESS=.39+.23*join;
}
