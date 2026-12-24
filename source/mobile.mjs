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
export async function mobile(req,res,url){
 const nonce=token()
 const finish=(status,data='',type='application/json')=>{
 res.writeHead(status,{'Content-Type':type+'; charset=utf-8','Cache-Control':'no-store','Referrer-Policy':'no-referrer','X-Content-Type-Options':'nosniff','Content-Security-Policy':"default-src 'none'; script-src 'nonce-"+nonce+"'; style-src 'unsafe-inline'; connect-src 'self'; frame-ancestors 'none'; form-action 'none'"})
 res.end(data)
 }
 if(req.method==='GET'&&url.pathname==='/movil'){
 return finish(200,`<!doctype html><html lang="es"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Imperium TVHD</title>
 <style>body{background:#10141e;color:white;font:17px system-ui;text-align:center;margin:0;padding:5vw}h2{color:#ffd886;font-size:1.15em}svg{width:min(86vw,65vh);max-width:92%;max-height:65vh}form{max-width:400px;margin:auto;text-align:left}input,button{box-sizing:border-box;width:100%;font:inherit;margin:8px 0 20px;padding:14px;border:0;border-radius:8px}button{background:#ffce73;font-weight:bold}</style>
 <h2 id="title">Imperium TVHD</h2><div id="code"></div><p id="msg"></p>
 <form hidden id="login"><label>Usuario<input id="user" autocomplete="username" required maxlength="128" autocapitalize="none"></label><label>Contraseña<input id="pass" type="password" required maxlength="256" autocomplete="current-password"></label><button>Iniciar sesión</button></form>
 <script nonce="${nonce}">
 const el=id=>document.getElementById(id),msg=el('msg'),form=el('login')
 async function post(data){
 const r=await fetch('/movil/'+data.action,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)})
 if(!r.ok)throw Error()
 return r.json()
 }
 async function tv(){
 try{
 el('title').textContent='Escanea con tu móvil'
 msg.textContent=''
 const auto=typeof window.ImperiumPair.redeem==='function'
 const s=await post({action:'start',auto})
 el('code').innerHTML=s.svg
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
 form.onsubmit=async e=>{
 e.preventDefault()
 if(form.hidden)return
 form.hidden=true
 try{const ack=await post({action:'send',id,user:el('user').value.trim(),password:el('pass').value})
 form.reset()
 if(!ack.receipt){msg.textContent='Pulsa Iniciar sesión en tu TV.';return}
 msg.textContent='Esperando la confirmación de la TV…'
 for(let i=0;i<40;i++){
 await new Promise(resolve=>setTimeout(resolve,1500))
 const r=await post({action:'status',id,receipt:ack.receipt})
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
 if(b.action==='status'&&s.receipt&&s.receipt===b.receipt)return finish(200,JSON.stringify({state:s.state}))
 if(b.action==='send'&&!s.receipt&&!s.data&&typeof b.user==='string'&&b.user.trim()&&b.user.length<=128&&typeof b.password==='string'&&b.password&&b.password.length<=256){
 s.data={user:b.user.trim(),password:b.password}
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
 const ready=!!s.data&&!s.delivered
 if(ready)s.delivered=true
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
 const credentials=s.data
 delete s.data
 s.expires=Date.now()+60000
 try{
 const response=await forward(new Request(req.url,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({androidId:body.androidId,deviceType:body.deviceType,homeVersion:'58',service:'auto',...credentials})}))
 const data=await response.clone().json()
 s.state=response.ok&&data.saved===true&&data.playlist&&!data.error?'success':'failed'
 return response
 }catch{
 s.state='failed'
 return reject()
 }
}
