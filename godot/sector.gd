extends RefCounted

# A circuit supplies the next port. Local boats replenish its outbound stores.
const NAMES=["Port Iris","Cygnus Relay","Nacre"]
const PORTS=["Kepler Yard","Beacon Nine","Pelagos Lab"]
const GOODS=["coil packs","filter mesh","cultures"]
const JOBS=["Dock tugs and couriers","Ore cutters and patrols","Research skiffs and medics"]
const CALLS=[
 ["Atlas","June","Thistle","Oak","Skua","Daybreak","Tallis","Comet"],
 ["Cinder","Loam","Fossil","Ash","Sentinel"],
 ["Petrel","Ibis","Plover","Kite"]]
const COLORS=[Color("90ceff"),Color("ffb04e"),Color("58ffe1")]
const BERTH=Vector3(-34,4,68)
var current=2
var roots=[]
var traffic=[]
var stock=[2,1,1]
var received=[0,0,0]
var cargo=-1
var radio=["Yard control online.","Caution. Ore tow in lane two.","Research lane open."]
var hold=[0.,0.,0.]
var inbound=false
var panel=Label.new()
var sky:ShaderMaterial
var lamps=[]

func setup(g,material):
 sky=material
 g.hud.add_child(panel)
 panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
 panel.offset_left=-390
 panel.offset_right=-30
 panel.offset_top=65
 panel.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 panel.add_theme_stylebox_override("normal",g.card())
 panel.add_theme_font_size_override("font_size",17)
 panel.hide()
 for i in range(3):
  var root=g.group(g.space,Vector3.ZERO)
  roots.append(root)
  root.visible=i==current
  var port=g.group(root,BERTH)
  var light=COLORS[i]
  var steel=Color("657995")
  g.drum(port,0,3.8,24 if i==1 else 15,steel,.6)
  g.drum(port,6,5.,2.,g.WHITE)
  g.drum(port,7.2,4.6,.6,light)
  for level in range([3,1,2][i]):
   var y=3.-5.*level
   g.ring(port,y,12.,1.15,g.WHITE)
   g.ring(port,y+.5,13.,.16,light,true)
   for arm in range(4):
    var pivot=g.group(port,Vector3(0,y,0))
    pivot.rotation.y=arm*PI/2
    g.box(pivot,Vector3(6,0,0),Vector3(12,1,1.7),steel)
    g.box(pivot,Vector3(12,0,0),Vector3(3.2,3,4),g.WHITE)
    g.box(pivot,Vector3(13.65,0,0),Vector3(.1,1,3),light,true)
  var beacon=g.group(port,Vector3(0,10,0))
  lamps.append(beacon)
  beacon.hide()
  for j in range(3): g.ring(beacon,j*1.1,2+j,.16,light,true)
  if i==1:
   var rng=RandomNumberGenerator.new()
   rng.seed=817
   for j in range(54):
    var rock=g.group(root,Vector3(rng.randf_range(24,118),rng.randf_range(-18,17),rng.randf_range(61,131)))
    rock.rotation=Vector3(rng.randf(),rng.randf(),rng.randf())*PI
    var mesh=SphereMesh.new()
    mesh.radial_segments=7
    mesh.rings=4
    g.place(rock,mesh,Vector3.ZERO,Color("947665")).scale=Vector3(1.7,1.,1.3)*rng.randf_range(2,8)
  for j in range(CALLS[i].size()):
   var boat=g.group(root,Vector3.ZERO)
   var patrol=j==CALLS[i].size()-1
   g.oval(boat,Vector3.ZERO,Vector3(2.4,1.6,6),g.WHITE)
   g.box(boat,Vector3(0,.6,1.2),Vector3(1.7,.45,1.6),g.INK)
   for side in [-1,1]:
    if patrol:
     g.box(boat,Vector3(side*1.7,0,-.8),Vector3(2.5,.4,2.4),steel)
    else:
     for k in range(3):
      g.box(boat,Vector3(side*1.35,0,k*1.4-1.6),Vector3(1.35,1.5,1.24),[steel,Color("b0693a"),g.WHITE][i])
    g.box(boat,Vector3(side*1.2,0,-2.36),Vector3(.83,.57,.45),light,true)
   var dock=BERTH+Vector3(13,j*2.-6,-9)
   var site=Vector3(64,j*2.-6,88 if i==1 else 36)
   var path=[dock,Vector3(20,j*2.-6,27),site,Vector3(8,j*2.-6,79)]
   if patrol: path=[Vector3(-58,9,38),Vector3(52,8,19),Vector3(52,14,109),Vector3(-52,12,100)]
   var leg=j%4
   boat.position=path[leg].lerp(path[(leg+1)%4],.24 if j<4 else .72)
   traffic.append({"id":i,"call":CALLS[i][j],"boat":boat,"path":path,"leg":(leg+1)%4,"wait":0.,"speed":12. if patrol else 5.+j*.68,"patrol":patrol,"loaded":leg>=2})

