extends RefCounted

var lips=[]
var mouths=[]
var heads=[]
var hands=[]
var eyes=[]
var doors=[]
var lamps=[]
var monitors=[]
var open=0.
const OFFICE=14.8
const ACCENTS=[Color("c68a38"),Color("ba5141"),Color("167d92"),Color("496da5")]
const SKIN=[Color("c49370"),Color("8b513a"),Color("b47a5c"),Color("9d6044")]

func officer(g,pos):
 var idx=g.crew.size()
 var root=g.group(g,pos)
 g.crew.append(root)
 var cloth=Color("17344c")
 var trim=ACCENTS[idx]
 var skin=SKIN[idx]
 var body=g.group(root,Vector3(0,1.02,0))
 var jacket=preload("res://art/duty_jacket.glb").instantiate()
 body.add_child(jacket)
 var mesh=jacket.get_child(0)
 for slot in range(mesh.mesh.get_surface_count()):
  var fabric=mesh.mesh.surface_get_material(slot).resource_name
  if fabric in ["Department","Weave"]:
   var cloth_mat=ShaderMaterial.new()
   cloth_mat.shader=preload("res://tailoring.gdshader")
   cloth_mat.set_shader_parameter("dye",trim if fabric=="Department" else cloth)
   mesh.set_surface_override_material(slot,cloth_mat)
 g.drum(body,.418,.085,.179,skin)
 var head=g.group(body,Vector3(0,.6,-.035))
 heads.append(head)
 portrait(g,head,idx)
 for side in [-1,1]:
  g.oval(body,Vector3(.294*side,.058,-.084),Vector3(.151,.49,.174),cloth).rotation.x=.47
  g.oval(body,Vector3(.296*side,.20,-.009),Vector3(.155,.17,.176),trim)
  var elbow=g.group(body,Vector3(.293*side,-.111,-.202))
  hands.append(elbow)
  g.oval(elbow,Vector3(0,0,-.226),Vector3(.124,.132,.55),cloth)
  for n in range(2):
   g.ring(elbow,0,.068,.011,g.GOLD).rotation.x=PI/2
   elbow.get_child(-1).position.z=-.375-n*.045
  g.oval(elbow,Vector3(0,.018,-.53),Vector3(.117,.067,.18),skin)
  for finger in range(4):
   g.oval(elbow,Vector3((finger-1.5)*.028,.01,-.619),Vector3(.027,.041,.105),skin)
  g.oval(root,Vector3(side*.16,.66,-.28),Vector3(.24,.23,.7),cloth)
  g.oval(root,Vector3(side*.16,.38,-.54),Vector3(.22,.61,.215),cloth)
  g.oval(root,Vector3(side*.16,.116,-.61),Vector3(.225,.17,.39),g.INK)

 matte(root)

const HEADS=[preload("res://art/park.glb"),preload("res://art/vale.glb"),preload("res://art/sen.glb"),preload("res://art/idris.glb")]
var jaws=[]
var brows=[]
var pupils=[]

func portrait(g,head,idx):
 var face=HEADS[idx].instantiate()
 head.add_child(face)
 jaws.append(face.get_node("Sculpt"))
 brows.append([face.get_node("BrowL"),face.get_node("BrowR")])
 var lip=SKIN[idx].lerp(Color("8e3938"),.6)
 mouths.append(g.oval(head,Vector3(0,-.088,-.151),Vector3(.079,.005,.009),Color("391e22")))
 lips.append(g.oval(head,Vector3(0,-.094,-.15),Vector3(.075,.011,.013),lip))
 for side in [-1,1]:
  var upper=g.oval(head,Vector3(side*.018,-.084,-.15),Vector3(.045,.009,.012),lip.darkened(.13))
  upper.rotation.z=-side*.11
  upper.rotation.y=-side*.13
  var eye=g.group(head,Vector3(.056*side,.002,-.125))
  eye.rotation.y=-side*.43
  eyes.append(eye)
  g.oval(eye,Vector3.ZERO,Vector3(.056,.021,.017),Color("e1d3c4"))
  var pupil=g.group(eye,Vector3(0,.001,-.008))
  pupils.append(pupil)
  g.oval(pupil,Vector3.ZERO,Vector3(.021,.021,.007),Color("593829"))
  g.oval(pupil,Vector3(0,0,-.002),Vector3(.012,.014,.006),Color("17171b"))
  g.oval(pupil,Vector3(-.003,.003,-.005),Vector3.ONE*.0037,g.WHITE,true)
  for n in range(7):
   var f=(n-3)/3.
   var lash=g.oval(eye,Vector3(.026*f,.011-.009*f*f,-.005),Vector3(.012,.003,.006),Color("352320"))
   lash.rotation.z=-.56*f
  g.oval(head,Vector3(side*.151,-.025,.001),Vector3(.017,.041,.035),g.INK)
  g.oval(head,Vector3(side*.16,-.024,.001),Vector3(.006,.019,.016),g.ICE,true)

