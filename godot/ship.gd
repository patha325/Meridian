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
var damage: Node3D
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

# Shared fittings keep new classes compatible with the same flight controls.
const TYPES={
 "Cruiser": { "size":1.0, "beam":1., "span":5.36, "lift":2.48, "engine":1., "speed":16., "turn":.85, "range":22. },
 "Escort": { "size":.69, "beam":.71, "span":3.92, "lift":1.72, "engine":.69, "speed":27., "turn":1.45, "range":16. },
 "Survey": { "size":.83, "beam":1.18, "span":6.24, "lift":2.84, "engine":.83, "speed":13., "turn":1., "range":48. }
}
var spec: Dictionary
var role: String
var speed:=0.0

func steer(dt:float,axes:Vector3,throttle:float,brake:bool,drive:float=1.):
 var step=axes.limit_length()*spec.turn*dt
 basis=(basis*Basis.from_euler(step)).orthonormalized()
 if brake:
  speed=move_toward(speed,0.,dt*spec.speed*2.)
 else:
  speed=clampf(speed+throttle*dt*spec.speed*.7,-spec.speed*.4,spec.speed)
 speed=clampf(speed,-spec.speed*.4*drive,spec.speed*drive)
 position+=basis.z*speed*dt

func construct(root,registry:String,kind:String):
 name=registry
 role=kind
 spec=TYPES[kind]
 var model=root.group(self,Vector3.ZERO)
 model.scale=Vector3.ONE*spec.size
 builder=root
 var s=root.group(model,Vector3(0,.82,2.4))
 s.scale.x=spec.beam
 var saucer=root.oval(s,Vector3.ZERO,Vector3(9.6,1.05,7.88),PEARL)
 saucer.mesh.radial_segments=96
 saucer.mesh.rings=40
 var tiles=ShaderMaterial.new()
 tiles.shader=preload("res://hull.gdshader")
 saucer.material_override=tiles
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
 var stripe={"Cruiser":BRASS,"Survey":Color("197a8d"),"Escort":Color("a03d31")}[kind]
 for j in range(1 if kind=="Cruiser" else 2):
  var radius=3.12+j*.23
  band(s,.525*sqrt(1.-pow(radius/4.8,2)),radius,.057,stripe)
 damage=root.group(s,Vector3.ZERO)
 damage.hide()
 for side in [-1,1]:
  var scar=root.group(damage,Vector3(2.38*side,.405,-1.47))
  scar.rotation.z=-side*.072
  root.oval(scar,Vector3.ZERO,Vector3(1.48,.13,.69),INK)
  for n in range(5):
   root.box(scar,Vector3(.18*n-.36,.063,.078*sin(n*3.9)),Vector3(.24,.049,.075),Color("ff682e"),true).rotation.y=.41*sin(n)
 # Recessed observation gallery and paired navigation lamps.
 band(s,.706,1.17,.029,LAMP,true)
 for side in [-1,1]:
  var lamp=Color("f23c29") if side>0 else Color("4cffa4")
  root.oval(s,Vector3(side*4.79,.019,0),Vector3(.124,.105,.23),lamp,true)
  for n in range(8):
   var a=.4+n*.32
   var x=side*3.97*sin(a)
   var z=3.25*cos(a)
   var hatch=root.group(s,Vector3(x,.311,z))
   hatch.rotation.y=a*side
   root.box(hatch,Vector3.ZERO,Vector3(.23,.046,.16),EDGE)
   root.box(hatch,Vector3(0,.026,0),Vector3(.153,.013,.047),INK)
 var nameplate=Label3D.new()
 nameplate.text=registry.to_upper()
 nameplate.font_size=68
 nameplate.pixel_size=.005
 nameplate.modulate=INK
 nameplate.outline_size=0
 nameplate.rotation.x=-1.39
 nameplate.position=Vector3(0,.49,2.04)
 s.add_child(nameplate)
 # Swept neck and scalloped lower aft profile.
 root.box(model,Vector3(0,-.09,.9),Vector3(1.36,1.92,1.74),PEARL).rotation.x=.42
 shell(model,[[-5.7,0,-.92,-.92],[-5.54,.48,-1.12,-.70],[-4,.81,-1.22,-.43],[-2.65,.94,-1.34,-.32],[-1.42,1.05,-1.84,-.25],[0,1.26,-2.36,-.24],[1.94,1.2,-2.37,-.31],[2.65,.89,-2.19,-.49],[2.7,0,-1.34,-1.34]],PEARL)
 var hangar=preload("res://art/hangar.glb").instantiate()
 model.add_child(hangar)
 hangar.position=Vector3(0,-.89,-5.18)
 hangar.scale.x=spec.beam
 var dish=Vector3(0,-1.34,2.68)
 root.oval(model,dish,Vector3(1.78,1.72,.35),INK)
 for i in range(6):
  face(model,dish+Vector3(0,0,.2-i*.012),.12+i*.123,.014,PLASMA,true)
 face(model,dish,.854,.044,BRASS)
 root.oval(model,dish+Vector3(0,0,.21),Vector3(.27,.27,.15),Color("bcfaff"),true)
 for sign_x in [-1,1]:
  var a=Vector3(.55*sign_x,-.89,-1.63)
  var b=Vector3(spec.span*sign_x,spec.lift,-3.04)
  for n in range(11):
   var z=-3.6+n*.52
   var x=.82+.4*smoothstep(-3.,.4,z)
   root.box(model,Vector3(sign_x*x,-.91,z),Vector3(.09,.069,.17),LAMP if n%3 else PLASMA,true)
  var pylon=root.group(model,(a+b)*.5)
  pylon.basis=Basis(Quaternion(Vector3.UP,(b-a).normalized()))
  # Cross sections narrow through the span, then flare into a nacelle saddle.
  var span=a.distance_to(b)
  var spar=root.group(pylon,Vector3.ZERO)
  spar.rotation.x=-PI/2
  shell(spar,[[-.52*span,.28,-.77,1.04],[-.38*span,.245,-.61,.87],[-.14*span,.159,-.53,.61],[.22*span,.13,-.46,.44],[.39*span,.18,-.56,.53],[.5*span,.25,-.72,.79]],PEARL)
  for side in [-1,1]:
   root.box(pylon,Vector3(.151*side,-.06*span,.04),Vector3(.032,.59*span,.17),INK)
   for k in range(5):
    root.box(pylon,Vector3(.172*side,(k*.076-.15)*span,.04),Vector3(.017,.048*span,.065),PLASMA,true)
  root.oval(model,b,Vector3(.93,.88,2.14),EDGE)
  var pod=root.group(model,Vector3(sign_x*spec.span,spec.lift,-3.45))
  pod.scale.z=spec.engine
  shell(pod,[[-4.7,0,0,0],[-4.56,.29,-.29,.29],[-3.4,.42,-.42,.42],[1.75,.58,-.58,.58],[3.69,.62,-.62,.62],[4.0,.55,-.55,.55],[4.01,0,0,0]],PEARL)
  for n in range(9):
   var z=-3.+n*.56
   face(pod,Vector3(0,0,z),.44+n*.018,.021,EDGE)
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
  # Layered exhaust vanes frame a luminous core. Scale along the engine axis.
  for n in range(4):
   face(pod,Vector3(0,0,-4.03-.17*n),.39-.034*n,.038,INK if n%2==0 else EDGE)
  face(pod,Vector3(0,0,-4.58),.25,.035,PLASMA,true)
  var nozzle=root.oval(pod,Vector3(0,0,-4.84),Vector3(.38,.38,.24),Color("8cfaff"),true)
  drive_lights.append(nozzle)
  for d in [-1,1]:
   for k in range(10):
    root.box(pod,Vector3(d*(.488+.015*k),0,-2.83+k*.48),Vector3(.064,.285,.038),EDGE)
  for n in range(3):
   root.box(model,Vector3(sign_x*(.115+n*.178),-.76,-5.42+n*.14),Vector3(.2,.084,.085),Color("ff6638"),true)

  if kind=="Escort":
   # Short paired outboard impulse housings.
   var rail=root.group(model,Vector3(sign_x*1.95,.68,-.58))
   root.box(rail,Vector3.ZERO,Vector3(.88,.52,3.8),EDGE)
   root.box(rail,Vector3(0,0,-1.92),Vector3(.69,.24,.05),Color("ff6435"),true)
 if kind=="Survey":
  # Aft interferometer stays below the engine sightline.
  root.box(model,Vector3(0,.1,-4),Vector3(.42,2.,.57),EDGE)
  root.box(model,Vector3(0,1.08,-4),Vector3(7.6,.34,.72),PEARL)
  for i in range(-8,9):
   root.box(model,Vector3(i*.42,1.08,-4.38),Vector3(.32,.17,.06),PLASMA,true)
  root.oval(model,Vector3(0,1.08,-4),Vector3(2.3,.75,2.3),INK)
  band(model,1.27,1.,.045,PLASMA,true).position.z=-4

var drive_lights=[]
func drive_glow(transit):
 var power=maxf(transit,absf(speed)/spec.speed)
 for nozzle in drive_lights:
  nozzle.scale.z=.24+power*.78+transit*3.4
  nozzle.position.z=-4.62-.32*nozzle.scale.z
