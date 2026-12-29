import {loginProvider,providerId} from '../pair/public-host.mjs'
import QR from './qr.cjs'
import {randomBytes} from 'node:crypto'
const sessions=new Map()
const token=()=>randomBytes(24).toString('hex')
setInterval(()=>{for(const [id,s] of sessions)if(s.expires<=Date.now())sessions.delete(id)},5000).unref()
function svg(url){
 const qr=new QR(0,0)
 qr.addData(url)
 qr.make()
 const n=qr.getModuleCount()
 let d=''
 for(let y=0;y<n;y++)for(let x=0;x<n;x++)if(qr.isDark(y,x))d+='M'+(x+4)+' '+(y+4)+'h1v1h-1z'
 return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 '+(n+8)+' '+(n+8)+'" shape-rendering="crispEdges"><rect width="100%" height="100%" fill="white"/><path d="'+d+'"/></svg>'
}
export async function mobile(req,res,url,db){
 const nonce=token()
 const finish=(status,data='',type='application/json')=>{
 res.writeHead(status,{'Content-Type':type+'; charset=utf-8','Cache-Control':'no-store','Referrer-Policy':'no-referrer','X-Content-Type-Options':'nosniff','Content-Security-Policy':"default-src 'none'; script-src 'nonce-"+nonce+"'; style-src 'unsafe-inline'; connect-src 'self'; frame-ancestors 'none'; form-action 'none'"})
 res.end(data)
 }
 if(req.method==='GET'&&url.pathname==='/movil'){
 return finish(200,`<!doctype html><html lang="es"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Imperium TVHD</title>
 <style>
 [hidden]{display:none!important}*{box-sizing:border-box}body{margin:0;background:#0c0d11;color:#faf7ef;font:16px/1.4 system-ui,sans-serif;padding:5vw;text-align:center}
 main{margin:auto;max-width:430px;padding:clamp(16px,5vw,34px);background:linear-gradient(145deg,#25222a,#14151b 60%);border:1px solid #625136;border-radius:22px}
 h2{font-size:1.35em;margin:0 0 12px}p{color:#d5d0c6;font-size:.92em;margin:10px 0 18px}small{display:block;color:#efc476;font-weight:700;letter-spacing:.18em;font-size:.72em;margin-bottom:12px}
 form{text-align:left}label{display:block;font-weight:600;font-size:.9em;margin-bottom:6px}
 input,button{width:100%;font:inherit;border-radius:11px;padding:14px}
 input{background:#101117;border:1px solid #726951;color:white;margin-bottom:18px}
 button{background:linear-gradient(105deg,#ffe09d,#e4ae4f);border:0;color:#211807;font-weight:bold;cursor:pointer}
 :focus{outline:3px solid #f3c76d;outline-offset:2px}.secret{position:relative}#pass{padding-right:54px}
 #eye{position:absolute;right:3px;top:3px;width:46px;height:46px;padding:10px;background:transparent;color:#ffdb92}
 #eye svg{width:100%;height:100%}#eye[aria-pressed=false] path:last-child{display:none}
 .tv{padding:3vw;display:flex;min-height:100vh;align-items:center;font-size:clamp(13px,5vw,21px)}
 .tv main{width:100%;padding:5vw 3vw}.tv h2{font-size:1.15em}.tv p{margin:10px 4% 0}.tv #code svg{display:block;margin:auto;width:74vw;max-width:94%;height:auto;max-height:50vh;border-radius:10px;background:white;padding:5px}
 </style>
 <main><small>IMPERIUM TVHD</small><h2 id="title">Iniciar sesión</h2><div id="code"></div><p id="msg" role="status"></p>
 <form hidden id="login"><label for="user">Usuario</label><input id="user" autocomplete="username" required maxlength="128" autocapitalize="none" spellcheck="false">
 <label for="pass">Contraseña</label><div class="secret"><input id="pass" type="password" required maxlength="256" autocomplete="current-password">
 <button type="button" id="eye" aria-pressed="false" aria-label="Mostrar contraseña"><svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M2 12Q12 -3 22 12Q12 27 2 12Z"/><circle cx="12" cy="12" r="3"/><path d="M3 3L21 21"/></svg></button></div>
 <label hidden id="choice">Proveedor<select id="provider" style="display:block;width:100%;font:inherit;padding:12px;margin:8px 0 16px;border-radius:10px"></select></label>
 <button>Iniciar sesión</button></form></main>
 <script nonce="${nonce}">
 const el=id=>document.getElementById(id),msg=el('msg'),form=el('login')
 const pass=el('pass'),eye=el('eye')
 function reveal(show){
 pass.type=show?'text':'password'
 eye.setAttribute('aria-label',show?'Ocultar contraseña':'Mostrar contraseña')
 eye.setAttribute('aria-pressed',String(show))
 }
 eye.onclick=()=>reveal(pass.type==='password')
 document.addEventListener('visibilitychange',()=>{if(document.hidden)reveal(false)})
 window.addEventListener('pagehide',()=>reveal(false))
 async function post(data){
 const r=await fetch('/movil/'+data.action,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)})
 if(!r.ok)throw Error()
 return r.json()
 }
 async function tv(){
 try{
 document.body.className='tv'
 el('title').textContent='Escanea con tu móvil'
 msg.textContent=''
 const auto=typeof window.ImperiumPair.redeem==='function'
 const s=await post({action:'start',auto})
 el('code').innerHTML=s.svg
 msg.textContent='Abre la cámara y escanea el código. Inicia sesión en tu móvil y la TV entrará automáticamente.'
 const poll=async()=>{
 try{
 const result=await post({action:'poll',id:s.id,key:s.key})
 if(result.ready){
 el('code').textContent=''
 msg.textContent='Iniciando sesión…'
 window.ImperiumPair.redeem(s.id,s.key)
 return setTimeout(poll,1500)
 }
 if(result.state==='success'){msg.textContent='Sesión iniciada';return}
 if(result.state==='choose'){msg.textContent='Elige el servicio en tu móvil.';return setTimeout(poll,1500)}
 if(result.state==='unlinked'){msg.textContent='Cuenta pendiente de vinculación. Contacta con el administrador.';return setTimeout(tv,7000)}
 if(result.state==='failed'){msg.textContent='Revisa tus datos y vuelve a escanear.';return setTimeout(tv,3500)}
 if(!result.user)return setTimeout(poll,2000)
 el('code').textContent=''
 window.ImperiumPair.fill(result.user,result.password,'')
 msg.textContent='Confirma Iniciar sesión en la TV'
 }catch(e){el('code').textContent='';msg.textContent='Renovando QR…';setTimeout(tv,2500)}
 }
 setTimeout(poll,2000)
 }catch(e){msg.textContent='QR no disponible. Usa el control remoto.'}
 }
 const id=location.hash.slice(1)
 if(/^[a-f0-9]{48}$/.test(id)){
 history.replaceState(null,'','/movil')
 form.hidden=false
 msg.textContent='Envía tus datos solo si estás frente a tu propia TV.'
 el('user').oninput=()=>{el('choice').hidden=true;el('provider').required=false;el('provider').replaceChildren()}
 form.onsubmit=async e=>{
 e.preventDefault()
 if(form.hidden)return
 reveal(false)
 form.hidden=true
 try{const ack=await post({action:'send',id,user:el('user').value.trim(),password:el('pass').value,service:el('provider').value})
 if(ack.choices){
 const select=el('provider')
 select.replaceChildren(new Option('Selecciona tu proveedor',''))
 for(const x of ack.choices)select.add(new Option(x.name,x.id))
 el('choice').hidden=false
 select.required=true
 form.hidden=false
 msg.textContent='Elige tu proveedor una vez para vincular esta cuenta. No necesitas escribir el DNS.'
 select.focus()
 return
 }
 form.reset()
 if(!ack.receipt){msg.textContent='Pulsa Iniciar sesión en tu TV.';return}
 msg.textContent='Esperando la confirmación de la TV…'
 for(let i=0;i<65;i++){
 await new Promise(resolve=>setTimeout(resolve,1500))
 const r=await post({action:'status',id,receipt:ack.receipt})
 if(r.state==='unlinked'){msg.textContent='Tu cuenta aún no está vinculada a un proveedor. Contacta con el administrador y vuelve a escanear.';return}
 if(r.state==='choose'&&r.choices?.length>1){
   const box=el('code')
   if(!box.children.length){
    msg.textContent='Selecciona el servicio vinculado a tu cuenta.'
    for(const c of r.choices){
      const btn=document.createElement('button')
      btn.textContent=c.name
      btn.style.marginBottom='10px'
      btn.onclick=async()=>{
        for(const x of box.children)x.disabled=true
        try{await post({action:'status',id,receipt:ack.receipt,service:c.id});msg.textContent='Confirmando en la TV…'}
        catch{msg.textContent='Selección vencida. Vuelve a escanear.'}
      }
      box.append(btn)
    }
   }
   continue
 }
 el('code').textContent=''
 if(r.state==='success'){msg.textContent='Inicio de sesión exitoso. Ya puedes cerrar esta ventana.';return}
 if(r.state==='failed'){msg.textContent='No se pudo iniciar sesión. Revisa tus datos y escanea el nuevo QR.';return}
 }
 msg.textContent='Sin confirmación. Comprueba tu TV.'}
 catch(e){form.reset();msg.textContent='No se pudo confirmar el acceso. Revisa la TV y escanea el QR vigente.'}
 }
 }else if(window.ImperiumPair)tv()
 else msg.textContent='Escanea el QR desde tu TV.'
 </script></html>`,'text/html')
 }
 if(req.method!=='POST'||req.headers.origin!==url.origin||url.protocol!=='https:'||req.headers['content-type']!=='application/json')return finish(403)
 let raw='',b
 req.setEncoding('utf8')
 for await(const chunk of req){raw+=chunk;if(raw.length>4096)return finish(413)}
 try{b=JSON.parse(raw)}catch{return finish(400)}
 if(!b||url.pathname!=='/movil/'+b.action)return finish(400)
 if(b.action==='start'){
 if(sessions.size>=1000)return finish(429)
 const id=token(),key=token()
 sessions.set(id,{key,auto:b.auto===true,expires:Date.now()+180000})
 return finish(200,JSON.stringify({id,key,svg:svg(url.origin+'/movil#'+id)}))
 }
 const s=sessions.get(b.id)
 if(!s||s.expires<=Date.now())return finish(410)
 if(b.action==='status'&&s.receipt&&s.receipt===b.receipt){
   if(s.state==='choose'&&b.service){
     if(!s.choices.some(c=>c.id===b.service)||!s.waiting)return finish(409)
     s.data={...s.waiting,service:b.service}
     delete s.waiting
     delete s.choices
     s.state='pending'
     s.delivered=false
     s.expires=Date.now()+20000
   }
   return finish(200,JSON.stringify({state:s.state,choices:s.choices}))
 }
 if(b.action==='send'&&!s.receipt&&!s.data&&typeof b.user==='string'&&b.user.trim()&&b.user.length<=128&&typeof b.password==='string'&&b.password&&b.password.length<=256){
 let service='auto'
 if(s.auto&&db&&process.env.IMPERIUM_PHASE2!=='1'){
 const {results}=await db.prepare("SELECT id,data FROM panel_records WHERE kind='dns'").all()
 const services=results.map(({id,data})=>{
 const {name,url,loginPrefix}=JSON.parse(data)
 return {id,name,url:url.trim().replace(/\/+$/,''),loginPrefix}
 })
 if(services.length>1){
 const choices=await Promise.all(services.map(async x=>({name:x.name+(x.url.startsWith('http:')?' · HTTP sin cifrar':''),id:await providerId(x)})))
 if(b.service){
 if(!choices.some(x=>x.id===b.service))return finish(409)
 service=b.service
 }else{
 // The mobile browser does not know the TV identity. Never consult another TV's login.
 const found=await loginProvider(db,services,b.user.trim())
 if(!found)return finish(200,JSON.stringify({choices}))
 service=await providerId(found)
 }
 }
 }
 if(s.receipt||s.data||s.expires<=Date.now())return finish(409)
 s.data={user:b.user.trim(),password:b.password,service}
 s.expires=Math.min(s.expires,Date.now()+20000)
 if(s.auto){
 s.receipt=token()
 s.state='pending'
 return finish(200,JSON.stringify({receipt:s.receipt}))
 }
 return finish(200,'{}')
 }
 if(b.action==='poll'&&s.key===b.key){
 if(s.auto){
 const ready=!!s.data&&(!s.delivered||Date.now()-s.deliveredAt>=5000)
 if(ready){s.delivered=true;s.deliveredAt=Date.now()}
 return finish(200,JSON.stringify({ready,state:s.state}))
 }
 if(s.data)sessions.delete(b.id)
 return finish(200,JSON.stringify(s.data||{}))
 }
 return finish(403)
}

