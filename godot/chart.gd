extends Control
const INK=Color("061422")
const ICE=Color("8caabf")
const PAPER=Color("edf7ff")
const TEAL=Color("65e2d5")
const GOLD=Color("ffd38b")
const LINE=Color("25435a")
const PALETTE=[Color("d87954"),Color("eac389"),Color("58c2d7"),Color("b78d70"),Color("a7a5e0")]
var stars
var system_id=2
var selected=2
var offset=0.
var report=""
var centers=[]

func open(model,i):
 stars=model
 system_id=i
 selected=0
 offset=0.
 report=""
 show()
 queue_redraw()

func select(j):
 selected=posmod(j,5)
 report=""
 queue_redraw()

func handle(key):
 match key:
  KEY_LEFT: select(selected-1)
  KEY_RIGHT: select(selected+1)
  KEY_UP: offset+=10.
  KEY_DOWN: offset-=10.
  KEY_HOME: offset=0.
  KEY_ENTER,KEY_KP_ENTER:
   var best=INF
   var winner=-1
   for j in range(5):
    var err=absf(reference(j)-1.)
    if err<best:
     best=err
     winner=j
   if winner==selected:
    stars.surveyed[system_id]=true
    report="Sen   /   Confirmed. Survey logged."
   else: report="Sen   /   Another orbit is closer. Try again."
 queue_redraw()

func reference(j):
 return stars.luminosity(system_id)/pow(stars.WORLDS[system_id][j][1],2.)

func label(x,y,value,sz=18,c=PAPER):
 draw_string(ThemeDB.fallback_font,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func project(point):
 # Logarithmic display only. All calculations use uncompressed distances.
 var v=Vector2(point[0],-point[1])
 var worlds=stars.WORLDS[system_id]
 var unit=worlds[0][1]
 var radius=58.+210.*log(v.length()/unit)/log(worlds[4][1]/unit)
 return Vector2(424,400)+v.normalized()*radius

func _draw():
 if stars==null: return
 var i=system_id
 var sun=stars.STARS[i]
 var worlds=stars.WORLDS[i]
 var w=worlds[selected]
 var s=stars.state(i,selected,offset)
 draw_rect(Rect2(Vector2.ZERO,size),INK)
 draw_set_transform((size-Vector2(1440,810))*.5)
 var rng=RandomNumberGenerator.new()
 rng.seed=439+i
 for n in range(410):
  draw_circle(Vector2(rng.randf_range(42,814),rng.randf_range(108,695)),rng.randf_range(.35,1.35),Color("53748b"))
 label(52,54,"M E R I D I A N     /     A S T R O M E T R I C S",16,TEAL)
 label(52,96,sun.name,33)
 label(535,86,"LIVE EPOCH" if offset==0. else "FORECAST    %+.0f days"%offset,18,GOLD)
 draw_line(Vector2(50,400),Vector2(800,400),LINE)
 draw_line(Vector2(424,114),Vector2(424,686),LINE)
 centers.clear()
 for j in range(5):
  var points=PackedVector2Array()
  for k in range(161): points.append(project(stars.orbit(worlds[j],TAU*k/160.)))
  draw_polyline(points,TEAL if j==selected else Color("385972"),1.8 if j==selected else 1.,true)
  centers.append(project(stars.state(i,j,offset).xy))
 for r in range(40,18,-2):
  draw_circle(Vector2(424,400),r,Color(sun.tint,.045))
 draw_circle(Vector2(424,400),19,sun.tint)
 var occupied=[Rect2(396,372,56,56)]
 for pos in centers: occupied.append(Rect2(pos-Vector2(16,16),Vector2(32,32)))
 for rank in range(5):
  var j=(selected+rank)%5
  var p=centers[j]
  if j==selected: draw_arc(p,18,0,TAU,48,TEAL,2.,true)
  draw_circle(p,8+j,PALETTE[j])
  draw_circle(p+Vector2(-3,2),5+j,Color(INK,.45))
  var caption=worlds[j][0]
  var width=ThemeDB.fallback_font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+10.
  var sign_x=-1 if p.x<424 else 1
  var box=Rect2()
  for k in range(18):
   var side=sign_x if k%2==0 else -sign_x
   var y=p.y-12+[-16,16,0,-40,40,-66,66,-92,92][k>>1]
   box=Rect2(p.x+19 if side>0 else p.x-19-width,y,width,24)
   if box.position.y<108 or box.end.y>672: continue
   if not occupied.any(func(other): return other.intersects(box)): break
  occupied.append(box)
  draw_rect(box,INK)
  label(box.position.x+5,box.position.y+18,caption,17,TEAL if j==selected else PAPER)
 var route="Current orbit" if selected==stars.local else "Space   /   Fly squadron     %.3f AU"%stars.separation(i,stars.local,selected)
 if selected!=stars.local and stars.cooling(i,selected)>=.05: route+="    +%.1f s cooling"%stars.cooling(i,selected)
 if offset!=0.: route="Home   /   Return to live time before flying"
 label(52,693,route,19,TEAL)
 label(540,693,"Log radius   /   Enlarged bodies",16,ICE)
 draw_rect(Rect2(842,35,553,674),Color("0c2336"))
 label(878,79,"PRIMARY    /    "+sun["class"],17,sun.tint)
 label(878,119,"%d K     •     %.2f solar masses"%[sun.temp,sun.mass],22)
 label(878,152,"%.2f solar radii     /     %.3f solar luminosity"%[sun.radius,stars.luminosity(i)],18,ICE)
 label(878,189,"Sector position    (%.1f,  %.1f,  %.1f) ly"%sun.xyz,17,ICE)
 draw_line(Vector2(878,211),Vector2(1358,211),LINE)
 label(878,256,w[0],31)
 label(1190,252,"LOCAL ORBIT" if selected==stars.local else "PLANET  %02d"%(selected+1),16,TEAL)
 var rows=[["Semi-major axis","%.3f AU"%w[1]],["Eccentricity","%.3f"%w[2]],["Orbital period","%.2f days"%s.days],["Distance to star","%.3f AU"%s.r],["Incident flux","%.3f × Earth"%s.flux],["Flux at semi-major axis","%.3f × Earth"%reference(selected)]]
 for k in range(rows.size()):
  label(878,298+k*39,rows[k][0],18,ICE)
  label(1180,298+k*39,rows[k][1],18,TEAL if k==5 else PAPER)
 draw_line(Vector2(878,525),Vector2(1358,525),LINE)
 label(878,566,"SCIENCE    /    "+("SURVEY FILED" if stars.surveyed[i] else "SEN’S REQUEST"),16,GOLD)
 label(878,601,"Find the orbit whose flux at its semi-major",19)
 label(878,628,"axis is closest to Earth’s. Press Enter to file.",19)
 label(878,675,report,18,TEAL)
 draw_line(Vector2(52,736),Vector2(1390,736),LINE)
 label(52,777,"←  →    Planet           ↑  ↓    Forecast ±10 days           Home    Live epoch           Enter    File survey           I / Esc    Return",19)
