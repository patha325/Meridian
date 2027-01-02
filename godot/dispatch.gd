extends RefCounted

var phase="offered"
var remaining=150.
var guild=0
var institute=0
var clock=0.
var freighters=[]
var casualty
var ribbon=Label.new()
var notice=""
var notice_time=0.

func setup(g):
 for n in range(2):
  var boat=g.group(g.space,Vector3.ZERO)
  g.box(boat,Vector3.ZERO,Vector3(2.6,2.,10.),g.WHITE)
  for side in [-1,1]:
   for k in range(4):
    g.box(boat,Vector3(side*2.,0,2*k-3),Vector3(1.7,2.4,1.8),Color("bf7b45") if n else Color("4a98a6"))
   g.box(boat,Vector3(side*1.,0,-5),Vector3(.66,.8,.44),g.ICE,true)
  freighters.append(boat)
 casualty=g.group(g.sector.roots[1],Vector3(0,7,93))
 g.oval(casualty,Vector3.ZERO,Vector3(6,4,12),g.WHITE)
 g.box(casualty,Vector3(0,.5,-2),Vector3(13,.8,4),g.INK)
 for side in [-1,1]:
  g.box(casualty,Vector3(side*5,1,-2),Vector3(2,2,7),g.WHITE)
  g.box(casualty,Vector3(side*5,1,-5.6),Vector3(1,1,.2),Color("ff513a"),true)
 g.ring(casualty,0,9,.12,g.GOLD,true).rotation.x=PI/2
 casualty.hide()
 g.hud.add_child(ribbon)
 ribbon.set_anchors_preset(Control.PRESET_CENTER_TOP)
 ribbon.offset_left=-315
 ribbon.offset_right=315
 ribbon.offset_top=74
 ribbon.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 ribbon.add_theme_font_size_override("font_size",17)
 var style=g.card()
 style.set_content_margin_all(11)
 ribbon.add_theme_stylebox_override("normal",style)
 ribbon.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ribbon.hide()

func tell(text):
 notice=text
 notice_time=5.

func summary():
 match phase:
  "offered": return "Linnet requests assistance at Cygnus Relay."
  "active": return "Linnet at Cygnus Relay. %d seconds until evacuation."%ceil(remaining)
  "rescued": return "Twelve rescued. Scan Skerry in Nacre for the source of the interference."
  "review": return "Skerry scan complete. The captain must decide who gets the warning."
  "public": return "The pilots have the warning. Freight traffic now avoids the plume."
  "lab": return "The Institute verified the warning. Its new filter extends field sensor range."
  "late": return "A tug evacuated the crew. Linnet and the sensor data were lost."
 return ""

func bulletin(g):
 var text=summary()
 var items=[]
 match phase:
  "offered":
   text+=" Twelve people are aboard. Take the call to start a 150-second rescue.\n\nSen   /   Their navigation array failed just as our six-second signal returned."
   items.append(["Accept and plot course","dispatch_accept"])
  "active":
   text+="\n\nAt Beacon Nine use V and H for helm. Press F to face Linnet, W to approach and E within sensor range."
   items.append(["Plot course to Cygnus Relay","dispatch_route"])
  "rescued":
   text+="\n\nSen   /   The crew heard the pulse through a cloud of ice. Use I to fly to Skerry, then E at the helm."
   items.append(["Plot course to Nacre","dispatch_route"])
  "review":
   text+="\n\nSen   /   Ice scatters the signal into a false heading. The Guild wants a warning now. The Institute wants time to validate a filter."
   items.append(["Warn the Guild  ·  faster freight","dispatch_public"])
   items.append(["Send to Institute  ·  improve sensors","dispatch_lab"])
  "public": text+="\n\nSen   /   I wanted another reading. But the pilots are already sharing safe headings."
  "lab": text+="\n\nSen   /   The filter works. The Guild is angry that we made them wait."
  "late": text+="\n\nSen   /   I am grateful the tug was there. We may never know what led them off course."
 text+="\n\nPilots’ Guild   %+d     /     Research Institute   %+d"%[guild,institute]
 items.append(["Return","dismiss"])
 g.page("THE FALSE HEADING",text,items)

