extends RefCounted

const ORDERS=["Hold","Wedge","Line abreast"]
const FACINGS=["Starboard","Port","Dorsal","Ventral","Fore","Aft"]
const SYSTEMS=["Weapons","Drive","Sensors"]
const STATS={
 "Cruiser":[120.,65.,19.,82.],
 "Escort":[85.,44.,23.,68.],
 "Survey":[80.,40.,12.,110.]
}
var order=0
var active=false
var attack=false
var red=false
var result=""
var units={}
var drones=[]
var target=0
var timer=0.
var saved={}
var effects=preload('res://effects.gd').new()
var arena:Node3D
var original
var previous_order=0
var repair=0.
var shake=0.

func begin(game):
 active=true
 original=game.ship
 previous_order=order
 order=1
 attack=false
 red=false
 result=""
 target=0
 timer=0.
 repair=0.
 shake=0.
 arena=game.group(game.space,Vector3.ZERO)
 game.buoy.hide()
 for i in range(game.fleet.size()):
  var v=game.fleet[i]
  effects.equip(game,arena,v)
  saved[v]=[v.transform,v.speed]
  v.transform=Transform3D(Basis.IDENTITY,[Vector3.ZERO,Vector3(17,2,-14),Vector3(-17,-2,-14)][i])
  v.speed=0.
  var stats=STATS[v.role]
  var faces=[]
  for j in range(6): faces.append(stats[1])
  units[v]={"hp":stats[0],"faces":faces,"systems":[100.,100.,100.],"cool":0.}
 for side in [-1,1]:
  var node=game.group(arena,Vector3(side*16,6,56))
  var hot=Color("ff5137")
  game.oval(node,Vector3.ZERO,Vector3(4,2.4,6),Color("394351"))
  game.oval(node,Vector3(0,0,-2.7),Vector3(1.7,1.3,1.),hot,true)
  for sign_x in [-1,1]:
   var wing=game.group(node,Vector3(sign_x*3.,.4,0))
   wing.rotation.z=.2*sign_x
   game.box(wing,Vector3.ZERO,Vector3(4,.55,2.2),Color("733746"))
   game.box(wing,Vector3(sign_x*1.7,0,-1),Vector3(.5,.8,4),hot,true)
  var marker=game.ring(node,0,6,.085,hot,true)
  marker.rotation.x=PI/2
  drones.append({"node":node,"marker":marker,"hp":315.,"cool":2. if side<0 else 3.,"side":side})
 game.select_ship(0)

func finish(game):
 active=false
 for v in game.fleet:
  v.transform=saved[v][0]
  v.show()
  v.damage.hide()
 order=previous_order
 game.buoy.show()
 effects.clear()
 arena.free()
 drones.clear()
 units.clear()
 game.select_ship(game.fleet.find(original))
 for v in game.fleet: v.speed=saved[v][1]
 saved.clear()
 shake=0.

func formation(game,dt):
 if order==0: return
 var lead=game.ship
 var side=-1
 for v in game.fleet:
  if v==lead or not v.visible: continue
  var offset=Vector3(18*side,2*side,-16 if order==1 else 0)
  var goal=lead.position+lead.basis*offset
  var rate=v.spec.speed*drive(v)
  v.position=v.position.move_toward(goal,rate*dt)
  v.basis=v.basis.slerp(lead.basis,minf(1.,v.spec.turn*dt)).orthonormalized()
  side+=2

func drive(v):
 return .25+.75*units[v].systems[1]/100. if active else 1.

func face(v,source):
 var d=v.to_local(source)
 var axis=d.abs().max_axis_index()
 return axis*2+int(d[axis]<0.)

func hit(v,source,damage):
 var u=units[v]
 var index=face(v,source)
 var leak=maxf(0.,damage-u.faces[index])
 u.faces[index]=maxf(0.,u.faces[index]-damage)
 u.hp=maxf(0.,u.hp-leak)
 var system=[2,2,2,1,0,1][index]
 u.systems[system]=maxf(0.,u.systems[system]-leak*2.)
 effects.impact(v,source,leak)
 if leak>0.: v.damage.show()
 if u.hp<=0.: v.hide()

func beam(game,a,b,color):
 var ray=game.box(arena,(a+b)*.5,Vector3(.19,.19,a.distance_to(b)),color,true)
 if a.distance_to(b)>.001:
  ray.look_at(b,Vector3.RIGHT if absf(a.direction_to(b).y)>.99 else Vector3.UP)
 var tween=ray.create_tween()
 tween.tween_property(ray,"scale",Vector3(.01,.01,1),.23)
 tween.tween_callback(ray.queue_free)

