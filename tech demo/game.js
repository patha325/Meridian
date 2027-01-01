'use strict'
const $=id=>document.getElementById(id),T=THREE,V=T.Vector3,pi=Math.PI,clamp=(x,l,h)=>Math.max(l,Math.min(x,h))
let seed=17
function rand(){seed=seed*16807%2147483647;return seed/2147483647}
function sky(){
 const c=$('sky'),w=c.width=1920,h=c.height=1080,g=c.getContext('2d')
 function haze(x,y,r,col){let f=g.createRadialGradient(x,y,0,x,y,r);f.addColorStop(0,col);f.addColorStop(1,'transparent');g.fillStyle=f;g.fillRect(x-r,y-r,2*r,2*r)}
 g.fillStyle='#030819';g.fillRect(0,0,w,h);g.globalCompositeOperation='lighter'
 for(let i=0;i<1300;i++){let x=rand()*w,y=700-x*.25+Math.sin(x*.006)*85+(rand()-.5)*rand()*500;haze(x,y,rand()*155+4,x<1100?'#3944ac10':'#af52700d')}
 for(let i=0;i<3800;i++){let x=rand()*w,y=rand()*h,r=rand()**7*2+.45;g.fillStyle='rgba(215,237,255,'+rand()+')';g.fillRect(x,y,r,r);if(r>2.25)haze(x,y,8,'#78bbff85')}
 let x=1310,y=475,r=265;haze(x,y,530,'#2699eaaa');g.globalCompositeOperation='source-over'
 g.save();g.beginPath();g.arc(x,y,r,0,2*pi);g.clip()
 let f=g.createRadialGradient(x+72,y+69,80,x+72,y+69,370)
 ;['#05091d','#0d1637','#244a80','#5189bb','#ffc599','#fffbee'].forEach((a,i)=>f.addColorStop([0,.52,.76,.9,.98,1][i],a))
 g.fillStyle=f;g.fillRect(0,0,w,h);g.translate(x,y);g.rotate(-.27)
 for(let i=0;i<1300;i++){g.strokeStyle=rand()<.5?'#ffffff09':'#03061f16';g.lineWidth=rand()*3;let a=rand()*600-300,b=rand()*530-265;g.beginPath();g.moveTo(a,b);g.quadraticCurveTo(a+60,b+rand()*9,a+rand()*200,b-9);g.stroke()}
 g.restore();g.strokeStyle='#98dcffa0';g.beginPath();g.arc(x,y,r,0,2*pi);g.stroke()
}
sky()
let renderer
try{renderer=new T.WebGLRenderer({canvas:$('scene'),alpha:true,antialias:true})}catch(e){$('goal').textContent='WebGL is unavailable. Open this file in a browser with hardware acceleration.';throw e}
const deck=new T.Scene(),space=new T.Scene(),cam=new T.PerspectiveCamera(68,1,.04,150),map=new T.OrthographicCamera(-50,50,40,-40,.1,500)
const ice=0x70edff,gold=0xffb358,red=0xff6551,steel=0x435673,dark=0x132339
function group(p,x=0,y=0,z=0){let a=new T.Group();p.add(a);a.position.set(x,y,z);return a}
function mesh(p,geo,c,x,y,z,lit=false){let a=new T.Mesh(geo,lit?new T.MeshBasicMaterial({color:c}):new T.MeshStandardMaterial({color:c,roughness:.65}));p.add(a);a.position.set(x,y,z);return a}
function box(p,c,x,y,z,w,h,d,l){return mesh(p,new T.BoxGeometry(w,h,d),c,x,y,z,l)}
function cyl(p,c,x,y,z,r,h,l){return mesh(p,new T.CylinderGeometry(r,r,h,32),c,x,y,z,l)}
function lights(s){s.add(new T.HemisphereLight(0xcfe8ff,0x7183bb,1.65));let a=new T.DirectionalLight(0xffe6c6,2.3);a.position.set(-6,10,-4);s.add(a)}
lights(deck);lights(space)
function screen(p,x,y,z,w,h,color){
 let s=group(p,x,y,z);box(s,0x050f20,0,0,0,w,h,.055,true)
 for(let j=0;j<5;j++)for(let i=0;i<6;i++)box(s,rand()<.25?gold:color,(i-2.5)*w/7,(j-2)*h/6,.035,w*(.03+rand()*.1),h*.055,.01,true)
 return s
}
function officer(x,z,c,angle){
 let a=group(deck,x,0,z);a.rotation.y=angle
 for(let i of [-1,1]){box(a,dark,.12*i,.42,0,.19,.84,.24);box(a,c,.295*i,1.16,-.08,.14,.42,.18);box(a,dark,.295*i,1,-.27,.14,.14,.4)}
 box(a,dark,0,1.05,0,.48,.56,.29);box(a,c,0,1.33,0,.53,.2,.3);cyl(a,0xbe8661,0,1.59,0,.165,.31);cyl(a,0x231e2b,0,1.73,.02,.18,.13)
}
for(let z of [0,11]){
 box(deck,0x1a283f,0,-.12,z,12,.24,11);box(deck,dark,0,4.35,z,12,.3,11)
 for(let i of [-1,1]){
 box(deck,steel,4.25*i,2.1,5.5,3.5,4.2,.3)
 box(deck,ice,2.49*i,2.1,5.5,.06,4.2,.33,true)
 box(deck,dark,i*6,2,z,.2,5,11)
 for(let j=-4;j<=4;j+=2){
 let side=group(deck,i*5.82,2,z+j);side.rotation.y=-i*pi/2;screen(side,0,0,0,1.83,1.35,ice)
 box(deck,steel,5.35*i,.6,z+j,1.3,1.2,1.96);box(deck,ice,4.67*i,1,z+j,.04,.05,1.8,true)
 }
 box(deck,0xb5eaff,i*2.7,4.14,z,.18,.05,10,true);box(deck,0x4589aa,i*2,.01,z,.035,.01,11,true)
 }
}
box(deck,steel,0,2,16.5,12,5,.3)
for(let y of [.38,4])box(deck,steel,0,y,-5.5,12,.95,.45)
for(let i of [-1,1]){
 box(deck,steel,i*4.9,2.2,-5.46,.38,4,.5).rotation.z=i*.36
 box(deck,ice,i*4.65,2.2,-5.2,.035,3.5,.055,true).rotation.z=i*.36
 let a=group(deck,i*2.9,0,-2.4);a.rotation.y=-i*.32
 box(a,steel,0,.54,0,2.15,1.08,.72);box(a,dark,0,.5,.37,2,.8,.05)
 screen(a,0,1.23,0,2.2,.61,ice).rotation.x=-1
 officer(i*2.58,-1.47,i===1?0x2d98ac:0xc27232,-i*.32)
}
box(deck,dark,0,.42,-4.75,9,.84,.64);screen(deck,0,.88,-4.5,6,.37,ice).rotation.x=-.8
const core=cyl(deck,ice,0,2,13,.64,4,true)
for(let i=0;i<=10;i++)cyl(deck,steel,0,.12+i*.39,13,i%5?.84:1.2,.14)
officer(-2,12,0xdb8233,-1.6)
const glow=new T.PointLight(ice,18,8);glow.position.set(0,2,11);deck.add(glow)
const grid=new T.GridHelper(108,18,0x467796,0x386581);grid.position.y=-6;grid.material.transparent=true;grid.material.opacity=.52;space.add(grid)
const units=[],beams=[]
function ship(name,x,y,z,hostile=false,station=false){
 let a=group(space,x,y,z),c=station?gold:hostile?red:ice
 if(station){
 for(let j of [-2,0,2]){let ring=mesh(a,new T.TorusGeometry(j?2:4,.32,8,48),j?steel:gold,0,j,0,!j);ring.rotation.x=pi/2}
 cyl(a,steel,0,0,0,1.3,7);box(a,steel,0,0,0,8,.35,.48);box(a,steel,0,0,0,.48,.35,8)
 }else{
 box(a,hostile?0xba5949:0xa7bdd1,0,0,0,1.5,.76,4.4)
 box(a,steel,0,.48,0,.95,.32,2)
 for(let i of [-1,1]){
 box(a,steel,i*1.35,0,.5,2,.22,1.2).rotation.y=-i*.38
 box(a,hostile?0x872f34:0x577490,i*2,.1,.75,.6,.54,3.8)
 box(a,c,i*2,.38,.8,.28,.05,2.95,true);box(a,c,i*2,.1,2.67,.51,.45,.11,true)
 }
 box(a,c,0,.41,-1.7,1,.05,.22,true)
 }
 let tag=document.createElement('button');tag.className='label';tag.style.color='#'+c.toString(16);$('labels').append(tag)
 let u={name,a,p:a.position,tag,hostile,station,guns:40,drive:40,hp:100,shield:hostile?20:50,cd:rand(),dest:null}
 tag.onclick=()=>select(u);units.push(u);return u
}
const lead=ship('Meridian',0,0,23),left=ship('Kestrel',-15,2,17),right=ship('Tern',15,-1,17),base=ship('Array',0,0,-6,false,true)
lead.a.scale.setScalar(1.35)
ship('Viper',-17,0,-20,true);ship('Moth',4,4,-28,true);ship('Wasp',19,-2,-15,true)
const allies=units.slice(0,3),foes=units.slice(4)
let power='Balanced',mode=0,selected=lead,focus=null,phase=0,elapsed=0,alert=false,scanned=false,peace=false,rescue=0,paused=false,ended=false,boost=0,patch=0,repair=0,formation=true,angle=0,tilt=.72,zoom=1,yaw=0,pitch=0,keys={},log=[],drag=null
const ranges=u=>u.p.distanceTo(base.p),alive=u=>u.hp>0,threat=()=>foes.some(u=>alive(u)&&u.guns>0)&&!peace
function say(who,msg){log.unshift(who+' — '+msg);$('radio').innerHTML='<b>'+who+'</b> &nbsp; '+msg}
function button(parent,label,fn,style=''){let b=document.createElement('button');b.textContent=label;b.className=style;b.onclick=fn;$(parent).append(b);return b}
function view(n,walk=false){
 if(expedition&&(warping||onGround||piloting&&n!==3))return
 if(n===4||n===5){roomView(n,walk);return}
 if(mode===5)return

 if(!walk&&n!==1){cam.position.set(0,1.86,n===0?2.45:8.4);yaw=n===0?0:pi;pitch=-.09}
 mode=n;$('labels').hidden=n!==1;$('pad').hidden=n===1;$('pad').style.visibility=n===1?'hidden':'visible'
 $('nav').replaceChildren();['Bridge','Fleet','Engineering','Helm'].forEach((s,i)=>button('nav',s,()=>view(i),i===mode?'on':''))
 actions()
}
function select(u){
 if(!alive(u)||u.guns===0||u===units[capture])return
 if(u.station){if(blockade)return closeHaven();if(survey||landing||expedition)return;approach();return}
 if(u.hostile){if(peace)return;focus=u;say('TACTICAL','Tracking '+u.name+'. Select Engage to authorise fire.')}
 else{selected=u;say('HELM',u.name+' selected. Tap open space to give a waypoint.')}
 actions()
}
function approach(){
 if(!alive(lead))return
 if(!phase)scan()
 lead.dest=new V(0,0,1);formation=true;selected=lead
 say('HELM','Setting course for transporter range. Escorts in close formation.');actions()
}
function scan(){
 if(blockade||survey||landing||expedition){phase=1;return}
 scanned=true;phase=1
 say('SCIENCE • SEN','The guard drones are replaying a quarantine order. We can transmit a medical override within 20 km, or disable them.')
 actions()
}
function engage(){
 if(!threat())return
 if(!scanned){phase=1}
 alert=true;phase=2;focus=focus&&alive(focus)?focus:foes.find(u=>alive(u)&&u.guns>0)
 say('TACTICAL • VALE','All ships engaging. Concentrating fire on '+focus.name+'.');actions()
}
function hail(){
 if(ranges(lead)>20){say('COMMS','Out of range. Approach the array first.');return}
 peace=true;alert=false;focus=null;phase=3
 say('COMMS • IDRIS','Override accepted. The drones have stood down. Bring us within '+radius()+' km for transport.');actions()
}
function fix(){
 if(repair)return
 repair=7;patch=30;say('ENGINEERING • ORR','Bypass engaged. Restoring hull integrity over seven seconds.');actions()
}
function powerMenu(){
 paused=true;keys={}
 $('modal').innerHTML='<em>CHIEF ENGINEER • ORR</em><h1>Power distribution</h1>We have one spare reactor bank, Captain. Where should I route it?<p><b>Medical</b> extends transport to 22 km and cuts the transfer to four seconds. The weapons will be offline aboard Meridian.</p><p><b>Tactical</b> doubles our flagship’s firing rate but locks out transport. Switch back to recover the researchers.</p><p><b>Balanced</b> restores normal weapons and 12 km transport.</p>'
 for(let s of ['Medical','Tactical','Balanced'])button('modal',s,()=>{power=s;resume();actions();say('ORR',s+' power profile active.')},power===s?'prime':'')
 $('modal').showModal()
}
function radius(){return power==='Medical'?22:12}
function actions(){
 if(onGround)return fieldActions()
 if(mode>=4)return roomActions()
 $('orders').replaceChildren()
 const add=(name,fn,prime=false)=>button('orders',name,fn,prime?'prime':'')
 if(!blockade&&!scanned&&threat())add('Scan array',scan,true)
 if(mode===1){
 const live=allies.filter(alive),nextAlly=live[(live.indexOf(selected)+1)%live.length]
 add('Select '+nextAlly.name,()=>select(nextAlly))
 for(let i of [-1,1])add(i<0?'−5 km':'+5 km',()=>{let p=(selected.dest||selected.p).clone();p.y=clamp(p.y+i*5,-15,15);selected.dest=p;if(selected!==lead)formation=false})
 add(formation?'Break formation':'Regroup',()=>{formation=!formation;actions()})
 }
 if(mode===0)add('Captain’s chair',talk)
 if(mode===3&&!piloting)add('Camera · '+angles[cameraMode],cycleCamera)
 if(mode===1||blockade)add('Formation · '+patterns[pattern],cyclePattern)
 if((blockade||episode()===1)&&threat())add('Torpedo ×'+ammo,launchTorpedo)
 if(blockade){battleActions(add);return}
 if(expedition){sectorActions(add);return}
 if(landing){landingCommands(add);return}
 if(survey){
 let pending=sites.find(s=>!s.done)
 if(pending)add('Course to '+pending.id,()=>orderSite(pending),true)
 else for(let n of [4,6,8])add('Tune '+n+' s',()=>tune(n),true)
 }else{
 if(threat())add('Target · '+subsystem,()=>{subsystem=({Hull:'Guns',Guns:'Drive',Drive:'Hull'})[subsystem];actions()})
 if(ranges(lead)>radius()||lead.dest)add('Approach array',approach,scanned&&ranges(lead)>20)
 if(scanned&&threat())add('Send override',hail,ranges(lead)<=20)
 if(threat())add(alert?'Focus fire':'Engage',engage)
 if(!threat()&&!rescue)add('Beam survivors',()=>{if(power==='Tactical')return say('OPS','Transport locked. Switch power in Engineering.');if(ranges(lead)>radius())return say('OPS','Approach to within '+radius()+' km.');rescue=.01;say('OPS','Transport locked. Maintain transporter range.');actions()},true)
 }
 if(mode===2){
 add('Power · '+power,powerMenu,true)
 add('Repair hull',()=>{if(patch>0)say('ORR','Repair crews are still resetting.');else fix()},lead.hp<100&&patch<=0)
 add('Recharge shields',()=>{if(boost>0)return say('ORR','Capacitors recharging.');fore=aft=25;lead.shield=50;boost=22;say('ORR','Shield banks restored.')})
 }else add('Damage control',()=>view(2))
 $('hint').textContent=mode===3?'W/S thrust · Drag or arrows to steer · A/D yaw · Z/X roll · Q/E lift · R level':mode===1?'Drag to orbit · Wheel to zoom · Select a ship, then tap space to move · ±5 km changes altitude':'WASD to walk · Drag to look · 1 Bridge   2 Fleet   3 Engineering · Space pauses'
}
function dialog(title,txt,end=false){
 paused=true;keys={};$('modal').innerHTML='<em>MERIDIAN &nbsp; / &nbsp; COMMAND LOG</em><h1>'+title+'</h1>'+txt+'<p></p>'
 if(!end)button('modal','Resume',resume,'prime')
 if(end&&won)button('modal',blockade?'Return to Array':expedition?'Continue to Glass Passage':landing?'Continue to Far Tide':survey?'Continue to Nightfall':'Play Echo Sounding',()=>jump(blockade?1:expedition?5:landing?4:survey?3:2),'prime')
 button('modal',end?'Replay mission':'Restart',()=>location.reload())
 $('modal').showModal()
}
function resume(){if(ended)return;$('modal').close();paused=false}
$('modal').oncancel=e=>{e.preventDefault();resume()}
$('pause').onclick=()=>dialog('Simulation paused',log.slice(0,5).join('<br><br>'))
$('help').onclick=()=>dialog('The Silent Array','Recover 42 researchers before the array fails. The four-minute clock starts on your first scan or attack.<p>Scan the array, then approach. Within 20 km, send a medical override or order an attack. Drones defend the inner 16 km. Clear the threat and stay within 12 km for transport.</p><p>In Fleet, select a friendly label and tap a destination. Select a drone to prioritise it. Escorts follow Meridian until given independent orders. Guns fire automatically during combat within 34 km.</p>Engineering can extend transporter range or boost weapons. The clock runs on all decks. Number keys switch views. Space pauses.')
function finish(win){
 ended=true;won=win
 if(win)completeEpisode()
 if(blockade)return battleEnd(win)
 if(expedition)return dialog(win?'Far Tide charted':'Survey window closed',win?'Three field stations recovered. '+(preserved?'The colony remains undisturbed.':'A geological sample is aboard.')+'<p>Shipyard access updated.</p>':'The next stellar flare made surface work impossible.',true)
 if(landing)return dialog(win?'Nightfall evacuated':'Signal lost',win?'All 17 survivors aboard. '+(archive?'The archive is intact.':'The archive was sacrificed to power the beacon.')+'<p>Officer trust · '+trust.join(' / ')+'</p>':'The station collapsed before extraction.',true)
 if(survey)return dialog(win?'Signal resolved':'Signal lost',win?'Your survey isolated a '+period+' second beacon. The fleet has charted a safe corridor.<p>'+readings.join(' / ')+'</p>':'The observation window closed.',true)
 dialog(win?'42 lives saved':lead.hp<=0?'Meridian lost':'Array offline',
 (win?(peace?'The medical override opened a safe corridor.':'The escort cleared the evacuation route.'):'The rescue window closed.')+'<p>Elapsed time &nbsp; '+Math.ceil(elapsed)+' s<br>Flagship hull &nbsp; '+Math.ceil(lead.hp)+'%<br>Escorts returning &nbsp; '+[left,right].filter(alive).length+' / 2<br>Drones disabled &nbsp; '+foes.filter(x=>!alive(x)).length+' / 3</p>'+ (win&&peace&&!foes.some(x=>!alive(x))?'Commendation for peaceful resolution.':''),true)
}
function fire(u,t,warhead=false,aim=subsystem){
 if(t===lead)sfx(4);else if(u===lead)sfx(3)
 if(!warhead){let line=new T.Line(new T.BufferGeometry().setFromPoints([u.p,t.p]),new T.LineBasicMaterial({color:u.hostile?red:ice}))
 space.add(line);beams.push({line,ttl:.23})}
 let damage=warhead?48:u.hostile?8:u===lead?[15,15,21][condition]:9
 if(u===lead)damage*=gunFactor()
 let front=t===lead&&u.p.clone().sub(t.p).dot(new V(0,0,-1).applyQuaternion(t.a.quaternion))>=0
 let absorbed=Math.min(damage,t===lead?(front?fore:aft):t.shield)
 if(t===lead){if(front)fore-=absorbed;else aft-=absorbed;impact=damage>absorbed?.56:.34}
 t.shield-=absorbed;damage-=absorbed
 flash(t,u,absorbed,damage)
 if(t.hostile&&aim!=='Hull'){
 let key=aim==='Guns'?'guns':'drive'
 if(t[key]>0){
 t[key]=Math.max(0,t[key]-damage)
 if(!t[key]){say('VALE',t.name+' '+aim.toLowerCase()+' disabled.');if(focus===t)focus=null}
 return
 }
 }
 if(t===lead&&damage>0)damageSystem(damage)
 t.hp=Math.max(0,t.hp-damage)
 if(!alive(t)){
 t.a.visible=false;t.tag.hidden=true;if(selected===t)selected=lead;if(focus===t)focus=null
 say('TACTICAL',t.name+' disabled.');actions()
 }
}
function tick(dt){
 if(paused)return
 if(advanceSystems(dt))return
 if(phase)elapsed+=dt
 if(elapsed>=240)return finish(false)
 if(mode===3)fly(dt)
 if(condition&&systems.shields>0){
 let rate=condition===1?2:1
 fore=Math.min(25,fore+rate*dt*shieldFactor());aft=Math.min(25,aft+rate*dt*shieldFactor());lead.shield=fore+aft
 }
 impact=Math.max(0,impact-dt);boost-=dt;patch-=dt
 if(repair>0){lead.hp=Math.min(100,lead.hp+dt*7);repair-=dt}
 if(!blockade&&phase&&!alert&&threat()&&allies.some(u=>alive(u)&&ranges(u)<16)){engage();say('VALE','Defence perimeter breached. Returning fire.')}
 for(let u of units){
 if(!alive(u)||u.station)continue
 let dest=u.dest,target=null
 if(formation&&u!==lead&&!u.hostile)dest=escortPoint(u)
 if(alert&&u.guns>0){
 let options=(u.hostile?allies:foes).filter(x=>alive(x)&&x.guns>0&&x!==units[capture]).sort((a,b)=>a.p.distanceTo(u.p)-b.p.distanceTo(u.p))
 target=chooseTarget(u,options)
 if(target){
 let d=u.p.distanceTo(target.p)
 if(u.hostile&&u.drive)dest=enemyCourse(u,target,d)
 if(!(u===lead&&systems.guns<=0)&&!(u===lead&&power==='Medical')&&d<34&&(u.cd-=dt)<=0){fire(u,target);u.cd=(blockade?2:1)*(u.hostile?2.4:u===lead&&power==='Tactical'?.775:1.55)}
 }
 }
 if(dest){
 let diff=dest.clone().sub(u.p),dist=diff.length()
 if(dist>.08){u.p.addScaledVector(diff.normalize(),Math.min(dist,dt*(u.hostile?2:u===lead?4*speedFactor():4)));u.a.quaternion.setFromUnitVectors(new V(0,0,-1),diff)}
 else if(u.dest){u.dest=null;actions()}
 }else if(target&&(u!==lead||mode!==3))u.a.quaternion.setFromUnitVectors(new V(0,0,-1),target.p.clone().sub(u.p).normalize())
 }
 updateCombat(dt)
 if(ended)return
 if(survey)collect()
 if(!alive(lead))return finish(false)
 if(!blockade&&alert&&!threat()){alert=false;phase=3;say('VALE','Defences neutralised. Ready for evacuation.');actions()}
 if(!blockade&&rescue&&power!=='Tactical'&&ranges(lead)<=radius()){rescue+=dt*(power==='Medical'?2:1);if(rescue>=8)return finish(true)}
 for(let i=beams.length-1;i>=0;i--){let b=beams[i];if((b.ttl-=dt)<0){space.remove(b.line);b.line.geometry.dispose();b.line.material.dispose();beams.splice(i,1)}}
}
const ray=new T.Raycaster(),cursor=new T.Vector2(),surface=$('scene')
surface.onpointerdown=e=>{drag={x:e.clientX,y:e.clientY,d:0};surface.setPointerCapture(e.pointerId)}
surface.onpointermove=e=>{
 if(!drag||paused)return
 let x=e.clientX-drag.x,y=e.clientY-drag.y;drag.d+=Math.abs(x)+Math.abs(y);drag.x=e.clientX;drag.y=e.clientY
 if(warping)return
 if(mode===3){steer(-y*.005,-x*.005,0);return}
 if(mode===1){angle-=x*.007;tilt=clamp(tilt+y*.006,.22,1.52)}
 else{yaw-=x*.005;pitch=clamp(pitch-y*.005,-1.25,1.25)}
}
surface.onpointercancel=()=>drag=null
surface.onpointerup=e=>{
 if(drag&&drag.d<6&&!paused&&[0,2,4,5].includes(mode))pickConsole(e)
 if(drag&&drag.d<6&&mode===1&&!paused){
 cursor.set(e.clientX/innerWidth*2-1,1-e.clientY/innerHeight*2);ray.setFromCamera(cursor,map)
 let hit=units.find(u=>alive(u)&&ray.ray.distanceToPoint(u.p)<3)
 if(hit)select(hit)
 else{
 let p=ray.ray.intersectPlane(new T.Plane(new V(0,1,0),-selected.p.y),new V())
 if(p){p.x=clamp(p.x,-48,48);p.z=clamp(p.z,-48,48);selected.dest=p;if(!phase)scan();if(selected!==lead)formation=false;say('HELM',selected.name+' moving to assigned coordinates.');actions()}
 }
 }
 drag=null
}
surface.onwheel=e=>{zoom=clamp(zoom*Math.exp(-e.deltaY*.001),.55,2.4)}
onkeydown=e=>{
 let k=e.key.toLowerCase();if(e.target.tagName==='INPUT')return;if(k===' '){e.preventDefault();if(!e.repeat)paused?resume():$('pause').click();return}
 if(paused||warping)return
 if(k==='f'&&!e.repeat)interact()
 if(k==='c'&&!e.repeat&&mode===3&&!piloting)cycleCamera()
 if(k==='t'&&!e.repeat&&(blockade||episode()===1))launchTorpedo()
 if(k.startsWith('arrow'))e.preventDefault()
 keys[k]=true;if(['1','2','3','4'].includes(k))view(+k-1)
}
onkeyup=e=>keys[e.key.toLowerCase()]=false
onblur=()=>{keys={};drag=null}
document.querySelectorAll('[data-key]').forEach(b=>{b.onpointerdown=e=>{b.setPointerCapture(e.pointerId);keys[b.dataset.key]=true};b.onlostpointercapture=()=>keys[b.dataset.key]=false})
function walk(dt){
 let p=cam.position,x=+!!keys.d-!!keys.a,z=+!!keys.s-!!keys.w
 yaw+=((+!!keys.arrowleft)-!!keys.arrowright)*dt*1.7
 let q=p.clone().add(new V(x,0,z).normalize().applyAxisAngle(new V(0,1,0),yaw).multiplyScalar(dt*3.6))
 q.x=clamp(q.x,-4.32,4.32);q.z=clamp(q.z,-3.85,15.85)
 if(!(Math.abs(q.z-5.5)<.44&&Math.abs(q.x)>2.2||Math.hypot(q.x,q.z-13)<1.6||Math.abs(q.x)>1.52&&q.z<-1&&q.z>-3.24||Math.hypot(q.x+2,q.z-12)<.6))p.copy(q)
 if(mode!==(p.z>5.5?2:0))view(p.z>5.5?2:0,true)
 cam.rotation.set(pitch,yaw,0,'YXZ')
}
const marker=mesh(space,new T.RingGeometry(3.7,3.83,48),ice,0,0,0,true);marker.rotation.x=-pi/2;marker.material.side=T.DoubleSide
const route=new T.Line(new T.BufferGeometry(),new T.LineDashedMaterial({color:ice,dashSize:1,gapSize:.6}));space.add(route)
function drawMap(){
 let aspect=innerWidth/innerHeight,h=Math.max(51,31/aspect)/zoom
 Object.assign(map,{left:-h*aspect,right:h*aspect,top:h,bottom:-h})
 map.position.set(145*Math.sin(angle)*Math.cos(tilt),145*Math.sin(tilt),145*Math.cos(angle)*Math.cos(tilt));map.lookAt(0,0,0);map.updateProjectionMatrix()
 marker.position.copy(selected.p);route.visible=!!selected.dest
 if(route.visible){route.geometry.setFromPoints([selected.p,selected.dest]);route.computeLineDistances()}
 renderer.render(space,map)
 for(let s of sites)if(!s.done){
 let p=s.p.clone().project(map);s.tag.textContent=s.id+' · '+s.p.y+' km';s.tag.style.left=(p.x+1)*50+'%';s.tag.style.top=(1-p.y)*50+'%'
 }
 const placed=[]
 for(let u of units.filter(alive)){
 let p=u.p.clone().project(map);const x=(p.x+1)*innerWidth/2
 let y=(1-p.y)*innerHeight/2+13
 if(blockade){
 const limit=innerHeight-document.querySelector('footer').offsetHeight-24
 y=Math.min(y,limit)
 while(placed.some(q=>Math.abs(x-q.x)<106&&Math.abs(y-q.y)<22))y-=23
 placed.push({x,y})
 }
 u.tag.style.left=x+'px';u.tag.style.top=y+'px'
 u.tag.textContent=(selected===u?'◆ ':focus===u?'◎ ':'')+u.name+(u.station?'':!u.guns?' SAFE':!u.drive?' DRIFT':' '+Math.ceil(u.hp)+'%')
 }
}
function resize(){renderer.setPixelRatio(Math.min(1.6,devicePixelRatio));renderer.setSize(innerWidth,innerHeight,false);cam.aspect=innerWidth/innerHeight;cam.updateProjectionMatrix()}
onresize=resize;resize()
function hud(){
 let d=ranges(lead),t=Math.ceil(240-elapsed)
 $('stats').innerHTML='<b>HULL '+Math.ceil(lead.hp)+'%</b> F '+Math.round(fore*4)+'% A '+Math.round(aft*4)+'% '+(power==='Balanced'?'':power)+' &nbsp; '+Math.floor(t/60)+':'+String(t%60).padStart(2,'0')
 $('goal').innerHTML=(power==='Tactical'&&!threat()?'Switch power in Engineering to unlock transport.':rescue?(d<=radius()?'Transporting '+Math.floor(42*rescue/8)+' / 42':'Return within '+radius()+' km to resume transport.'):!phase?'Scan the array to locate 42 missing researchers.':!threat()?d>radius()?'Approach within '+radius()+' km of the array.':'Beam the survivors aboard.':!scanned?'Scan to identify the drones or disable all three.':d>20?'Approach within 20 km to send a medical override.':'Transmit the override or disable the drones.')+'<br><small>ARRAY '+d.toFixed(1)+' KM &nbsp; · &nbsp; '+(peace?'CLEAR':foes.filter(u=>alive(u)&&u.guns).length+' ARMED')+'</small>'
 if(survey)$('goal').innerHTML=(readings.length<3?'Sample A, B and C. Assign a ship to each gold marker in Fleet.':'Tune to the interval between consecutive pulses.')+'<br><b>'+readings.slice().sort().join(' / ')+'</b>'
 $('scene').style.filter=impact?'sepia(.7) saturate(2)':''
 $('prompt').innerHTML=mode===2?'<small>HULL REPAIR '+(patch>0?Math.ceil(patch)+'s':'READY')+' · SHIELDS '+(boost>0?Math.ceil(boost)+'s':'READY')+'</small>':mode===1?'<small>'+selected.name.toUpperCase()+' · ALT '+selected.p.y.toFixed(1)+' KM</small>':''
}
let last=performance.now(),next=0
function frame(now){
 let dt=Math.min(.25,(now-last)/1000);last=now
 if(!paused){tick(dt);if(mode===0||mode===2)walk(dt);else if(mode>=4)walkRoom(dt)}
 if(now>next){hud();voyageHud();combatHud();next=now+120}
 updateDeck(now);animateWatch(dt)
 if(mode===1)drawMap()
 else if(mode===3)outside(false)
 else{if(mode===0)outside(true);renderer.render(onGround?surfaceWorld:mode>=4?interior:deck,cam)}
 requestAnimationFrame(frame)
}
// Feed the same simulation into a physical screen and a third-person camera.
const feed=new T.WebGLRenderTarget(832,260),optic=new T.PerspectiveCamera(36,3.2,.1,300)
const backdrop=new T.CanvasTexture($('sky'));backdrop.colorSpace=T.SRGBColorSpace;backdrop.repeat.y=.556;backdrop.offset.y=.222
const viewport=new T.Mesh(new T.PlaneGeometry(10.3,3.26),new T.MeshBasicMaterial({map:feed.texture}))
viewport.position.set(0,2.24,-5.51);deck.add(viewport)
const seat=group(deck,0,0,3.35)
cyl(seat,steel,0,.39,0,.28,.78);box(seat,dark,0,.81,0,1.3,.24,1.2)
box(seat,steel,0,1.33,.54,1.26,1.34,.21)
for(let i of [-1,1]){box(seat,steel,.74*i,1,0,.22,.52,1.13);box(seat,ice,.74*i,1.27,-.23,.14,.02,.48,true)}
let subsystem='Hull',fore=25,aft=25,impact=0
for(let u of [...allies,...foes]){

 const a=u.a,col=u.hostile?red:ice
 let prow=mesh(a,new T.ConeGeometry(.92,2.7,6),u.hostile?0xba5949:0x9eb7cc,0,0,-2.4)
 prow.rotation.x=-pi/2;prow.scale.z=.52
 for(let i of [-1,1]){
 let fin=box(a,steel,i*1.94,.37,1.65,.15,.93,1.25);fin.rotation.z=-i*.45
 for(let j=0;j<6;j++)box(a,gold,.76*i,.17,-1.45+j*.45,.04,.09,.19,true)
 let jet=mesh(a,new T.ConeGeometry(.24,1.6,12),col,i*2,.1,3.5,true);jet.rotation.x=pi/2
 jet.material.transparent=true;jet.material.opacity=.65
 }
}
function outside(bridge){
 grid.visible=route.visible=marker.visible=false
 lead.a.visible=!bridge&&!piloting;shuttle.position.copy(lead.p);shuttle.quaternion.copy(lead.a.quaternion)
 const fwd=new V(0,0,-1).applyQuaternion(lead.a.quaternion)
 optic.aspect=bridge?3.2:innerWidth/innerHeight;optic.fov=bridge?36:62;optic.updateProjectionMatrix()
 if(bridge){
  optic.up.set(0,1,0);let target=focus||base
  optic.position.copy(lead.p).add(new V(0,2,0))
  optic.lookAt(target.p)
  space.background=backdrop;renderer.setRenderTarget(feed)
 }else{
  optic.up.set(0,1,0).applyQuaternion(lead.a.quaternion);optic.position.copy(lead.p).addScaledVector(fwd,-15).addScaledVector(optic.up,5)
  optic.lookAt(lead.p.clone().addScaledVector(fwd,9))
 }
 if(!bridge&&!piloting)cameraShot()
 renderer.render(space,optic)
 if(bridge){renderer.setRenderTarget(null);space.background=null}
 grid.visible=marker.visible=true;lead.a.visible=!piloting
}
function steer(x,y,z){
 lead.dest=null
 lead.a.rotateX(x).rotateY(y).rotateZ(z)
 lead.a.quaternion.normalize()
}
function fly(dt){
 const axis=(a,b)=>Number(!!keys[a])-Number(!!keys[b])
 const turn=axis('a','d')+axis('arrowleft','arrowright'),tilt=axis('arrowup','arrowdown'),bank=axis('z','x')
 const v=new V(axis('l','j'),axis('e','q'),axis('s','w'))
 if(keys.r){lead.a.quaternion.identity();lead.dest=null}
 if(!(turn||tilt||bank||v.lengthSq()))return
 if(!phase)scan()
 steer(tilt*dt*1.35,turn*dt*1.6,bank*dt*1.8)
 lead.p.addScaledVector(v.normalize().applyQuaternion(lead.a.quaternion),dt*6*speedFactor())
 lead.p.clampScalar(-60,60)
}
function talk(){
 paused=true;keys={}
 $('modal').innerHTML='<em>COMMAND CHAIR</em><h1>Senior staff</h1><p id="reply">Select an officer for a recommendation.</p>'
 const lines={
 'Sen · Science':survey?'Take three readings from different positions. Compare successive pulse times, then tune the receiver to the common interval.':peace?'The array is safe. Recover the team.':'Scan first. Send the override between 16 and 20 km to avoid exchanging fire.',
 'Vale · Tactical':survey?'We can split the formation. Send each escort to a separate marker.':alert?'Turn a fresh shield toward incoming fire. Their guns fail after 40 points penetrate the shields.':'Select a drone in Fleet. Choose Guns to neutralise it without destroying the hull.',
 'Orr · Engineering':survey?'Use altitude controls to match each marker, or assign a course automatically.':'Switch to Medical for a four-second transfer at up to 22 km. Tactical power locks the transporter.'}
 Object.entries(lines).forEach(([name,line],i)=>button('modal',name,()=>{
 let reply=officerReport(i,landing?advice[i]:line)
 $('reply').textContent=traits[i]+' · Trust '+trust[i]+'/100. '+reply;say(name,reply)
}))
 button('modal','Local AI briefing',localBriefing)
 button('modal','Resume',resume,'prime')
 document.querySelector("dialog").showModal()
}
function jump(n){location.hash=n===5?'passage':n===4?'tide':n===3?'nightfall':n===2?'survey':'rescue';location.reload()}
$('missions').onclick=()=>{
 dialog('Mission select','Starting a mission resets this flight.')
 campaignMenu()
 button('modal','01 · The Silent Array',()=>jump(1))
 button('modal','02 · Echo Sounding',()=>jump(2),'prime')
}
const survey=location.hash==='#survey',sites=[],readings=[];let period=[4,6,8][Math.floor(Math.random()*3)]
if(survey){
 peace=true;scanned=true
 document.querySelector('aside em').textContent='02  /  LACUNA'
 document.querySelector('h2').textContent='Echo Sounding'
 for(let u of foes){u.hp=0;u.a.visible=false;u.tag.hidden=true}
 base.name='Pulse';base.a.clear()
 for(let i=0;i<4;i++){let r=mesh(base.a,new T.TorusGeometry(2+i,.1,8,64),i%2?ice:gold,0,0,0,true);r.rotation.x=i*.67}
 for(let [i,p] of [new V(-21,5,-12),new V(21,-5,-12),new V(0,0,-29)].entries()){
  let orb=mesh(space,new T.OctahedronGeometry(2),gold,p.x,p.y,p.z,true);orb.material.wireframe=true
  let tag=document.createElement('button');tag.className='label';tag.style.color='var(--gold)';$('labels').append(tag)
  let s={p,orb,tag,id:'ABC'[i],done:false};sites.push(s);tag.onclick=()=>orderSite(s)
 }
 $('help').onclick=()=>dialog('Echo Sounding','Select a ship in Fleet, then a gold survey marker. Or use Course to send the selected ship to the next site. Any vessel within 3 km records a pulse automatically. Compare the three timestamps and tune the receiver before the four-minute window closes.')
}
function orderSite(s){
 if(s.done)return
 phase=1;formation=false;selected.dest=s.p.clone()
 say('HELM',selected.name+' en route to '+s.id+'. Recording begins within 3 km.');actions()
}
function collect(){
 for(let s of sites){
  if(s.done)continue
  let u=allies.find(a=>a.p.distanceTo(s.p)<3)
  if(!u)continue
  phase=1;s.done=true;s.orb.visible=false;s.tag.hidden=true
  readings.push(s.id+' · '+(13+period*sites.indexOf(s))+' s')
  say('SEN',u.name+' recorded '+readings.at(-1)+'. '+(readings.length===3?'Tune to the pulse interval.':'Proceed to another site.'));actions()
 }
}
function tune(n){
 if(n!==period){elapsed+=20;say('SEN','No lock. Retuning cost 20 seconds. Subtract the time at A from B.');return}
 finish(true)
}

function boot(){view(0);if(survey)say('SEN','A repeating signal. Send ships to A, B and C to measure its period.');else say('SCIENCE • SEN','No response from the array, Captain. A scan will start the four-minute rescue window.');initVoyage();frame(last)}
