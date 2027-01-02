extends RefCounted

const NAMES=["Bridge","Engineering","Sickbay","Observation lounge"]
const NUMBERS=["01","07","04","02"]
const TEAL=Color("43e0dc")
const STEEL=Color("25384d")
const WOOD=Color("92543b")
var rooms=[]
var riders=[]
var motors=[]
var lamps=[]
var current=0
var reports=0
var rota=""
var announced=""
var clock=0.
var previous
var previous_yaw
var previous_pitch

func build(g):
 for i in range(1,4):
  var room=g.group(g,Vector3.ZERO)
  rooms.append(room)
  room.hide()
  var accent=[g.ICE,g.ICE,TEAL,g.GOLD][i]
  var base=WOOD if i==3 else STEEL
  g.box(room,Vector3(0,-.11,0),Vector3(12,.22,12),base)
  g.box(room,Vector3(0,4.52,0),Vector3(12,.24,12),g.WHITE)
  g.box(room,Vector3(0,2.2,5.9),Vector3(12,4.4,.2),g.INK)
  if i!=3: g.box(room,Vector3(0,2.2,-5.9),Vector3(12,4.4,.2),base)
  for sign_x in [-1,1]:
   g.box(room,Vector3(5.9*sign_x,2.2,0),Vector3(.2,4.4,12),g.WHITE)
   for k in range(6):
    var z=-5.+2.*k
    g.box(room,Vector3(5.69*sign_x,2.2,z),Vector3(.25,4.4,.14),base)
    g.box(room,Vector3(5.53*sign_x,2.2,z),Vector3(.07,2.55,.058),accent,true)
    g.box(room,Vector3(3.55*sign_x,4.31,z),Vector3(4.5,.18,.14),base)
   g.box(room,Vector3(1.48*sign_x,.013,0),Vector3(.025,.02,11.8),accent,true)
   g.box(room,Vector3(2.28*sign_x,4.24,0),Vector3(.18,.09,11.9),g.LIGHT,true)
   var lamp=OmniLight3D.new()
   lamp.position=Vector3(sign_x*2.7,3.55,-1.3)
   lamp.omni_range=7.
   room.add_child(lamp)
   lamps.append(lamp)
   var console=g.group(room,Vector3(3.38*sign_x,0,-1.42))
   g.box(console,Vector3(0,.52,0),Vector3(1.95,1.04,.71),base)
   g.box(console,Vector3(0,1.03,0),Vector3(2.42,.09,.96),g.WHITE)
   var screen=g.group(console,Vector3(0,1.37,-.28))
   screen.rotation.x=-.26
   g.box(screen,Vector3.ZERO,Vector3(2.4,.69,.1),g.INK)
   g.interior.panel(g,screen,i,["","REACTOR","VITALS","ORBIT"][i])
   rider(g,room,i,sign_x)
  g.box(room,Vector3(0,3.85,-5.6),Vector3(11.6,1.12,.4),g.INK)
  g.box(room,Vector3(0,3.31,-5.34),Vector3(11.6,.035,.06),accent,true)
  g.interior.label(g,room,NUMBERS[i]+"    /    "+NAMES[i].to_upper(),Vector3(0,3.85,-5.32),.012)
  if i==1:
   var core=g.group(room,Vector3(0,0,-3.15))
   g.drum(core,2.19,.67,4.38,g.INK)
   for n in range(16):
    var ring=g.ring(core,.24+n*.26,.72,.084,g.ICE,true)
    motors.append(ring)
   for n in range(8):
    var a=TAU*n/8.
    g.box(core,Vector3(.84*cos(a),2.18,.84*sin(a)),Vector3(.12,4.36,.12),STEEL)
   for y in [.24,4.12]:
    g.drum(core,y,1.18,.48,g.WHITE)
    g.ring(core,y,1.18,.035,g.GOLD,true)
   g.ring(core,.034,1.75,.026,g.ICE,true)
  elif i==2:
   for side in [-1,1]:
    var bed=g.group(room,Vector3(2.68*side,0,-3.94))
    g.box(bed,Vector3(0,.49,0),Vector3(2.6,.98,.89),g.INK)
    g.box(bed,Vector3(0,1,0),Vector3(3.45,.18,1.32),g.WHITE)
    g.oval(bed,Vector3(side*1.14,1.16,0),Vector3(.76,.27,1.1),TEAL)
    for x in [.68,.82]:
     var scan=g.ring(bed,1.13,.91,.042,TEAL,true)
     scan.rotation.z=PI/2
     scan.position.x=x*side
   for size in [Vector3(.32,1.22,.1),Vector3(1.22,.32,.1)]:
    g.box(room,Vector3(0,2.25,-5.54),size,TEAL,true)
  else:
   var table=g.group(room,Vector3(0,0,-3.49))
   g.drum(table,.46,.36,.92,g.INK)
   g.drum(table,.96,1.6,.12,WOOD)
   g.ring(table,.99,1.59,.025,g.GOLD,true)
   g.oval(table,Vector3(0,1.66,0),Vector3.ONE*.62,g.ICE,true)
   for n in range(3):
    g.ring(table,1.66,.57+n*.26,.012,g.GOLD,true).rotation.x=.22*n
   for side in [-1,1]:
    g.box(table,Vector3(side*2.17,.43,0),Vector3(.95,.86,2.7),Color("465b76"))
    g.box(table,Vector3(side*2.58,.95,0),Vector3(.22,.91,2.7),g.WHITE)

