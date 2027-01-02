extends RefCounted

# Mean radii (km) and sidereal rotation periods (hours), fictional worlds.
var RADII=[[3400.,5500.,6900.,8400.,56300.],[2300.,5800.,3600.,4700.,38400.],[2900.,6500.,6210.,4100.,61400.]]
var HOURS=[[55.,38.,27.,19.,11.],[94.,70.,33.,36.,13.],[69.,30.,23.,32.,10.]]
var COLORS=[
 [Color("dc663a"),Color("c89c74"),Color("9469ba"),Color("ba6845"),Color("ce9d64")],
 [Color("905444"),Color("82ada0"),Color("abbabf"),Color("c77931"),Color("83bdbc")],
 [Color("cc5a36"),Color("c9964d"),Color("188bb6"),Color("86aec9"),Color("c88d68")]]
var destination=-1
var duration=0.
var remaining=0.
var distance_au=0.
var origin=PackedFloat64Array([0.,0.,0.])
var target_name=""
var visited=[[],[],[]]

func at_port(g):
 return g.sector.current<3 and destination<0 and g.stars.local==g.stars.STARS[g.sector.current].home

func reset(g,j):
 g.stars.local=j
 var i=g.sector.current
 if not visited[i].has(j): visited[i].append(j)
 origin.fill(0.)
 g.sector.roots[i].position=Vector3.ZERO
 g.buoy.position=Vector3(0,18,104)
 g.sector.inbound=false
 for k in range(g.fleet.size()):
  var v=g.fleet[k]
  v.transform=Transform3D(Basis.IDENTITY,[Vector3.ZERO,Vector3(-15,3,7),Vector3(9,-3,-15)][k])
  v.speed=0.
 g.set_starlight()
 g.sector.display(g)

func rebase(g):
 if g.tactics.active or g.ship.position.length()<2048.: return
 var shift=g.ship.position
 for k in range(3): origin[k]+=shift[k]
 for v in g.fleet: v.position-=shift
 g.sector.roots[g.sector.current].position-=shift
 g.buoy.position-=shift

func depart(g,j):
 if destination>=0 or g.tactics.active or j==g.stars.local: return
 var i=g.sector.current
 distance_au=g.stars.separation(i,g.stars.local,j)
 target_name=g.stars.WORLDS[i][j][0]
 duration=2.+1.4*sqrt(distance_au)+g.stars.cooling(i,j)
 remaining=duration
 destination=j
 g.chart.hide()
 if not g.outside: g.set_exterior(true)
 g.set_helm(true)
 g.sector.display(g)

func progress(g,dt):
 remaining=maxf(0.,remaining-dt)
 if remaining==0.:
  var j=destination
  destination=-1
  reset(g,j)
  g.set_helm(true)
  return
 g.telemetry.text="TRANSFER    /    "+target_name+"\n%.3f AU    •    %.1f s to arrival"%[distance_au,remaining]
 g.prompt.text="SQUADRON IN TRANSIT"

func render(g):
 var i=g.sector.current
 var j=g.stars.local
 var shader=g.sector.sky
 var info=g.stars.state(i,j)
 var radius=RADII[i][j]*1000.
 var v=g.ship if g.outside else g.fleet[0]
 var delta=Vector3.ZERO
 for k in range(3): delta[k]=(origin[k]+v.position[k])/radius
 # A local arrival frame looking across the day/night boundary. +Z is the bow.
 var center=Vector3(-.32,.19,2.85 if j==4 else 2.15)-delta
 var phase=atan2(info.xy[1],info.xy[0])
 var epoch=g.stars.state(i,j,-g.stars.seconds/86400.).xy
 var azimuth=phase-atan2(epoch[1],epoch[0])+.62
 var light=Vector3(-cos(azimuth),.24,-sin(azimuth)).normalized()
 var time=g.stars.seconds
 var rotation=fposmod(time*TAU/(HOURS[i][j]*3600.),TAU)
 # One representative satellite per world, in a tilted circular orbit.
 var mass_ratio=pow(RADII[i][j]/6371.,3)*(0.24 if j==4 else .95)
 var lunar_radius=9. if j==4 else 6.
 var lunar_angle=.63+time*sqrt(3.9860044e14*mass_ratio/pow(lunar_radius*radius,3))
 var moon=center+Vector3(cos(lunar_angle),-.35*sin(lunar_angle),.93675*sin(lunar_angle))*lunar_radius
 var transit=0.
 if destination>=0: transit=sin(PI*remaining/duration)
 shader.set_shader_parameter("flight",g.outside)
 shader.set_shader_parameter("planet",center)
 shader.set_shader_parameter("moon",moon)
 shader.set_shader_parameter("sunward",light)
 shader.set_shader_parameter("primary",g.stars.STARS[i].tint)
 shader.set_shader_parameter("sun_radius",g.stars.STARS[i].radius*695700000./(info.r*g.stars.AU_M))
 shader.set_shader_parameter("albedo",COLORS[i][j])
 shader.set_shader_parameter("giant",j==4)
 shader.set_shader_parameter("spin",rotation)
 shader.set_shader_parameter("transit",transit)
 shader.set_shader_parameter("companion_phase",time*TAU/(86400.*365.25*sqrt(pow(120.,3)/1.78)))
 g.sunlight.basis=Basis.looking_at(-light,Vector3.UP)
 shader.set_shader_parameter("ocean",i==2 and j==2)
 shader.set_shader_parameter("drift",fposmod(time*.001,1000.))
 shader.set_shader_parameter("passage",1.-remaining/duration if destination>=0 else 0.)
 shader.set_shader_parameter("axis",-g.camera.global_basis.z)
 g.camera.fov=65.+14.*transit*transit
 g.sunlight.visible=g.outside
 for craft in g.fleet:
  craft.drive_glow(transit)
