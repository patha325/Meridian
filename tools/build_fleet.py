"""Rebuild the three engineering hulls with blender -b -t 2 -P tools/build_fleet.py."""
from pathlib import Path
from math import sin, cos, tau, copysign
import bpy

out = Path(__file__).resolve().parents[1] / "godot/art"
bpy.ops.wm.read_factory_settings(use_empty=True)

def paint(name, rgb, metallic=.35, glow=0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes.get('Principled BSDF')
    b.inputs['Base Color'].default_value = (*rgb, 1)
    b.inputs['Metallic'].default_value = metallic
    b.inputs['Roughness'].default_value = .32
    if glow:
        b.inputs['Emission Color'].default_value = (*rgb, 1)
        b.inputs['Emission Strength'].default_value = glow
    return m

white = paint('Pearl', (.72,.766,.8))
steel = paint('Alloy', (.26,.33,.41), .58)
ink = paint('Inset', (.013,.028,.051))
gold = paint('Gilt', (.83,.5,.21), .68)
red = paint('Vermilion', (.45,.04,.018))
teal = paint('Pelagic', (.018,.29,.34))
blue = paint('Receiver', (.045,.58,1), .08, 2)
fire = paint('Thrust', (1,.081,.013), .08, 3)
warm = paint('Cabin', (1,.69,.32), .08, 1.8)

# Sections in ship coordinates (bow +Z). One mesh with material groups per GLB.
def piece(mat, rows, power=.55, count=12, across=False):
    first = len(verts)
    def curve(v):
        return copysign(abs(v)**power,v)
    for z,x,y,w,h in rows:
        for i in range(count):
            angle=tau*i/count
            u=x+w*curve(cos(angle))
            v=y+h*curve(sin(angle))
            verts.append((z,u,v) if across else (u,-z,v))
    for j in range(len(rows)-1):
        for i in range(count):
            a=first+j*count+i
            b=first+j*count+(i+1)%count
            faces.append(((a,b,b+count,a+count),mat,True))
    faces.append((tuple(reversed(range(first,first+count))),mat,False))
    faces.append((tuple(range(len(verts)-count,len(verts))),mat,False))

def plate(mat,x,y,z,w,h,d):
    piece(mat,[(z+t*d/2,x,y,w/2,h/2) for t in (-1,1)],.32,8)

def body(role):
    # Both end stations mate to shared hangar and deflector fittings.
    widths = {'cruiser':[.67,.88,1.08,1.26,1.21],
              'escort':[.99,1.47,1.66,1.7,1.38],
              'survey':[.79,1.13,1.35,1.39,1.16]}[role]
    rows=[(-5.43,0,-.89,.51,.28)]
    for z,w,y,h in zip([-4.65,-3.35,-1.7,0,1.72],widths,
                       [-.85,-.83,-.96,-1.17,-1.29],[.4,.51,.83,1.18,1.09]):
        rows.append((z,0,y,w,h))
    rows.extend([(2.45,0,-1.34,1.03,.96),(2.68,0,-1.34,.88,.86)])
    piece(white,rows,.51 if role=='escort' else .86,32)
    piece(steel,[(z,0,y,w*1.012,.154) for z,x,y,w,h in rows],.48)
    piece(ink,[(z,0,y,w*1.023,.098) for z,x,y,w,h in rows],.44)
    # Windows follow the actual outer skin, including the rising stern.
    for a,b in zip(rows,rows[1:]):
        for n in range(3):
            z,_,y,w,_=[i+(j-i)*(n+.5)/3 for i,j in zip(a,b)]
            for s in (-1,1):
                plate(blue if n==0 else warm,s*w*1.024,y,z,.044,.069,min(.16,(b[0]-a[0])*.21))
    piece(steel,[(-3.13,0,-1.17,.23,.09),(-1.6,0,-1.69,.43,.13),
                 (0,0,-2.27,.55,.18),(1.6,0,-2.3,.47,.12),(2.23,0,-2.17,.24,.055)])
    # Saddle rises into the primary hull.
    piece(white,[(-2.6,0,-.41,.36,.19),(-1,0,-.01,.57,.45),
                 (.4,0,.14,.83,.62),(1.61,0,.15,.65,.56),(2.11,0,.16,.28,.3)])
    for s in (-1,1):
        piece(ink,[(-1,s*.56,.03,.052,.11),(.4,s*.815,.14,.053,.18),(1.61,s*.64,.18,.036,.095)])
        for k in range(6):
            plate(warm,s*(.634+.039*k),.105+.014*k,-.8+.216*k,.05,.058,.124)

def cruiser(s):
    # Twin swept shoulders around a recessed launch trench.
    def sweep(mat,dy,scale):
        piece(mat,[(z,s*x,y+dy*h,w*scale,h*scale) for z,x,y,w,h in
            [(-4.46,.65,-.31,.24,.2),(-3.87,.86,-.16,.41,.26),(-2.5,1.05,.14,.55,.31),
             (-1.35,1.24,.51,.73,.32),(-.28,1.55,.71,.83,.38),(1.28,1.98,.78,.62,.22)]])
    sweep(white,0,1)
    sweep(gold,.93,.24)
    plate(ink,s*.65,-.31,-4.47,.45,.28,.055)
    plate(fire,s*.65,-.31,-4.51,.36,.109,.04)
    for k in range(6):
        plate(steel,s*(.91+.036*k),.175+.047*k,-3.55+k*.22,.44,.066,.094)

def escort(s):
    # Broad delta shoulders and inset paired impulse banks.
    piece(steel,[(-4.65,s*2.7,.32,.38,.16),(-3.92,s*2.14,.36,1.29,.34),
                 (-2.52,s*1.78,.41,1.85,.49),(-.5,s*1.34,.56,1.33,.43),(2,s*.84,.57,.69,.23)])
    piece(white,[(-4.61,s*2.68,.54,.42,.09),(-3.8,s*2.45,.64,.96,.21),
                 (-2.42,s*2,.81,1.42,.26),(-.5,s*1.69,.86,1.08,.24),(1.6,s*1.28,.92,.6,.16)])
    piece(red,[(-4.47,s*2.72,.637,.15,.034),(-3.78,s*2.56,.84,.18,.044),
               (-2.42,s*2.44,1.062,.17,.041),(-.51,s*2.03,1.092,.078,.032)])
    piece(ink,[(-4.72,s*2.68,.34,.45,.2),(-4.1,s*2.68,.35,.47,.22)])
    for k in (-1,1):
        plate(fire,s*2.68,.34+k*.073,-4.73,.72,.066,.046)
    for k in range(5):
        plate(ink,s*(2.08-.089*k),.88+.046*k,-3.59+.239*k,.47,.059,.14)
    piece(white,[(-4.2,s*.79,-.67,.22,.21),(-3.47,s*1.16,-.26,.55,.66),
                 (-1.76,s*1.16,.06,.65,.65),(.3,s*.91,.31,.61,.45)])

def survey():
    # Receiver arc with a continuous illuminated trailing edge, below the engines.
    piece(white,[(-4.77,0,.03,.23,.66),(-4.18,0,.17,.54,1.03),(-3.14,0,.02,.31,.67)])
    def arc(x):
        return 4.53-.11*x*x,1.06+.027*x*x
    for m,shift,w,h in [(white,0,.61,.23),(teal,.39,.27,.198),(ink,.58,.12,.136),(blue,.69,.044,.043)]:
        piece(m,[(i/4,arc(i/4)[0]+shift,arc(i/4)[1],w,h) for i in range(-19,20)],.47,12,True)
    for i in range(-11,12):
        x=i*.4
        d,y=arc(x)
        plate(steel,x,y+.226,-d,.062,.047,.76)
    for s in (-1,1):
        piece(white,[(-3.24,s*4.68,1.61,.12,.17),(-2.64,s*4.68,1.63,.37,.38),
                     (-1.8,s*4.68,1.64,.42,.42),(-.45,s*4.68,1.7,.17,.21)])
        plate(blue,s*4.68,1.61,-3.25,.21,.23,.04)
        piece(teal,[(-2.92,s*4.68,1.86,.064,.043),(-1.84,s*4.68,2.053,.14,.055),(-.64,s*4.68,1.93,.043,.04)])

for role in ('cruiser','escort','survey'):
    verts,faces=[],[]
    body(role)
    if role=='survey':
        survey()
    else:
        for s in (-1,1):
            (escort if role=='escort' else cruiser)(s)
    mesh=bpy.data.meshes.new(role)
    mesh.from_pydata(verts,[],[f[0] for f in faces])
    materials=list(dict.fromkeys(f[1] for f in faces))
    for m in materials: mesh.materials.append(m)
    for poly,(_,m,smooth) in zip(mesh.polygons,faces):
        poly.material_index=materials.index(m)
        poly.use_smooth=smooth
    assert not mesh.validate()
    obj=bpy.data.objects.new('Engineering',mesh)
    bpy.context.collection.objects.link(obj)
    bpy.ops.export_scene.gltf(filepath=str(out/(role+'.glb')),export_format='GLB',export_animations=False)
    bpy.data.objects.remove(obj,do_unlink=True)
