extends Control
const NAMES=["Alina Sen","Mara Vale","Samir Idris","Jun Park"]
const ROLES=["Science","Tactical","Operations","Helm"]
const VOICES=["Curious and precise. Separate evidence from interpretation.","Direct and protective. Discuss exposure and shield arcs.","Pragmatic and warm. Consider crews, supplies and the Guild.","Calm and concise. Think in routes, distances and escape options."]
const COMMANDS=["red alert","yellow alert","focus fire","hold fire","switch target","repair","wedge","line abreast","hold position","end drill"]
var game
var room=Node3D.new()
var speaker=0
var policy=""
var standing=[50,50,50]
var drills=0
var active=false
var firing=false
var reply=""
var order=LineEdit.new()
var entered=false

func setup(g):
 game=g
 g.hud.add_child(self)
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 hide()
 add_child(order)
 order.placeholder_text="Type an order and press Enter"
 order.max_length=48
 order.position=Vector2(475,646)
 order.custom_minimum_size=Vector2(490,48)
 order.text_submitted.connect(execute)
 g.deck.add_child(room)
 room.position.z=g.interior.OFFICE
 room.rotation.y=PI
 # Observation office, desk and a brass orrery.
 var walnut=Color("805037")
 var dark=Color("182d41")
 g.box(room,Vector3(0,-.12,0),Vector3(10,.24,10),dark)
 g.box(room,Vector3(0,4.2,0),Vector3(10,.28,10),g.WHITE)
 for side in [-1,1]:
  g.box(room,Vector3(side*3.13,2,4.8),Vector3(3.76,4.2,.3),walnut)
 for side in [-1,1]:
  g.box(room,Vector3(4.8*side,2,0),Vector3(.34,4.2,10),dark)
  g.box(room,Vector3(4.35*side,2,-4.7),Vector3(1.,4.2,.3),walnut)
  g.box(room,Vector3(3.88*side,2,-4.5),Vector3(.06,4.2,.12),g.LIGHT,true)
  for j in range(4):
   g.box(room,Vector3(4.42*side,1.+j*.65,0),Vector3(.58,.08,6),walnut)
   for k in range(6):
    g.box(room,Vector3(4.43*side,1.3+j*.65,-2.6+k*.24+j*.82),Vector3(.34,.49,.19),[g.WHITE,g.GOLD,Color("3d717d")][(j+k)%3])
  g.box(room,Vector3(0,2+1.63*side,-4.65),Vector3(9,.83,.3),g.WHITE)
  g.box(room,Vector3(0,2+1.2*side,-4.48),Vector3(8,.05,.04),g.LIGHT,true)
  g.box(room,Vector3(side*1.38,.54,-.74),Vector3(.32,1.08,1.4),g.WHITE)
 g.box(room,Vector3(0,1.08,-.74),Vector3(3.85,.16,1.6),walnut)
 g.box(room,Vector3(0,1.17,-.41),Vector3(1.34,.04,.68),g.INK)
 for j in range(5): g.box(room,Vector3(-.2,1.2,-.63+j*.095),Vector3(.68-j*.064,.015,.022),g.ICE,true)
 g.oval(room,Vector3(-1.19,1.68,-.94),Vector3.ONE*.2,g.LIGHT,true)
 for j in range(4):
  var orbit=g.ring(room,0,.24+j*.105,.009,g.GOLD,true)
  orbit.position=Vector3(-1.19,1.68,-.94)
  orbit.rotation.x=.25+j*.21
  g.oval(orbit,Vector3(.24+j*.105,0,0),Vector3.ONE*.072,g.ICE,true)
 g.oval(room,Vector3(1.26,1.4,-.92),Vector3(.43,.58,.43),g.WHITE)
 for j in range(7):
  var leaf=g.oval(room,Vector3(1.26+.2*cos(j),1.83,-.92+.19*sin(j)),Vector3(.13,.74,.18),Color("378572"))
  leaf.rotation.z=cos(j)*.7
 for j in range(3): g.ring(room,4.,1.+j*.35,.045,g.LIGHT,true)
 var lamp=OmniLight3D.new()
 lamp.position=Vector3(0,3.,.8)
 lamp.omni_range=8.
 lamp.light_energy=2.
 room.add_child(lamp)

func toggle_room():
 entered=not entered
 game.sound.cue("door")
 game.seated=false
 game.camera.position=Vector3(0,1.78,game.interior.OFFICE-3.2 if entered else 3.8)
 game.pitch=-.12 if entered else 0.
 game.yaw=PI if entered else 0.
 game.camera.rotation=Vector3(game.pitch,game.yaw,0)
 game.station=""

func room_step(dt):
 var step=Vector3(game.key_axis(KEY_D,KEY_A),0,game.key_axis(KEY_S,KEY_W)).normalized().rotated(Vector3.UP,game.yaw)
 var p=game.camera.position+step*minf(dt,.05)*3.
 p.x=clampf(p.x,-3.7,3.7)
 p.z=clampf(p.z,9.7,game.interior.OFFICE+3.9)
 var local_z=game.interior.OFFICE-p.z
 if p.z<10.5 and absf(p.x)>1.02: return
 if absf(p.x)>2.18 or local_z>.38 or local_z< -1.92:
  game.camera.position=p
  if p.z<9.96: entered=false
 game.camera.rotation=Vector3(game.pitch,game.yaw,0)
 game.title.text="  MERIDIAN    /    CAPTAIN’S READY ROOM"
 game.prompt.text="E   STAFF CONFERENCE      •      O   CREW      •      K   BRIDGE"

