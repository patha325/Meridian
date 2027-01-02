extends RefCounted

const LISTEN=preload("res://art/staff.webp")
const SPEAK=preload("res://art/replies.webp")
const STATIONS=[2,1,3,0]
var feed=SubViewport.new()
var lens=Camera3D.new()
var screen=TextureRect.new()
var caption=Label.new()
var live=false
var speaker=-1
var remaining=0.
var elapsed=0.
var speech=0.
var rounded=0.
var lift=0.
var beats=[]
var duration=0.
var speaking=false

func setup(g):
 feed.size=Vector2i(672,816)
 feed.render_target_update_mode=SubViewport.UPDATE_DISABLED
 feed.msaa_3d=Viewport.MSAA_2X
 feed.world_3d=g.get_viewport().world_3d
 g.add_child(feed)
 feed.add_child(lens)
 lens.current=true
 lens.near=.035
 var key=OmniLight3D.new()
 key.position=Vector3(-.28,.21,-.43)
 key.light_color=Color("ffe3cb")
 key.light_energy=.34
 key.omni_range=1.05
 lens.add_child(key)
 key.hide()
 screen.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 screen.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
 screen.texture=feed.get_texture()
 g.portrait.add_child(screen)
 screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 screen.hide()
 g.portrait.add_child(caption)
 caption.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
 caption.offset_left=24
 caption.offset_right=307
 caption.offset_top=-69
 caption.offset_bottom=-23
 var card=g.card()
 card.set_content_margin_all(12)
 caption.add_theme_stylebox_override("normal",card)
 caption.add_theme_font_size_override("font_size",15)
 caption.add_theme_color_override("font_color",g.ICE)
 caption.mouse_filter=Control.MOUSE_FILTER_IGNORE

func bind(g,index,words):
 speaker=index
 elapsed=0.
 g.portrait.material.set_shader_parameter("push",0.)
 say(g,words)
 refresh(g)

func say(g,words):
 remaining=clampf(words.length()/17.,1.7,9.) if speaker>=0 and words!="" else 0.
 duration=remaining
 speech=0.
 rounded=0.
 lift=0.
 beats.clear()
 # Text cadence only. A punctuation hold leaves the jaw at rest.
 for c in words.to_lower().left(480):
  var beat=Vector3(.29,0.,0.)
  if c in "aeiäé": beat=Vector3(.89,0.,.31)
  elif c in "ouöå": beat=Vector3(.66,.8,.19)
  elif c in "bmp ": beat=Vector3.ZERO
  elif c in ".!?,…":
   beat=Vector3(0.,0.,.96 if c=="?" else .04)
   for i in range(3 if c=="," else 5): beats.append(beat)
  beats.append(beat)
 pose(g,remaining>0.)

func pose(g,on):
 speaking=on
 g.portrait.texture=SPEAK if on else LISTEN
 if speaker<0: return
 var state="REPORTING" if on else "LISTENING"
 if g.decks.current or g.outside: caption.text=state
 else: caption.text=state+"     /     F2   "+("Portrait" if screen.visible else "Station camera")

func refresh(g):
 screen.visible=live and speaker>=0 and not g.outside and g.decks.current==0
 lens.get_child(0).visible=screen.visible
 feed.render_target_update_mode=SubViewport.UPDATE_ALWAYS if screen.visible else SubViewport.UPDATE_DISABLED
 if screen.visible:
  var h=g.interior.heads[STATIONS[speaker]]
  h.rotation.y=angle_for(h)-h.get_parent().rotation.y
  frame(h)
 pose(g,speaking)

func angle_for(h):
 return .53*signf(h.global_position.x)

func frame(h):
 var turn=angle_for(h)+h.get_parent().get_parent().rotation.y
 var anchor=h.global_position
 var radius=.86+.018*sin(elapsed*.67)
 lens.global_position=anchor+Vector3(-sin(turn)*radius,.047+.009*sin(elapsed*.92),-cos(turn)*radius)
 lens.look_at(anchor-Vector3.UP*.115)
 lens.fov=61.-2.*smoothstep(0.,2.8,elapsed)

func tick(g,dt):
 if speaker<0: return
 elapsed+=dt
 g.portrait.material.set_shader_parameter("push",smoothstep(0.,4.,elapsed)*.034)
 remaining=maxf(0.,remaining-dt)
 if remaining<=0. and speaking: pose(g,false)
 var target=Vector3.ZERO
 if speaking and not beats.is_empty():
  target=beats[clampi(int((1.-remaining/duration)*beats.size()),0,beats.size()-1)]
 speech=move_toward(speech,target.x,dt*11.)
 rounded=move_toward(rounded,target.y,dt*9.)
 lift=move_toward(lift,target.z,dt*4.)
 if screen.visible: frame(g.interior.heads[STATIONS[speaker]])
