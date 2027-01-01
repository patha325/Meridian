const landing=location.hash==='#nightfall',traits=['Sen · Curious','Vale · Protective','Orr · Resourceful']
const advice=['The source may hold a record of the lost expedition. Preserve the archive.','Prioritise the seventeen lives in the vault.','Restoring the relay buys us a second power source.']
let condition=0,won=false,awayStep=0,archive=false,partner=0,trust=[50,50,50],shake=!matchMedia('(prefers-reduced-motion: reduce)').matches
const stripes=[],consoles=[],colours=[ice,0xffbc38,0xff493d]
function setAlert(n,quiet=false){
 condition=n
 document.body.style.setProperty('--alert','#'+colours[n].toString(16))
 $('status').textContent=['STANDARD POWER','SHIELDS +2 / s PER BANK','WEAPONS +40%   •   SHIELDS +1 / s'][n]
 for(let i=0;i<3;i++)$('systems').children[i].classList.toggle('selected',n===i)
 if(!quiet){sfx(n);say('OPS',['Normal running.','Yellow alert. Priority to shield recovery.','Red alert. Weapons and shields powered. Fire requires engagement orders.'][n])}
}
for(let i=0;i<3;i++)$('systems').children[i].onclick=()=>setAlert(i)
function oval(p,c,x,y,z,w,h,d,lit=false){
 let m=mesh(p,new T.SphereGeometry(1,40,16),c,x,y,z,lit);m.scale.set(w,h,d);return m
}
function cruiser(u){
 const a=u.a;a.clear()
 const ivory=0xc5cbd0,slate=0x65798d
 oval(a,slate,0,0,.4,.82,.59,2.38)
 oval(a,ivory,0,.12,.25,.78,.53,2.39)
 box(a,steel,0,.43,-.35,.8,.67,2.8)
 oval(a,slate,0,.6,-1.47,2.52,.32,2.03)
 oval(a,ivory,0,.7,-1.5,2.51,.31,2.02)
 oval(a,slate,0,.92,-1.24,1.26,.19,1.16)
 oval(a,ivory,0,1.02,-1.24,.82,.19,.76)
 oval(a,ice,0,1.18,-1.25,.35,.08,.28,true)
 for(let r of [1.53,2.14]){
 let band=mesh(a,new T.TorusGeometry(r,.024,5,64),slate,0,r<2?.935:.855,-1.5)
 band.rotation.x=pi/2;band.scale.y=.8
 }
 for(let i of [-1,1]){
 let wing=box(a,slate,1.52*i,.36,1.39,3,.16,.73);wing.rotation.z=i*.32;wing.rotation.y=-i*.22
 oval(a,ivory,i*2.85,.85,1.54,.34,.33,2.24)
 oval(a,0xff794d,i*2.85,.86,-.43,.31,.3,.43,true)
 box(a,dark,2.85*i,1.06,1.67,.43,.14,3.54)
 box(a,0x55caff,2.85*i,1.14,1.67,.23,.04,3.32,true)
 oval(a,ice,i*2.85,.87,3.54,.23,.2,.39,true)
 oval(a,i<0?red:0x5effb2,i*2.49,.67,-1.5,.07,.07,.07,true)
 for(let j=0;j<13;j++){let q=.12+j*.23;box(a,j%4?gold:ice,i*2.494*Math.sin(q),.68,-1.5+2.01*Math.cos(q),.071,.054,.074,true)}
 }
}
allies.forEach(cruiser)
// Bridge arches, amber handrails, command pit and alert strips
for(let i of [-1,1]){
 for(let z of [-4,0,4]){
 let strut=box(deck,steel,i*4.76,3.32,z,.32,2.65,.32);strut.rotation.z=i*.68
 let bar=box(deck,ice,i*4.54,3.23,z,.07,2.45,.36,true);bar.rotation.z=i*.68;stripes.push(bar)
 }
 box(deck,0x794733,i*3.47,1.04,2.5,.14,.15,3.7)
 for(let z of [1,2.5,4])cyl(deck,steel,3.47*i,.51,z,.06,1)
 for(let z of [0,11])stripes.push(box(deck,ice,i*3.12,.025,z,.057,.02,10,true))
}
for(let r of [1.13,1.22]){
 let ring=mesh(deck,new T.TorusGeometry(r,.026,6,64),gold,0,.028,3.34,true);ring.rotation.x=pi/2
}
const breach=group(deck,3.9,1,10)
for(let i=0;i<14;i++)box(breach,i%2?red:dark,rand()*.45,rand()*1.7,rand()*2,.3,.085,.38,true).rotation.x=i
function hotspot(obj,name,fn){consoles.push({obj,name,fn});return obj}
hotspot(seat,'Command chair',talk)
for(let i of [-1,1]){
 const panel=screen(deck,i*2.8,1.6,-2.62,1.46,.48,i<0?gold:ice);panel.rotation.y=-i*.32
 hotspot(panel,i<0?'Helm':'Tactical',()=>view(i<0?3:1))
}
hotspot(core,'Power distribution',powerMenu)
hotspot(screen(deck,1.4,1.5,5.25,.61,.8,gold),'Turbolift',liftMenu)
function pickConsole(e){
 ray.setFromCamera(new T.Vector2(e.clientX/innerWidth*2-1,1-e.clientY/innerHeight*2),cam)
 if(onGround)return
 if(mode>=4){if(ray.intersectObject(targetNode,true).length)interact();return}
 let hit=consoles.map(c=>[c,ray.intersectObject(c.obj,true)[0]?.distance??Infinity]).sort((a,b)=>a[1]-b[1])[0]
 if(hit[1]<8)hit[0].fn()
}
function updateDeck(now){
 const c=colours[condition]
 for(let a of stripes)a.material.color.setHex(c).multiplyScalar(condition?.82+.18*Math.cos(now*.006):1)
 core.material.color.setHex(lead.hp<70?red:c);glow.color.copy(core.material.color)
 breach.visible=lead.hp<100
 const k=shake&&!paused&&mode!==1?impact*15:0
 surface.style.transform=k?'translate('+Math.sin(now*.089)*k+'px,'+Math.cos(now*.071)*k+'px) rotate('+Math.sin(now*.095)*k*.12+'deg) scale(1.05)':''
 if(mode>=4)targetNode.rotation.y=now*.001
}
const interior=new T.Scene();lights(interior)
const plating=box(interior,dark,0,-.12,0,14,.24,20)
box(interior,steel,0,4.2,0,14,.4,20)
for(let i of [-1,1]){
 box(interior,steel,0,2,i*10,14,4,.3)
 box(interior,dark,i*7,2,0,.4,4,20)
 for(let z=-9;z<10;z+=3){
 box(interior,steel,i*6.4,2,z,.86,4,.46)
 box(interior,ice,i*5.95,2,z,.04,2.8,.22,true)
 box(interior,steel,i*4.8,.58,z,1.5,1.16,2)
 box(interior,gold,i*4.8,1.18,z,1.5,.04,.16,true)
 }
 box(interior,ice,i*1.9,.012,0,.06,.02,20,true)
 box(interior,ice,i*2.7,3.98,0,.2,.04,20,true)
}
const targetNode=group(interior)
cyl(targetNode,steel,0,.52,0,.76,1)
cyl(targetNode,gold,0,1.04,0,.8,.1,true)
mesh(targetNode,new T.OctahedronGeometry(.47),ice,0,1.74,0,true).material.wireframe=true
const points=[[0,2],[-3,-5],[3,-5],[0,6]],tasks=['Scan the sealed hatch','Restore the relay','Open the cryovault','Extract the team']
function positionNode(){
 const [x,z]=mode===4?[0,1]:points[awayStep]
 targetNode.position.set(x,0,z)
 plating.material.color.setHex(mode===4?0x193953:0x433340)
}
function roomView(n){
 if(onGround||mode===5&&n!==5)return
 mode=n;cam.position.set(0,1.75,7.6);yaw=0;pitch=-.11;keys={}
 $('labels').hidden=true;$('pad').hidden=false;$('pad').style.visibility='visible'
 $('nav').replaceChildren()
 button('nav',n===4?'Deck 3 · Transport':'Nightfall · Vault',()=>{},'on')
 positionNode();roomActions()
}
function roomActions(){
 $('orders').replaceChildren()
 button('orders',mode===4?'Use transporter':tasks[awayStep],interact,'prime')
 if(mode===4)button('orders','Return to bridge',()=>view(0))
 $('hint').textContent='Walk with WASD · Drag to turn · Reach the glowing terminal and press F'
}
function walkRoom(dt){
 if(onGround)return roam(dt)
 let v=new V(+!!keys.d-!!keys.a,0,+!!keys.s-!!keys.w)
 yaw+=(+!!keys.arrowleft-!!keys.arrowright)*dt*1.7
 cam.position.addScaledVector(v.normalize().applyAxisAngle(new V(0,1,0),yaw),dt*4)
 cam.position.x=clamp(cam.position.x,-3.9,3.9);cam.position.z=clamp(cam.position.z,-9,9)
 cam.rotation.set(pitch,yaw,0,'YXZ')
}
function liftMenu(){
 if(piloting||warping)return
 if(mode===5)return say('OPS','Complete extraction at the beacon first.')
 dialog('Turbolift','Select a deck.')
 ;['Deck 1 · Bridge','Deck 2 · Engineering','Deck 3 · Transport'].forEach((t,i)=>button('modal',t,()=>{resume();view([0,2,4][i])}))
}
$('lift').onclick=liftMenu
function landingCommands(add){
 if(mode===2){add('Power · '+power,powerMenu);add('Repair hull',fix)}
 add('Approach Nightfall',()=>{phase=1;lead.dest=new V(0,0,1);say('HELM','Course set. Use Deck 3 within 12 km.')},ranges(lead)>12)
 add('Transport deck',()=>view(4),ranges(lead)<=12)
 $('hint').textContent='Reach Nightfall · Transport from Deck 3 · Field team must return before collapse'
}
function interact(){
 if(onGround)return sampleSite()
 if(mode<4){if(mode===0)talk();else if(mode===2)powerMenu();return}
 if(Math.hypot(cam.position.x-targetNode.position.x,cam.position.z-targetNode.position.z)>2.3)return say('OPS','Move within 2.3 m of the terminal.')
 if(mode===4){
 if(!landing)return say('OPS','Select Nightfall under Missions for away operations.')
 if(ranges(lead)>12||power==='Tactical')return say('OPS','Approach within 12 km and leave Tactical power before beaming down.')
 dialog('Choose your specialist','Sen can preserve the archive. Vale clears the hatch. Orr can repair the relay remotely.')
 traits.forEach((s,i)=>button('modal',s,()=>{
 partner=i;resume();sfx(5);phase=1;lead.dest=null;awayStep=i===1?1:0;roomView(5)
 say('OPS',advice[i])
 }))
 return
 }
 if(awayStep===3){sfx(5);finish(true);return}
 if(awayStep===2){
 dialog('The last power cell','Evacuate immediately, or preserve the expedition logs first. Sen can recover them instantly. Other specialists require 30 seconds.')
 for(let keep of [false,true])button('modal',keep?'Recover archive':'Evacuate now',()=>{resume();archive=keep;if(keep&&partner!==0)elapsed+=30;advance()})
 return
 }
 advance()
}
function advance(){
 awayStep+=awayStep===0&&partner===2?2:1
 positionNode();roomActions();sfx(0)
 yaw=Math.atan2(cam.position.x-targetNode.position.x,cam.position.z-targetNode.position.z)
 say('OPS',tasks[awayStep]+'. Follow the distance readout.')
}
function voyageHud(){
 if(expedition)return sectorHud()
 $('flight').innerHTML=mode===3?'<b>＋</b><br>ALT '+lead.p.y.toFixed(1)+' km':''
 if(landing)$('goal').textContent=mode===5?tasks[awayStep]:ranges(lead)>12?'Approach Nightfall within 12 km.':'Beam down from the transporter on Deck 3.'
 if(mode>=4){
 let dx=targetNode.position.x-cam.position.x,dz=targetNode.position.z-cam.position.z
 let angle=Math.atan2(-dx,-dz)-yaw
 $('prompt').innerHTML='<b>'+ (Math.cos(angle)>.94?'Ahead':Math.sin(angle)>0?'← Turn left':'Turn right →')+' · '+Math.hypot(dx,dz).toFixed(1)+' m</b>'
 }
}
const slot='meridian-03-save',career='meridian-03-crew'
let record={done:[],trust:[50,50,50]}
function episode(){return blockade?5: expedition?4:landing?3:survey?2:1}
function completeEpisode(){
 if(record.done.includes(episode()))return
 record.done.push(episode())
 let gains=blockade?(peace?[8,6,3]:[2,10,5]):expedition?(preserved?[10,5,2]:[2,4,10]):landing?[archive?10:0,archive?2:8,4]:survey?[10,2,4]:peace?[6,4,3]:[1,8,4]
 if(landing)gains[partner]+=6
 trust=trust.map((x,i)=>Math.min(100,x+gains[i]));record.trust=trust
 try{localStorage.setItem(career,JSON.stringify(record))}catch{say('OPS','Storage unavailable. Campaign progress is temporary.')}
}
function campaignMenu(){
 button('modal','05 · Glass Passage',()=>jump(5),'prime')
 button('modal','04 · Far Tide',()=>jump(4),'prime')
 button('modal','03 · Nightfall',()=>jump(3))
 $('modal').insertAdjacentHTML('beforeend','<p>Completed '+record.done.length+' / 5 · Trust<br>'+traits.map((t,i)=>t+' '+trust[i]).join('<br>')+'</p>')
}
function snapshot(){
 return {combat:combatSave(),sector:sectorSave(),episode:episode(),condition,mode,awayStep,archive,partner,yaw,pitch,pos:cam.position.toArray(),period,readings,done:sites.map(s=>s.done),focus:units.indexOf(focus),selected:units.indexOf(selected),
 state:[phase,elapsed,alert,scanned,peace,rescue,boost,patch,repair,formation,power,fore,aft,subsystem],
 ships:units.map(u=>({p:u.p.toArray(),q:u.a.quaternion.toArray(),d:u.dest?.toArray(),hp:u.hp,shield:u.shield,cd:u.cd,guns:u.guns,drive:u.drive}))}
}
function restore(v){
 ;[phase,elapsed,alert,scanned,peace,rescue,boost,patch,repair,formation,power,fore,aft,subsystem]=v.state
 v.ships.forEach((o,i)=>{
 let u=units[i];u.p.fromArray(o.p);u.a.quaternion.fromArray(o.q);u.dest=o.d?new V().fromArray(o.d):null
 for(let k of ['hp','shield','cd','guns','drive'])u[k]=o[k]
 u.a.visible=alive(u);u.tag.hidden=!alive(u)
 })
 focus=units[v.focus]||null;selected=units[v.selected];period=v.period
 readings.splice(0,readings.length,...v.readings)
 sites.forEach((s,i)=>{s.done=v.done[i];s.orb.visible=!s.done;s.tag.hidden=s.done})
 partner=v.partner;archive=v.archive;awayStep=v.awayStep
 restoreCombat(v.combat);loadSector(v.sector);if(!onGround)view(v.mode);cam.position.fromArray(v.pos);yaw=v.yaw;pitch=v.pitch;setAlert(v.condition,true)
 say('OPS','Flight restored.')
}
$('save').onclick=()=>{
 dialog('Flight recorder','One manual save slot in this browser. Saving replaces the previous flight.')
 button('modal','Save flight',()=>{try{localStorage.setItem(slot,JSON.stringify(snapshot()));resume();say('OPS','Flight saved.')}catch{resume();say('OPS','Save failed. Allow local storage.')}})
 button('modal','Load flight',()=>{try{
 let v=JSON.parse(localStorage.getItem(slot));if(!v)throw Error()
 sessionStorage.setItem(slot,'load');jump(v.episode)
 }catch{resume();say('OPS','No accessible saved flight.')}})
}
function initVoyage(){
 prepareBattle()
 setAlert(0,true)
 if(landing){
 peace=scanned=true
 for(let u of foes){u.hp=0;u.a.visible=false;u.tag.hidden=true}
 base.name='Nightfall'
 document.querySelector('aside em').textContent='03  /  PERIHELION'
 document.querySelector('h2').textContent='Nightfall'
 $('help').onclick=()=>dialog('Nightfall','Approach the station, go to Deck 3 and walk forward to the transporter. Press F at each glowing terminal. The relay and archive choices affect your extraction time.')
 say('OPS','Seventeen survivors below. Approach the station, then take the lift to Deck 3.')
 actions()
 }
 try{
 record=JSON.parse(localStorage.getItem(career))||record;trust=record.trust
 setupSector();if(sessionStorage.getItem(slot)){sessionStorage.removeItem(slot);restore(JSON.parse(localStorage.getItem(slot)))}
 }catch{say('OPS','Browser storage unavailable. Check your save settings.')}
}

