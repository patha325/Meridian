extends RefCounted

const FIELDS=["phase","index","seconds","sequence","result"]
const ISSUES=["The coolant pump has seized. We're drifting across the yard approach.","Ore dust has fouled our drive relays. The tow is still attached.","The sampling boom shorted our power bus. We have live cultures aboard."]
var phase="quiet"
var index=-1
var seconds=35.
var sequence=0
var result=""
var banner=Label.new()
var marker
var rings=[]

func setup(g):
 g.hud.add_child(banner)
 banner.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
 banner.offset_left=-290
 banner.offset_right=290
 banner.offset_top=-174
 banner.offset_bottom=-112
 banner.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 banner.add_theme_stylebox_override("normal",g.card())
 banner.add_theme_color_override("font_color",Color("ffcc83"))
 banner.hide()
 marker=g.group(g.space,Vector3.ZERO)
 for n in range(2):
  var ring=g.ring(marker,0,4.6+n*.68,.072,Color("ffb454"),true)
  ring.rotation.x=PI/2
  rings.append(ring)
 marker.hide()

func valid(g,d):
 if not d is Dictionary or d.get("phase") not in ["quiet","call","respond","patrol"]: return false
 if not d.get("index") is int or not d.get("sequence") is int or d.sequence<0: return false
 if not d.get("seconds") is float or not is_finite(d.seconds) or d.seconds<0. or d.seconds>180.: return false
 if d.phase=="quiet": return d.index==-1
 return d.index>=0 and d.index<g.sector.traffic.size() and not g.sector.traffic[d.index].patrol

func local(g):
 return index>=0 and g.nav.at_port(g) and g.sector.traffic[index].id==g.sector.current

func patrol(g):
 for t in g.sector.traffic:
  if t.id==g.sector.traffic[index].id and t.patrol: return t

func blocked(g,t):
 if index<0: return false
 var boat=g.sector.traffic[index]
 return t==boat or (phase=="patrol" and t.id==boat.id and t.patrol)

func start(g):
 var candidates=[]
 for k in range(g.sector.traffic.size()):
  var t=g.sector.traffic[k]
  if t.id==g.sector.current and not t.patrol and t.wait<=0.: candidates.append(k)
 if candidates.is_empty(): return
 index=candidates[sequence%candidates.size()]
 sequence+=1
 seconds=45.
 phase="call"
 g.sound.cue("confirm")
 var t=g.sector.traffic[index]
 g.sector.message(t.id,t.call+"   /   Mayday. Drive offline. Request assistance.",8.)

func finish(g,report):
 var t=g.sector.traffic[index]
 result=t.call+"   /   "+report
 g.sector.message(t.id,result,9.)
 g.dispatch.tell(result)
 phase="quiet"
 index=-1
 seconds=100.
 marker.hide()
 banner.hide()

func divert(g):
 if phase=="respond": g.dispatch.guild-=1
 phase="patrol"
 seconds=0.
 var p=patrol(g)
 g.sector.message(p.id,p.call+"   /   Diverting to "+g.sector.traffic[index].call+".",8.)

func tick(g,dt):
 banner.hide()
 marker.hide()
 if g.dialogue.visible or g.tactics.active: return
 if phase=="quiet":
  if not g.outside or not g.helm or not g.nav.at_port(g) or g.dispatch.phase=="active": return
  seconds=maxf(0.,seconds-dt)
  if seconds==0.: start(g)
  return
 var t=g.sector.traffic[index]
 if phase=="patrol":
  var p=patrol(g)
  var delta=t.boat.position-p.boat.position
  if delta.length()<=7.:
   finish(g,p.call+" restored propulsion.")
   return
  p.boat.basis=Basis.looking_at(delta,Vector3.RIGHT if absf(delta.normalized().y)>.99 else Vector3.UP,true)
  p.boat.position+=delta.normalized()*minf(delta.length()-6.,dt*p.speed)
 else:
  seconds=maxf(0.,seconds-dt)
  if seconds==0.: divert(g)
 if g.nav.destination>=0 or g.chart.visible or g.atlas.visible: return
 if not local(g) or not g.outside:
  if phase=="respond":
   banner.text="F8   "+t.call+"   /   "+g.sector.NAMES[t.id]+"   /   %d s"%ceil(seconds)
   banner.show()
  return
 marker.position=t.boat.global_position
 marker.visible=true
 var v=g.camera.position-marker.position
 if v.length()>.01: marker.look_at(g.camera.position,Vector3.RIGHT if absf(v.normalized().y)>.99 else Vector3.UP)
 rings[1].scale=Vector3.ONE*(1.+.13*sin(g.elapsed*4.))
 if g.helm or phase=="respond":
  var line="F8   "+t.call+"   /   "
  if phase=="call": line+="Distress   %d s"%ceil(seconds)
  elif phase=="patrol": line+=patrol(g).call+" inbound"
  else: line+="%d m   /   %d m link   /   %d s"%[ceil(distance(g)),floor(link(g)),ceil(seconds)]
  banner.text=line
  banner.show()

func distance(g):
 return g.ship.global_position.distance_to(g.sector.traffic[index].boat.global_position)

func link(g):
 return g.ship.spec.range*(1.15 if g.dispatch.institute>=2 else 1.)

func ready(g):
 return local(g) and g.outside and g.helm and distance(g)<=link(g) and absf(g.ship.speed)<=2.

