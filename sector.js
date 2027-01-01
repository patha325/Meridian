'use strict'
const expedition=location.hash==='#tide'
const ports=['Port Iris','Cygnus Relay','Nacre'],systems={drive:100,shields:100,guns:100}
let warping=0,port=0,destination=0,charted=false,piloting=false,onGround=false,preserved=false,site=0,assigned='',clock=0,shipType=0,kit='',damageIndex=0
const classes=['Explorer','Interceptor','Research'],kits=['drive','shields','guns']
const gunFactor=()=> (shipType===1?1.2:1)*(kit==='guns'?1.2:1)*(systems.guns<50?.65:1)
const speedFactor=()=>piloting?1.45:(shipType===1?1.24:shipType===2?.88:1)*(kit==='drive'?1.3:1)*(.35+.65*systems.drive/100)
const shieldFactor=()=> (shipType===2?1.5:1)*(kit==='shields'?1.5:1)*systems.shields/100
function damageSystem(d){
 const part=kits[damageIndex++%3]
 systems[part]=Math.max(0,systems[part]-d*4)
 say('ORR',part.toUpperCase()+' at '+Math.round(systems[part])+'%. Assign a team in Shipyard.')
}
function yard(){
 if(piloting||onGround||warping)return say('OPS','Shipyard unavailable during transit or a sortie.')
 dialog('Shipyard',classes[shipType]+' class · '+(kit||'No')+' upgrade. One team restores 10 points per second. Select a damaged system.')
 for(let part of kits){
 const b=button('modal',(assigned===part?'Repairing ':'Repair ')+part+' '+Math.round(systems[part])+'%',()=>{assigned=part;resume();say('ORR','Repair crew sent to '+part+'.')})
 b.disabled=systems[part]>=100
 }
 if(phase||alert||port!==0){$('modal').insertAdjacentHTML('beforeend','<p>Refits require a fresh mission at departure.</p>');return}
 $('modal').insertAdjacentHTML('beforeend','<p>Choose a class before departure. Interceptors gain speed and firepower. Research vessels trade speed for stronger recharge.</p>')
 classes.forEach((s,i)=>button('modal',s,()=>{shipType=i;fit();persistFit();resume()},shipType===i?'on':''))
 $('modal').insertAdjacentHTML('beforeend','<p>Equip one upgrade. Complete an episode to unlock all three.</p>')
 if(record.done.length)for(let k of kits)button('modal','Fit '+k,()=>{kit=k;persistFit();resume()},kit===k?'on':'')
}
$('ops').onclick=yard
function persistFit(){
 record.fit=[shipType,kit]
 try{localStorage.setItem(career,JSON.stringify(record))}catch{say('OPS','Refit applied for this flight only.')}
}
function fit(){
 lead.a.scale.set(...[[1.35,1.35,1.35],[.94,.83,1.2],[1.54,1.15,1.28]][shipType])
 research.visible=shipType===2
}
const research=group(lead.a)
for(let x of [-1,1]){
 cyl(research,steel,x,.99,.7,.07,1.5)
 mesh(research,new T.TorusGeometry(.56,.07,8,24),gold,x,1.7,.7,true)
}
function officerReport(i,fallback){
 if(blockade)return ['Inspect Haven from within 20 km. Her transponder is broadcasting a false weapons signature.','Engage only if necessary. Disarm three vessels to demand surrender.','Send security to intercept boarders. Seal the bulkhead first if they are near the core.'][i]
 let lines=expedition?['The relay holds the coordinates to Nacre. Scan it within 12 km.','Enter the green gate under shuttle power. Use the autopilot if visibility drops.','A warp jump stresses the drive. Assign repairs before the next jump.']:['','','']
 if(i===2&&kits.some(k=>systems[k]<100))lines[2]='Damage report: '+kits.map(k=>k+' '+Math.round(systems[k])+'%').join(', ')+'. Use Shipyard for repairs.'
 if(i===1&&alert)lines[1]='Under fire. '+(fore<aft?'Turn our stern toward them.':'Keep the bow facing them.')+' Red alert increases firepower.'
 return (trust[i]>=60?'Captain, I recommend the following. ':'')+(lines[i]||fallback)
}
function localBriefing(){
 const m=$('modal')
 if($('model'))return
 m.insertAdjacentHTML('beforeend','<p>Optional Ollama on this device. Sends only mission, alert and hull to localhost. Responses are advice only.</p><input id="model" placeholder="Installed model name" maxlength="80">')
 button('modal','Ask first officer',async()=>{
 const out=$('reply'),model=$('model').value.trim()
 if(!model){out.textContent='Enter an installed model first.';return}
 out.textContent='Contacting local officer…'
 try{
 const r=await fetch('http://127.0.0.1:11434/api/generate',{method:'POST',redirect:'error',headers:{'Content-Type':'application/json'},body:JSON.stringify({model,stream:false,prompt:'Give one short advisory sentence in character as a starship first officer. Mission: '+document.querySelector('h2').textContent+'. Alert: '+['normal','yellow','red'][condition]+'. Hull: '+Math.round(lead.hp)+'%.'}),signal:AbortSignal.timeout(20000)})
 const v=await r.json();if(!r.ok||!v.response)throw Error()
 out.textContent=v.response.slice(0,450)
 }catch{out.textContent='Local model unavailable. Select a staff officer for onboard advice.'}
 })
}
// Articulated watchkeepers patrol separate stations and divert to damage control.
function watchkeeper(x,colour,skin){
 const body=group(deck,x,0,3),joints=[]
 oval(body,colour,0,1.17,0,.285,.37,.18)
 oval(body,skin,0,1.68,0,.16,.205,.157)
 oval(body,0x231c27,0,1.81,-.018,.17,.115,.16)
 cyl(body,dark,0,1.44,0,.139,.11)
 box(body,gold,.128,1.29,.155,.07,.08,.04,true)
 for(let sign of [-1,1]){
 oval(body,0x192331,sign*.066,1.71,.144,.016,.018,.012)
 let hip=group(body,sign*.124,.92,0),arm=group(body,sign*.29,1.37,0)
 let knee=group(hip,0,-.415,0)
 cyl(hip,dark,0,-.2,0,.102,.43);cyl(knee,dark,0,-.19,0,.083,.4)
 box(knee,0x111726,0,-.395,.048,.17,.139,.27)
 cyl(arm,colour,0,-.18,0,.082,.36)
 cyl(arm,dark,0,-.435,.04,.074,.22).rotation.x=-.25
 oval(arm,skin,0,-.59,.091,.068,.107,.068)
 joints.push({hip,arm,knee,sign})
 }
 return {body,joints}
}
const watch=[watchkeeper(-1.48,0xb24b37,0xce906d),watchkeeper(1.48,0x317a99,0x94573e)]
let divert=0
function animateWatch(dt){
 if(!paused)divert=Math.max(0,Math.min(1,divert+dt*(assigned?1:-1)*.25))
 watch.forEach(({body,joints},i)=>{
 let t=(clock*.105+i*.5)*Math.PI,offset=4+6*i*divert
 body.position.z=offset+Math.sin(t)*(4.2-2.5*i*divert)
 body.rotation.y=Math.PI/2-Math.atan(12*Math.cos(t))
 const step=clock*5.2+i,weight=Math.abs(Math.cos(t))
 body.position.y=.04*weight*Math.abs(Math.sin(step))
 for(let {hip,arm,knee,sign} of joints){
 hip.rotation.x=sign*.51*Math.sin(step)*weight
 knee.rotation.x=Math.max(0,sign*Math.cos(step))*.59*weight
 arm.rotation.x=-hip.rotation.x*.74
 }
 })
 if(onGround)veins.forEach((v,i)=>v.material.color.setHex(0x71e6cc).multiplyScalar(.65+.32*Math.sin(clock*1.05+i*.61)))
 if(warping)$('jumpFx').style.opacity=Math.sin(Math.PI*warping/3)
}
function advanceSystems(dt){
 clock+=dt
 if(assigned){
 systems[assigned]=Math.min(100,systems[assigned]+dt*10)
 if(systems[assigned]>=100){say('ORR',assigned+' restored. Crew ready.');assigned=''}
 }
 if(warping){
 warping=Math.max(0,warping-dt)
 if(!warping){$('jumpFx').hidden=true;arrive(destination)}
 return true
 }
 return false
}
function sectorMap(){
 if(warping||piloting||onGround)return
 dialog('The Iris sector','<svg viewBox="0 0 360 150" style="width:100%;background:#030d1c;border-radius:12px"><path d="M45 95L175 39L310 91" fill="none" stroke="#719eab" stroke-dasharray="4 5"/>'+ports.map((name,i)=>{
 let x=[45,175,310][i],y=[95,39,91][i]
 return '<g id="star'+i+'" style="cursor:pointer"><circle cx="'+x+'" cy="'+y+'" r="20" stroke="'+(port===i?'#fbca79':'#244761')+'" fill="#102840"/><circle cx="'+x+'" cy="'+y+'" r="8" fill="'+['#93e4ff','#ffbf80','#aaffc8'][i]+'"/><text x="'+x+'" y="'+(y+37)+'" fill="white" text-anchor="middle" font-size="12">'+name+'</text></g>'
 }).join('')+'</svg>Current system · '+ports[port]+'. '+(charted?'Nacre route mapped.':'Scan Cygnus Relay to chart Nacre.'))
 ports.forEach((name,i)=>{
 const b=button('modal','Warp to '+name,()=>{resume();destination=i;view(3);phase=1;warping=3;keys={};$('jumpFx').hidden=false;sfx(5);actions()})
 b.disabled=i===port||i===2&&!charted
 $('star'+i).onclick=()=>b.click()
 })
}
function arrive(n,restoring=false){
 port=n
 base.name=['Dock','Relay','Landing gate'][port]
 base.a.visible=!piloting||port===2
 $('sky').style.filter=['','hue-rotate(90deg)','hue-rotate(-48deg)'][n]
 if(!restoring){
 allies.forEach((u,i)=>{u.p.set([0,-13,13][i],0,23);u.dest=null;u.a.quaternion.identity()})
 systems.drive=Math.max(0,systems.drive-20)
 say('HELM','Arrived at '+ports[n]+'. Drive at '+Math.round(systems.drive)+'%.')
 }
 base.a.children.forEach(c=>c.visible=n!==2)
 gate.visible=n===2
 actions()
}
const gate=mesh(base.a,new T.TorusGeometry(4,.22,10,64),0x67ffd9,0,0,0,true)
gate.visible=false
const shuttle=group(space)
box(shuttle,0xb4bfcd,0,0,0,2.1,1.1,3.8)
box(shuttle,dark,0,.52,-.96,1.9,.45,1.55)
for(let i of [-1,1]){
 box(shuttle,steel,i*1.24,-.24,.2,.44,.47,3.6)
 box(shuttle,ice,i*1.24,-.24,2.02,.37,.37,.08,true)
}
shuttle.visible=false
function launch(){
 piloting=true;lead.a.visible=false;shuttle.visible=true
 lead.p.set(0,0,22);lead.a.quaternion.identity();lead.dest=null
 view(3);say('VALE','Fly forward through the green gate. Enter within 4 km to land.')
}
function sectorActions(add){
 if(warping){$('hint').textContent='Warp transit';return}
 if(onGround){fieldActions();return}
 if(!piloting)add('Sector map',sectorMap,true)
 if(port===1&&!charted){
 add('Approach relay',()=>{lead.dest=new V(0,0,1);phase=1})
 add('Scan relay',()=>{
 if(ranges(lead)>12)return say('SEN','Move within 12 km first.')
 charted=true;say('SEN','Nacre located. Plot a course on the sector map.');actions()
 },true)
 }
 if(port===2&&!piloting)add('Launch shuttle',launch,true)
 if(piloting){
 add('Gate autopilot',()=>{lead.dest=base.p.clone()})
 add('Land',()=>{if(ranges(lead)>4)return say('VALE','Close to 4 km first.');land()},true)
 }
 $('hint').textContent=piloting?'W/S thrust · Drag to steer · Enter the gate and select Land':'Sector map plots warp jumps · Shipyard assigns repair teams'
}
const surfaceWorld=new T.Scene()
surfaceWorld.background=new T.Color(0x9fded7)
surfaceWorld.fog=new T.FogExp2(0x94c4c8,.026)
lights(surfaceWorld)
const sun=oval(surfaceWorld,0xffefb5,-24,23,-61,8,8,8,true)
oval(surfaceWorld,0xaf91ae,27,17,-53,12,12,12)
box(surfaceWorld,0x806076,0,-.16,0,180,.3,180)
for(let i=0;i<96;i++){
 let a=i*2.4,r=20+rand()*43,h=4+rand()*22
 mesh(surfaceWorld,new T.ConeGeometry(4+rand()*9,h,7),i%2?0x554669:0x85637a,r*Math.sin(a),0,r*Math.cos(a)).rotation.z=rand()*.45
}
for(let i=0;i<105;i++){
 let x=rand()*46-23,z=rand()*46-23
 if(Math.abs(x)<8&&Math.abs(z)<12)continue
 let h=.25+rand()*2.2
 mesh(surfaceWorld,new T.OctahedronGeometry(h),i%3?0x598d96:0xd4978d,x,.36*h,z).scale.set(.38,1,.4)
}
// Terrace shadows and veins of bioluminescent minerals on the basin floor.
const veins=[]
for(let j=0;j<7;j++){
 let path=[]
 for(let i=0;i<42;i++)path.push(new V(-17+i*.8,.012,4*j-13+Math.sin(i*.27+j)*1.3+rand()*.45))
 let seam=mesh(surfaceWorld,new T.TubeGeometry(new T.CatmullRomCurve3(path),84,.027+rand()*.05,5,false),0x6cbdbe,0,0,0,true)
 veins.push(seam)
}
for(let j=0;j<90;j++){
 let x=rand()*32-16,z=rand()*32-16
 let stone=mesh(surfaceWorld,new T.DodecahedronGeometry(.15+rand()*.47),j%2?0x594865:0x9b6d79,x,0,z)
 stone.scale.set(1,.27,.68)
}
const beacons=[[0,1],[-5,-6],[5,-8]].map(([x,z])=>{
 let obj=group(surfaceWorld,x,0,z)
 let rim=mesh(obj,new T.TorusGeometry(.78,.035,6,36),ice,0,.06,0,true);rim.rotation.x=pi/2
 for(let side of [-1,1])box(obj,steel,side*.36,.32,0,.1,.79,.14).rotation.z=side*.66
 cyl(obj,steel,0,.52,0,.26,1.04)
 mesh(obj,new T.OctahedronGeometry(.42),gold,0,1.44,0,true)
 return obj
})
const fieldNames=['Read the seismometer','Analyse the vents','Survey the colony']
function fieldActions(){
 $('orders').replaceChildren()
 button('orders',fieldNames[site],sampleSite,'prime')
 $('hint').textContent='WASD to walk · Drag to turn · F to sample within 2.5 m'
}
function faceSite(){
 let v=beacons[site].position.clone().sub(cam.position)
 yaw=Math.atan2(-v.x,-v.z);pitch=-.09
}
function land(){
 piloting=false;onGround=true;mode=5;keys={};shuttle.visible=false
 $('nav').replaceChildren();button('nav','Nacre · Basin',()=>{},'on')
 cam.position.set(0,1.72,8);faceSite();fieldActions()
 say('SEN','The vent pulses match the signal. Investigate the three gold markers.')
}
function roam(dt){
 yaw+=(+!!keys.arrowleft-!!keys.arrowright)*dt*1.7
 cam.position.addScaledVector(new V(+!!keys.d-!!keys.a,0,+!!keys.s-!!keys.w).normalize().applyAxisAngle(new V(0,1,0),yaw),dt*4.5)
 cam.position.clamp(new V(-12,0,-14),new V(12,3,14))
 cam.rotation.set(pitch,yaw,0,'YXZ')
}
function fieldDistance(){
 const b=beacons[site].position
 return Math.hypot(b.x-cam.position.x,b.z-cam.position.z)
}
function sampleSite(){
 if(fieldDistance()>2.5)return say('SEN','Move closer to the marked instrument.')
 sfx(0)
 if(site===2){
 dialog('The singing reef','The entire basin responds to our footsteps. Taking a core will silence a vent. Which record should we bring home?')
 for(let keep of [true,false])button('modal',keep?'Record from orbit':'Collect a core',()=>{resume();preserved=keep;finish(true)})
 return
 }
 beacons[site++].visible=false;faceSite();fieldActions()
 say('SEN',site===1?'The tremors repeat every six seconds. Follow the plume.':'The vents respond in sequence. We may be standing on a single colony.')
}
function sectorHud(){
 const b=beacons[site].position
 const a=Math.atan2(cam.position.x-b.x,cam.position.z-b.z)-yaw
 $('goal').textContent=warping?'Warping to '+ports[destination]:onGround?fieldNames[site]+' · '+fieldDistance().toFixed(1)+' m · '+(Math.cos(a)>.93?'ahead':Math.sin(a)>0?'turn left':'turn right'):piloting?'Gate · '+ranges(lead).toFixed(1)+' km. Land within 4 km.':port===2?'Launch a shuttle to study the surface.':charted?'Warp to Nacre.':port===1?'Scan relay within 12 km · '+ranges(lead).toFixed(1)+' km':'Use Sector map to warp to Cygnus Relay.'
 $('flight').innerHTML=mode===3?'<b>＋</b>':''
 $('prompt').textContent=onGround?'NACRE  /  '+(site+1)+' OF 3':ports[port]+'  ·  DRIVE '+Math.round(systems.drive)+'%'
}
function sectorSave(){return {systems,damageIndex,assigned,shipType,kit,port,charted,piloting,onGround,site,warping,destination,clock}}
function loadSector(v){
 if(!v)return
 Object.assign(systems,v.systems)
 ;({damageIndex,assigned,shipType,kit,charted,site,destination,clock}=v);fit()
 if(!expedition)return
 arrive(v.port,true)
 if(v.piloting){piloting=true;shuttle.visible=true;lead.a.visible=false;view(3)}
 if(v.onGround){land();beacons.forEach((b,i)=>b.visible=i>=site)}
 if(v.warping){view(3);warping=v.warping;$('jumpFx').hidden=false;actions()}
}
function setupSector(){
 if(record.fit){[shipType,kit]=record.fit;fit()}
 if(!expedition)return
 scanned=peace=true
 for(let u of foes){u.hp=0;u.a.visible=false;u.tag.hidden=true}
 document.querySelector('aside em').textContent='04  /  IRIS SECTOR'
 document.querySelector('h2').textContent='Far Tide'
 $('help').onclick=()=>dialog('Far Tide','Warp to Cygnus Relay and scan within 12 km. Warp to Nacre and fly the shuttle to the landing gate. Investigate three field stations on foot before the four-minute window closes. Each jump stresses the drive. Use Shipyard to repair it.')
 arrive(0,true);say('SEN','An unknown pulse is crossing the sector. Plot a jump to Cygnus Relay.')
}

