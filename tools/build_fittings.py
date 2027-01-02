"""Rebuild Meridian's original glTF assets with blender -b -t 2 -P tools/build_fittings.py."""
import bpy
import math
from pathlib import Path
from math import sin, cos, tau
out = Path(__file__).resolve().parents[1] / 'godot' / 'art'
bpy.ops.wm.read_factory_settings(use_empty=True)

def mat(name, rgb, rough=.42, metal=.05, lit=False):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    m.use_fake_user=True
    shader=m.node_tree.nodes.get('Principled BSDF')
    shader.inputs['Base Color'].default_value=(*rgb,1)
    shader.inputs['Metallic'].default_value=metal
    shader.inputs['Roughness'].default_value=rough
    if lit:
        shader.inputs['Emission Color'].default_value=(*rgb,1)
        shader.inputs['Emission Strength'].default_value=2
    return m

pearl=mat('Porcelain',(.68,.75,.81),.28,.32)
frame=mat('Titanium',(.086,.119,.161),.31,.76)
ink=mat('Ceramic',(.009,.021,.036),.24)
pad=mat('Upholstery',(.024,.049,.078),.68)
brass=mat('Champagne',(.81,.48,.175),.27,.68)
ice=mat('Light guide',(.18,.75,1.),lit=True)
amber=mat('Impulse', (1.,.092,.014),lit=True)
cloth=mat('Weave',(.012,.026,.067),.81,0)
trim=mat('Department',(.05,.21,.30),.74,0)

def finish(obj,m):
    obj.data.materials.append(m)
    return obj

def block(x,y,z,w,h,d,m,r=.015,tilt=0):
    # Inputs in Godot coordinates. Blender Z is up.
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x,-z,y))
    obj=bpy.context.object
    obj.scale=(w,d,h)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    obj.rotation_euler.x=tilt
    if r:
        b=obj.modifiers.new('Machined edge','BEVEL')
        b.width=min(r,.46*min(w,h,d))
        b.segments=3
        b.harden_normals=True
        obj.modifiers.new('Planar normals','WEIGHTED_NORMAL')
    return finish(obj,m)

def loft(rows,m,p=.62,n=40):
    verts=[]
    def rounded(x): return math.copysign(abs(x)**p,x)
    for y,width,depth,z in rows:
        for i in range(n):
            a=tau*i/n
            verts.append((width*rounded(cos(a)),depth*rounded(sin(a))-z,y))
    faces=[(j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i) for j in range(len(rows)-1) for i in range(n)]
    faces.extend([tuple(reversed(range(n))),tuple(range(len(verts)-n,len(verts)))])
    mesh=bpy.data.meshes.new(m.name)
    mesh.from_pydata(verts,[],faces)
    for face in list(mesh.polygons)[:-2]: face.use_smooth=True
    obj=bpy.data.objects.new(m.name,mesh)
    bpy.context.collection.objects.link(obj)
    return finish(obj,m)

def save(name):
    bpy.ops.object.select_all(action='SELECT')
    bpy.context.view_layer.objects.active=bpy.context.selected_objects[0]
    bpy.ops.object.convert(target='MESH')
    bpy.ops.object.join()
    obj=bpy.context.object
    obj.name=name
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',export_animations=False,export_cameras=False,export_lights=False)
    bpy.ops.object.delete()

loft([(0,.34,.34,0),(.04,.37,.37,0),(.1,.26,.26,0),(.13,.185,.185,0),(.39,.17,.17,0),(.44,.34,.29,0)],frame,1)
loft([(.1,.26,.26,0),(.114,.23,.23,0)],ice,1)
loft([(.41,.37,.32,0),(.48,.47,.42,0),(.56,.47,.43,0)],pearl,.45)
block(0,.58,-.06,.84,.16,.79,pad,.074)
loft([(.46,.395,.088,.29),(.74,.449,.094,.341),(1.17,.43,.09,.393),(1.29,.336,.093,.405),(1.33,.266,.086,.402)],pearl,.48)
for j in range(5):
    block(0,.716+j*.12,.218+j*.014,.75-j*.016,.116,.147,pad,.043,-.114)
block(0,1.269,.302,.59,.18,.194,ink,.073)
block(0,1.003,.484,.46,.54,.041,frame,.024)
for i in range(6):
    block(0,.867+i*.044,.51,.315-.014*i,.015,.013,ink,.003)
block(0,1.198,.511,.215,.022,.018,ice)
for s in (-1,1):
    block(s*.46,.69,.1,.107,.44,.27,frame,.048,-.26)
    block(s*.46,.852,-.035,.175,.105,.795,pearl,.05)
    block(s*.46,.91,-.037,.156,.036,.732,ink)
    for j in range(6):
        block(s*.46,.932,-.339+j*.042,.104,.011,.018,brass if j==0 else ice,.002)
    block(s*.327,.982,.46,.027,.55,.051,brass,.01,-.11)
save('command_seat')

loft([(.012,1.08,.46,0),(.093,1.21,.52,0),(.16,1.14,.47,0)],frame,.47)
loft([(.16,1.11,.45,0),(.19,1.1,.45,0)],ice,.47)
loft([(.19,1.1,.45,0),(.59,.955,.35,-.061),(.82,1.08,.42,-.036),(.96,1.36,.54,0)],pearl,.47)
loft([(.951,1.36,.54,0),(.99,1.428,.581,0)],brass,.47)
loft([(.99,1.428,.581,0),(1.071,1.46,.60,0),(1.124,1.392,.572,0)],ink,.47)
for s in (-1,1):
    block(s*.724,.53,.352,.32,.50,.078,frame,.037,.13)
    for i in range(7):
        block(s*.724,.4+i*.04,.401-i*.005,.217,.015,.012,ink if i else ice,0)
    block(s*1.235,1.13,0,.127,.013,.56,frame)
    for k in range(4): block(s*1.235,1.14,.12*k-.20,.096,.018,.062,brass if k==1 else ice,.004)
save('flight_console')

loft([(-.411,.20,.153,0),(-.39,.213,.162,0),(-.265,.209,.154,0),(-.2,.213,.153,0),(-.19,.216,.16,0),(-.17,.215,.154,0),(.04,.252,.166,-.012),(.13,.273,.164,-.016),(.163,.276,.164,-.016)],cloth,.9)
loft([(.159,.277,.165,-.016),(.17,.28,.166,-.016)],brass,.9)
loft([(.17,.28,.166,-.016),(.23,.306,.16,-.015),(.261,.285,.148,-.01),(.294,.205,.135,0),(.319,.114,.106,0)],trim,.9)
loft([(.302,.128,.116,0),(.365,.115,.11,0)],cloth,1)
loft([(.365,.115,.11,0),(.372,.116,.111,0)],brass,1)
block(0,-.004,-.18,.012,.33,.011,frame,.004)
for i in range(3): block(.091+.022*i,.221,-.166+.004*i,.014,.026,.014,brass,.005)
save('duty_jacket')

# Aft shuttle bay, recessed doors and ribbed impulse vents.
block(0,0,0,1.52,.645,1.22,pearl,.18)
block(0,-.013,-.596,1.19,.435,.105,frame,.045)
for i in range(6): block(0,-.151+.057*i,-.651,.814,.042,.022,ink,.005)
block(0,.175,-.658,.761,.027,.012,ice,.005)
for side in [-1,1]:
    block(.73*side,.043,-.19,.349,.329,.84,ink,.081)
    for i in range(4): block(.73*side,-.043+.059*i,-.609,.225,.032,.026,amber,.006)
    block(.575*side,.329,0,.064,.045,.66,brass)
save('hangar')