func roster():
 var items=[]
 for i in range(4): items.append([NAMES[i]+"     /     "+ROLES[i],"crew_"+str(i)])
 game.page("SENIOR STAFF","Choose a department. Meet privately in the ready room with K.",items)

func conference():
 if policy:
  game.page("STANDING ORDERS","You chose "+policy+". Vale and Idris remember the decision.\n\n"+report(1)+"\n\n"+report(2),[["Speak with the crew","staff"],["Close","dismiss"]])
 else:
  game.page("STANDING ORDERS","Vale   /   Keep Kestrel and Tern close. If we lose a shield, they can cover us.\n\nIdris   /   Give them room, Captain. A wider search line could save hours on a distress call.",[["Back Vale   ·   Set wedge formation","policy_wedge"],["Back Idris   ·   Set line abreast","policy_line"],["Defer","dismiss"]])

func report(i):
 var phase=game.dispatch.phase
 match i:
  0: return game.dispatch.summary()
  1:
   if phase=="late": return "Vale   /   We left that tug to cover Linnet alone. Next time, send Kestrel ahead."
   if drills: return "Vale   /   We cleared %d drill%s. I want another pass with the forward shield turned away."%[drills,"s" if drills!=1 else ""]
   if game.red: return "Vale   /   I remember the order to raise shields. The faster pulse could have been a warning."
   return "Vale   /   "+("You backed me in conference. Keep the escorts close." if policy=="wedge" else ("I still think that wide search line leaves our flank exposed." if policy else "Let me run the drone engagement from your chair."))
  2:
   if phase=="public": return "Idris   /   The Guild rerouted both freighters. I’m glad you trusted the pilots."
   if phase=="lab": return "Idris   /   The filter works. The Guild still wonders why we waited."
   if game.sector.cargo>=0: return "Idris   /   "+game.sector.manifest()+". I’ll verify the seals before transfer."
   return "Idris   /   "+("You gave my search teams room to work. Thank you." if policy=="line abreast" else ("Vale got the wedge. I still want a wider search line." if policy else "Hearth and Northwind are running the supply circuit."))
 if game.atlas.records.has(5): return "Park   /   I keep thinking about those two surveyors we recovered at Wolf 359. That approach was worth it."
 return "Park   /   We’re at "+game.stars.WORLDS[game.sector.current][game.stars.local][0]+". I can plot the shortest route back to Nacre or set our next formation."

func talk(i):
 speaker=i
 var items=[]
 if i==0: items.append(["Review First Light","sen"])
 if i==1: items.append(["Run bridge combat drill","start_drill"])
 if i==2: items.append(["Review rescue dispatch","crew_dispatch"])
 if i==3: items.append(["Plot return to Nacre","plot"])
 items.append(["Open local conversation","crew_chat"])
 items.append(["Other officers","staff"])
 var walk=game.interior.walk
 if not entered and not game.decks.current and not game.outside and not active:
  if walk.visitor<0:
   items.append(["Take the chair and call officer over","crew_call"])
  elif walk.ready() and walk.visitor==game.conversation.STATIONS[i]:
   items.append(["Return to your station","crew_return"])
 game.page(NAMES[i].to_upper(),report(i),items,i)
 game.options.get_child(-1).text=ROLES[i].to_upper()+"     /     TRUST   "+str(game.trust if i==0 else standing[i-1])

func facts():
 return " Standing orders: "+(policy if policy else "undecided")+". Bridge drills won: "+str(drills)+". "+report(speaker)+" "+game.decks.status(game)

func act(action):
 if action.begins_with("crew_") and action.length()==6:
  talk(action.right(1).to_int())
 elif action.begins_with("policy_") and not policy:
  var wedge=action=="policy_wedge"
  policy="wedge" if wedge else "line abreast"
  standing[0]+=5 if wedge else -2
  standing[1]+=-2 if wedge else 5
  game.tactics.order=1 if wedge else 2
  conference()
 elif action=="staff": roster()
 elif action=="crew_call":
  game.close_page()
  game.seated=true
  game.camera.position=Vector3(0,1.66,1.28)
  game.pitch=-.13
  game.yaw=0.
  game.camera.rotation=Vector3(game.pitch,0,0)
  game.interior.walk.call_officer(game.conversation.STATIONS[speaker])
 elif action=="crew_return":
  game.close_page()
  game.interior.walk.dismiss()
 elif action=="crew_chat": game.advanced(speaker)
 elif action=="crew_dispatch":
  if entered: toggle_room()
  game.dispatch.bulletin(game)
 elif action=="start_drill":
  game.close_page()
  if entered: toggle_room()
  game.tactics.begin(game)
  active=true
  firing=false
  reply="Vale   /   Drones inbound. Awaiting orders."
  game.camera.position=Vector3(0,1.66,1.28)
  game.camera.rotation=Vector3.ZERO
  game.telemetry.hide()
  game.seated=true
  game.title.text="  MERIDIAN    /    BRIDGE SIMULATION"
  game.prompt.text="Enter   Type order     •     R / Y   Alert     •     G   Fire / hold     •     T   End"
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  show()

