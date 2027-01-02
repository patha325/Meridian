extends Node3D

const WHITE = Color("e6e9e9")
const INK = Color("122133")
const GOLD = Color("d8a364")
const ICE = Color("6cf3ff")
const LIGHT = Color("ffdb9c")
const FLOOR = Color("34404f")
var interior=preload("res://interior.gd").new()
var sound=preload("res://sound.gd").new()
var camera := Camera3D.new()
var materials := {}
var crew: Array[Node3D] = []
var status_lights: Array[MeshInstance3D] = []
var seated := false
var stage := 0
var trust := 50
var evidence := false
var opinion := false
var ending := ""
var elapsed := 0.0
var pitch := 0.0
var yaw := 0.0
var hud := CanvasLayer.new()
var prompt := Label.new()
var title := Label.new()
var dialogue := PanelContainer.new()
var options := VBoxContainer.new()
var conversation=preload("res://conversation.gd").new()
var portrait := TextureRect.new()
var station := ""
var choice_list: Array = []
var red := false
var chat=preload("res://consult.gd").new()
const Hull=preload("res://ship.gd")
var fleet=[]
var ship
var helm=false
var watch=preload("res://watch.gd").new()
var relief=preload("res://relief.gd").new()
var dispatch=preload("res://dispatch.gd").new()
var checkpoint=preload("res://checkpoint.gd").new()
var nav=preload("res://navigation.gd").new()
var atlas=preload("res://atlas.gd").new()
var stars=preload("res://stars.gd").new()
var chart=preload("res://chart.gd").new()
var sunlight=DirectionalLight3D.new()
var sector=preload("res://sector.gd").new()
var tactics=preload("res://tactics.gd").new()
var decks=preload("res://decks.gd").new()
var deck=Node3D.new()
var space=Node3D.new()
var buoy=Node3D.new()
var sample=""
var telemetry=Label.new()
var entry: LineEdit
var response: Label
var in_chat=false
var outside=false
var saved_position: Vector3
var cinema=false
var orbit_angle=.69
# Angle, elevation and distance in unscaled hull coordinates.
const INSPECTION=[Vector3(2.28,.86,19.9),Vector3(-.84,-.38,16.6),Vector3(1.57,1.46,17.4)]
var inspection=-1
var elevation=.29
var distance=18.0

func finish_material(c: Color, glow: bool) -> StandardMaterial3D:
 var k = str(c)+str(glow)
 if materials.has(k): return materials[k]
 var m := StandardMaterial3D.new()
 m.albedo_color = c
 m.roughness = .49 if c!=GOLD else .31
 m.metallic = 0.45 if c == GOLD else 0.12
 m.emission_enabled = glow
 m.emission = c
 m.emission_energy_multiplier = 1.25
 materials[k]=m
 return m

func place(parent: Node3D, shape: Mesh, pos: Vector3, color: Color, glow=false) -> MeshInstance3D:
 var obj := MeshInstance3D.new()
 obj.mesh=shape
 obj.material_override=finish_material(color,glow)
 obj.position=pos
 parent.add_child(obj)
 return obj

func box(parent,pos,size,c,lit=false) -> MeshInstance3D:
 var b:=BoxMesh.new()
 b.size=size
 return place(parent,b,pos,c,lit)

func oval(parent,pos,size,c,lit=false) -> MeshInstance3D:
 var s:=SphereMesh.new()
 s.radial_segments=24
 s.rings=12
 var o:=place(parent,s,pos,c,lit)
 o.scale=size
 return o

func drum(parent,y,r,h,c,top=1.0) -> MeshInstance3D:
 var b:=CylinderMesh.new()
 b.radial_segments=64
 b.top_radius=r*top
 b.bottom_radius=r
 b.height=h
 return place(parent,b,Vector3(0,y,0),c)

func ring(parent,y,r,width,c,lit=false) -> MeshInstance3D:
 var t:=TorusMesh.new()
 t.inner_radius=r-width
 t.outer_radius=r+width
 t.rings=96
 t.ring_segments=8
 return place(parent,t,Vector3(0,y,0),c,lit)

func group(parent,pos) -> Node3D:
 var g:=Node3D.new()
 parent.add_child(g)
 g.position=pos
 return g

func chair(pos:Vector3):
 var seat=preload("res://art/command_seat.glb").instantiate()
 add_child(seat)
 seat.position=pos
 return seat

func console(pos,side):
 var g=group(self,pos)
 g.rotation.y=side*-.20
 g.add_child(preload("res://art/flight_console.glb").instantiate())
 var display=group(g,Vector3(0,1.44,-.16))
 display.rotation.x=-.39
 box(display,Vector3.ZERO,Vector3(2.33,.68,.095),INK)
 interior.panel(self,display,crew.size())
 for row in range(2):
  for key in range(14):
   var x=(key-6.5)*.135
   box(g,Vector3(x,1.134,.25+.13*row),Vector3(.112,.014,.078),ICE if (key+row)%5==0 else Color("406785"),true)
 var seat=chair(pos+Vector3(0,0,1.18))
 interior.officer(self,pos+Vector3(0,0,1.06),g,seat)

func window_frame(side):
 var path=Curve3D.new()
 for i in range(37):
  var a=PI*i/36
  path.add_point(Vector3(side*(5.24+1.39*sin(a)),2.22+1.52*cos(a),-5.22))
 var rib=CSGPolygon3D.new()
 var contour=PackedVector2Array()
 for i in range(24):
  contour.append(Vector2(cos(TAU*i/24)*.34,sin(TAU*i/24)*.41))
 var guide=Path3D.new()
 guide.curve=path
 guide.name="Port" if side<0 else "Starboard"
 add_child(guide)
 add_child(rib)
 rib.polygon=contour
 rib.material=finish_material(WHITE,false)
 rib.mode=CSGPolygon3D.MODE_PATH
 rib.path_node=rib.get_path_to(guide)
 rib.path_interval=.08
 rib.smooth_faces=true

func build_deck():
 var deck_mesh=drum(self,-.11,9.4,.22,FLOOR)
 var deck_material=ShaderMaterial.new()
 deck_material.shader=preload("res://deck.gdshader")
 deck_mesh.material_override=deck_material
 drum(self,4.62,9.6,.24,WHITE)
 for r in [2.4,2.52,5.6,7.3]: ring(self,.011,r,.015,GOLD if r<6 else LIGHT,true)
 for r in [2.8,3.55,3.8,6.8]:
  ring(self,4.41,r,.09 if r==2.8 else .045,LIGHT if r==2.8 else GOLD,r==2.8)
 drum(self,4.485,2.5,.06,WHITE)
 for i in range(48):
  var a=TAU*i/48
  var g=group(self,Vector3.ZERO)
  g.rotation.y=a
  if i in [23,24,25]: continue
  var front=cos(a)>.53
  box(g,Vector3(0,.38,-8.15),Vector3(1.15,.76,.44),WHITE)
  box(g,Vector3(0,4.1,-8.15),Vector3(1.15,.88,.44),WHITE)
  status_lights.append(box(g,Vector3(0,.77,-7.95),Vector3(1.045,.055,.06),LIGHT,true))
  if not front:
   box(g,Vector3(0,2.15,-8.3),Vector3(1.16,3.9,.26),WHITE)
   box(g,Vector3(0,2.04,-8.12),Vector3(1.02,1.44,.15),INK)
   for j in range(4):
    box(g,Vector3(0,1.83+j*.16,-8),Vector3(.76-.12*j,.028,.03),ICE,true)
   if i%3==0:
    oval(g,Vector3(.48,2.3,-7.87),Vector3(.53,5,.8),WHITE)
    box(g,Vector3(.48,2.4,-7.46),Vector3(.06,2.8,.045),LIGHT,true)
 for side in [-1,1]:
  console(Vector3(side*2.52,0,-2.8),side)
  console(Vector3(side*5.45,0,.33),side)
  window_frame(side)
 chair(Vector3(0,0,1.7))
 var world=WorldEnvironment.new()
 var env=Environment.new()
 env.background_mode=Environment.BG_SKY
 var sky=Sky.new()
 var sky_material=ShaderMaterial.new()
 sky_material.shader=preload("res://orbit.gdshader")
 sector.sky=sky_material
 sky.sky_material=sky_material
 env.sky=sky
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("dfecff")
 env.ambient_light_energy=.45
 world.environment=env
 add_child(world)
 var sun=sunlight
 sun.rotation_degrees=Vector3(-42,142,0)
 sun.light_color=Color("fff1d7")
 sun.light_energy=1.07
 sun.shadow_enabled=true
 add_child(sun)
 for i in [-1,1]:
  var lamp=OmniLight3D.new()
  lamp.position=Vector3(3*i,3.5,.2)
  lamp.light_energy=1.84
  lamp.light_color=Color("fce6d2") if i==1 else Color("d3eaff")
  lamp.omni_range=9
  add_child(lamp)

func ui_label(parent,text_value,sz,color):
 var l=Label.new()
 l.text=text_value
 l.add_theme_font_size_override("font_size",sz)
 l.add_theme_color_override("font_color",color)
 l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 parent.add_child(l)
 return l