func next_target():
 for i in range(drones.size()):
  target=(target+1)%drones.size()
  if drones[target].hp>0: break

func weapon_range(v):
 return STATS[v.role][3]*(.45+.55*units[v].systems[2]/100.)

func fire(game,v):
 var u=units[v]
 var enemy=drones[target]
 if u.cool>0 or v.position.distance_to(enemy.node.position)>weapon_range(v): return
 u.cool=1.1 if red else 1.65
 var power=STATS[v.role][2]*(1.35 if red else .7)*(.25+.75*u.systems[0]/100.)
 enemy.hp=maxf(0.,enemy.hp-power)
 beam(game,v.position+v.basis.z*3.,enemy.node.position,Color("65edff"))
 if enemy.hp<=0:
  effects.burst(game,arena,enemy.node.position,1.)
  enemy.node.hide()
  next_target()
  if drones[target].hp<=0: result="Exercise complete   /   Both drones disabled"

func controls(game,key):
 if result: return
 match key:
  KEY_G: attack=not attack
  KEY_R: red=true
  KEY_Y: red=false
  KEY_B: next_target()
  KEY_X:
   if repair<=0.:
    var systems=units[game.ship].systems
    var i=systems.find(systems.min())
    if systems[i]<100.:
     var config={"":[45.,8.],"split":[35.,5.],"pair":[65.,10.]}[game.decks.rota]
     systems[i]=minf(100.,systems[i]+config[0])
     repair=config[1]
  KEY_F:
   var aim=game.ship.position.direction_to(drones[target].node.position)
   if aim.length_squared()>.1:
    game.ship.basis=Basis.looking_at(aim,Vector3.RIGHT if absf(aim.y)>.99 else Vector3.UP,true)

func tick(game,dt,trigger):
 effects.advance(dt)
 if result: return
 timer+=dt
 repair=maxf(0.,repair-dt)
 shake=maxf(0.,shake-dt)
 formation(game,dt)
 for v in game.fleet:
  if not v.visible: continue
  var u=units[v]
  u.cool=maxf(0.,u.cool-dt)
  for i in range(6):
   u.faces[i]=minf(STATS[v.role][1],u.faces[i]+dt*(1. if red else 4.))
  if (trigger if v==game.ship else attack): fire(game,v)
  if result:
   shake=0.
   return
 for drone in drones:
  if drone.hp<=0: continue
  drone.marker.visible=drone==drones[target]
  var node=drone.node
  var victim=game.ship
  for v in game.fleet:
   if v.visible and v.position.distance_to(node.position)<victim.position.distance_to(node.position): victim=v
  var offset=Vector3(drone.side*(22+10*sin(timer*.4)),9*sin(timer*.58+drone.side),38*cos(timer*.15))
  node.position=node.position.move_toward(victim.position+offset,8.*dt)
  drone.cool-=dt
  if drone.cool<=0 and node.position.distance_to(victim.position)<85:
   drone.cool=1.85
   beam(game,node.position,victim.position,Color("ff5733"))
   hit(victim,node.position,22.)
   if victim==game.ship:
    shake=.29
    if not victim.visible:
     var survivor=game.fleet.filter(func(v): return v.visible)
     if survivor.is_empty():
      result="Exercise failed   /   Squadron disabled"
      shake=0.
      return
     game.select_ship(game.fleet.find(survivor[0]))

func readout(v):
 if result: return result+"\nT    Restore patrol"
 var u=units[v]
 var enemy=drones[target]
 var dist=v.position.distance_to(enemy.node.position)
 var text="SIMULATION   /   "+("RED   •   Weapons" if red else "YELLOW   •   Shields")
 text+="\n%s    /    %s"%[ORDERS[order],"Focus fire" if attack else "Hold fire"]
 text+="\n\nDrone %d    %d HP    %d m   /   %d m range"%[target+1,ceil(enemy.hp),ceil(dist),weapon_range(v)]
 text+="\nHull  %d    •    Repair  %s"%[ceil(u.hp),"ready" if repair<=0 else "%ds"%ceil(repair)]
 for i in [4,5,0,1,2,3]:
  text+=("\n" if i%2==0 else "     ")+FACINGS[i]+"  "+str(ceil(u.faces[i]))
 text+="\n"
 for i in range(3): text+="\n%s    %d%%"%[SYSTEMS[i],u.systems[i]]
 for wing in units:
  if wing!=v: text+="\n%s   ·   "%wing.name+("Hull %d"%ceil(units[wing].hp) if wing.visible else "Disabled")
 return text+"\n\nC   Formation     G   Wing fire\nR / Y   Alert       X   Repair\nB   Target            F   Face target"