func execute(text):
 var cmd=text.strip_edges().to_lower()
 order.clear()
 order.release_focus()
 var t=game.tactics
 if cmd=="end drill":
  if t.result.contains("complete"): drills+=1
  t.finish(game)
  active=false
  hide()
  game.telemetry.hide()
  game.seated=false
  game.camera.position=Vector3(0,1.85,3.8)
  game.pitch=0.
  game.yaw=0.
  for strip in game.status_lights: strip.material_override=game.finish_material(Color("ff4528") if game.red else game.LIGHT,true)
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  return
 if t.result: return
 match cmd:
  "red alert","yellow alert":
   t.controls(game,KEY_R if cmd=="red alert" else KEY_Y)
   for strip in game.status_lights: strip.material_override=game.finish_material(Color("ff4528") if t.red else game.LIGHT,true)
  "focus fire","hold fire":
   firing=cmd=="focus fire"
   t.attack=firing
  "switch target": t.next_target()
  "repair": t.controls(game,KEY_X)
  "wedge","line abreast","hold position": t.order=COMMANDS.find(cmd)-5 if cmd!="hold position" else 0
  _:
   reply="Vale   /   Order unclear. Choose a listed command."
   return
 reply="Vale   /   "+cmd.capitalize()+" acknowledged."
 game.sound.acknowledge(cmd.capitalize()+", Captain.")

func key(e):
 if not e is InputEventKey or not e.pressed or e.echo: return
 if e.keycode==KEY_ESCAPE:
  order.release_focus()
  order.clear()
  return
 if order.has_focus(): return
 match e.keycode:
  KEY_ENTER: order.grab_focus()
  KEY_T: execute("end drill")
  KEY_R: execute("red alert")
  KEY_Y: execute("yellow alert")
  KEY_G: execute("hold fire" if firing else "focus fire")
  KEY_B: execute("switch target")
  KEY_X: execute("repair")

func tick(dt):
 var t=game.tactics
 if not order.has_focus(): t.tick(game,minf(dt,.05),firing)
 game.camera.position=Vector3(0,1.66,1.28)+Vector3(sin(game.elapsed*80.),cos(game.elapsed*85.),0)*t.shake*.65
 game.telemetry.hide()
 game.title.text="  MERIDIAN    /    BRIDGE SIMULATION"
 game.prompt.text="Enter   Type order     •     R / Y   Alert     •     G   Fire / hold     •     T   End"
 order.position=Vector2(size.x/2-245,size.y-190)
 queue_redraw()

func _draw():
 if not active: return
 var t=game.tactics
 var center=size*.5-Vector2(0,47)
 draw_rect(Rect2(center-Vector2(418,236),Vector2(836,472)),Color("061827f2"))
 var p=center-Vector2(178,10)
 for r in [48,96,144,184]: draw_arc(p,r,0,TAU,90,Color("2a5665"),1.4,true)
 for v in game.fleet:
  if v.visible: dot(p,v.position,v.name,game.ICE)
 for d in t.drones:
  if d.hp>0: dot(p,d.node.position,"%d"%ceil(d.hp),game.GOLD if d==t.drones[t.target] else Color("ff6958"))
 var x=center.x+53
 var y=center.y-190
 var u=t.units[game.ship]
 var lines=["VALE    /    "+("RED ALERT" if t.red else "YELLOW ALERT"),t.ORDERS[t.order]+"    •    "+("Firing" if firing else "Holding fire"),str(game.ship.name)+"    /    Hull %d"%ceil(u.hp),"Fore %d    Aft %d"%[u.faces[4],u.faces[5]],"Port %d    Starboard %d"%[u.faces[1],u.faces[0]],"Dorsal %d    Ventral %d"%[u.faces[2],u.faces[3]],"Repair   ·   "+("Ready" if t.repair<=0. else "%d s"%ceil(t.repair))+"    /    Drive %d%%"%u.systems[1],"red alert    /    yellow alert","focus fire    /    hold fire","repair    /    switch target","wedge    /    line abreast","hold position    /    end drill"]
 for i in range(lines.size()):
  draw_string(ThemeDB.fallback_font,Vector2(x,y+i*30),lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,18,game.ICE if i==0 else game.WHITE)
 draw_string(ThemeDB.fallback_font,center+Vector2(-385,210),t.result if t.result else reply,HORIZONTAL_ALIGNMENT_LEFT,-1,19,game.GOLD)

func dot(p,pos,label,c):
 var at=p+Vector2(pos.x,-pos.z)*2.65
 draw_circle(at,6,c)
 draw_string(ThemeDB.fallback_font,at+Vector2(9,4),label,HORIZONTAL_ALIGNMENT_LEFT,-1,15,c)
