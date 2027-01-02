extends RefCounted

var shells={}
var bursts=[]
var hold=false

func equip(g,arena,v):
 var shell=g.oval(arena,Vector3.ZERO,Vector3.ONE,g.ICE)
 shell.mesh.radial_segments=64
 shell.mesh.rings=32
 shell.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://shield.gdshader")
 shell.material_override=mat
 shell.hide()
 var extent=Vector3(maxf(6.6,v.spec.span+.95),maxf(3.68,v.spec.lift+1.),9.)*v.spec.size
 shells[v]={"node":shell,"extent":extent,"age":1.}

func impact(v,source,leak):
 var entry=shells[v]
 var d=v.basis.inverse()*(source-v.position)
 var direction=(d/entry.extent).normalized()
 entry.age=0.
 entry.node.material_override.set_shader_parameter("strike",direction)
 entry.node.material_override.set_shader_parameter("breach",1. if leak>0. else 0.)
 if leak>0.: burst(v.builder,entry.node.get_parent(),v.position+v.basis*(direction*entry.extent*.63),.55)
 align_shell(v,entry)

func align_shell(v,entry):
 entry.node.visible=v.visible and entry.age<1.
 if not entry.node.visible: return
 entry.node.transform=Transform3D(v.basis.scaled_local(entry.extent*2.),v.position)
 entry.node.material_override.set_shader_parameter("age",entry.age)

func burst(g,arena,point,power):
 var root=g.group(arena,point)
 var flash=g.oval(root,Vector3.ZERO,Vector3.ONE,Color("ffe8a6"),true)
 var light=OmniLight3D.new()
 light.light_color=Color("ff8436")
 light.omni_range=14.*power
 root.add_child(light)
 var shards=[]
 for i in range(24):
  var y=1.-(i+.5)/12.
  var d=Vector3(sqrt(1.-y*y)*cos(i*2.4),y,sqrt(1.-y*y)*sin(i*2.4))
  var spark=g.box(root,Vector3.ZERO,Vector3(.09,.09,1.3),Color("ff682e") if i%3 else g.LIGHT,true)
  spark.basis=Basis.looking_at(d)
  shards.append([spark,d*(5.+i%7)])
 bursts.append({"root":root,"flash":flash,"lamp":light,"shards":shards,"age":0.,"power":power})

func advance(dt):
 if hold: return
 for v in shells:
  var entry=shells[v]
  if entry.age<1.:
   entry.age=minf(1.,entry.age+dt/.78)
   align_shell(v,entry)
 for b in bursts.duplicate():
  b.age+=dt/.82
  var t=b.age
  if t>=1.:
   b.root.queue_free()
   bursts.erase(b)
   continue
  b.flash.scale=Vector3.ONE*b.power*(.05+6.*sin(sqrt(t)*PI)*(1.-t))
  b.lamp.light_energy=5.*b.power*(1.-t)*(1.-t)
  for piece in b.shards:
   piece[0].position=piece[1]*b.power*sqrt(t)
   piece[0].scale=Vector3.ONE*b.power*(1.-t)

func clear():
 shells.clear()
 bursts.clear()
 hold=false