func card():
 var s=StyleBoxFlat.new()
 s.bg_color=Color("0b2031ed")
 s.set_corner_radius_all(18)
 s.set_content_margin_all(24)
 s.border_color=GOLD
 s.border_width_left=3
 return s

func interface_setup():
 add_child(hud)
 hud.add_child(title)
 title.position=Vector2(32,16)
 var backing=StyleBoxFlat.new()
 backing.bg_color=Color("081e30d6")
 backing.set_corner_radius_all(7)
 backing.set_content_margin_all(9)
 title.add_theme_stylebox_override("normal",backing)
 title.add_theme_font_size_override("font_size",19)
 title.add_theme_constant_override("outline_size",1)
 hud.add_child(prompt)
 prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
 prompt.offset_left=-345
 prompt.offset_right=345
 prompt.offset_top=-100
 prompt.offset_bottom=-28
 prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 prompt.add_theme_stylebox_override("normal",card())
 hud.add_child(telemetry)
 telemetry.position=Vector2(32,65)
 telemetry.add_theme_font_size_override("font_size",17)
 telemetry.add_theme_stylebox_override("normal",card())
 telemetry.hide()
 hud.add_child(portrait)
 portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 portrait.stretch_mode=TextureRect.STRETCH_SCALE
 portrait.anchor_right=.46
 portrait.texture=preload("res://art/staff.webp")
 portrait.material=ShaderMaterial.new()
 portrait.material.shader=preload("res://portrait.gdshader")
 portrait.resized.connect(func():
  portrait.material.set_shader_parameter("aspect",portrait.size.x/maxf(1.,portrait.size.y)))
 portrait.hide()
 conversation.setup(self)
 hud.add_child(dialogue)
 dialogue.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
 dialogue.set_anchor_and_offset(SIDE_LEFT,.46,0)
 var sheet=card()
 sheet.bg_color=Color("102a40")
 sheet.set_corner_radius_all(0)
 sheet.set_content_margin_all(54)
 dialogue.add_theme_stylebox_override("panel",sheet)
 var center=CenterContainer.new()
 dialogue.add_child(center)
 center.add_child(options)
 options.custom_minimum_size.x=530
 options.add_theme_constant_override("separation",17)
 dialogue.hide()

func set_starlight():
 var i=sector.current
 var body=stars.state(i,stars.local)
 sunlight.light_color=Color.WHITE.lerp(stars.STARS[i].tint,.42)
 sunlight.light_energy=clampf(pow(body.flux,.25),.56,1.3)

func routes():
 if sector.current>=3:
  atlas.open(sector.current)
  return
 var body=sector.manifest()+"\n"
 var items=[]
 for i in range(3):
  body+="\n"+sector.NAMES[i]+"   /   "+sector.JOBS[i]+"\n"+str(sector.stock[i])+" lots of "+sector.GOODS[i]+"   •   "+str(sector.received[i])+" deliveries\n"
  if sector.current!=i: items.append(["Warp to "+sector.NAMES[i]+"     /     %.2f ly"%stars.distance(sector.current,i),i])
 items.append(["Stay in "+stars.STARS[sector.current].name,"dismiss"])
 page("IRIS SECTOR",body,items)

func page(heading,body,items,officer=-1):
 in_chat=false
 chat.cancel()
 if heading=="IDRIS   /   ENGINEERING": officer=2
 if heading=="PARK   /   SECOND WATCH": officer=3
 portrait.visible=officer>=0
 conversation.bind(self,officer,body)
 if portrait.visible:
  watch.speaker=officer
  portrait.material.set_shader_parameter("cell",Vector2(officer%2,officer>>1))
  portrait.material.set_shader_parameter("aspect",portrait.size.x/maxf(1.,portrait.size.y))
 dialogue.show()
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 for child in options.get_children():
  options.remove_child(child)
  child.queue_free()
 ui_label(options,"M E R I D I A N     /     DISPATCH" if heading=="THE FALSE HEADING" else "M E R I D I A N     /     01    +    FIRST LIGHT",15,LIGHT)
 if portrait.visible:
  options.get_child(0).text="M E R I D I A N     /     "+watch.ROLES[officer].to_upper()
 ui_label(options,heading,34,WHITE)
 ui_label(options,body,22,Color("d9eaf4"))
 choice_list=items
 for i in range(items.size()):
  var b=Button.new()
  b.text=str(i+1)+"     "+items[i][0]
  b.alignment=HORIZONTAL_ALIGNMENT_LEFT
  b.custom_minimum_size.y=54
  b.add_theme_font_size_override("font_size",18)
  if portrait.visible:
   for style in ["normal","hover","pressed","focus"]:
    var skin=StyleBoxFlat.new()
    skin.bg_color=Color("1a354c") if style=="normal" else Color("285477")
    skin.border_color=ICE if style!="normal" else Color("6385a2")
    skin.set_border_width_all(1)
    skin.border_width_left=4
    skin.set_corner_radius_all(8)
    skin.content_margin_left=18
    b.add_theme_stylebox_override(style,skin)
  b.pressed.connect(choose.bind(i))
  options.add_child(b)
 if heading in ["LEAVE COMMAND?","SAVE FAILED","CHECKPOINT UNAVAILABLE"]:
  ui_label(options,"ESC    /    RESUME",15,ICE)
  return
 if heading in ["SHIP LIFT","IDRIS   /   ENGINEERING","SICKBAY   /   NIGHT ROUNDS","PARK   /   SECOND WATCH","SECOND WATCH"]:
  ui_label(options,"SECOND WATCH     /     ESC   CLOSE",15,ICE)
  return
 if heading=="IRIS SECTOR":
  ui_label(options,"P    APPROACH PORT      /      L    TRANSFER",15,ICE)
  return
 ui_label(options,"SEN    /    TRUST  "+str(trust)+"          ESC    /    BRIDGE",15,ICE)

func close_page():
 chat.cancel()
 in_chat=false
 dialogue.hide()
 portrait.hide()
 conversation.bind(self,-1,"")
 choice_list=[]
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func briefing():
 if ending!="":
  command()
  return
 page("ALINA SEN",("The signal changed when we stopped transmitting." if not sample else sample+" caught the same six-second gap at the buoy. Listen to what our beacon does to it."),[["Play it back.","listen"],["What do you think it means?","ask"],["Alert the bridge.","alert"],["Advanced · Open conversation","chat"]],0)

func command():
 seated=true
 camera.position=Vector3(0,1.66,1.28)
 yaw=0
 pitch=0
 if sector.current==2 and not nav.at_port(self) and not ending:
  page("FIRST LIGHT","Return to Nacre orbit to resume first contact.",[["Return to Nacre orbit","return_orbit"],["Leave the chair","stand"]])
 elif sector.current>=3 and not ending:
  page("FIRST LIGHT","The signal is at Nacre. Plot the next jump to resume contact.",[["Plot course to Nacre","plot"],["Leave the chair","stand"]])
 elif sector.current!=2 and not ending:
  page("FIRST LIGHT","The signal is still at Nacre. We can return now or continue the supply run.",[["Return squadron to Nacre",2],["Leave the chair","stand"]])
 elif ending!="":
  page("CAPTAIN’S LOG",ending,[["Replay First Light","reset"],["Leave the chair","stand"]])
 elif stage==0:
  page("FIRST LIGHT","Since leaving Nacre, we have heard the same rhythm we recorded in the vents. This time it is following us. Sen requests radio silence. Our escort is waiting for orders.",[["Consult Alina Sen","sen"],["Take the ship to red alert","alert"],["Leave the chair","stand"]])
 else:
  var items=[["Order a protective withdrawal","leave"],["Transmit our identification","send"],["Consult Sen again","sen"]]
  if evidence: items.push_front(["Repeat the missing interval in silence","quiet"])
  page("YOUR ORDERS","Signal analysis complete." if evidence else "We have no translation. Sen can replay the exchange.",items)

