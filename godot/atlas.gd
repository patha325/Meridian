extends Control
# Rounded RA hours, Dec degrees and distances from OpenStax Astronomy 2e, Appendix I.
# Stellar mass, radius, temperature and all planetary systems are game estimates.
const DATA=[
 ["Proxima Centauri",14.+29./60.,-62.-40./60.,4.2,"M5.5 V",.122,.154,3000.],
 ["Barnard's Star",17.+57./60.,4.+42./60.,6.,"M4 V",.16,.19,3200.],
 ["Wolf 359",10.+56./60.,7.,7.8,"M6 V",.10,.14,2800.],
 ["Sirius A",6.+45./60.,-16.-42./60.,8.6,"A1 V",2.06,1.71,9850.]]
const RANGE_LY=8.5
const SOL=[-4.,0.,0.]
const CONTACT=["Echo anomaly","Derelict tug","Distress pod","Echo anomaly","Derelict tug"]
const FINDING=["A double reflection. The emitter is a survey probe.","The tug’s log records an evacuation. All hands escaped.","Two surveyors recovered. Sickbay reports both stable.","An ice plume scatters the primary’s light.","Recovered a chart of the original Iris expedition."]
const TEAL=Color("66e8d7")
const MUTED=Color("93b2ca")
const GOLD=Color("ffd383")
var model
var selected=3
var current=2
var yaw=.26
var pitch=-.34
var scale_map=1.
var route=[]
var scans={}
var records={}
var target=-1

func setup(g):
 model=g.stars
 for row in DATA+[['Wayfarer',0.,0.,0.,"K5 V",.68,.74,4430.]]:
  var i=model.STARS.size()
  var a=row[1]*PI/12.
  var d=deg_to_rad(row[2])
  var xyz=[SOL[0]+row[3]*cos(a)*cos(d),row[3]*sin(a)*cos(d),row[3]*sin(d)]
  var rng=RandomNumberGenerator.new()
  rng.seed=9300+i
  if i==7: xyz=[-16.,rng.randf_range(3.,5.),rng.randf_range(-3.,-2.)]
  var tint=Color("b1d6ff") if row[7]>6000 else Color("ffac76")
  model.STARS.append({"name":row[0],"xyz":xyz,"class":row[4],"mass":row[5],"radius":row[6],"temp":row[7],"home":2,"tint":tint})
  var worlds=[]
  var radii=[]
  var hours=[]
  var colors=[]
  for j in range(5):
   var axis=sqrt(model.luminosity(i))*pow(2.,j-2)*rng.randf_range(.91,1.09)
   worlds.append(["Survey "+str(j+1),axis,rng.randf_range(.01,.13),rng.randf_range(0,TAU),rng.randf_range(0,TAU)])
   radii.append(rng.randi_range(34000,76000) if j==4 else rng.randi_range(2400,7900))
   hours.append(rng.randi_range(9,65))
   colors.append(Color.from_hsv(rng.randf(),.57,.79))
  model.WORLDS.append(worlds)
  model.surveyed.append(false)
  g.nav.visited.append([])
  g.nav.RADII.append(radii)
  g.nav.HOURS.append(hours)
  g.nav.COLORS.append(colors)
  var root=g.group(g.space,Vector3.ZERO)
  g.sector.roots.append(root)
  root.hide()
  var item=g.group(root,Vector3(0,0,85))
  match CONTACT[i-3]:
   "Echo anomaly":
    for k in range(6):
     g.ring(item,0,4.+k*.52,.11,TEAL,true).rotation=Vector3(1.3,k*.55,0.)
   "Derelict tug":
    item.rotation=Vector3(.34,.8,-.52)
    g.box(item,Vector3.ZERO,Vector3(4,3,11),Color("896954"))
    for side in [-1,1]:
     g.box(item,Vector3(side*3,0,-1),Vector3(2,2,7),Color("455566"))
    g.box(item,Vector3(0,1.5,3),Vector3(3,.3,1),GOLD,true)
   "Distress pod":
    g.oval(item,Vector3.ZERO,Vector3(4,5,4),g.WHITE)
    g.ring(item,0,2.1,.3,Color("ff5627"),true)
    g.ring(item,0,5.,.1,GOLD,true).rotation.x=PI/2

