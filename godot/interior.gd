extends RefCounted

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
 var hair=[Color("17171d"),Color("502d23"),Color("302222"),Color("1c1c20")][idx]
 var body=g.group(root,Vector3(0,1.02,0))
 g.oval(body,Vector3.ZERO,Vector3(.58,.88,.4),cloth)
 g.oval(body,Vector3(0,.222,0),Vector3(.69,.265,.405),trim)
 g.drum(body,.355,.17,.1,cloth,.89)
 g.ring(body,.406,.149,.009,g.GOLD)
 g.box(body,Vector3(.16,.233,-.19),Vector3(.087,.025,.02),g.LIGHT,true)
 g.drum(body,.44,.103,.15,skin)
 var head=g.group(body,Vector3(0,.6,-.035))
 heads.append(head)
 g.oval(head,Vector3.ZERO,Vector3(.355,.443,.39),skin)
 g.oval(head,Vector3(0,-.076,-.049),Vector3(.287,.254,.30),skin)
 g.oval(head,Vector3(0,-.028,-.195),Vector3(.048,.078,.057),skin)
 g.oval(head,Vector3(0,-.112,-.183),Vector3(.10,.017,.017),skin.darkened(.41))
 g.oval(head,Vector3(0,.103,.037),Vector3(.381,.31,.405),hair)
 g.oval(head,Vector3(0,.02,.113),Vector3(.32,.276,.23),hair)
 if idx==2:
  for i in range(7):
   var a=TAU*i/7.
   g.oval(head,Vector3(.064*cos(a),.045+.063*sin(a),.237),Vector3(.139,.15,.15),hair.lightened(.018*i))
 if idx==1: g.oval(head,Vector3(0,.132,.09),Vector3(.425,.35,.386),hair)
 if idx==3: g.oval(head,Vector3(0,-.127,-.044),Vector3(.301,.194,.314),hair)
 for side in [-1,1]:
  g.oval(head,Vector3(.165*side,-.013,.003),Vector3(.061,.108,.055),skin)
  var eye=g.group(head,Vector3(.072*side,.011,-.181))
  eyes.append(eye)
  g.oval(eye,Vector3.ZERO,Vector3(.064,.029,.016),Color("ebdbca"))
  g.oval(eye,Vector3(0,0,-.008),Vector3(.022,.025,.009),g.INK)
  g.oval(head,Vector3(.069*side,.053,-.179),Vector3(.083,.017,.021),hair).rotation.z=.12*side
  g.oval(head,Vector3(.173*side,-.022,.026),Vector3(.035,.07,.07),g.INK)
  g.oval(head,Vector3(.19*side,-.022,.026),Vector3(.012,.025,.025),g.ICE,true)
  g.oval(body,Vector3(.294*side,.058,-.084),Vector3(.175,.49,.20),cloth).rotation.x=.47
  g.oval(body,Vector3(.296*side,.20,-.009),Vector3(.18,.19,.211),trim)
  var elbow=g.group(body,Vector3(.293*side,-.111,-.202))
  hands.append(elbow)
  g.oval(elbow,Vector3(0,0,-.226),Vector3(.151,.167,.56),cloth)
  for n in range(2):
   g.ring(elbow,0,.068,.011,g.GOLD).rotation.x=PI/2
   elbow.get_child(-1).position.z=-.375-n*.045
  g.oval(elbow,Vector3(0,.018,-.53),Vector3(.131,.091,.204),skin)
  for finger in range(4):
   g.oval(elbow,Vector3((finger-1.5)*.028,.01,-.619),Vector3(.027,.041,.105),skin)
  g.oval(root,Vector3(side*.16,.66,-.28),Vector3(.24,.23,.7),cloth)
  g.oval(root,Vector3(side*.16,.38,-.54),Vector3(.22,.61,.215),cloth)
  g.oval(root,Vector3(side*.16,.116,-.61),Vector3(.225,.17,.39),g.INK)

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
  var focused=g.dialogue.visible and g.watch.speaker==[3,1,0,2][j]
  h.rotation.y=lerp_angle(h.rotation.y,facing if focused else .22*sin(.74*t+j*2),minf(1.,4.*dt))
  h.rotation.x=-.14+.055*sin(1.4*t+j)
  h.position.y=.6+.008*sin(1.85*t+j)
  for k in range(2):
   eyes[j*2+k].scale.y=.08 if fmod(t+j*.72,3.8)<.115 else 1.
   var phase=t*(3.7+.3*j)+k*PI+j
   hands[j*2+k].rotation.x=.45+.075*maxf(0.,sin(phase))+.018*sin(phase*3.)
   hands[j*2+k].rotation.y=.11*sin(.4*phase)