func choose(i):
 if i<0 or i>=choice_list.size(): return
 var action=choice_list[i][1]
 if action is int:
  close_page()
  atlas.target=-1
  sector.jump(self,action)
  return
 if action.begins_with("lift") or action.begins_with("rota_"):
  decks.act(self,action)
  return
 if action.begins_with("crew_") or action.begins_with("policy_") or action in ["staff","start_drill"]:
  watch.act(action)
  return
 if action.begins_with("aid_"):
  relief.act(self,action)
  return
 if action.begins_with("dispatch_"):
  dispatch.act(self,action)
  return
 match action:
  "intro_guide": flight_guide(true)
  "welcome": welcome()
  "save_info": page("CHECKPOINT UNAVAILABLE","Neither checkpoint could be read. Copy your save files before starting a new campaign if you want to keep them.",[["Back","welcome"]])
  "quit_now": get_tree().quit()
  "save_exit":
   if checkpoint.write(self): get_tree().quit()
   else: page("SAVE FAILED","The campaign is still running. Check available disk space and try saving again.",[["Resume","dismiss"]])
  "load_save":
   close_page()
   if not checkpoint.resume(self): dispatch.tell("No readable campaign save")
  "plot":
   close_page()
   if watch.entered: watch.toggle_room()
   atlas.target=2
   atlas.open(sector.current)
  "return_orbit":
   close_page()
   nav.depart(self,stars.STARS[sector.current].home)
  "reset": get_tree().reload_current_scene()
  "stand":
   seated=false
   camera.position=Vector3(0,1.85,3.8)
   close_page()
  "dismiss": close_page()
  "sen":
   if watch.entered: watch.toggle_room()
   briefing()
  "chat": advanced()
  "ask":
   if not opinion: trust+=6
   opinion=true
   stage=1
   page("ALINA SEN","They may be waiting for us to leave a gap. I think the silence is part of their language. Let me isolate the last three exchanges.",[["Analyse the recording","listen"],["Return to command","chair"]],0)
  "listen":
   stage=1
   evidence=true
   page("ALINA SEN","Three pulses, then six seconds of silence. When our beacon filled the gap, they started again. We can answer by switching the beacon off for exactly six seconds.",[["Return to command","chair"],["Back to the deck","stand"]],0)
  "alert":
   stage=1
   if not red: trust-=3
   red=true
   for strip in status_lights: strip.material_override=finish_material(Color("ff4528"),true)
   page("RED ALERT","Shields up. The pulse is accelerating. No weapons signatures detected.",[["Listen to Sen’s recording","listen"],["Issue orders","chair"]])
  "chair": command()
  "quiet","leave","send":
   if action=="quiet":
    trust+=10
    ending="At the sixth second the signal returns, carrying the rhythm of our own heartbeat. Sen labels the first entry in the Nacre dictionary: a pause. First contact established."
   elif action=="leave":
    ending="The escort leads Meridian beyond the signal. The crew is safe. Sen archives the unanswered call alongside the Nacre recording."
   else:
    trust-=4
    ending="Our identification burst fills the gap. A last pulse crosses the bow. The Nacre monitors go silent at the same instant."
   stage=2
   command()

func _ready():
 add_child(chat)
 chat.answer.connect(func(text):
  if in_chat and is_instance_valid(response):
   response.text=text
   conversation.say(self,text))
 add_child(deck)
 build_deck()
 for child in get_children():
  if child!=deck and child is Node3D and not child is DirectionalLight3D:
   child.reparent(deck)
 interior.install(self)
 add_child(sound)
 add_child(space)
 space.hide()
 for row in [["Meridian","Cruiser",Vector3.ZERO],["Kestrel","Escort",Vector3(-15,3,7)],["Tern","Survey",Vector3(9,-3,-15)]]:
  var hull=Hull.new()
  space.add_child(hull)
  hull.position=row[2]
  hull.construct(self,row[0],row[1])
  fleet.append(hull)
 ship=fleet[0]
 space.add_child(buoy)
 buoy.position=Vector3(0,18,104)
 oval(buoy,Vector3.ZERO,Vector3.ONE*2,GOLD,true)
 for r in [3.,4.]:
  ring(buoy,0,r,.09,ICE,true).rotation.x=1.3
 add_child(camera)
 camera.current=true
 camera.fov=65
 camera.position=Vector3(0,1.85,3.8)
 interface_setup()
 sector.setup(self,sector.sky)
 dispatch.setup(self)
 relief.setup(self)
 watch.setup(self)
 decks.build(self)
 hud.add_child(chart)
 chart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 chart.hide()
 hud.add_child(atlas)
 atlas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 atlas.hide()
 atlas.setup(self)
 nav.reset(self,stars.local)
 nav.render(self)
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 if "--test-chat" in OS.get_cmdline_user_args(): test_chat()
 elif "--test" in OS.get_cmdline_user_args(): check_story()
 elif "--capture" in OS.get_cmdline_user_args(): capture()
 else: welcome()

func welcome(path=checkpoint.PATH):
 var items=[["Take command","dismiss"],["First flight guide","intro_guide"]]
 if not checkpoint.read(self,path).is_empty():
  items.append(["Continue from checkpoint","load_save"])
 elif not checkpoint.read(self,path+".bak").is_empty():
  items.append(["Recover previous checkpoint","load_save"])
 elif FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak"):
  items.append(["Checkpoint unavailable · details","save_info"])
 items.append(["Exit to desktop","quit_now"])
 page("FIRST LIGHT","Nacre orbit     /     First watch\n\nA signal from the ocean floor has followed us into orbit. Each time our beacon transmits, the signal starts again.\n\nScience officer Alina Sen is waiting for your orders. Press O, then 1 to speak to her.",items)
 options.get_child(0).text="M E R I D I A N     /     "+ProjectSettings.get_setting("application/config/version")+"     PREVIEW"
 options.get_child(-1).text="NUMBER KEYS OR CLICK     /     ESC   TAKE COMMAND"

func flight_guide(intro=false):
 var body="Speak to Sen with O, 1. Review First Light and listen to her recording. At the central chair, press E to give orders. J opens your log.\n\nWASD   Walk     •     Mouse   Look     •     F4   Lift\nF5   Save     •     F9   Load     •     F6   Sound"
 if outside:
  body="Tab   Switch ship     •     H   Helm or inspect\nW / S   Thrust     •     Space   Brake\nArrows   Pitch and yaw     •     A / D   Roll\nV   Return to bridge     •     G   Galaxy map\n\nAt Nacre station orbit, face the listening buoy with F at the helm. Approach with W and record with E when in range."
 page("FIRST FLIGHT" if intro else "QUICK REFERENCE",body,[["Back to opening","welcome"]] if intro else [["Resume","dismiss"]])
 options.get_child(-1).text="F1   GUIDE WHEN EXPLORING     /     ESC   RESUME"

func confirm_exit():
 var items=[["Resume","dismiss"]]
 if not tactics.active and not decks.current and not watch.entered:
  items.append(["Save checkpoint and exit","save_exit"])
 items.append(["Exit without saving","quit_now"])
 page("LEAVE COMMAND?","Progress since your last manual checkpoint will be lost if you exit without saving.",items)



