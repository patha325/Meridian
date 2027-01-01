'use strict'
const blockade=location.hash==='#passage'
const angles=['Chase','Track','Orbit'],patterns=['Screen','Wedge','Stack'],shots=[],bursts=[]
let cameraMode=0,pattern=0,ammo=6,reload=0,raid=-1,security=0,sealed=false,capture=-1,prize=-1,outcome='',extraction=0
const active=u=>u&&alive(u)&&u.guns>0
const armed=()=>foes.filter(active)
const nearest=()=>armed().sort((a,b)=>a.p.distanceTo(lead.p)-b.p.distanceTo(lead.p))[0]
function cycleCamera(){cameraMode=(cameraMode+1)%3;actions()}
function cameraShot(){
 if(!cameraMode)return
 const target=focus||nearest()||base
 optic.up.set(0,1,0)
 if(cameraMode===1){
 let n=target.p.clone().sub(lead.p).normalize()
 const mid=lead.p.clone().lerp(target.p,.5)
 const side=n.clone().cross(optic.up)
 if(side.lengthSq()<.01)side.set(1,0,0)
 side.normalize()
 const distance=lead.p.distanceTo(target.p)
 const width=Math.max(16,(distance+13)*.95/Math.min(1.7,optic.aspect))
 const eye=mid.clone().addScaledVector(side,width).add(new V(0,10,0))
 // Keep intervening hulls out of the tracking shot by lifting the camera.
 for(let i=0;i<5;i++){
 const ray=new T.Line3(eye,mid)
 if(!units.some(u=>u!==target&&u!==lead&&alive(u)&&ray.closestPointToPoint(u.p,true,new V()).distanceTo(u.p)<5))break
 eye.y+=5
 }
 optic.position.copy(eye);optic.lookAt(mid)
 }else{
 const t=clock*.24
 optic.position.copy(lead.p).add(new V(Math.sin(t)*16,5+Math.cos(t*2)*3,Math.cos(t)*16))
 optic.lookAt(lead.p)
 }
}
function cyclePattern(){
 pattern=(pattern+1)%patterns.length;formation=true
 allies.slice(1).forEach(u=>u.dest=null)
 say('HELM','Reforming in '+patterns[pattern].toLowerCase()+' formation.');actions()
}
function escortPoint(u){
 const i=allies.indexOf(u)-1,side=i%2?1:-1,row=1+Math.floor(i/2)
 const offset=[new V(12*side*row,i%2?-1:2,-4*row),new V(side*9*row,side*3*row,7*row),new V(side*5,side*8*row,5*row-6)][pattern]
 if(pattern)offset.applyQuaternion(lead.a.quaternion)
 return lead.p.clone().add(offset).clampScalar(-60,60)
}
function chooseTarget(u,options){
 if(!u.hostile)return active(focus)&&focus!==units[capture]&&u.p.distanceTo(focus.p)<34?focus:options[0]
 if(!blockade)return options[0]
 if(u.role==='Raider')return lead
 if(u.role==='Hunter')return options.sort((a,b)=>a.hp-b.hp)[0]
 return options[0]
}
function enemyCourse(u,target,d){
 if(!blockade)return d>21?target.p:null
 if(u.role==='Guard')return d>30?target.p:d<15?u.p.clone().add(u.p.clone().sub(target.p).normalize().multiplyScalar(5)):null
 if(u.role==='Hunter')return d>18?target.p.clone().add(new V(6,7,0)):null
 return d>9?target.p:null
}
function projectile(t,aim,pos){
 const body=group(space)
 oval(body,0xffe6aa,0,0,0,.4,.4,.78,true)
 let tail=oval(body,0xff653b,0,0,1,.31,.31,1.3,true)
 tail.material.transparent=true;tail.material.opacity=.67
 body.position.copy(pos);shots.push({body,t,aim})
}
function discard(obj){
 obj.removeFromParent()
 obj.traverse(o=>{if(o.isMesh){o.geometry.dispose();o.material.dispose()}})
}
function launchTorpedo(){
 const target=active(focus)?focus:nearest()
 if(!target||!threat())return
 if(!ammo||reload>0||power==='Medical'||!systems.guns)return say('VALE',!ammo?'Magazine empty.':reload>0?'Tubes cycling.':'Weapons offline.')
 if(lead.p.distanceTo(target.p)>55)return say('VALE','Close to 55 km or select a nearer target.')
 focus=target;if(!alert)engage()
 projectile(target,subsystem,lead.p);ammo--;reload=4;sfx(3);actions()
 say('VALE',target.name+' targeted. Torpedo away.')
}
function flash(t,u,absorbed,damage){
 let effect=group(space)
 if(absorbed){
 let shield=oval(effect,u.hostile?0xff7858:ice,0,0,0,4.4,2.1,5.2,true)
 Object.assign(shield.material,{transparent:true,opacity:.38,wireframe:true,depthWrite:false})
 }
 if(damage){
 const dir=u.p.clone().sub(t.p).normalize().multiplyScalar(1.7)
 for(let i=0;i<8;i++){
 let spark=oval(effect,i%2?gold:red,dir.x,dir.y,dir.z,.11,.11,.45,true)
 spark.userData.speed=new V(rand()-.5,rand()-.5,rand()-.5).multiplyScalar(18)
 spark.quaternion.setFromUnitVectors(new V(0,0,1),spark.userData.speed.clone().normalize())
 }
 }
 effect.position.copy(t.p);bursts.push({effect,t,life:.45})
}
function makeScars(u){
 u.scars=[]
 for(let i of [-1,1]){
 const burn=group(u.a,i*.92,u.hostile?.36:.92,u.hostile?.2:-1.6)
 oval(burn,0x210f12,0,0,0,.48,.16,.58,true)
 oval(burn,0xff661e,0,.14,0,.27,.055,.34,true)
 burn.visible=false;u.scars.push(burn)
 }
}
function updateCombat(dt){
 reload=Math.max(0,reload-dt)
 for(const u of [...allies,...foes])u.scars.forEach((s,i)=>s.visible=u.hp<(i?50:100))
 for(let i=bursts.length-1;i>=0;i--){
 const b=bursts[i];b.life-=dt
 b.effect.position.copy(b.t.p)
 for(let o of b.effect.children){
 if(o.userData.speed)o.position.addScaledVector(o.userData.speed,dt)
 else o.material.opacity=Math.max(0,b.life*.76)
 }
 if(b.life<=0){discard(b.effect);bursts.splice(i,1)}
 }
 for(let i=shots.length-1;i>=0;i--){
 let {t,body,aim}=shots[i],delta=t.p.clone().sub(body.position)
 if(!active(t)||peace||delta.length()<=dt*29){
 if(active(t)&&!peace)fire(lead,t,true,aim)
 discard(body);shots.splice(i,1)
 }else{body.lookAt(t.p);body.rotateY(Math.PI);body.position.addScaledVector(delta.normalize(),dt*29)}
 }
 if(!blockade||!alive(lead))return
 if(alert&&raid<0&&foes.some(u=>active(u)&&u.role==='Raider'&&u.p.distanceTo(lead.p)<18)){
 raid=20;say('SECURITY','Intruders on Deck 2. Open Security and dispatch a team.');actions()
 }
 if(raid>0){
 raid=Math.max(0,raid-dt)
 if(security>0&&(security-=dt)<=0){raid=0;say('SECURITY','Intruders detained.')}
 else if(!raid){systems.drive=0;lead.hp=Math.max(0,lead.hp-25);say('ORR','Sabotage. Drive offline. Repair in Shipyard.')}
 if(!raid)actions()
 }
 if(capture>=0){
 const t=units[capture]
 if(!alive(t)||lead.p.distanceTo(t.p)>26){capture=-1;boardingTime=0;say('SECURITY','Boarding party recalled.')}
 else if((boardingTime-=dt)<=0){
 t.guns=0;t.drive=0;prize=capture;capture=-1;if(t===focus)focus=null
 say('SECURITY','Bridge secured. The captain has agreed to stand down.');actions()
 }
 }
 if(alert&&!threat()){alert=false;outcome='Blockade disabled';actions()}
 if(extraction&&ranges(lead)<=12&&raid<=0){extraction+=dt;if(extraction>=8)finish(true)}
}
let boardingTime=0
function prepareBattle(){
 if(blockade){
 base.name='Haven'
 base.a.clear()
 oval(base.a,0xb4c9cf,0,0,0,2.1,1.42,4.7)
 for(let sign of [-1,1]){
 const pod=box(base.a,0xc0e6ea,sign*2.14,0,.4,1.33,1.62,5.9)
 box(base.a,0x33daca,sign*2.14,.86,.4,1.35,.08,1.22,true)
 box(base.a,ice,sign*2.14,0,3.41,1.07,.59,.22,true)
 for(let j=0;j<7;j++)box(base.a,gold,sign*2.82,.21,j*.72-1.8,.06,.24,.31,true)
 }
 oval(base.a,steel,0,1.23,-.68,1.2,.46,1.68)
 oval(base.a,ice,0,1.54,-.84,.93,.21,1.05,true)
 for(let [name,x,y] of [['Lynx',-24,5],['Swift',24,-5]]){
 const u=ship(name,x,y,15);cruiser(u);allies.push(u)
 }
 for(let [name,x,y,z] of [['Aster',-26,5,-2],['Dusk',26,-6,-2],['Rill',-10,-9,-10],['Kite',10,10,-10]])foes.push(ship(name,x,y,z,true))
 foes.forEach((u,i)=>{
 u.role=['Raider','Guard','Hunter'][i%3]
 const c=[0xff4433,0xfcac56,0xd18cff][i%3]
 for(let side of [-1,1]){
 const fin=box(u.a,0x51304a,side*1.52,.47,-.28,.18,1.4,2.7);fin.rotation.z=side*.53
 box(u.a,c,side*1.19,1.08,-.28,.13,.09,2.85,true)
 }
 u.a.scale.setScalar(u.role==='Guard'?1.25:.91)
 })
 document.querySelector('aside em').textContent='05  /  THE STRAIT'
 document.querySelector('h2').textContent='Glass Passage'
 $('help').onclick=()=>dialog('Glass Passage','Haven is a hospital ship. Approach within 20 km, inspect her manifest and hail the patrol before opening fire. Alternatively, neutralise three ships and demand surrender. Stay within 12 km for eight seconds to escort Haven out.<p>Select enemy labels to focus fire. T launches a torpedo at the selected subsystem. Disarmed or immobilised ships with no shields can be boarded within 26 km. Keep a security team ready for raiders.</p>Use C to cycle helm cameras.')
 say('IDRIS','The patrol claims Haven carries weapons. Verify her manifest or break the blockade.')
 }
 for(const u of [...allies,...foes])makeScars(u)
}
function closeHaven(){
 phase=phase||1;lead.dest=new V(0,0,3);selected=lead
 say('HELM','Closing to 9 km from Haven.');actions()
}
function standDown(reason){
 resume();capture=-1;boardingTime=0;peace=true;alert=false;focus=null;outcome=reason;phase=3
 say('IDRIS',reason+'. Close to 12 km and escort Haven.');actions()
}
function diplomacy(){
 dialog('Captain Yara · Patrol command',alert?'You opened fire. What terms do you offer?':scanned?'We will consider verified evidence.':'Your hospital ship is broadcasting an armed transponder. Send proof or withdraw.')
 button('modal','Transmit manifest',()=>{
 if(scanned&&!alert)return standDown('Inspection accepted')
 resume();say('IDRIS',alert?'Too late for inspection. Demand surrender after neutralising three.':'Inspect Haven within 20 km first.')
 })
 button('modal','Demand surrender',()=>{
 if(armed().length<=4||prize>=0)return standDown('Patrol surrendered')
 resume();say('YARA','We still have the advantage. Three ships must be neutralised first.')
 })
}
function securityDesk(){
 dialog('Security control',raid>0?'Boarders advancing. '+Math.ceil(raid)+' seconds until sabotage. Dispatch takes five seconds.':'Board a shieldless vessel with disabled guns or drive. Hold within 26 km for six seconds.')
 if(raid>0){
 if(capture>=0)button('modal','Recall marines',()=>{capture=-1;boardingTime=0;resume()})
 if(!sealed)button('modal','Seal bulkheads',()=>{sealed=true;raid+=10;resume()})
 if(security<=0&&capture<0)button('modal','Dispatch team',()=>{security=5;resume()})
 }
 if(!peace&&capture<0&&security<=0&&raid<=0)for(let t of foes.filter(t=>alive(t)&&!t.shield&&(!t.guns||!t.drive)&&lead.p.distanceTo(t.p)<=26&&units[prize]!==t)){
 button('modal','Board '+t.name,()=>{resume();capture=units.indexOf(t);boardingTime=6;if(focus===t)focus=null;say('SECURITY','Boarding party away. Hold position.')})
 }
}
function battleActions(add){
 if(threat()){
 if(!alert&&!scanned)add('Inspect Haven',()=>{if(ranges(lead)>20)return say('SEN','Close to 20 km.');scanned=true;say('SEN','False signal confirmed. Hail the patrol.');actions()})
 add('Hail patrol',diplomacy,scanned&&!alert)
 add('Target · '+subsystem,()=>{subsystem=({Hull:'Guns',Guns:'Drive',Drive:'Hull'})[subsystem];actions()})
 add(alert?'Focus fire':'Engage',engage)
 }else if(!extraction)add('Escort Haven',()=>{if(ranges(lead)>12)return say('HELM','Approach Haven within 12 km.');extraction=.01;actions()},true)
 add('Approach Haven',closeHaven,!phase)
 add('Security',securityDesk,raid>0)
 if(mode===2){add('Power · '+power,powerMenu);add('Repair hull',()=>{if(patch<=0)fix()})}
 $('hint').textContent=mode===3?'C camera · T launch · W/S thrust · Drag to steer':mode===1?'Select a ship label · Click to position · Drag to orbit · Scroll to zoom':'Inspect before engaging · T launch · 2 Fleet · 4 Helm'
}
function combatHud(){
 if(blockade){
 const objective=raid>0?'Security breach · '+Math.ceil(raid)+' s':extraction?'Escort '+Math.min(100,Math.floor(extraction/8*100))+'% · Hold within 12 km':!threat()?'Escort Haven within 12 km.':alert?'Disarm three ships to demand surrender.':scanned?'Hail patrol and transmit manifest.':'Inspect Haven within 20 km before firing.'
 $('goal').innerHTML=objective+'<br><small>HAVEN '+ranges(lead).toFixed(1)+' KM · '+(peace?0:armed().length)+' ARMED</small>'
 }
 if(!blockade&&episode()!==1)return
 if(mode<4&&mode!==2){
 let t=focus||nearest()
 $('prompt').innerHTML='<small>'+[formation?patterns[pattern]:'Independent',reload>0?'Reload '+Math.ceil(reload)+'s':'Tubes '+ammo,security>0&&raid>0?'Security '+Math.ceil(security)+'s':'',capture>=0?'Boarding '+Math.ceil(boardingTime)+'s':'',t&&!peace?t.name+' '+(t.role||'')+' · '+Math.ceil(lead.p.distanceTo(t.p))+' km':''].filter(Boolean).join(' / ')+'</small>'
 }
}
function battleEnd(win){
 dialog(win?'Haven is clear':'Corridor lost',(win?outcome:alive(lead)?'Time expired':'Flagship lost')+'<p>Friendly ships remaining '+allies.filter(alive).length+' / 5<br>Enemy hulls preserved '+foes.filter(alive).length+' / 7<br>Torpedoes remaining '+ammo+'</p>',true)
}
function combatSave(){
 return {cameraMode,pattern,ammo,reload,raid,security,sealed,capture,prize,boardingTime,outcome,extraction,shots:shots.map(s=>[units.indexOf(s.t),s.aim,s.body.position.toArray()])}
}
function restoreCombat(v){
 if(!v)return
 ;({cameraMode,pattern,ammo,reload,raid,security,sealed,capture,prize,boardingTime,outcome,extraction}=v)
 for(let [i,aim,p] of v.shots)projectile(units[i],aim,new V().fromArray(p))
}
boot()