func rider(g,room,i,side):
 var root=g.group(room,Vector3.ZERO)
 var cloth=Color("1c3149")
 var trim=[g.ICE,g.GOLD,TEAL,Color("be6558")][i]
 var skin=Color("ae7156") if side==1 else Color("deaa87")
 g.oval(root,Vector3(0,1.12,0),Vector3(.53,.8,.39),cloth)
 g.oval(root,Vector3(0,1.31,0),Vector3(.61,.24,.416),trim)
 g.oval(root,Vector3(0,1.63,0),Vector3(.36,.45,.4),skin)
 g.oval(root,Vector3(0,1.74,.026),Vector3(.39,.29,.41),Color("241e27"))
 var limbs=[]
 for s in [-1,1]:
  g.oval(root,Vector3(s*.078,1.64,-.183),Vector3(.047,.031,.024),g.INK)
  var leg=g.group(root,Vector3(.132*s,.84,0))
  g.oval(leg,Vector3(0,-.38,0),Vector3(.223,.87,.23),cloth)
  g.oval(leg,Vector3(0,-.75,-.064),Vector3(.23,.18,.36),g.INK)
  var arm=g.group(root,Vector3(.285*s,1.34,0))
  g.oval(arm,Vector3(0,-.24,0),Vector3(.17,.65,.19),cloth)
  g.oval(arm,Vector3(0,-.58,0),Vector3(.13,.21,.15),skin)
  limbs.append([leg,arm])
 riders.append([root,limbs,side])

func animate(g,dt):
 clock+=dt
 var urgent=g.red or (g.tactics.active and g.tactics.red)
 for light in lamps:
  light.light_color=Color("ff4528") if urgent else g.LIGHT
  light.light_energy=2.3+sin(clock*5.) if urgent else 1.15
 if current==0: return
 if current==1:
  for n in range(motors.size()):
   motors[n].scale.y=1.+.65*sin(clock*5.-n*.54)
 var u=fmod(clock,48.)
 var f=clampf(fmod(u,24.)/6.,0.,1.)
 var blend=smoothstep(0.,1.,f)
 var stride=sin(PI*f)
 for j in range(2):
  var actor=riders[(current-1)*2+j]
  var side=actor[2]*(1 if u<24. else -1)
  var root=actor[0]
  root.position=Vector3(3.38*side*(1.-2.*blend),.032*stride*absf(sin(clock*8.)), -.46+stride*(1.12+.55*actor[2]))
  root.rotation.y=side*1.57*minf(1.,stride*3.)
  for k in range(2):
   var swing=(2*k-1)*.52*sin(clock*8.)*stride
   actor[1][k][0].rotation.x=swing
   actor[1][k][1].rotation.x=-swing+.96*(1.-stride)

func lift(g):
 g.page("SHIP LIFT",status(g),[["01   Bridge","lift0"],["07   Engineering","lift1"],["04   Sickbay","lift2"],["02   Observation lounge","lift3"]])

func travel(g,dest):
 g.close_page()
 if dest==current: return
 if current==0:
  if g.watch.entered: g.watch.toggle_room()
  previous=g.camera.transform
  previous_pitch=g.pitch
  previous_yaw=g.yaw
 else: rooms[current-1].hide()
 current=dest
 g.deck.visible=current==0
 if current:
  rooms[current-1].show()
  g.camera.position=Vector3(0,1.76,4.45)
  g.pitch=-.04
  g.yaw=0.
  g.camera.rotation=Vector3(g.pitch,0,0)
 else:
  g.camera.transform=previous
  g.pitch=previous_pitch
  g.yaw=previous_yaw
 g.sound.cue("door")
 animate(g,0.)

func move(g,dt):
 var d=Vector3(g.key_axis(KEY_D,KEY_A),0,g.key_axis(KEY_S,KEY_W)).normalized().rotated(Vector3.UP,g.yaw)
 var p=g.camera.position+d*minf(dt,.05)*3.3
 p.x=clampf(p.x,-5.16,5.16)
 p.z=clampf(p.z,-.48,5.28)
 if absf(p.x)>1.7: p.z=maxf(.28,p.z)
 g.camera.position=p
 g.camera.rotation=Vector3(g.pitch,g.yaw,0)
 g.title.text="  MERIDIAN    /    "+NUMBERS[current]+"    "+NAMES[current].to_upper()
 g.prompt.text="E   SECOND WATCH     /     F4   LIFT     /     K   BRIDGE"