func _unhandled_input(e):
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F2 and portrait.visible and not decks.current and not outside:
  conversation.live=not conversation.live
  conversation.refresh(self)
  return
 if e is InputEventKey and e.pressed and not e.echo and not watch.active and not dialogue.visible and not chart.visible and not atlas.visible:
  if e.keycode==KEY_F10:
   hud.visible=not hud.visible
   return
  if e.keycode not in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_SPACE]:
   hud.show()
 if watch.active:
  watch.key(e)
  return
 if nav.destination>=0: return
 if atlas.visible:
  if e is InputEventKey and e.pressed and (not e.echo or e.keycode in [KEY_A,KEY_D,KEY_S,KEY_W,KEY_UP,KEY_DOWN]):
   atlas.handle(self,e.keycode)
  return
 if chart.visible:
  if e is InputEventKey and e.pressed:
   if e.keycode in [KEY_ESCAPE,KEY_I]:
    if not e.echo: chart.hide()
   elif e.keycode==KEY_SPACE:
    if chart.offset==0. and not e.echo: nav.depart(self,chart.selected)
   else: chart.handle(e.keycode)
  return
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_ESCAPE:
   if dialogue.visible: close_page()
   else: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
   return
  if dialogue.visible:
   if in_chat: return
   if e.keycode>=KEY_1 and e.keycode<=KEY_4: choose(e.keycode-KEY_1)
   return
  if e.keycode==KEY_Q:
   confirm_exit()
   return
  if e.keycode==KEY_F1 and not tactics.active and not decks.current and not watch.entered:
   flight_guide()
   return
  if e.keycode in [KEY_F6,KEY_F7]:
   sound.switch(self,e.keycode==KEY_F7)
   return
  if not outside:
   if e.keycode==KEY_F4:
    decks.lift(self)
    return
   if decks.current:
    if e.keycode==KEY_K: decks.travel(self,0)
    if e.keycode==KEY_E: decks.consult(self)
    return
   if e.keycode==KEY_K:
    watch.toggle_room()
    return
   if e.keycode==KEY_O:
    watch.roster()
    return
   if watch.entered:
    if e.keycode==KEY_E: watch.conference()
    return
  if not tactics.active:
   match e.keycode:
    KEY_F8:
     relief.open(self)
     return
    KEY_B:
     dispatch.bulletin(self)
     return
    KEY_F5:
     dispatch.tell("Campaign saved" if checkpoint.write(self) else "Save failed")
     return
    KEY_F9:
     page("LOAD CAMPAIGN","Loading replaces unsaved progress. The previous backup is used if the latest save cannot be read.",[["Load last checkpoint","load_save"],["Cancel","dismiss"]])
     return
   if outside and helm and e.keycode in [KEY_E,KEY_F] and dispatch.interact(self,e.keycode): return
  if e.keycode==KEY_I and not tactics.active:
   chart.open(stars,sector.current)
   return
  if e.keycode==KEY_G and not tactics.active:
   atlas.open(sector.current)
   return
  if e.keycode==KEY_M and not tactics.active:
   routes()
   return
  if e.keycode==KEY_U and not tactics.active:
   nav.depart(self,stars.STARS[sector.current].home)
   return
  if e.keycode==KEY_F11 and outside and not helm:
   cinema=false
   inspection=(inspection+1)%INSPECTION.size()
   inspect_hull()
   return
  if e.keycode==KEY_F3 and outside and not helm:
   inspection=-1
   cinema=not cinema
   if cinema:
    elevation=.18
    distance=15.
   position_orbit()
   return
  if outside and helm:
   if not tactics.active and sector.current>=3 and e.keycode in [KEY_E,KEY_F]:
    atlas.interact(self,e.keycode==KEY_F)
    return
   if not tactics.active and nav.at_port(self):
    match e.keycode:
     KEY_N: sector.hail(ship,self)
     KEY_P:
      sector.inbound=not sector.inbound
      ship.speed=0.
     KEY_L: sector.transfer(ship)
   if e.keycode==KEY_T:
    if tactics.active: tactics.finish(self)
    else: tactics.begin(self)
    return
   if e.keycode==KEY_C:
    tactics.order=(tactics.order+1)%tactics.ORDERS.size()
    return
   if tactics.active:
    if e.keycode==KEY_V: tactics.finish(self)
    elif e.keycode==KEY_TAB:
     for step in range(1,fleet.size()+1):
      var index=(fleet.find(ship)+step)%fleet.size()
      if fleet[index].visible:
       select_ship(index)
       break
     return
    elif e.keycode>=KEY_1 and e.keycode<=KEY_3:
     if fleet[e.keycode-KEY_1].visible: select_ship(e.keycode-KEY_1)
     return
    else:
     tactics.controls(self,e.keycode)
     return
  if e.keycode==KEY_J:
   var log_text="01    Nacre   /   A repeating pattern was detected in the vents. It followed us into orbit."
   if sample: log_text+="\n\nPassive scan   /   "+sample+" recorded six seconds of silence between pulse groups."
   if opinion: log_text+="\n\n02    Hypothesis   /   Sen thinks the gaps may carry meaning."
   if red: log_text+="\n\nAlert   /   Shields raised. No weapons signatures."
   if evidence: log_text+="\n\n03    Verified   /   Three pulses and a six-second silence. The beacon interrupts the exchange."
   if ending!="": log_text+="\n\n04    Outcome   /   "+ending
   if sector.received.max()>0 or sector.cargo>=0:
    log_text+="\n\nSupply circuit    /    "+str(sector.received.reduce(func(a,b): return a+b))+" deliveries. "+sector.manifest()+"."
    if sector.received.min()>0: log_text+=" All three ports are operational."
   if stars.surveyed.has(true):
    log_text+="\n\nStellar surveys    /    %d of 8 filed"%stars.surveyed.count(true)
   var visited_count=0
   for bodies in nav.visited: visited_count+=bodies.size()
   log_text+="\n\nOrbits    %d / 40     •     Field scans    %d / 25     •     Contacts    %d / 5"%[visited_count,atlas.scans.size(),atlas.records.size()]
   if atlas.records.has(sector.current): log_text+="\n"+atlas.records[sector.current]
   page("MISSION LOG",log_text,[["Return","dismiss"]])
   return
  if e.keycode==KEY_V:
   set_exterior(not outside)
   return
  if outside:
   match e.keycode:
    KEY_TAB: select_ship((fleet.find(ship)+1)%fleet.size())
    KEY_1,KEY_2,KEY_3: select_ship(e.keycode-KEY_1)
    KEY_H: set_helm(not helm)
    KEY_F:
     if helm and nav.at_port(self) and sector.current==2 and ship.position.distance_to(buoy.position)>1.:
      sector.inbound=false
      var aim=ship.position.direction_to(buoy.position)
      ship.basis=Basis.looking_at(aim,Vector3.RIGHT if absf(aim.y)>.99 else Vector3.UP,true)
    KEY_E:
     if helm: record_signal()
   return
  if e.keycode==KEY_E:
   if interior.walk.ready():
    watch.talk(conversation.STATIONS.find(interior.walk.visitor))
   elif station=="Science": briefing()
   elif station in ["Tactical","Helm","Operations"]: watch.talk({"Tactical":1,"Operations":2,"Helm":3}[station])
   elif station=="Chair": command()
  if e.keycode==KEY_R and ending!="": get_tree().reload_current_scene()
 if dialogue.visible: return
 if e is InputEventMouseButton and e.pressed:
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  if outside and not helm and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
   inspection=-1
   distance=clamp(distance+(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1),12.,46.)
   position_orbit()
 if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
  if outside:
   if helm: return
   cinema=false
   inspection=-1
   orbit_angle-=e.relative.x*.004
   elevation=clamp(elevation+e.relative.y*.004,-1.47,1.47)
   position_orbit()
   return
  if e.relative.length()>1.: interior.walk.tracking=false
  yaw-=e.relative.x*.002
  pitch=clamp(pitch-e.relative.y*.002,-1.15,1.15)

func _process(dt):
 if chart.visible or atlas.visible:
  relief.banner.hide()
  return
 stars.seconds+=dt
 elapsed+=dt
 sound.update(self,dt)
 conversation.tick(self,dt)
 interior.tick(self,dt)
 sector.advance(dt,self)
 dispatch.tick(self,dt)
 relief.tick(self,dt)
 if nav.destination>=0:
  if not freeze_transit: nav.progress(self,dt)
  nav.render(self)
  return
 nav.rebase(self)
 nav.render(self)
 sector.display(self)
 if dialogue.visible: return
 decks.animate(self,dt)
 decks.invite(self)
 if decks.current:
  decks.move(self,dt)
  return
 if watch.active:
  watch.tick(dt)
  return
 if watch.entered:
  watch.room_step(dt)
  return
 if outside:
  if cinema and not helm:
   orbit_angle+=.13*dt
   elevation=.18+.24*sin(orbit_angle*2.)
   position_orbit()
  if helm:
   var axes=Vector3(key_axis(KEY_DOWN,KEY_UP),key_axis(KEY_LEFT,KEY_RIGHT),key_axis(KEY_D,KEY_A))
   var step=minf(dt,.05)
   if axes.length_squared()>0 or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_SPACE):
    sector.inbound=false
   if sector.inbound and not tactics.active:
    sector.pilot(ship,step)
   elif not tactics.active or not tactics.result:
    ship.steer(step,axes,key_axis(KEY_W,KEY_S),Input.is_key_pressed(KEY_SPACE),tactics.drive(ship))
   if tactics.active:
    tactics.tick(self,step,Input.is_key_pressed(KEY_ENTER))
   else: tactics.formation(self,step)
   position_orbit()
   update_flight()
  return
 if not seated:
  var dir=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
  var p=camera.position+dir.normalized().rotated(Vector3.UP,yaw)*min(dt,.05)*3.3
  p.x=clamp(p.x,-6.4,6.4)
  p.z=clamp(p.z,-4.35,10.15)
  var free=p.length_squared()<54 and Vector2(p.x,p.z-1.7).length()>.78
  for seat in interior.walk.homes:
   if abs(p.x-seat.origin.x)<1.38 and abs(p.z-seat.origin.z+.5)<1.27: free=false
  if p.z>7.0: free=absf(p.x)<1.02 and (absf(p.z-8.3)>.36 or interior.open>.91)
  if free:
   camera.position=p
   if p.z>10.04:
    watch.entered=true
    return
 elif Input.is_key_pressed(KEY_S):
  seated=false
  camera.position=Vector3(0,1.85,3.8)
 camera.rotation=Vector3(pitch,yaw,0)
 var at=camera.position
 station="Chair" if seated or Vector2(at.x,at.z-1.7).length()<2.4 else ""
 if not seated and Vector2(at.x-2.52,at.z+1.74).length()<2.6: station="Science"
 if not seated:
  for i in [0,1,3]:
   var pos=interior.walk.homes[i].origin
   if Vector2(at.x-pos.x,at.z-pos.z).length()<2.45: station=["Helm","Tactical","Science","Operations"][i]
 title.text="  M E R I D I A N      /      01    BRIDGE      •      "+("RED ALERT" if red else "FIRST LIGHT")+"     /     "+objective()
 if interior.walk.visitor>=0:
  var guest=watch.NAMES[conversation.STATIONS.find(interior.walk.visitor)]
  prompt.text=guest+"     /     "+("E   SPEAK     •     E THEN 4   DISMISS" if interior.walk.ready() else ("RETURNING TO STATION" if interior.walk.returning else "APPROACHING COMMAND"))
  return
 if station in ["Science","Tactical","Operations","Helm"]:
  prompt.text="E   "+station.to_upper()+"    •    O   CREW    •    K   READY ROOM"
  return
 prompt.text=("E   COMMAND   /   V   EXTERIOR   /   J   LOG   /   F1   GUIDE   /   G   MAP" if station=="Chair" else "WASD    WALK     /     MOUSE    LOOK     /     F1    GUIDE     /     Q    QUIT")

func press_key(code):
 var event=InputEventKey.new()
 event.keycode=code
 event.pressed=true
 _unhandled_input(event)

