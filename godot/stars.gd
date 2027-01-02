extends RefCounted

# Stellar coordinates in light-years, orbital elements in AU and radians.
# Keep layers separate. Only project to single-precision vectors when drawing.
var STARS=[
 {"name":"Port Iris","class":"F8 V","xyz":[-4.,2.,3.],"mass":1.18,"radius":1.21,"temp":6200.,"home":2,"tint":Color("d4eeff")},
 {"name":"Cygnus Relay","class":"M2 V","xyz":[2.,5.,-1.],"mass":.43,"radius":.44,"temp":3500.,"home":3,"tint":Color("ff9766")},
 {"name":"Nacre","class":"K2 V","xyz":[0.,0.,0.],"mass":.79,"radius":.80,"temp":5070.,"home":2,"tint":Color("ffce82")}
]
# Name, semi-major axis, eccentricity, mean anomaly at epoch, periapsis angle.
var WORLDS=[
 [["Kiln",.33,.05,.8,.2],["Porcelain",.74,.1,3.,.5],["Iris",1.41,.03,1.9,.7],["Rook",2.5,.18,4.,1.4],["Silk",5.9,.07,5.,2.]],
 [["Flint",.061,.014,.1,0.],["Sable",.162,.08,4.,.2],["Croft",.32,.06,2.,.5],["Cinder",.73,.14,4.7,1.1],["Vesper",1.75,.12,3.,.9]],
 [["Aster",.09,.025,3.,.5],["Brass",.28,.13,1.5,.7],["Nacre",.62,.04,5.1,.38],["Skerry",1.12,.15,3.8,.5],["Harbour",3.8,.08,1.1,.7]]
]
const AU_M=149597870700.0
const MU_SUN=1.3271244e20
var local=2
var seconds=0.
var surveyed=[false,false,false]

func distance(i,j):
 var sq=0.
 for k in range(3): sq+=pow(STARS[i].xyz[k]-STARS[j].xyz[k],2)
 return sqrt(sq)

func luminosity(i):
 var star=STARS[i]
 return star.radius*star.radius*pow(star.temp/5772.,4)

func period(mass,a):
 return TAU*sqrt(pow(a*AU_M,3)/(MU_SUN*mass))/86400.

func orbit(w,u):
 var a=w[1]
 var e=w[2]
 var x=a*(cos(u)-e)
 var y=a*sqrt(1.-e*e)*sin(u)
 return PackedFloat64Array([x*cos(w[4])-y*sin(w[4]),x*sin(w[4])+y*cos(w[4])])

func state(i,j,offset_days=0.):
 var w=WORLDS[i][j]
 var days=period(STARS[i].mass,w[1])
 var mean=fposmod(w[3]+TAU*(seconds/86400.+offset_days)/days,TAU)
 var u=mean
 for n in range(6):
  u-=(u-w[2]*sin(u)-mean)/(1.-w[2]*cos(u))
 var xy=orbit(w,u)
 var r=w[1]*(1.-w[2]*cos(u))
 return {"xy":xy,"r":r,"days":days,"flux":luminosity(i)/(r*r)}

func facts(i):
 var j=local
 var s=state(i,j)
 var info=" %s is a simulated %s system. Local orbit at %s, %.3f AU, %.3f times Earth irradiance."%[STARS[i].name,STARS[i].class,WORLDS[i][j][0],s.r,s.flux]
 if surveyed[i]: info+=" The captain identified the orbit closest to Earth reference flux at its semi-major axis."
 return info

func validate():
 if absf(period(1.,1.)-365.257)>.002: return false
 if absf(distance(2,0)-sqrt(29.))>1.e-9: return false
 for i in range(STARS.size()):
  for j in range(5):
   var w=WORLDS[i][j]
   var s=state(i,j)
   var again=state(i,j,s.days)
   var nearest=state(i,j,-w[3]*s.days/TAU-seconds/86400.)
   if absf(nearest.r-w[1]*(1.-w[2]))>1.e-10: return false
   if absf(s.r*s.r-s.xy[0]*s.xy[0]-s.xy[1]*s.xy[1])>1.e-10: return false
   for k in range(2):
    if absf(s.xy[k]-again.xy[k])>1.e-10: return false
 return true

func separation(i,a,b):
 var start=state(i,a).xy
 var end=state(i,b).xy
 return sqrt(pow(start[0]-end[0],2)+pow(start[1]-end[1],2))

# Fictional thermal margins for compressed orbital arrivals.
func cooling(i,j):
 return clampf(log(maxf(1.,state(i,j).flux))*.72,0.,3.)