func open(g):
 banner.hide()
 var msg="Guild   %+d     /     Institute   %+d\n"%[g.dispatch.guild,g.dispatch.institute]
 var choices=[]
 if phase=="quiet":
  msg+=result+"\nMonitor station traffic at helm. "
  if g.dispatch.phase=="active": msg+="Linnet has priority."
  elif not g.nav.at_port(g): msg+="Return to a station orbit."
  elif sequence==0: choices.append(["Scan local traffic now","aid_scan"])
  else: msg+="Next check in %d s."%ceil(seconds)
 else:
  var t=g.sector.traffic[index]
  msg+=t.call+"   /   "+g.sector.NAMES[t.id]+"\n"
  if phase=="patrol": msg+=patrol(g).call+" is on the way."
  elif phase=="call":
   msg+=ISSUES[t.id]+"\nPass for patrol assistance without penalty. Missing an accepted call costs one Guild point."
   if local(g): choices.append(["Accept and face ship   /   %d s to assist"%(105 if g.dispatch.guild>=2 else 90),"aid_accept"])
   choices.append(["Send local patrol","aid_pass"])
  elif not local(g): msg+="Return to station orbit there within %d s. Use M for routes or U for home orbit."%ceil(seconds)
  elif ready(g):
   msg+="Link stable. We can restart the drive or leave a recorder to help the Institute trace the fault."
   choices=[["Restart drive   /   Guild +1","aid_fix"],["Restart with recorder   /   Institute +1","aid_log"]]
  else:
   msg+="%d s left. Approach with W. Hold Space to slow to 2 m/s or less within %d m. Press F8 again."%[ceil(seconds),floor(link(g))]
   choices.append(["Take helm and face ship","aid_face"])
 choices.append(["Close channel","dismiss"])
 g.page("OPEN CHANNEL",msg,choices)
 g.options.get_child(0).text="M E R I D I A N     /     CIVILIAN TRAFFIC"
 g.options.get_child(-1).text="At +2      Guild   +15 s      /      Institute   +15% link range"

func act(g,action):
 g.close_page()
 if action=="aid_scan" and phase=="quiet" and sequence==0 and g.nav.at_port(g) and g.dispatch.phase!="active":
  start(g)
  open(g)
 elif action=="aid_pass" and phase=="call": divert(g)
 elif local(g) and ((action=="aid_accept" and phase=="call") or (action=="aid_face" and phase=="respond")):
  if phase=="call":
   seconds=105. if g.dispatch.guild>=2 else 90.
   phase="respond"
  if not g.outside: g.set_exterior(true)
  g.set_helm(true)
  var delta=g.sector.traffic[index].boat.global_position-g.ship.global_position
  if delta.length()>.01: g.ship.basis=Basis.looking_at(delta,Vector3.RIGHT if absf(delta.normalized().y)>.99 else Vector3.UP,true)
  g.position_orbit()
 elif phase=="respond" and ready(g):
  if action=="aid_fix":
   g.dispatch.guild+=1
   finish(g,"Drive online. Guild +1")
  elif action=="aid_log":
   g.dispatch.institute+=1
   finish(g,"Recorder transmitting. Institute +1")

func check(g):
 var path="user://relief-%s.tmp"%Time.get_ticks_usec()
 var base=path+".initial"
 if not g.checkpoint.write(g,base): return false
 g.dispatch.phase="offered"
 g.dispatch.guild=2
 g.dispatch.institute=1
 g.sector.jump(g,2)
 if not g.outside: g.set_exterior(true)
 g.set_helm(true)
 seconds=.01
 g._process(.05)
 if phase!="call": return false
 var t=g.sector.traffic[index]
 var stopped=t.boat.position
 g.press_key(KEY_F8)
 g._process(50.)
 if phase!="call" or t.boat.position!=stopped: return false
 g.choose(0)
 if phase!="respond" or seconds!=105.: return false
 if not g.checkpoint.write(g,path): return false
 g.sector.jump(g,1)
 g._process(.05)
 if local(g) or marker.visible or ready(g): return false
 g._process(106.)
 if phase!="patrol" or g.dispatch.guild!=1: return false
 for j in range(400):
  g._process(.05)
  if phase=="quiet": break
 if phase!="quiet" or g.dispatch.guild!=1: return false
 if not g.checkpoint.resume(g,path) or phase!="respond" or seconds!=105.: return false
 if t.boat.position!=stopped or not local(g): return false
 g.ship.position=t.boat.global_position+Vector3.RIGHT*2500.
 g.nav.rebase(g)
 if ready(g) or absf(distance(g)-2500.)>.01: return false
 g.ship.position=t.boat.global_position+Vector3.RIGHT*10.
 g.ship.speed=3.
 if ready(g): return false
 g.ship.speed=0.
 if not ready(g): return false
 var before=link(g)
 g.press_key(KEY_F8)
 g.choose(1)
 if phase!="quiet" or g.dispatch.institute!=2 or link(g)<=before: return false
 act(g,"aid_log")
 if g.dispatch.institute!=2: return false
 seconds=0.
 g._process(.05)
 g.press_key(KEY_F8)
 g.choose(1)
 if phase!="patrol" or g.dispatch.guild!=2: return false
 if not g.checkpoint.resume(g,path): return false
 g.ship.position=t.boat.global_position+Vector3.RIGHT*10.
 g.press_key(KEY_F8)
 g.choose(0)
 if phase!="quiet" or g.dispatch.guild!=3: return false
 if g.stars.cooling(2,0)<=g.stars.cooling(2,4): return false
 if not g.checkpoint.resume(g,base): return false
 for f in [path,base]: DirAccess.remove_absolute(f)
 print("Relief: off-site patrol, checkpoint, link limits and both factions passed")
 return true