func check_fleet():
 var start=camera.position
 press_key(KEY_V)
 if fleet.size()!=3 or deck.visible or not space.visible: return false
 var unique=[]
 for i in range(fleet.size()):
  var vessel=fleet[i]
  var initial=vessel.transform
  var frame=vessel.engineering.get_node("Engineering").mesh
  if frame in unique or frame.get_surface_count()<6: return false
  unique.append(frame)
  if i==0: press_key(KEY_F11)
  for view in range(INSPECTION.size()):
   if inspection!=view or not is_equal_approx(camera.position.distance_to(ship.position),INSPECTION[view].z*ship.spec.size): return false
   if not camera.is_position_in_frustum(ship.position): return false
   for part in ship.find_children("*","MeshInstance3D",true,false):
    if not part.is_visible_in_tree(): continue
    for corner in range(8):
     if not camera.is_position_in_frustum(part.to_global(part.get_aabb().get_endpoint(corner))): return false
   press_key(KEY_F11)
  if vessel.transform!=initial or vessel.speed!=0.: return false
  if ship!=vessel or vessel.collectors.size()!=2: return false
  for cap in vessel.collectors:
   if absf(vessel.to_local(cap.global_position).x)<4.8*vessel.spec.beam*vessel.spec.size: return false
  for axis in [Vector3.RIGHT,Vector3.UP,Vector3.BACK]:
   vessel.steer(.2,axis,1.,false)
   if vessel.basis.is_equal_approx(Basis.IDENTITY): return false
   vessel.transform=initial
  vessel.steer(2.,Vector3.ZERO,1.,false)
  if vessel.speed!=vessel.spec.speed: return false
  press_key(KEY_TAB)
  if vessel.speed!=0. or vessel.position==initial.origin: return false
  vessel.transform=initial
 print("Shipyard: three unique engineering hulls and nine camera views passed")
 press_key(KEY_H)
 if inspection!=-1: return false
 press_key(KEY_E)
 if not helm or sample: return false
 press_key(KEY_F)
 ship.steer(.5,Vector3.ZERO,1.,false)
 if ship.position.y<=0: return false
 ship.position=buoy.position-Vector3.BACK*35
 press_key(KEY_E)
 if sample: return false
 ship.transform=Transform3D.IDENTITY
 press_key(KEY_3)
 var old=ship.transform
 ship.position=buoy.position-Vector3.BACK*35
 press_key(KEY_E)
 ship.transform=old
 press_key(KEY_V)
 if sample!="Tern" or not mission_facts().contains("Tern") or evidence or trust!=50 or stage!=0: return false
 if outside or not camera.position.is_equal_approx(start) or not deck.visible: return false
 sample=""
 select_ship(0)
 telemetry.hide()
 camera.position=start
 camera.rotation=Vector3.ZERO
 print("Fleet: three classes, helm, range gates and bridge return passed")
 return true

func check_drill():
 var before=mission_facts()
 var old=fleet[2].transform
 press_key(KEY_V)
 press_key(KEY_3)
 press_key(KEY_H)
 press_key(KEY_C)
 var initial=fleet[0].position
 tactics.formation(self,.2)
 if initial==fleet[0].position: return false
 press_key(KEY_T)
 if not tactics.active or ship!=fleet[0]: return false
 var u=tactics.units[ship]
 for i in range(3):
  var axis=Vector3.ZERO
  axis[i]=1.
  if tactics.face(ship,axis)!=2*i or tactics.face(ship,-axis)!=2*i+1: return false
 tactics.hit(ship,Vector3.BACK,80.)
 if tactics.effects.shells.size()!=3 or not tactics.effects.shells[ship].node.visible or tactics.effects.bursts.is_empty(): return false
 tactics.effects.advance(1.)
 if tactics.effects.shells[ship].node.visible or not tactics.effects.bursts.is_empty(): return false
 if u.faces[4]!=0 or u.faces[5]!=65 or u.systems[0]!=70 or u.hp!=105: return false
 press_key(KEY_X)
 if u.systems[0]!=100 or tactics.repair<=0: return false
 tactics.hit(ship,Vector3.FORWARD,85.)
 tactics.hit(ship,Vector3.UP,85.)
 if tactics.drive(ship)>=1. or tactics.weapon_range(ship)>=82.: return false
 press_key(KEY_B)
 press_key(KEY_F)
 if tactics.target!=1 or ship.basis.z.dot(ship.position.direction_to(tactics.drones[1].node.position))<.99: return false
 press_key(KEY_G)
 press_key(KEY_R)
 for i in range(400): tactics.tick(self,.05,true)
 if not tactics.result.contains("complete"): return false
 press_key(KEY_T)
 if ship!=fleet[2] or ship.transform!=old or tactics.active or tactics.order!=1: return false
 press_key(KEY_T)
 for v in fleet:
  tactics.units[v].faces.fill(0.)
  tactics.units[v].hp=1.
 for i in range(220): tactics.tick(self,.05,false)
 if not tactics.result.contains("failed"): return false
 press_key(KEY_V)
 if tactics.active or outside or before!=mission_facts() or not buoy.visible: return false
 for v in fleet:
  if not v.visible: return false
 fleet[0].position=initial
 fleet[1].position=Vector3(-15,3,7)
 ship=fleet[0]
 tactics.order=0
 print("Drill: formation, shields, systems, victory, defeat and restore passed")
 return true

func check_sector():
 press_key(KEY_V)
 press_key(KEY_H)
 press_key(KEY_M)
 choose(0)
 if sector.current!=0 or buoy.visible: return false
 press_key(KEY_L)
 if sector.cargo!=-1: return false
 press_key(KEY_P)
 for i in range(120): _process(.05)
 var inventory=sector.stock[0]
 press_key(KEY_L)
 if sector.cargo!=0 or sector.stock[0]!=inventory-1: return false
 press_key(KEY_N)
 if not sector.radio[0].contains(" m"): return false
 press_key(KEY_M)
 choose(0)
 if sector.current!=1: return false
 press_key(KEY_P)
 for i in range(120): _process(.05)
 press_key(KEY_L)
 if sector.cargo!=-1 or sector.received[1]!=1 or not sector.lamps[1].visible: return false
 press_key(KEY_T)
 _process(.05)
 if sector.roots[1].visible: return false
 press_key(KEY_T)
 _process(.05)
 if buoy.visible or not sector.roots[1].visible: return false
 for i in range(800): sector.advance(.05)
 if sector.stock[0]<inventory: return false
 press_key(KEY_M)
 choose(1)
 press_key(KEY_V)
 if sector.current!=2 or not buoy.visible or evidence or trust!=50: return false
 print("Sector: routes, transfer, resupply, hail and isolation passed")
 return true

func check_astronomy():
 if not stars.validate(): return false
 var before=stars.seconds
 var initial=ship.transform
 press_key(KEY_I)
 if not chart.visible: return false
 press_key(KEY_UP)
 _process(1.)
 if chart.offset!=10 or stars.seconds!=before or ship.transform!=initial: return false
 press_key(KEY_HOME)
 press_key(KEY_ENTER)
 if stars.surveyed[2] or chart.offset!=0: return false
 press_key(KEY_RIGHT)
 press_key(KEY_RIGHT)
 press_key(KEY_ENTER)
 press_key(KEY_ESCAPE)
 if chart.visible or not stars.surveyed[2] or not mission_facts().contains("Earth reference flux"): return false
 if trust!=50 or evidence or stage!=0: return false
 print("Astrometry: orbital closure, survey and isolated forecast passed")
 return true

func check_navigation():
 press_key(KEY_I)
 for k in range(4): press_key(KEY_RIGHT)
 press_key(KEY_UP)
 press_key(KEY_SPACE)
 if nav.destination>=0 or not chart.visible: return false
 press_key(KEY_HOME)
 press_key(KEY_SPACE)
 if nav.destination!=4 or sector.roots[2].visible or nav.distance_au<3.: return false
 press_key(KEY_F10)
 if hud.visible: return false
 nav.progress(self,nav.duration*.5)
 nav.render(self)
 if camera.fov<78. or not sunlight.visible: return false
 for craft in fleet:
  if craft.drive_lights.size()!=2 or craft.drive_lights[0].scale.z<4.: return false
 press_key(KEY_F10)
 if not hud.visible: return false
 _process(10.)
 if camera.fov!=65. or ship.drive_lights[0].scale.z>.3: return false
 print("Presentation: transit lens, engine response and HUD restoration passed")
 if stars.local!=4 or not helm or buoy.visible or sector.panel.visible: return false
 press_key(KEY_L)
 press_key(KEY_E)
 press_key(KEY_P)
 if sector.cargo!=-1 or sample or sector.inbound: return false
 press_key(KEY_U)
 _process(10.)
 if not nav.at_port(self) or not buoy.visible: return false
 ship.position=Vector3(2500,40,120)
 var relative=buoy.position-ship.position
 var berth=sector.BERTH-ship.position
 nav.rebase(self)
 if ship.position!=Vector3.ZERO or buoy.position!=relative or sector.roots[2].position+sector.BERTH!=berth: return false
 nav.reset(self,2)
 press_key(KEY_V)
 if outside or trust!=50 or evidence: return false
 print("Navigation: transfer, remote isolation and rebase passed")
 return true

