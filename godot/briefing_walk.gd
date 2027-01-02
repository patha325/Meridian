extends RefCounted

# A single clear aisle to command. Coordinates are local to the bridge deck.
const RISE=1.95
const TURN=.52
const PACE=1.14
const BONE=.485
var homes=[]
var chairs=[]
var legs=[]
var hips=[]
var visitor=-1
var clock=0.
var returning=false
var path=[]
var heading=[]
var duration=[]
var arrival=0.
var tracking=false
var hold=false # deterministic frame capture

func fit(g,root,chair,cloth):
 homes.append(root.transform)
 chairs.append([chair,chair.transform])
 hips.append(g.oval(root,Vector3(0,.72,0),Vector3(.428,.27,.325),cloth))
 for side in [-1,1]:
  var thigh=g.group(root,Vector3.ZERO)
  var shin=g.group(root,Vector3.ZERO)
  var boot=g.group(root,Vector3.ZERO)
  g.drum(thigh,.243,.124,.486,cloth,.78)
  g.oval(shin,Vector3.ZERO,Vector3(.197,.201,.19),cloth)
  g.drum(shin,.172,.095,.344,cloth,.81)
  g.drum(shin,.39,.085,.19,g.INK,.87)
  g.drum(shin,.304,.086,.016,Color("52606e"))
  g.oval(boot,Vector3(0,-.021,-.054),Vector3(.166,.173,.319),g.INK)
  g.oval(boot,Vector3(0,-.089,-.061),Vector3(.17,.05,.333),Color("101825"))
  legs.append([thigh,shin,boot])

func call_officer(i):
 if visitor!=-1: return
 tracking=true
 visitor=i
 returning=false
 clock=0.
 var home=homes[i].origin
 var side=signf(home.x)
 var start=home+Vector3(-side*.58,0,.37)
 var bend=Vector3(side*(2.03 if i%2 else 1.26),0,start.z)
 path=[start,bend,Vector3(side*.62,0,-.41)]
 heading=[]
 duration=[]
 arrival=RISE
 for j in range(2):
  var d=path[j+1]-path[j]
  heading.append(atan2(-d.x,-d.z))
  duration.append(d.length()/PACE)
  arrival+=duration[j]+TURN
 heading.append(atan2(side*.62,-1.69))

func ready():
 return visitor>=0 and not returning and clock>=arrival

func dismiss():
 if ready():
  returning=true
  clock=0.

func reset(g):
 if visitor>=0:
  g.crew[visitor].transform=homes[visitor]
  chairs[visitor][0].transform=chairs[visitor][1]
 visitor=-1
 tracking=false
 returning=false
 hold=false
 clock=0.

func advance(g,dt):
 if visitor<0 or hold: return
 if not g.seated or g.outside or g.decks.current or g.watch.entered or g.watch.active:
  reset(g)
  return
 clock=minf(arrival,clock+dt)
 if returning and clock>=arrival: reset(g)

func sample_pose(g,i):
 var root=g.crew[i]
 var home=homes[i]
 var side=signf(home.origin.x)
 var t=arrival-clock if returning else clock
 var release=smoothstep(0.,.39,t)
 var swivel=smoothstep(.39,1.19,t)
 var stand=smoothstep(1.19,RISE,t)
 var yaw=lerp_angle(home.basis.get_euler().y,heading[0],swivel)
 var pivot=home.origin+Vector3(0,0,.12+.25*smoothstep(.19,.62,t))
 var chair=chairs[i][0]
 chair.position=pivot
 chair.rotation.y=heading[0]*swivel
 root.position=pivot+Vector3(0,0,-.12-.46*stand).rotated(Vector3.UP,yaw)
 var gait=0.
 var stride=0.
 if t>=RISE:
  var left=t-RISE
  root.position=path[0]
  for j in range(2):
   var span=duration[j]
   var u=clampf(left/span,0.,1.)
   var backwards=PI if returning else 0.
   yaw=heading[j]+backwards
   root.position=path[j].lerp(path[j+1],u)
   if left<span:
    stride=smoothstep(0.,.19,minf(left,span-left))
    gait=(span-left if returning else left)*TAU*1.03
    break
   left-=span
   var next=heading[j+1]+(backwards if j==0 else 0.)
   yaw=lerp_angle(yaw,next,smoothstep(0.,TURN,left))
   if left<TURN: break
   left-=TURN
  if returning:
   # Turn at command before departing and back up to the cushion to sit.
   if clock<TURN: yaw=lerp_angle(heading[2],heading[1]+PI,smoothstep(0.,TURN,clock))
   if t<RISE+.41: yaw=heading[0]+PI*smoothstep(RISE,RISE+.41,t)
 root.rotation.y=yaw
 return Vector4(release,stand,gait,stride)

func lower_body(interior,i,pose):
 var stand=pose.y
 var height=lerpf(.72,1.035,stand)-.024*pose.w*absf(sin(pose.z))
 hips[i].position.y=height
 for k in range(2):
  var sign_x=k*2-1
  var rig=legs[2*i+k]
  var hip=Vector3(sign_x*.121,height,0)
  var phase=pose.z+k*PI
  var ankle=Vector3(sign_x*.134,.119+.103*pose.w*maxf(0.,sin(phase)),lerpf(-.49,-.03,stand)+.234*pose.w*cos(phase))
  var axis=(ankle-hip).normalized()
  var pole=Vector3(.062*sign_x,0,-1).slide(axis).normalized()
  var knee=(ankle+hip)*.5+pole*sqrt(maxf(0.,BONE*BONE-.25*hip.distance_squared_to(ankle)))
  interior.pose_sleeve(rig[0],hip,knee)
  interior.pose_sleeve(rig[1],knee,ankle)
  rig[2].position=ankle
  rig[2].rotation.y=-sign_x*.07
 return height-.72

func follow(g,dt):
 if not tracking or visitor<0: return
 var delta=g.crew[visitor].position-g.camera.position
 var target=atan2(-delta.x,-delta.z)
 g.yaw=lerp_angle(g.yaw,target,1.-exp(-dt*6.))
 g.pitch=lerpf(g.pitch,-.16,1.-exp(-dt*4.))
