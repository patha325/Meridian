extends Node
# Runtime ship machinery, ventilation and short console confirmations.
const RATE=22050
var bed=AudioStreamPlayer.new()
var effects=AudioStreamPlayer.new()
var samples={}
var muted=false
var spoken=false
var voices=[]
var alarm=false
var last_jump=false
var available=false

func wave(mode,seconds):
 var stream=AudioStreamWAV.new()
 var count=int(seconds*RATE)
 var bytes=PackedByteArray()
 bytes.resize(count*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=419
 var air=0.
 for i in range(count):
  var t=float(i)/RATE
  var x=float(i)/count
  air=air*.94+rng.randf_range(-.06,.06)
  var value=0.
  match mode:
   "ship": value=.19*sin(TAU*62*t)+.11*sin(TAU*124.5*t)+.049*sin(TAU*187*t)+air*.45
   "door": value=air*1.7+.065*sin(TAU*(140.-64.*x)*t)
   "alarm": value=.26*sin(TAU*(365.+85.*x)*t)*(.5-.5*cos(4.*PI*x))
   "drive": value=.22*sin(TAU*(52.+114.*x)*t)+air*.55
   "confirm": value=.16*sin(TAU*(850.+240.*x)*t)
  if mode!="ship": value*=sin(PI*x)
  bytes.encode_s16(i*2,int(clampf(value,-.98,.98)*32767.))
 stream.data=bytes
 stream.mix_rate=RATE
 stream.format=AudioStreamWAV.FORMAT_16_BITS
 if mode=="ship":
  stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
  stream.loop_end=count
 return stream

func _ready():
 add_child(bed)
 add_child(effects)
 available=DisplayServer.get_name()!="headless" and DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH)
 for pair in [["ship",2.],["door",.61],["alarm",.98],["drive",1.3],["confirm",.115]]:
  samples[pair[0]]=wave(pair[0],pair[1])
 bed.stream=samples.ship
 bed.volume_db=-20.
 effects.volume_db=-10.
 if AudioServer.get_driver_name()!="Dummy": bed.play()

func cue(id):
 if muted or AudioServer.get_driver_name()=="Dummy": return
 effects.stream=samples[id]
 effects.play()

func acknowledge(words):
 cue("confirm")
 if spoken and not muted and not voices.is_empty():
  DisplayServer.tts_speak(words,voices[0],74,1.,1.,0,true)

func switch(g,voice):
 if voice:
  if available: voices=DisplayServer.tts_get_voices_for_language("en")
  spoken=not spoken and not voices.is_empty()
  if not spoken and available: DisplayServer.tts_stop()
  g.dispatch.tell("Vale voice enabled" if spoken else ("No English system voice" if voices.is_empty() else "Voice disabled"))
  if spoken: acknowledge("Tactical standing by.")
 else:
  muted=not muted
  bed.stream_paused=muted
  if muted:
   effects.stop()
   if available: DisplayServer.tts_stop()
  g.dispatch.tell("Ship audio muted" if muted else "Ship audio restored")

func update(g,dt):
 var red=g.tactics.red if g.tactics.active else g.red
 if red and not alarm: cue("alarm")
 alarm=red
 var jump=g.nav.destination>=0
 if jump and not last_jump: cue("drive")
 last_jump=jump
 var level=-26. if g.watch.entered else (-17. if red else -20.)
 bed.volume_db=move_toward(bed.volume_db,level,dt*11.)
 bed.pitch_scale=move_toward(bed.pitch_scale,1.+absf(g.ship.speed)*.011+(.22 if jump else 0.),dt*.8)