func act(g,action):
 g.close_page()
 if action=="dispatch_accept" and phase=="offered": phase="active"
 if action in ["dispatch_accept","dispatch_route"]:
  var dest=1 if phase=="active" else 2
  if dest!=g.sector.current:
   g.atlas.target=dest
   g.atlas.open(g.sector.current)
  elif phase=="active" and not g.nav.at_port(g):
   g.nav.depart(g,g.stars.STARS[dest].home)
  elif not g.outside or not g.helm:
   if not g.outside: g.set_exterior(true)
   g.set_helm(true)
 elif phase=="review":
  if action=="dispatch_public":
   phase="public"
   guild+=2
   institute-=1
  elif action=="dispatch_lab":
   phase="lab"
   guild-=1
   institute+=2
   g.trust+=3
  apply_bonus(g)
  bulletin(g)

func apply_bonus(g):
 for ship in g.fleet:
  ship.spec=ship.TYPES[ship.role].duplicate()
  if phase=="lab": ship.spec.range*=1.25

func on_site(g):
 return phase=="active" and g.sector.current==1 and g.nav.at_port(g)

func interact(g,key):
 if on_site(g):
  var delta=casualty.global_position-g.ship.global_position
  if key==KEY_F:
   g.sector.inbound=false
   if delta.length()>.01: g.ship.basis=Basis.looking_at(delta,Vector3.RIGHT if absf(delta.normalized().y)>.99 else Vector3.UP,true)
  elif delta.length()<=g.ship.spec.range:
   phase="rescued"
   casualty.hide()
   g.ship.speed=0.
   g.sector.inbound=false
   guild+=1
   g.trust+=4
   tell("Twelve aboard    /    B   Read Sen’s report")
  return true
 if phase=="rescued" and g.sector.current==2 and g.stars.local==3 and key==KEY_E:
  phase="review"
  bulletin(g)
  return true
 return false

func tick(g,dt):
 var live=not g.dialogue.visible and not g.tactics.active
 if not live: dt=0.
 if phase=="active":
  remaining=maxf(0.,remaining-dt)
  if remaining<=0.:
   phase="late"
   guild-=1
   g.trust-=2
   tell("Relief tug on site    /    B   Read the report")
 casualty.visible=phase=="active"
 casualty.rotation.z=.35+sin(clock*.35)*.1
 var old=clock
 clock+=dt*(1.5 if phase=="public" else 1.)
 for n in range(2):
  var t=clock+18.*n
  var i=int(t/36.)%3
  var boat=freighters[n]
  var f=fmod(t,36.)/36.
  var p=Vector3(78,8+n*5,38)
  var dock=g.sector.BERTH+Vector3(16,3,0)
  var inbound=f<.5
  boat.visible=g.nav.at_port(g) and i==g.sector.current and not g.tactics.active
  boat.position=g.sector.roots[i].position+p.lerp(dock,1.-absf(2.*f-1.))
  boat.basis=Basis.looking_at(dock-p if inbound else p-dock,Vector3.UP,true)
  if inbound==false and floor((old+18.*n-18.)/36.)!=floor((t-18.)/36.):
   g.sector.stock[i]=mini(6,g.sector.stock[i]+1)
   g.sector.message(i,("Hearth" if n==0 else "Northwind")+"   /   Freight ashore. Next stop "+g.sector.NAMES[(i+1)%3]+".",6.)
 notice_time-=dt
 ribbon.visible=live and not g.chart.visible and not g.atlas.visible and g.nav.destination<0
 if notice_time>0: ribbon.text=notice
 elif g.decks.current:
  ribbon.text="F4   Lift    •    K   Bridge"+("    /    Linnet   %ds"%ceil(remaining) if phase=="active" else "")
 elif phase=="active":
  ribbon.text="LINNET   /   %ds     •     B   Dispatch"%ceil(remaining)
  if on_site(g) and g.helm:
   var d=g.ship.global_position.distance_to(casualty.global_position)
   ribbon.text+="     •     %d m     "%ceil(d)+("E   Rescue" if d<=g.ship.spec.range else "F   Face ship")
 elif phase=="rescued": ribbon.text="B   Dispatch    /    Nacre · Skerry    /    E   Scan at helm"
 elif phase=="review": ribbon.text="B   Review the Skerry scan"
 elif not g.outside: ribbon.text="F4   Lift   •   O   Crew   •   K   Ready room   •   B   Dispatch   •   F5 / F9   Save / Load"
 else: ribbon.hide()