func matte(node):
 if node is MeshInstance3D and node.material_override is StandardMaterial3D:
  var mat=node.material_override
  if not mat.emission_enabled:
   mat=mat.duplicate()
   mat.roughness=.83
   mat.metallic=0.
   mat.metallic_specular=.18
   node.material_override=mat
 for child in node.get_children(): matte(child)

func label(g,parent,txt,p,sz):
 var n=Label3D.new()
 n.text=txt
 n.position=p
 n.pixel_size=sz
 n.font_size=42
 n.outline_size=0
 n.modulate=g.ICE
 parent.add_child(n)
 return n

func panel(g,display,idx,caption=""):
 var mesh=g.box(display,Vector3(0,0,.053),Vector3(2.29,.633,.015),g.INK)
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://panel.gdshader")
 mat.set_shader_parameter("station",float(idx))
 mesh.material_override=mat
 monitors.append(mat)
 label(g,display,caption if caption else ["HELM","TACTICAL","SCIENCE","OPERATIONS"][idx],Vector3(-.72,.23,.071),.00165)
 for side in [-1,1]:
  g.box(display,Vector3(side*1.168,0,0),Vector3(.035,.66,.11),g.GOLD)

func install(g):
 var deck=g.deck
 for n in range(3):
  var z=-4.92+n*.16
  g.box(deck,Vector3(0,3.83+n*.10,z),Vector3(10.65,.105,.17),g.INK if n==0 else (g.LIGHT if n==1 else g.WHITE),n==1)
 for side in [-1,1]:
  g.box(deck,Vector3(side*4.68,2.1,-5.24),Vector3(.08,3.2,.135),g.INK).rotation.z=side*-.22
  g.box(deck,Vector3(side*4.59,2.1,-5.18),Vector3(.023,3.2,.035),g.ICE,true).rotation.z=side*-.22
  var plinth=g.group(deck,Vector3(side*2.52,0,-2.16))
  g.drum(plinth,.021,1.61,.042,g.INK).scale.z=.88
  g.ring(plinth,.052,1.55,.018,g.ICE,true).scale.z=.88
  for i in range(6):
   g.box(deck,Vector3(side*.99,.019,3.04+i*.46),Vector3(.053,.018,.28),g.LIGHT,true)
  var lamp=OmniLight3D.new()
  lamp.position=Vector3(3.2*side,2.85,-1.7)
  lamp.light_color=g.ICE
  lamp.omni_range=5.
  lamp.light_energy=1.
  deck.add_child(lamp)
  lamps.append(lamp)
  g.box(deck,Vector3(1.43*side,1.63,9.16),Vector3(.23,3.26,2.8),g.INK)
  g.box(deck,Vector3(1.28*side,1.63,8.07),Vector3(.08,3.26,.12),g.LIGHT,true)
  g.box(deck,Vector3(1.27*side,.13,9.13),Vector3(.09,.06,2.7),g.ICE,true)
  var hatch=g.group(deck,Vector3(.65*side,1.52,8.3))
  doors.append(hatch)
  g.box(hatch,Vector3.ZERO,Vector3(1.3,3.04,.15),Color("51677a"))
  g.box(hatch,Vector3(-side*.53,0,0),Vector3(.028,2.82,.18),g.ICE,true)
  g.box(hatch,Vector3(0,.24,0),Vector3(1.29,.28,.18),g.INK)
 g.box(deck,Vector3(0,.51,-5.24),Vector3(10.69,.55,.49),g.WHITE)
 g.box(deck,Vector3(0,.83,-5.16),Vector3(10.45,.063,.17),g.ICE,true)
 g.box(deck,Vector3(0,0,9.37),Vector3(2.85,.022,2.28),g.FLOOR)
 g.box(deck,Vector3(0,3.6,9.1),Vector3(3.36,1.18,2.6),g.WHITE)
 g.box(deck,Vector3(0,3.39,7.79),Vector3(3.36,.5,.15),g.INK)
 label(g,deck,"01     /     READY ROOM",Vector3(0,3.38,7.69),.004).rotation.y=PI
 # Recessed overhead bays and edge lighting frame the forward glass.
 for side in [-1,1]:
  for n in range(6):
   var rib=g.group(deck,Vector3.ZERO)
   rib.rotation.y=side*(.91+n*.237)
   g.box(rib,Vector3(0,3.98,-7.41),Vector3(1.59,.48,.68),g.INK)
   g.box(rib,Vector3(0,3.74,-7.13),Vector3(1.29,.032,.136),g.ICE,true)
   g.box(rib,Vector3(0,.27,-7.82),Vector3(1.79,.043,.19),g.ICE,true)
  var pool=OmniLight3D.new()
  pool.position=Vector3(2.5*side,1.84,-2.62)
  pool.light_color=Color("72dafe")
  pool.light_energy=.34
  pool.omni_range=1.76
  deck.add_child(pool)
 for n in range(32):
  var strut=g.group(deck,Vector3.ZERO)
  strut.rotation.y=TAU*n/32
  g.box(strut,Vector3(0,4.44,5.25),Vector3(.09,.095,2.82),Color("63788c"))
  g.box(strut,Vector3(0,4.36,4.39),Vector3(.07,.04,.68),g.LIGHT,true)