export async function redeemMobile(req,forward){
 const body=await req.clone().json().catch(()=>null)
 if(!body||!Object.hasOwn(body,'qrId'))return forward(req)
 const s=sessions.get(body.qrId)
 const reject=()=>Response.json({error:'QR no válido. Escanea el nuevo código.'},{headers:{'Cache-Control':'no-store'}})
 if(!s?.auto||!s.delivered||!s.data||s.key!==body.qrKey||s.expires<=Date.now()||!/^[0-9a-f]{8,32}$/i.test(body.androidId||''))return reject()
 if(s.bound&&s.bound!==body.androidId)return reject()
 s.bound=body.androidId
 const credentials=s.data
 delete s.data
 s.expires=Date.now()+60000
 try{
 const response=await forward(new Request(req.url,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({androidId:body.androidId,deviceType:body.deviceType,homeVersion:'58',service:'auto',...credentials})}))
 const data=await response.clone().json()
 if(response.ok&&data.choices?.length>1&&credentials.service==='auto'){
   s.state='choose'
   s.choices=data.choices
   s.waiting=credentials
   return Response.json({error:'Elige tu servicio en el móvil.'},{headers:{'Cache-Control':'no-store'}})
 }
 if(data.pending){s.state='unlinked';return response}
 s.state=response.ok&&data.saved===true&&data.playlist&&!data.error?'success':'failed'
 return response
 }catch{
 s.state='failed'
 return reject()
 }
}

