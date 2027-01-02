shader_type canvas_item;
render_mode unshaded;
uniform vec2 cell = vec2(0.);
uniform float push;
uniform float aspect = .82;
void fragment(){
 // Preserve the eye line on wide displays. Pad inside the atlas seams.
 vec2 p=UV;
 p.x=(p.x-.5)*min(1.,aspect)+.5;
 p.y*=min(1.,1./aspect);
 p=mix(p,vec2(.5,.32),push);
 vec2 coord=(cell+mix(vec2(.005),vec2(.995),p))*.5;
 vec3 photo=texture(TEXTURE,coord).rgb;
 float shade=.74*smoothstep(.66,1.,UV.y)+.27*smoothstep(.82,1.,UV.x);
 photo=mix(photo,vec3(.014,.047,.09),shade);
 COLOR=vec4(photo,1.);
}