func path(a,b):
 var dist=[]
 var prev=[]
 var pending=[]
 for k in range(model.STARS.size()):
  dist.append(0. if k==a else INF)
  prev.append(-1)
  pending.append(k)
 while not pending.is_empty():
  var u=pending[0]
  for k in pending:
   if dist[k]<dist[u]: u=k
  pending.erase(u)
  for v in pending:
   var edge=model.distance(u,v)
   if edge<=RANGE_LY and dist[u]+edge<dist[v]:
    dist[v]=dist[u]+edge
    prev[v]=u
 if dist[b]==INF: return []
 var out=[b]
 while out[0]!=a: out.push_front(prev[out[0]])
 return out

func open(i):
 current=i
 if target>=0: selected=target
 elif selected==current: selected=2 if i!=2 else 3
 route=path(current,selected)
 show()
 queue_redraw()

func handle(g,key):
 match key:
  KEY_ESCAPE,KEY_G: hide()
  KEY_LEFT,KEY_RIGHT:
   selected=posmod(selected+(1 if key==KEY_RIGHT else -1),model.STARS.size())
   target=-1
  KEY_A: yaw-=.15
  KEY_D: yaw+=.15
  KEY_W: pitch=minf(1.5,pitch+.12)
  KEY_S: pitch=maxf(-1.5,pitch-.12)
  KEY_UP: scale_map=minf(1.28,scale_map+.05)
  KEY_DOWN: scale_map=maxf(.55,scale_map-.05)
  KEY_HOME:
   selected=2
   target=-1
  KEY_ENTER,KEY_KP_ENTER:
   if route.size()>1:
    hide()
    target=selected if route.size()>2 else -1
    g.sector.jump(g,route[1])
    if not g.outside: g.set_exterior(true)
    g.set_helm(true)
    return
 route=path(current,selected)
 queue_redraw()

func scan_report(g):
 var i=g.sector.current
 var j=model.local
 if not scans.has(i*5+j): return "E   Analyse orbit"
 var temp=255.*pow(model.state(i,j).flux,.25)
 return "Survey filed    /    %d K equilibrium\nAssumed albedo 0.30    •    No greenhouse"%round(temp)

func readout(g):
 var i=g.sector.current
 var j=model.local
 if j!=2: return scan_report(g)
 if records.has(i): return records[i]
 var dist=g.ship.position.distance_to(g.sector.roots[i].get_child(0).global_position)
 return CONTACT[i-3]+"   /   %d m"%ceil(dist)+"\n"+("E   Investigate" if dist<=g.ship.spec.range else "F   Face contact    •    Scan within %d m"%g.ship.spec.range)

func interact(g,face_only):
 var i=g.sector.current
 var j=model.local
 if j==2:
  var item=g.sector.roots[i].get_child(0)
  if records.has(i): return
  var delta=item.global_position-g.ship.global_position
  if face_only:
   if delta.length()>.1: g.ship.basis=Basis.looking_at(delta,Vector3.RIGHT if absf(delta.normalized().y)>.99 else Vector3.UP,true)
   return
  if delta.length()>g.ship.spec.range: return
  g.ship.speed=0.
  records[i]=FINDING[i-3]
  if CONTACT[i-3]=="Distress pod": item.hide()
 elif face_only: return
 scans[i*5+j]=true
 model.WORLDS[i][j][0]=["Ember","Mica","Shoal","Veld","Crown"][j]+" "+str(i-2)