func status(g):
 if rota!="": return "Second Watch   /   "+("Split shifts. Repairs restore 35 every 5 seconds." if rota=="split" else "Paired shifts. Repairs restore 65 every 10 seconds.")
 if reports==3: return "Second Watch   /   Both reports are in. Meet Park in the observation lounge."
 return "Second Watch   /   "+("Engineering report filed." if reports&1 else "Visit Engineering.")+" "+("Medical report filed." if reports&2 else "Visit Sickbay.")+" Press E on each deck."

func invite(g):
 if g.outside or g.dialogue.visible or g.dispatch.notice_time>0 or g.tactics.active or g.dispatch.phase=="active" or rota!="": return
 var event="rescue" if g.dispatch.phase in ["rescued","review","public","lab"] else ("drill" if g.watch.drills else "start")
 if announced==event or (event=="start" and clock<9.): return
 announced=event
 var line={"start":"Idris   /   Captain, we need a relief watch. F4 for decks.","rescue":"Park   /   Linnet’s crew are safe. Ours need a break. F4","drill":"Vale   /   We won, but the repair team is exhausted. F4"}
 g.dispatch.tell(line[event])
 g.sound.cue("confirm")

func consult(g):
 if rota!="":
  g.page("SECOND WATCH",status(g),[["Dismiss","dismiss"]])
  return
 if current==1:
  reports|=1
  g.page("IDRIS   /   ENGINEERING","Both drive specialists are on the same watch. Together they can rebuild a relay in one pass. When they sleep, a junior has to wake them both.",[["File report and open lift","lift_menu"],["Stay","dismiss"]])
 elif current==2:
  reports|=2
  g.page("SICKBAY   /   NIGHT ROUNDS","I found our youngest fitter asleep in a pressure suit. Split the specialists across shifts and a senior will always be on call. Each repair will be smaller.",[["File report and open lift","lift_menu"],["Stay","dismiss"]])
 elif reports!=3: lift(g)
 else:
  g.page("PARK   /   SECOND WATCH","Idris wants the pair together. The night crew want a mentor. Which roster shall I post for future drills? This decision is final for this campaign.",[["Split shifts   /   35 repair every 5 s   ·   Park +4","rota_split"],["Paired shifts   /   65 repair every 10 s   ·   Idris +4","rota_pair"],["Decide later","dismiss"]])

func act(g,action):
 if action=="lift_menu": lift(g)
 elif action.begins_with("lift"): travel(g,action.right(1).to_int())
 elif reports==3 and current==3 and rota=="":
  rota=action.trim_prefix("rota_")
  g.watch.standing[2 if rota=="split" else 1]+=4
  consult(g)

func check(g):
 var path="user://roster-%s.tmp"%Time.get_ticks_usec()
 var before=g.camera.transform
 var standing=g.watch.standing.duplicate()
 g.press_key(KEY_F4)
 g.choose(3)
 g.press_key(KEY_E)
 if reports!=0 or g.choice_list.size()!=4: return false
 g.choose(1)
 if current!=1 or g.deck.visible or not rooms[0].visible: return false
 clock=0.
 animate(g,0.)
 var start=riders[0][0].position.x
 animate(g,6.)
 if riders[0][0].position.x*start>=0.: return false
 g.press_key(KEY_E)
 g.choose(0)
 g.choose(2)
 g.press_key(KEY_E)
 g.choose(0)
 g.choose(3)
 if reports!=3 or current!=3: return false
 for j in range(2):
  g.press_key(KEY_E)
  g.choose(j)
  g.close_page()
  g.press_key(KEY_K)
  if current!=0 or not g.deck.visible or not g.camera.transform.is_equal_approx(before): return false
  if g.watch.standing[2-j]!=standing[2-j]+4: return false
  g.tactics.begin(g)
  var unit=g.tactics.units[g.ship]
  g.tactics.hit(g.ship,g.ship.position+Vector3.FORWARD,70.)
  if not g.ship.damage.visible: return false
  unit.systems[1]=0.
  g.tactics.controls(g,KEY_X)
  if unit.systems[1]!=[35.,65.][j] or g.tactics.repair!=[5.,10.][j]: return false
  g.tactics.finish(g)
  if g.ship.damage.visible: return false
  if not g.checkpoint.write(g,path): return false
  rota=""
  reports=0
  if not g.checkpoint.resume(g,path) or reports!=3 or rota!=["split","pair"][j]: return false
  rota=""
  g.watch.standing=standing.duplicate()
  if j==0:
   before=g.camera.transform
   travel(g,3)
 reports=0
 for suffix in ["",".bak"]: DirAccess.remove_absolute(path+suffix)
 print("Decks: lift, relief, roster and repairs passed")
 return true