func tick(g,dt):
 var t=g.elapsed
 var alarm=g.tactics.red if g.tactics.active else g.red
 for lamp in lamps:
  lamp.light_color=Color("ff361b") if alarm else g.ICE
  lamp.light_energy=2.8+1.4*sin(t*4.) if alarm else .78
 for mat in monitors: mat.set_shader_parameter("alarm",alarm)
 var c=g.camera.position
 var near=not g.outside and absf(c.x)<2. and absf(c.z-8.3)<2.55
 var previous=open
 open=move_toward(open,1. if near else 0.,dt*2.4)
 if previous==0 and open>0: g.sound.cue("door")
 for j in range(2): doors[j].position.x=(2*j-1)*(.65+1.32*smoothstep(0.,1.,open))
 for j in range(heads.size()):
  var h=heads[j]
  var facing=clampf(atan2(-c.x+g.crew[j].position.x,-c.z+g.crew[j].position.z),-1.05,1.05)
  var focused=g.conversation.speaker==[3,1,0,2][j]
  var voice=g.conversation.speech if focused else 0.
  if focused and g.conversation.screen.visible: facing=g.conversation.angle_for(h)
  var rounded=g.conversation.rounded if focused else 0.
  var lift=g.conversation.lift if focused else 0.
  var brow=.0014*sin(t*1.73+j)+.005*lift
  jaws[j].set_blend_shape_value(0,voice)
  mouths[j].scale=Vector3(.078-.029*rounded,.004+.014*voice,.01)
  mouths[j].position.y=-.088-.006*voice
  lips[j].position.y=-.094-.012*voice
  lips[j].scale.x=.077-.028*rounded
  h.rotation.y=lerp_angle(h.rotation.y,facing+.032*sin(t*1.43) if focused else .22*sin(.74*t+j*2),minf(1.,4.*dt))
  h.rotation.x=(.018 if focused else -.14)+.036*sin(1.4*t+j)+.025*voice
  h.rotation.z=.034*sin(t*.87+j)+lift*.028
  h.position.y=.604+.005*sin(1.85*t+j)
  var blink=absf(fmod(t+j*.72,3.54+j*.21)-.17)
  for k in range(2):
   brows[j][k].position.y=brow*(1. if k else .71)
   eyes[j*2+k].scale.y=.048+.952*smoothstep(.018,.114,blink)
   var gaze=sin(floor(t*.86+j)*37.)*(.002 if focused else .004)
   pupils[j*2+k].position.x=lerpf(pupils[j*2+k].position.x,gaze,minf(1.,dt*16.))
   var phase=t*(3.7+.3*j)+k*PI+j
   hands[j*2+k].rotation.x=.45+.075*maxf(0.,sin(phase))+.018*sin(phase*3.)
   hands[j*2+k].rotation.y=.11*sin(.4*phase)