func label(x,y,t,sz=18,c=Color("f1f7ff")):
 draw_string(ThemeDB.fallback_font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func point(xyz):
 var v=Vector3(xyz[0]+6.,xyz[1]-1.,xyz[2]).rotated(Vector3.UP,yaw).rotated(Vector3.RIGHT,pitch)
 return Vector2(457,390)+Vector2(v.x,-v.y)*scale_map*32.

func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),Color("05121e"))
 draw_set_transform((size-Vector2(1440,810))*.5)
 var rng=RandomNumberGenerator.new()
 rng.seed=673
 for n in range(590):
  draw_circle(Vector2(rng.randf_range(25,880),rng.randf_range(90,710)),rng.randf_range(.35,1.3),Color("405b78"))
 for n in range(-10,11,2):
  draw_line(point([n-6,-8,0]),point([n-6,10,0]),Color("0d2639"),1.)
 for n in range(-8,11,2):
  draw_line(point([-16,n,0]),point([4,n,0]),Color("0d2639"),1.)
 var nodes=model.STARS
 for i in range(nodes.size()):
  var v=nodes[i].xyz
  var p=point(v)
  draw_line(p,point([v[0],v[1],0.]),Color("5485a6"),1.5)
  for j in range(i):
   if model.distance(i,j)<=RANGE_LY: draw_line(p,point(nodes[j].xyz),Color("20435b"),1.,true)
 var length_ly=0.
 for j in range(1,route.size()):
  var a=route[j-1]
  var b=route[j]
  length_ly+=model.distance(a,b)
  draw_line(point(nodes[a].xyz),point(nodes[b].xyz),TEAL,3.,true)
 var sol=point(SOL)
 draw_circle(sol,4,GOLD)
 var taken=[Rect2(sol-Vector2(7,7),Vector2(14,14))]
 for star in nodes: taken.append(Rect2(point(star.xyz)-Vector2(16,16),Vector2(32,32)))
 for i in range(nodes.size()):
  var p=point(nodes[i].xyz)
  var c=nodes[i].tint
  for r in range(18,6,-3): draw_circle(p,r,Color(c,.08))
  draw_circle(p,6,c)
  if i in [current,selected]: draw_arc(p,16,0,TAU,48,GOLD if i==current else TEAL,2.,true)
 for idx in range(nodes.size()+1):
  var ref=idx==nodes.size()
  var pos=sol if ref else point(nodes[idx].xyz)
  var caption="Sol" if ref else nodes[idx].name
  var w=ThemeDB.fallback_font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+10.
  var area=Rect2()
  for k in range(24):
   var dy=[-21,21,0,-46,46,-71,71,-96,96,-121,121,-146][k>>1]
   var x=pos.x+18 if k%2==0 else pos.x-w-18
   area=Rect2(x,pos.y+dy-12,w,24)
   if area.position.x<14 or area.end.x>892 or area.position.y<98 or area.end.y>724: continue
   if not taken.any(func(r): return r.intersects(area)): break
  taken.append(area)
  if area.get_center().distance_to(pos)>w*.5+30: draw_line(pos,area.get_center(),MUTED,1.)
  draw_rect(area,Color("061422ee"))
  label(area.position.x+5,area.position.y+18,caption,17,GOLD if ref else (TEAL if idx==selected else Color.WHITE))
 draw_rect(Rect2(903,40,486,666),Color("0c2336"))
 label(52,57,"M E R I D I A N     /     STELLAR NAVIGATION",19,TEAL)
 label(52,96,"Origin    •    "+nodes[current].name,22,GOLD)
 label(940,87,"DESTINATION     /     %02d"% (selected+1),17,TEAL)
 label(940,137,nodes[selected].name,32)
 label(940,178,nodes[selected]["class"]+"    /    "+("Catalogue star" if selected in [3,4,5,6] else "Fictional star"),18,MUTED)
 label(940,215,"%.2f ly direct     •     %.1f ly limit"%[model.distance(current,selected),RANGE_LY])
 label(940,269,"PLOTTED COURSE    /    %.2f ly"%length_ly,17,TEAL)
 for j in range(route.size()):
  var line=nodes[route[j]].name
  if j>0: line+="    ·    %.2f ly"%model.distance(route[j-1],route[j])
  label(940,311+36*j,line,19,GOLD if j==0 else Color.WHITE)
 label(940,508,"LOCAL INTELLIGENCE",16,TEAL)
 label(940,547,"Station network" if selected<3 else ("Contact resolved" if records.has(selected) else CONTACT[selected-3]),22)
 label(940,582,"All planetary systems are fictional.",17,MUTED)
 if selected in [3,4,5,6]: label(940,612,"%.1f ly from Sol    /    OpenStax"%DATA[selected-3][3],16,MUTED)
 label(940,660,"Enter    /    Jump to "+nodes[route[1]].name if route.size()>1 else "You are here",20,GOLD)
 label(52,764,"←  →   Select     WASD   Rotate     ↑  ↓   Zoom     Home   Nacre     Enter   Next jump     G / Esc   Close",19)
