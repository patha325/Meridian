"""Build the four original Meridian head rigs. blender -b -t 2 -P tools/build_heads.py"""
import bpy
from math import sin,cos,pi,exp,sqrt,tau
from pathlib import Path
out=Path(__file__).resolve().parents[1]/'godot'/'art'
bpy.ops.wm.read_factory_settings(use_empty=True)
def material(name,col,rough=.72):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    m.use_fake_user=True
    m.diffuse_color=(*col,1)
    bs=m.node_tree.nodes.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=(*col,1)
    bs.inputs['Roughness'].default_value=rough
    return m

def mesh(name,verts,faces,m):
    geo=bpy.data.meshes.new(name)
    geo.from_pydata([(x,-z,y) for x,y,z in verts],[],[f[::-1] for f in faces])
    geo.update()
    for f in geo.polygons: f.use_smooth=True
    o=bpy.data.objects.new(name,geo)
    bpy.context.collection.objects.link(o)
    geo.materials.append(m)
    return o

def grid(name,func,m,n,k):
    verts=[func(tau*i/n,j/k) for j in range(k+1) for i in range(n)]
    faces=[(j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i) for j in range(k) for i in range(n)]
    return mesh(name,verts,faces,m)

def oval(name,c,r,m,rot=0):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,location=(c[0],-c[2],c[1]))
    o=bpy.context.object
    o.name=name
    o.scale=(r[0],r[2],r[1])
    o.rotation_euler.y=-rot
    for p in o.data.polygons:p.use_smooth=True
    o.data.materials.append(m)

def bell(u):return exp(-u*u)
def hermite(t,rows):
    j=min(len(rows)-2,int(t))
    f=t-j
    a,b,c,d=[rows[max(0,min(i,len(rows)-1))] for i in (j-1,j,j+1,j+2)]
    return tuple(.5*(2*B+(C-A)*f+(2*A-5*B+4*C-D)*f*f+(3*B-A-3*C+D)*f**3) for A,B,C,D in zip(a,b,c,d))

for idx,name in enumerate(['park','vale','sen','idris']):
    skin=material('Complexion',[(.62,.35,.226),(.326,.137,.080),(.54,.253,.146),(.435,.205,.117)][idx])
    hair=material('Hair',[(.017,.014,.021),(.063,.022,.015),(.034,.019,.016),(.029,.023,.022)][idx])
    shade=material('Brows',(.033,.016,.014))
    lip=material('Lip',[(.33,.092,.071),(.23,.05,.047),(.39,.085,.071),(.27,.073,.054)][idx])
    shadow=material('Mouth',(.041,.009,.009))
    jaw=[.109,.102,.092,.118][idx]
    nose=[.033,.036,.042,.046][idx]
    # Ring height, half width, anterior and posterior depth, in metres.
    rows=[(-.166,.001,-.114,-.112),(-.157,.048,-.139,-.047),(-.138,.079,-.144,.017),
          (-.112,jaw,-.139,.058),(-.089,jaw+.011,-.145,.077),(-.065,.124,-.144,.104),
          (-.044,.134,-.143,.127),(-.021,.138,-.144,.145),(.005,.136,-.144,.153),
          (.028,.136,-.146,.157),(.054,.138,-.146,.156),(.093,.134,-.14,.146),
          (.129,.113,-.114,.125),(.157,.071,-.069,.086),(.172,.001,.012,.014)]
    def shape(a,t):
        y,w,front,back=hermite((len(rows)-1)*t,rows)
        x=w*sin(a)
        z=front+(back-front)*.5*(1-cos(a))
        if cos(a)>0:
            s=abs(x)
            z+=.014*bell((s-.056)/.037)*bell((y-.002)/.022)
            z-=.010*bell((s-.061)/.049)*bell((y-.034)/.017)
            z-=.013*bell((s-.071)/.042)*bell((y+.032)/.033)
            z-=nose*bell(x/.019)*bell((y+.037)/.028)+.018*bell(x/.014)*bell(y/.048)
            z-=.021*bell((s-.021)/.012)*bell((y+.048)/.012)
            z-=.005*bell(x/.052)*bell((y+.085)/.021)
            z-=.004*bell(x/.042)*bell((y+.14)/.019)
        return x,y,z
    head=grid('Sculpt',shape,skin,96,70)
    head.shape_key_add(name='Basis')
    key=head.shape_key_add(name='Jaw')
    for v in key.data:
        x,z,y=v.co
        w=min(1.,max(0.,(-y-.078)/.034))*min(1.,max(0.,(z+.02)/.13))
        v.co.z-=.012*w
        v.co.y-=.003*w
    for side in (-1,1):
        oval('Ear',(.134*side,-.024,.003),(.019,.043,.026),skin,-.11*side)
        oval('Concha',(.147*side,-.024,-.004),(.007,.023,.014),lip)
        oval('Nostril',(.017*side,-.053,-.163),(.006,.0028,.004),shadow)
        # Curved tapered brow, rigged independently.
        # Closed tubes follow the brow line.
        verts=[]
        for j in range(17):
            t=j/16
            x=.023+.071*t
            y=.034+.011*sin(2.85*t)-.005*t
            z=-.159+.52*x*x/.136
            for i in range(8):
                a=tau*i/8
                verts.append((side*x,y+.006*(1.-t*.72)*sin(a),z+.004*cos(a)))
        fs=[(j*8+i,j*8+(i+1)%8,(j+1)*8+(i+1)%8,(j+1)*8+i) for j in range(16) for i in range(8)]
        mesh('BrowL' if side<0 else 'BrowR',verts,fs,shade)
    def crown(a,t):
        # Hairline rises over the temples and falls to the nape.
        blend=max(0.,min(1.,(cos(a)-.1)/.4))
        h=blend*(.085-.012*sin(3*a+idx)-.027*sin(a)**2)+(1-blend)*(-.044+.104*cos(a))
        b=t*pi/2
        groove=.003*sin(39*a+6*t)+.002*cos(21*a-7*t)
        if idx==2: groove+=.009*cos(12*a+4*t)
        r=cos(b)*(1+groove+.08*sin(pi*t))
        return .15*sin(a)*r+.014*t, h+(.199-h)*sin(b)+groove*cos(b), .012-.18*cos(a)*r
    grid('Crown',crown,hair,88,20)
    if idx==1:
        oval('Chignon',(0,.143,.128),(.094,.088,.089),hair)
    if idx==2:
        for i in range(15):
            a=tau*i/15
            oval('Curl',(.137*sin(a),.058+.045*cos(a)+.008*sin(3*a),.012-.152*cos(a)),(.032,.053,.036),hair,.4*cos(a))
    if idx==0:
        oval('Quiff',(-.015,.124,-.103),(.125,.051,.056),hair,.25)
    if idx==3:
        # Fitted stubble over the jaw, clear of the lips.
        head.data.materials.append(hair)
        for poly in head.data.polygons:
            x,z,y=poly.center
            if z>.012 and y<-.103+.065*min(1.,abs(x)/.124)**2:poly.material_index=1
        for side in [-1,1]: oval('Moustache',(.022*side,-.074,-.148),(.026,.005,.006),hair,-side*.19)
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',export_animations=False,export_morph=True,export_morph_normal=False)
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