func check_atlas():
 for a in range(stars.STARS.size()):
  for b in range(stars.STARS.size()):
   var route=atlas.path(a,b)
   if route.is_empty() or route.front()!=a or route.back()!=b: return false
   for k in range(1,route.size()):
    if stars.distance(route[k-1],route[k])>atlas.RANGE_LY: return false
 press_key(KEY_G)
 press_key(KEY_RIGHT)
 press_key(KEY_RIGHT)
 if atlas.selected!=5 or atlas.route.size()<3: return false
 press_key(KEY_ENTER)
 if sector.current==5 or atlas.target!=5: return false
 press_key(KEY_G)
 press_key(KEY_ENTER)
 if sector.current!=5 or nav.at_port(self) or not helm: return false
 press_key(KEY_E)
 if not atlas.records.is_empty(): return false
 press_key(KEY_F)
 ship.position=Vector3(0,0,76)
 press_key(KEY_E)
 if not atlas.records.has(5) or not mission_facts().contains("surveyors"): return false
 press_key(KEY_I)
 press_key(KEY_SPACE)
 _process(10.)
 press_key(KEY_E)
 if atlas.scans.size()!=2 or stars.WORLDS[5][0][0]!="Ember 3": return false
 press_key(KEY_G)
 press_key(KEY_HOME)
 press_key(KEY_ENTER)
 press_key(KEY_G)
 press_key(KEY_ENTER)
 if sector.current!=2 or not buoy.visible or trust!=50 or evidence: return false
 press_key(KEY_V)
 print("Atlas: all routes, range gate, rescue, discovery and return passed")
 return true

func check_campaign():
 var path="user://drill-check-%s.tmp"%Time.get_ticks_usec()
 var initial=path+".initial"
 welcome(path)
 if choice_list.size()!=3: return false
 choose(1)
 if choice_list[0][1]!="welcome": return false
 press_key(KEY_ESCAPE)
 press_key(KEY_F1)
 if not dialogue.visible: return false
 choose(0)
 press_key(KEY_Q)
 if not dialogue.visible or choice_list[1][1]!="save_exit": return false
 choose(0)
 if dialogue.visible: return false
 if not checkpoint.write(self,initial): return false
 press_key(KEY_B)
 choose(0)
 press_key(KEY_ENTER)
 if sector.current!=1 or dispatch.phase!="active": return false
 _process(10.)
 press_key(KEY_B)
 _process(6.)
 if dispatch.remaining!=140.: return false
 press_key(KEY_ESCAPE)
 press_key(KEY_E)
 if dispatch.phase!="active": return false
 sector.cargo=1
 ship.position=Vector3(0,7,90)
 if not checkpoint.write(self,path): return false
 _process(151.)
 if dispatch.phase!="late" or trust!=48: return false
 if not checkpoint.resume(self,path) or dispatch.remaining!=140. or sector.cargo!=1 or trust!=50: return false
 press_key(KEY_E)
 if dispatch.phase!="rescued" or trust!=54: return false
 press_key(KEY_B)
 choose(0)
 press_key(KEY_ENTER)
 press_key(KEY_I)
 for i in range(3): press_key(KEY_RIGHT)
 press_key(KEY_SPACE)
 _process(12.)
 press_key(KEY_E)
 if dispatch.phase!="review" or not dialogue.visible: return false
 choose(1)
 if dispatch.phase!="lab" or fleet[2].spec.range!=60: return false
 close_page()
 if not checkpoint.write(self,path) or not checkpoint.resume(self,path) or fleet[2].spec.range!=60: return false
 var damaged=FileAccess.open(path,FileAccess.WRITE)
 damaged.store_string("bad")
 damaged.close()
 welcome(path)
 if choice_list[2][0]!="Recover previous checkpoint": return false
 close_page()
 if not checkpoint.resume(self,path) or fleet[2].spec.range!=48: return false
 if not checkpoint.write(self,path): return false
 welcome(path)
 if choice_list[2][0]!="Continue from checkpoint": return false
 close_page()
 damaged=FileAccess.open(path,FileAccess.WRITE)
 damaged.store_string("bad")
 damaged.close()
 if not checkpoint.resume(self,path) or fleet[2].spec.range!=48: return false
 print("Readiness: guide, quit cancellation and repeated backup recovery passed")
 press_key(KEY_E)
 sector.jump(self,2)
 nav.reset(self,3)
 press_key(KEY_E)
 choose(0)
 if dispatch.phase!="public" or dispatch.guild!=3: return false
 var before=dispatch.clock
 close_page()
 dispatch.tick(self,2.)
 if dispatch.clock-before!=3.: return false
 if not checkpoint.resume(self,initial): return false
 var dir=DirAccess.open("user://")
 for f in [path,path+".bak",initial]: dir.remove(f)
 print("Campaign: checkpoint, deadline, rescue and both rewards passed")
 return true

func check_watch():
 var path="user://watch-check-%s.tmp"%Time.get_ticks_usec()
 press_key(KEY_K)
 if not watch.entered or -camera.basis.z.z<.98: return false
 press_key(KEY_E)
 choose(1)
 if watch.policy!="line abreast" or tactics.order!=2 or watch.standing[1]!=55: return false
 close_page()
 press_key(KEY_K)
 if watch.entered or -camera.basis.z.z>-.98: return false
 if not checkpoint.write(self,path): return false
 watch.policy=""
 watch.standing=[50,50,50]
 if not checkpoint.resume(self,path) or watch.policy!="line abreast" or watch.standing[0]!=48: return false
 DirAccess.open("user://").remove(path)
 press_key(KEY_O)
 choose(1)
 choose(0)
 if not watch.active or outside: return false
 tactics.shake=.29
 interior.tick(self,.016)
 if interior.heads[0].get_parent().rotation.x>-.13: return false
 tactics.shake=0.
 interior.tick(self,.016)
 if interior.heads[0].get_parent().rotation.x<-.09: return false
 watch.execute("win")
 if watch.firing or tactics.result: return false
 watch.execute("red alert")
 watch.execute("focus fire")
 for i in range(500): watch.tick(.05)
 if not tactics.result.contains("complete"): return false
 press_key(KEY_T)
 if tactics.active or watch.active or watch.drills!=1 or tactics.order!=2: return false
 print("Watch: conference, checkpoint and bridge orders passed")
 return true

func check_briefings():
 var walk=interior.walk
 var saved=camera.transform
 var angles=Vector2(yaw,pitch)
 var was_seated=seated
 for i in range(4):
  press_key(KEY_O)
  choose(i)
  choose(3)
  var j=conversation.STATIONS[i]
  if walk.visitor!=j or not seated or dialogue.visible: return false
  var previous=crew[j].position
  for inbound in [false,true]:
   for step in range(230):
    interior.tick(self,.04)
    if not inbound and walk.clock>1.:
     camera.rotation=Vector3(pitch,yaw,0)
     var crown=interior.heads[j].global_position+Vector3.UP*.2
     var screen=camera.unproject_position(crown)/get_viewport().get_visible_rect().size
     if screen.y<.16 or screen.x<.05 or screen.x>.95: return false
    if previous.distance_to(crew[j].position)>.09: return false
    previous=crew[j].position
    for k in range(2):
     var leg=walk.legs[j*2+k]
     if leg[2].position.y<.117: return false
     for segment in range(2):
      if absf(leg[segment].position.distance_to(leg[segment+1].position)-walk.BONE)>.001: return false
     var arm=interior.hands[j*2+k]
     if absf(arm.lower.position.distance_to(arm.hand.position)-.337)>.001: return false
   if not inbound:
    if not walk.ready() or not crew[j].position.is_equal_approx(walk.path[2]): return false
    press_key(KEY_E)
    if conversation.speaker!=i or choice_list.size()!=4: return false
    choose(3)
    if not walk.returning: return false
  if walk.visitor!=-1 or not crew[j].transform.is_equal_approx(walk.homes[j]): return false
  if not walk.chairs[j][0].transform.is_equal_approx(walk.chairs[j][1]): return false
 watch.talk(0)
 choose(3)
 interior.tick(self,2.4)
 press_key(KEY_V)
 interior.tick(self,.04)
 if walk.visitor!=-1: return false
 press_key(KEY_V)
 seated=was_seated
 camera.transform=saved
 yaw=angles.x
 pitch=angles.y
 print("Briefings: four officer round trips and interrupted walk passed")
 return true