func message(i,text,seconds=4.):
 if hold[i]>0. and seconds<=4.: return
 radio[i]=text
 hold[i]=seconds

func advance(dt,g=null):
 for i in range(3): hold[i]-=dt
 for t in traffic:
  if g and g.relief.blocked(g,t): continue
  if t.wait>0:
   t.wait-=dt
   continue
  var p=t.path[t.leg]
  var b=t.boat
  var i=t.id
  b.look_at(p,Vector3.UP,true)
  b.position=b.position.move_toward(p,t.speed*dt)
  if b.position!=p: continue
  if t.patrol:
   message(i,t.call+"   /   Sector %d clear. Continuing patrol."%(t.leg+1))
  elif t.leg==0:
   stock[i]=mini(6,stock[i]+1)
   t.loaded=false
   t.wait=5.
   message(i,t.call+"   /   "+GOODS[i].capitalize()+" unloaded at "+PORTS[i]+".")
  elif t.leg==2:
   t.loaded=true
   t.wait=4.
   message(i,t.call+"   /   Loaded "+GOODS[i]+". Returning to "+PORTS[i]+".")
  t.leg=(t.leg+1)%4

func hail(v,g=null):
 var best=null
 var dist=INF
 for t in traffic:
  if t.id!=current: continue
  var d=v.position.distance_to(roots[current].position+t.boat.position)
  if d<dist:
   best=t
   dist=d
 var reply="Patrolling the outer markers." if best.patrol else ("Carrying "+GOODS[current]+" to "+PORTS[current]+"." if best.loaded else "Empty hold. Out for another load.")
 if g and g.relief.blocked(g,best):
  reply="Diverting to assist." if best.patrol else "Drive offline. F8 for emergency channel."
 message(current,"%s   /   %d m   /   "%[best.call,dist]+reply,8.)

func manifest():
 if cargo>=0: return GOODS[cargo].capitalize()+" aboard for "+PORTS[(cargo+1)%3]
 if current>=3: return "Outside station network"
 return "%d lots of %s for %s"%[stock[current],GOODS[current],NAMES[(current+1)%3]]

func transfer(v):
 if v.position.distance_to(BERTH+roots[current].position)>26.:
  message(current,"Outside transfer range. Press P to approach.",8.)
 elif cargo<0:
  if stock[current]<=0:
   message(current,"Waiting for a local delivery.",8.)
   return
  cargo=current
  stock[current]-=1
  message(current,manifest()+". Press M to plot transit.",8.)
 elif (cargo+1)%3!=current:
  message(current,"Consigned to "+NAMES[(cargo+1)%3]+". Press M for routes.",8.)
 else:
  received[current]+=1
  lamps[current].show()
  if received[current]==1:
   for t in traffic:
    if t.id==current and (t.patrol if current==1 else not t.patrol):
     t.speed*=1.5
  var effect=["Clinic open. Couriers accelerated.","Beacon restored. Patrol accelerated.","Lab open. Skiffs accelerated."][current]
  if received[current]>1: effect="Reserves replenished. Thank you, Captain."
  elif received.min()>0: effect+=" Supply circuit complete."
  message(current,PORTS[current]+"   /   "+effect,10.)
  cargo=-1

func jump(g,i):
 if i==current or g.stars.distance(current,i)>g.atlas.RANGE_LY: return
 roots[current].hide()
 current=i
 sky.set_shader_parameter("system_id",i)
 g.nav.reset(g,g.stars.STARS[i].home)
 if i<3: message(i,"Welcome to "+PORTS[i]+". "+JOBS[i]+" on approach.",6.)
 if g.outside: g.set_helm(g.helm)

func pilot(v,dt):
 var delta=BERTH+roots[current].position-v.position
 if delta.length()<=21.:
  v.speed=0.
  inbound=false
  message(current,"Transfer link ready. Press L to exchange freight.",8.)
  return
 v.basis=Basis.looking_at(delta,Vector3.RIGHT if absf(delta.normalized().y)>.99 else Vector3.UP,true)
 v.speed=v.spec.speed
 v.position=v.position.move_toward(BERTH+roots[current].position,v.speed*dt)

func display(g):
 var local=g.nav.at_port(g)
 panel.visible=local and g.outside and g.helm and not g.tactics.active and not g.dialogue.visible
 roots[current].visible=(local or (current>=3 and g.stars.local==2 and g.nav.destination<0)) and not g.tactics.active
 g.buoy.visible=local and current==2 and not g.tactics.active
 if not panel.visible: return
 var d=g.ship.position.distance_to(BERTH+roots[current].position)
 panel.text=NAMES[current].to_upper()+"     /     %d contacts"%CALLS[current].size()
 panel.text+="\n"+PORTS[current]+"   ·   %d m"%ceil(d)+"\n"+manifest()
 panel.text+="\n\n"+radio[current]+"\n\nM   Routes     N   Hail nearest\n"
 panel.text+="P   Cancel approach" if inbound else ("L   Transfer freight" if d<=26 else "P   Approach port")
