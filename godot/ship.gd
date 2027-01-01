extends Node3D
# Hull coordinates: bow +Z, dorsal +Y, nacelle centres above the saucer.
const PEARL=Color("dfded5")
const EDGE=Color("9faeb9")
const INK=Color("122539")
const BRASS=Color("c69d60")
const PLASMA=Color("269aff")
const LAMP=Color("ffd491")
var builder
var collectors=[]
var dome: Node3D

# Each section gives longitudinal position, half beam, keel, and crown.
func shell(parent,sections,colour):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var count=64
 for i in range(sections.size()-1):
  for j in range(count):
   for k in [0,2,1,2,3,1]:
    var row=sections[i+(k>>1)]
    var a=TAU*(j+(k&1))/count
    st.add_vertex(Vector3(cos(a)*row[1],lerpf(row[2],row[3],.5+.5*sin(a)),row[0]))
 st.index()
 st.generate_normals()
 var hull=builder.place(parent,st.commit(),Vector3.ZERO,colour)
 hull.material_override=hull.material_override.duplicate()
 hull.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
 return hull

func band(parent,y,r,w,c,lit=false):
 var b=builder.ring(parent,y,r,w,c,lit)
 b.scale.z=.82
 return b

func face(parent,p,r,w,c,lit=false):
 var b=builder.ring(parent,0,r,w,c,lit)
 b.rotation.x=PI/2
 b.position=p

func construct(root):
 builder=root
 var s=root.group(self,Vector3(0,.82,2.4))
 root.oval(s,Vector3.ZERO,Vector3(9.6,1.05,7.88),PEARL)
 root.drum(s,0,4.64,.20,INK).scale.z=.82
 for r in [1.4,2.35,3.8,4.22,4.54]:
  band(s,.525*sqrt(1.0-pow(r/4.8,2)),r,.022,BRASS if r>4 else EDGE)
 for i in range(120):
  if i%6==0: continue
  var a=TAU*i/120
  root.box(s,Vector3(4.79*cos(a),0,3.935*sin(a)),Vector3(.048,.06,.105),LAMP if i%4 else PLASMA,true).rotation.y=-a
 root.drum(s,.51,1.62,.28,PEARL,.78).scale.z=.82
 root.drum(s,.67,1.23,.115,INK).scale.z=.82
 band(s,.735,1.21,.026,BRASS)
 for i in range(24):
  var a=TAU*i/24
  root.oval(s,Vector3(1.23*cos(a),.68,1.01*sin(a)),Vector3(.076,.046,.078),LAMP,true)
 dome=root.oval(s,Vector3(0,.74,0),Vector3(2.42,.51,1.99),PEARL)
 var nameplate=Label3D.new()
 nameplate.text="M E R I D I A N"
 nameplate.font_size=68
 nameplate.pixel_size=.005
 nameplate.modulate=INK
 nameplate.outline_size=0
 nameplate.rotation.x=-1.39
 nameplate.position=Vector3(0,.49,2.04)
 s.add_child(nameplate)
 # Swept neck and scalloped lower aft profile.
 root.box(self,Vector3(0,-.09,.9),Vector3(1.36,1.92,1.74),PEARL).rotation.x=.42
 shell(self,[[-5.7,0,-.92,-.92],[-5.54,.48,-1.12,-.70],[-4,.81,-1.22,-.43],[-2.65,.94,-1.34,-.32],[-1.42,1.05,-1.84,-.25],[0,1.26,-2.36,-.24],[1.94,1.2,-2.37,-.31],[2.65,.89,-2.19,-.49],[2.7,0,-1.34,-1.34]],PEARL)
 var dish=Vector3(0,-1.34,2.68)
 root.oval(self,dish,Vector3(1.78,1.72,.35),INK)
 for i in range(6):
  face(self,dish+Vector3(0,0,.2-i*.012),.12+i*.123,.014,PLASMA,true)
 face(self,dish,.854,.044,BRASS)
 root.oval(self,dish+Vector3(0,0,.21),Vector3(.27,.27,.15),Color("bcfaff"),true)
 for sign_x in [-1,1]:
  var a=Vector3(.55*sign_x,-.89,-1.63)
  var b=Vector3(5.36*sign_x,2.48,-3.04)
  var pylon=root.group(self,(a+b)*.5)
  pylon.basis=Basis(Quaternion(Vector3.UP,(b-a).normalized()))
  root.box(pylon,Vector3.ZERO,Vector3(.27,a.distance_to(b),1.08),PEARL)
  root.box(pylon,Vector3(0,0,.55),Vector3(.19,a.distance_to(b),.035),BRASS)
  var pod=root.group(self,Vector3(sign_x*5.36,2.48,-3.45))
  shell(pod,[[-4.7,0,0,0],[-4.56,.29,-.29,.29],[-3.4,.42,-.42,.42],[1.75,.58,-.58,.58],[3.69,.62,-.62,.62],[4.0,.55,-.55,.55],[4.01,0,0,0]],PEARL)
  for z in [2.67,3.67,3.98]:
   face(pod,Vector3(0,0,z),.61 if z<3.8 else .55,.032,BRASS if z>3 else EDGE)
  var cap=root.oval(pod,Vector3(0,0,4.02),Vector3(1.05,1.05,.6),Color("fa3510"),true)
  collectors.append(cap)
  face(pod,Vector3(0,0,4.26),.31,.025,Color("ff8714"),true)
  for d in [-1,1]:
   var strip=root.group(pod,Vector3(.51*d,0,-.49))
   strip.rotation.y=.041*d
   root.box(strip,Vector3.ZERO,Vector3(.105,.32,5.84),INK)
   root.box(strip,Vector3(.058*d,0,0),Vector3(.032,.119,5.55),PLASMA,true)
  root.oval(pod,Vector3(0,0,-4.57),Vector3(.49,.49,.28),PLASMA,true)