func check_interior():
 if not check_briefings(): return false
 if interior.hands.size()!=8: return false
 for step in range(120):
  for rig in interior.hands:
   interior.reach(rig,step*.1,rig.side,step>85,.1)
   var start=rig.upper.position
   var elbow=rig.lower.position
   var wrist=rig.hand.position
   if absf(start.distance_to(elbow)-.337)>.0001 or absf(wrist.distance_to(elbow)-.337)>.0001: return false
   var tip=rig.console.to_local(rig.finger.to_global(Vector3(0,0,-.088)))
   if absf(tip.z-.38)>.027 or tip.y<1.149 or tip.y>1.21 or absf(tip.x)>.95: return false
 print("Bridge: eight articulated arms track angled consoles")

 for i in range(4):
  watch.talk(i)
  if not conversation.speaking or portrait.texture!=conversation.SPEAK: return false
  press_key(KEY_F2)
  if not conversation.screen.visible or conversation.feed.render_target_update_mode!=SubViewport.UPDATE_ALWAYS: return false
  var station=conversation.STATIONS[i]
  var jaw=interior.jaws[station]
  if jaw.get_blend_shape_count()!=1 or jaw.find_blend_shape_by_name("Jaw")!=0: return false
  conversation.say(self,"aou?")
  conversation.tick(self,.14)
  interior.tick(self,.14)
  if jaw.get_blend_shape_value(0)<.5: return false
  conversation.tick(self,10.)
  interior.tick(self,.1)
  if jaw.get_blend_shape_value(0)>.01: return false
  if conversation.speaking or portrait.texture!=conversation.LISTEN: return false
  press_key(KEY_F2)
  if conversation.screen.visible: return false
  if not portrait.visible or portrait.material.get_shader_parameter("cell")!=Vector2(i%2,i>>1): return false
  close_page()
  if portrait.visible: return false
 if not tactics.effects.shells.is_empty(): return false
 print("Dialogue: speaking, listening and live camera passed")
 print("Art: portrait routing, shields and burst cleanup passed")
 if interior.heads.size()!=4 or interior.monitors.size()!=10: return false
 if sound.samples.ship.data.size()!=88200: return false
 var previous=camera.transform
 camera.position=Vector3(0,1.8,6.8)
 interior.tick(self,.5)
 if interior.open<.99: return false
 camera.transform=previous
 interior.tick(self,.5)
 if interior.open>.01: return false
 print("Interior: staffed consoles, door and audio buffer passed")
 return true

func check_story():
 if not check_fleet() or not check_drill() or not check_sector() or not check_astronomy() or not check_navigation() or not check_atlas() or not check_campaign() or not check_watch() or not check_interior() or not decks.check(self) or not relief.check(self):
  push_error("Fleet checks failed")
  get_tree().quit(1)
  return
 set_exterior(true)
 if ship.collectors.size()!=2 or ship.dome.global_position.y<=.82 or not outside:
  get_tree().quit(1)
  return
 set_exterior(false)
 command()
 choose(0)
 choose(1)
 choose(0)
 choose(0)
 choose(0)
 if stage!=2 or trust!=66 or not ending.contains("contact established"):
  push_error("First contact failed")
  get_tree().quit(1)
  return
 briefing()
 if choice_list[0][1]!="reset":
  get_tree().quit(1)
  return
 for path in [0,1]:
  stage=0
  ending=""
  evidence=false
  command()
  choose(1)
  choose(1)
  choose(path)
  if stage!=2 or not red or not ending.contains("escort" if path==0 else "burst"):
   push_error("Alternate ending failed")
   get_tree().quit(1)
   return
 print("First Light: three endings, trust and alert passed")
 get_tree().quit()

var freeze_transit=false

func capture():
 for shot in ["welcome","bridge","engineering","sickbay","lounge","officer","standing","walking","reporting","passage","office","staff","command","dispatch","science","listening","vale","idris","park","camera","vale_live","idris_live","park_live","exterior","cruiser","escort","survey","ventral","hangar","fleet","helm","mayday","approach","atlas","astrometry","warp","harbour","vista","routes","iris","cygnus","drill","impact","channel"]:
  if shot=="welcome": welcome()
  if shot=="bridge": close_page()
  if shot in ["engineering","sickbay","lounge"]:
   press_key(KEY_F4)
   choose(["","engineering","sickbay","lounge"].find(shot))
  if shot=="officer":
   press_key(KEY_K)
   camera.position=Vector3(1.48,1.76,-2.36)
   yaw=-2.09
   pitch=-.17
  if shot in ["standing","walking","reporting"]:
   var walk=interior.walk
   if shot=="standing":
    watch.talk(0)
    choose(3)
    walk.hold=true
    walk.tracking=false
   walk.clock={"standing":1.94,"walking":3.55,"reporting":walk.arrival}[shot]
   interior.tick(self,0.)
   if shot!="reporting":
    camera.position=Vector3(-1.65,1.51,1.01)
    camera.look_at(crew[walk.visitor].position+Vector3.UP*1.04)
    yaw=camera.rotation.y
    pitch=camera.rotation.x
   else:
    camera.position=Vector3(0,1.66,1.28)
    yaw=-.35
    pitch=-.12
  if shot=="passage":
   interior.walk.reset(self)
   seated=false
   pitch=0.
   camera.position=Vector3(0,1.82,5.94)
   yaw=PI
   interior.open=1.
  if shot=="office": press_key(KEY_K)
  if shot=="staff": press_key(KEY_E)
  if shot=="command":
   close_page()
   watch.act("start_drill")
   watch.execute("red alert")
  if shot=="dispatch":
   watch.execute("end drill")
   dispatch.bulletin(self)
  if shot in ["vale","idris","park"]: watch.talk(["sen","vale","idris","park"].find(shot))
  if shot=="listening": conversation.tick(self,10.)
  if shot=="camera":
   watch.talk(0)
   press_key(KEY_F2)
  if shot in ["vale_live","idris_live","park_live"]:
   watch.talk(["camera","vale_live","idris_live","park_live"].find(shot))
  if shot=="exterior":
   press_key(KEY_F2)
   close_page()
   set_exterior(true)
  if shot in ["cruiser","escort","survey","ventral"]:
   if shot=="cruiser" or shot=="ventral": press_key(KEY_F11)
   else: press_key(KEY_TAB)
   hud.hide()
  if shot=="hangar":
   select_ship(0)
   press_key(KEY_F3)
   orbit_angle=PI-.34
   distance=12.
   press_key(KEY_F10)
  if shot=="fleet":
   press_key(KEY_F3)
   orbit_angle=.69
   distance=39.
   elevation=.46
   position_orbit()
   telemetry.hide()
  if shot=="helm":
   select_ship(2)
   set_helm(true)
  if shot=="mayday":
   press_key(KEY_F8)
   if relief.phase=="quiet": choose(0)
  if shot=="approach":
   choose(0)
  if shot=="atlas":
   press_key(KEY_G)
   press_key(KEY_RIGHT)
   press_key(KEY_RIGHT)
   press_key(KEY_RIGHT)
   press_key(KEY_RIGHT)
  if shot=="astrometry":
   press_key(KEY_ESCAPE)
   press_key(KEY_I)
   press_key(KEY_RIGHT)
   press_key(KEY_RIGHT)
  if shot=="warp":
   press_key(KEY_RIGHT)
   press_key(KEY_RIGHT)
   press_key(KEY_SPACE)
   nav.progress(self,nav.duration*.5)
   freeze_transit=true
   press_key(KEY_F10)
  if shot=="harbour":
   freeze_transit=false
   press_key(KEY_F10)
   nav.progress(self,10.)
  if shot=="vista":
   press_key(KEY_F10)
  if shot=="routes":
   press_key(KEY_U)
   nav.progress(self,10.)
   routes()
  if shot=="iris":
   close_page()
   sector.jump(self,0)
  if shot=="cygnus": sector.jump(self,1)
  if shot=="drill":
   sector.jump(self,2)
   press_key(KEY_T)
   press_key(KEY_R)
   press_key(KEY_G)
   tactics.fire(self,ship)
  if shot=="impact":
   press_key(KEY_F10)
   tactics.hit(ship,ship.position+Vector3(7,4,-5),12.)
   tactics.units[ship].cool=0.
   tactics.drones[tactics.target].hp=1.
   tactics.fire(self,ship)
   tactics.effects.advance(.22)
   tactics.effects.hold=true
  if shot=="channel":
   hud.show()
   tactics.finish(self)
   set_exterior(false)
   advanced()
  if shot=="science":
   briefing()
   await get_tree().process_frame
  for i in range(5):
   await get_tree().process_frame
   await RenderingServer.frame_post_draw
  if shot=="science" or shot=="channel":
   print("Conversation panel ",dialogue.get_global_rect()," portrait ",portrait.get_global_rect())
   if not dialogue.is_visible_in_tree() or not portrait.visible or portrait.size.x<500 or dialogue.size.y<640 or dialogue.position.x>get_viewport().get_visible_rect().size.x*.55:
    push_error("Dialogue is outside the visible viewport")
    get_tree().quit(1)
    return
  var result=get_viewport().get_texture().get_image().save_png("../"+shot+".png")
  if result!=OK:
   get_tree().quit(1)
   return
 get_tree().quit()

func mission_facts():
 var fact="First Light. A rhythm heard in the vents on Nacre has followed us into orbit. Its origin is unknown. Our escort awaits orders. An unknown signal changes when our survey beacon stops."
 fact+=" Current system is "+stars.STARS[sector.current].name+". "+sector.manifest()+"."
 fact+=stars.facts(sector.current)
 fact+=" "+dispatch.summary()+" Guild standing %d. Institute standing %d."%[dispatch.guild,dispatch.institute]
 if relief.index>=0:
  var casualty=sector.traffic[relief.index]
  fact+=" "+casualty.call+" is disabled in "+sector.NAMES[casualty.id]+". Open Channel status "+relief.phase+"."
 elif relief.result: fact+=" "+relief.result
 if sector.current>=3 and atlas.scans.has(sector.current*5+stars.local): fact+=" "+atlas.scan_report(self)
 if atlas.records.has(sector.current): fact+=" "+atlas.records[sector.current]
 if sample: fact+=" "+sample+" recorded a six-second silence at the buoy."
 if opinion: fact+=" Sen suspects that gaps matter."
 if red: fact+=" Shields are raised. The pulse accelerated. No weapons signatures detected."
 if evidence: fact+=" Recording confirmed three pulses and a six-second silence."
 if ending: fact+=" Mission outcome: "+ending
 return fact+" Current trust: "+str(trust)+"."

