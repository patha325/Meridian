extends RefCounted

const PATH="user://meridian-094.save"
const STORY=["stage","trust","evidence","opinion","ending","red","sample"]
const DISPATCH=["phase","remaining","guild","institute","clock"]
const ECON=["stock","received","cargo","radio","hold","inbound"]
const ATLAS=["records","scans","target","selected"]
const FORMAT="Meridian 0.9.4"

func fields(obj,names):
 var out={}
 for key in names: out[key]=obj.get(key)
 return out

func restore(obj,data,names):
 for key in names: obj.set(key,data[key])

func snapshot(g):
 var fleet=[]
 for v in g.fleet: fleet.append([v.transform,v.speed])
 var traffic=[]
 for t in g.sector.traffic:
  traffic.append([t.boat.transform,t.leg,t.wait,t.speed,t.loaded])
 return {"format":FORMAT,"relief":fields(g.relief,g.relief.FIELDS),"decks":fields(g.decks,["reports","rota"]),"watch":fields(g.watch,["policy","standing","drills"]),"story":fields(g,STORY),"dispatch":fields(g.dispatch,DISPATCH),
  "system":g.sector.current,"orbit":g.stars.local,"clock":g.stars.seconds,
  "surveys":g.stars.surveyed,"visited":g.nav.visited,"offset":g.nav.origin,
  "atlas":fields(g.atlas,ATLAS),"economy":fields(g.sector,ECON),
  "fleet":fleet,"command":g.fleet.find(g.ship),"formation":g.tactics.order,
  "traffic":traffic,"outside":g.outside,"helm":g.helm}

func write(g,path=PATH):
 var temp=path+".writing"
 var file=FileAccess.open(temp,FileAccess.WRITE)
 if not file: return false
 file.store_var(snapshot(g),false)
 file.flush()
 var ok=file.get_error()==OK
 file.close()
 if not ok or read(g,temp).is_empty(): return false
 var dir=DirAccess.open("user://")
 var backup=path+".bak"
 # Never replace the last usable backup with a broken primary.
 var rotated=false
 if dir.file_exists(path):
  if read(g,path).is_empty():
   if dir.remove(path)!=OK: return false
  else:
   if dir.file_exists(backup) and dir.remove(backup)!=OK: return false
   if dir.rename(path,backup)!=OK: return false
   rotated=true
 if dir.rename(temp,path)==OK: return true
 if rotated: dir.rename(backup,path)
 return false

func read(g,path):
 var file=FileAccess.open(path,FileAccess.READ)
 if not file or file.get_length()<8 or file.get_length()>1048576: return {}
 var data=file.get_var(false)
 if not data is Dictionary or data.get("format")!=FORMAT: return {}
 if not data.has("watch"): data.watch={"policy":"","standing":[50,50,50],"drills":0}
 if not data.watch is Dictionary or not data.watch.get("standing") is Array or data.watch.standing.size()!=3: return {}
 if not data.has("decks"): data.decks={"reports":0,"rota":""}
 if not data.decks is Dictionary or data.decks.get("reports") not in [0,1,2,3] or data.decks.get("rota") not in ["","pair","split"]: return {}
 if data.decks.rota!="" and data.decks.reports!=3: return {}
 if not data.has("relief"): data.relief={"phase":"quiet","index":-1,"seconds":35.,"sequence":0,"result":""}
 if not g.relief.valid(g,data.relief): return {}
 var template=snapshot(g)
 for key in template:
  if not data.has(key) or typeof(data[key])!=typeof(template[key]): return {}
  if template[key] is Dictionary:
   for sub in template[key]:
    if not data[key].has(sub) or typeof(data[key][sub])!=typeof(template[key][sub]): return {}
 if data.system<0 or data.system>=8 or data.orbit<0 or data.orbit>=5: return {}
 if data.command<0 or data.command>=3 or data.formation<0 or data.formation>=3: return {}
 if data.traffic.size()!=g.sector.traffic.size() or data.fleet.size()!=3: return {}
 if data.visited.size()!=8 or data.surveys.size()!=8 or data.offset.size()!=3: return {}
 if data.economy.cargo not in [-1,0,1,2]: return {}
 for key in ["stock","received","radio","hold"]:
  if data.economy[key].size()!=3: return {}
 for row in data.fleet+data.traffic:
  if not row is Array or row.size()<2 or not row[0] is Transform3D: return {}
 for row in data.traffic:
  if row.size()!=5 or row[1] not in [0,1,2,3]: return {}
 return data

func resume(g,path=PATH):
 var data=read(g,path)
 var backup=data.is_empty()
 if backup: data=read(g,path+".bak")
 if data.is_empty(): return false
 g.close_page()
 g.interior.walk.reset(g)
 g.chat.history.clear()
 g.chat.last_reply="Campaign restored. Ask about the current assignment."
 g.seated=false
 g.yaw=0.
 g.pitch=0.
 g.camera.position=Vector3(0,1.85,3.8)
 g.camera.rotation=Vector3.ZERO
 g.outside=false
 g.helm=false
 g.deck.show()
 g.space.hide()
 g.telemetry.hide()
 restore(g.decks,data.decks,["reports","rota"])
 g.decks.announced=""
 restore(g.watch,data.watch,["policy","standing","drills"])
 restore(g,data.story,STORY)
 restore(g.dispatch,data.dispatch,DISPATCH)
 restore(g.relief,data.relief,g.relief.FIELDS)
 g.relief.marker.hide()
 g.dispatch.apply_bonus(g)
 for strip in g.status_lights:
  strip.material_override=g.finish_material(Color("ff4528") if g.red else g.LIGHT,true)
 g.stars.seconds=data.clock
 g.stars.surveyed=data.surveys
 g.nav.visited=data.visited
 g.sector.roots[g.sector.current].hide()
 g.sector.current=data.system
 g.sector.sky.set_shader_parameter("system_id",data.system)
 g.nav.reset(g,data.orbit)
 restore(g.atlas,data.atlas,ATLAS)
 for i in range(3,8):
  for j in range(5):
   g.stars.WORLDS[i][j][0]=["Ember","Mica","Shoal","Veld","Crown"][j]+" "+str(i-2) if g.atlas.scans.has(i*5+j) else "Survey "+str(j+1)
 g.sector.roots[5].get_child(0).visible=not g.atlas.records.has(5)
 g.nav.origin=data.offset
 var offset=Vector3(data.offset[0],data.offset[1],data.offset[2])
 g.sector.roots[data.system].position=-offset
 g.buoy.position-=offset
 for i in range(3):
  g.sector.lamps[i].visible=data.economy.received[i]>0
  g.fleet[i].transform=data.fleet[i][0]
 for i in range(data.traffic.size()):
  var row=data.traffic[i]
  var t=g.sector.traffic[i]
  t.boat.transform=row[0]
  t.leg=row[1]
  t.wait=row[2]
  t.speed=row[3]
  t.loaded=row[4]
 g.ship=g.fleet[data.command]
 g.tactics.order=data.formation
 if data.outside:
  g.set_exterior(true)
  g.set_helm(data.helm)
 for i in range(3): g.fleet[i].speed=data.fleet[i][1]
 restore(g.sector,data.economy,ECON)
 g.sector.display(g)
 g.nav.render(g)
 g.dispatch.tell("Previous backup restored" if backup else "Campaign restored")
 g.dispatch.tick(g,0.)
 return true