func advanced(index=0):
 watch.speaker=index
 chat.set_officer(index)
 var surname=watch.NAMES[index].get_slice(" ",1)
 page(surname.to_upper()+"    /    OPEN CHANNEL","",[],index)
 if index>0: options.get_child(-1).text=watch.ROLES[index].to_upper()+"     /     TRUST   "+str(watch.standing[index-1])
 in_chat=true
 # Keep the story step visible independently of model-generated text.
 ui_label(options,objective(),16,LIGHT)
 var row=HBoxContainer.new()
 options.add_child(row)
 var provider=OptionButton.new()
 provider.add_item("Ollama")
 provider.add_item("Ollaborate")
 provider.select(int(chat.council))
 provider.item_selected.connect(func(i): chat.council=i==1)
 row.add_child(provider)
 var model=LineEdit.new()
 row.add_child(model)
 model.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 model.placeholder_text="Installed model tag"
 model.text=chat.model
 model.max_length=80
 model.text_changed.connect(func(t): chat.model=t.strip_edges())
 ui_label(options,"Optional • Send shares your question, current briefing and four recent exchanges with the selected local service.",15,WHITE)
 var scroll=ScrollContainer.new()
 scroll.custom_minimum_size=Vector2(510,148)
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 options.add_child(scroll)
 response=ui_label(scroll,chat.last_reply,19,ICE)
 response.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 entry=LineEdit.new()
 entry.placeholder_text="Ask "+surname+"…"
 entry.max_length=480
 options.add_child(entry)
 entry.text_submitted.connect(func(_t): send_question())
 var controls=HBoxContainer.new()
 options.add_child(controls)
 for pair in [["Send",send_question],["Clear chat",clear_chat],["Return",return_officer]]:
  var b=Button.new()
  b.text=pair[0]
  b.custom_minimum_size=Vector2(150,42)
  b.pressed.connect(pair[1])
  controls.add_child(b)
 entry.grab_focus()

func return_officer():
 if watch.speaker==0 and not watch.entered: briefing()
 else: watch.talk(watch.speaker)

func clear_chat():
 chat.cancel()
 chat.history.clear()
 chat.last_reply="Conversation cleared. Mission progress retained."
 conversation.say(self,"")
 response.text=chat.last_reply
 entry.clear()

func send_question():
 if chat.pending: return
 if entry.text.strip_edges()=="" or chat.model=="":
  response.text="Enter a model tag and a question."
  return
 conversation.say(self,"")
 response.text="Awaiting local reply…"
 if chat.submit(entry.text,mission_facts()+watch.facts()):
  entry.clear()
  entry.grab_focus()

func objective():
 if ending!="": return "04    Review the captain’s log"
 if evidence: return "03    Choose a response at the command chair"
 if stage>0: return "02    Review Sen’s recording or issue orders"
 return "01    Consult science about the signal"

func key_axis(positive,negative):
 return int(Input.is_key_pressed(positive))-int(Input.is_key_pressed(negative))

func inspect_hull():
 var view=INSPECTION[inspection]
 orbit_angle=view.x
 elevation=view.y
 distance=view.z
 position_orbit()

func set_exterior(enable):
 inspection=-1
 sector.inbound=false
 outside=enable
 deck.visible=not enable
 space.visible=enable
 if enable:
  saved_position=camera.position
  select_ship(fleet.find(ship))
 else:
  helm=false
  ship.speed=0.
  telemetry.hide()
  camera.position=saved_position
  camera.rotation=Vector3(pitch,yaw,0)

func select_ship(index):
 ship.speed=0.
 ship=fleet[index]
 orbit_angle=.69
 elevation=.29
 distance=18.
 set_helm(helm)
 if inspection>=0: inspect_hull()

func set_helm(enable):
 if enable: inspection=-1
 cinema=false
 sector.inbound=false
 helm=enable
 ship.speed=0.
 title.text="  "+str(ship.name).to_upper()+"     /     "+ship.role.to_upper()+"     /     "+("HELM" if helm else "EXTERIOR")
 prompt.text="TAB   SHIP     •     H   INSPECT     •     I   STARS     •     G   MAP     •     V   BRIDGE" if helm else "TAB   SHIP     •     H   HELM     •     F3   FLYBY     •     F11   INSPECT     •     V   BRIDGE"
 position_orbit()
 update_flight()
 telemetry.show()

func update_flight():
 if tactics.active:
  telemetry.text=tactics.readout(ship)
  prompt.text="ENTER   FIRE     •     TAB   SHIP     •     T   END DRILL     •     V   BRIDGE"
  return
 if not nav.at_port(self):
  var i=sector.current
  var j=stars.local
  var body=stars.state(i,j)
  if i>=3:
   telemetry.text="%s   /   %s\n%.3f AU     •     %+.1f m/s\n\n"%[stars.STARS[i].name,stars.WORLDS[i][j][0],body.r,ship.speed]+atlas.readout(self)+"\n\nU   Contact orbit     G   Plot jump"
   if atlas.target>=0: telemetry.text+="\nCourse    /    "+stars.STARS[atlas.target].name
   return
  telemetry.text="%s   /   %s\n%.3f AU   •   %.2f × Earth flux\nRadius   %d km     Rotation   %d h\n%+.1f m/s    •    U   Return to station orbit"%[stars.STARS[i].name,stars.WORLDS[i][j][0],body.r,body.flux,nav.RADII[i][j],nav.HOURS[i][j],ship.speed]
  return
 var r=ship.position.distance_to(buoy.position)
 var task="Nacre buoy    %d m    /    scan within %d m"%[ceil(r),ship.spec.range]
 if sector.current!=2: task="M   Routes   /   First Light at Nacre"
 elif ending: task="First Light complete    /    J   Log"
 elif sample: task=sample+" recorded the gap    /    V   Return to Sen"
 elif helm and r<=ship.spec.range: task="E    Record the pulse passively"
 telemetry.text="01   Meridian     02   Kestrel     03   Tern\n%s   ·   %d m/s max   ·   %d m sensors"%[ship.role,ship.spec.speed,ship.spec.range]
 if helm:
  if atlas.target>=0: telemetry.text+="\nG   Continue to "+stars.STARS[atlas.target].name
  if sector.current==2 and not sample and not ending: telemetry.text+="\nF   Face listening buoy"
  telemetry.text+="\nF8   Calls    •    C   Formation   /   "+tactics.ORDERS[tactics.order]+"     •     T   Combat drill"
  telemetry.text+="\n\n%+.1f m/s    •    "%ship.speed+task+"\nW/S   Thrust    Arrows   Steer    A/D   Roll    Space   Brake"

func record_signal():
 if sector.current!=2 or not nav.at_port(self): return
 if ending or sample or ship.position.distance_to(buoy.position)>ship.spec.range: return
 sample=str(ship.name)
 ship.speed=0.

func position_orbit():
 if helm:
  camera.position=ship.position+ship.basis*Vector3(0,5,-17)*ship.spec.size
  camera.look_at(ship.position+ship.basis.z*9,ship.basis.y)
  if tactics.shake>0.:
   camera.position+=ship.basis*Vector3(sin(elapsed*94.),cos(elapsed*79.),0)*tactics.shake*1.6
  return
 var axis=Vector3(sin(orbit_angle)*cos(elevation),sin(elevation),cos(orbit_angle)*cos(elevation))
 camera.position=ship.position+ship.basis*axis*distance*ship.spec.size
 camera.look_at(ship.position,ship.basis.y)

func test_chat():
 command()
 choose(0)
 advanced()
 var before=mission_facts()
 for i in range(6):
  chat.council=i%2==1
  entry.text="Question "+str(i)
  send_question()
  while chat.pending: await get_tree().process_frame
  if not response.text.begins_with("Advisory") or before!=mission_facts() or stage!=0 or evidence or ending!="":
   push_error("Dialogue channel failed: "+response.text)
   get_tree().quit(1)
   return
 if chat.history.size()!=8:
  get_tree().quit(1)
  return
 for idx in [1,2,3]:
  advanced(idx)
  if not chat.history.is_empty():
   get_tree().quit(1)
   return
  for council in [false,true]:
   chat.council=council
   entry.text="Question"
   send_question()
   while chat.pending: await get_tree().process_frame
   if not response.text.begins_with("Advisory") or before!=mission_facts():
    get_tree().quit(1)
    return
 advanced()
 chat.council=false
 chat.model="missing"
 entry.text="Question"
 send_question()
 while chat.pending: await get_tree().process_frame
 if response.text!=chat.FAILED:
  get_tree().quit(1)
  return
 clear_chat()
 briefing()
 choose(0)
 if not evidence or not chat.history.is_empty():
  get_tree().quit(1)
  return
 print("Optional dialogue: both backends, state isolation, memory limit and fallback passed")
 get_tree().quit()
