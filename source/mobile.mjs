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
 <form hidden id="login"><label>Usuario<input id="user" autocomplete="username" required maxlength="128" autocapitalize="none"></label><label>Contraseña<input id="pass" type="password" required maxlength="256" autocomplete="current-password"></label><button>Enviar a mi TV</button></form>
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
 const s=await post({action:'start'})
 el('code').innerHTML=s.svg
 const poll=async()=>{
 try{
 const result=await post({action:'poll',id:s.id,key:s.key})
 if(!result.user)return setTimeout(poll,2000)
 el('code').textContent=''
 window.ImperiumPair.fill(result.user,result.password,'')
 msg.textContent='Confirma Iniciar sesión en la TV'
 }catch(e){el('code').textContent='';msg.textContent='Vuelve a abrir el inicio de sesión para renovar el QR.'}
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
 try{await post({action:'send',id,user:el('user').value.trim(),password:el('pass').value})
 form.reset();form.hidden=true;msg.textContent='Pulsa Iniciar sesión en tu TV.'}
 catch(e){msg.textContent='No se pudo enviar. Vuelve a escanear el QR.'}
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
 sessions.set(id,{key,expires:Date.now()+180000})
 return finish(200,JSON.stringify({id,key,svg:svg(url.origin+'/movil#'+id)}))
 }
 const s=sessions.get(b.id)
 if(!s||s.expires<=Date.now())return finish(410)
 if(b.action==='send'&&!s.data&&typeof b.user==='string'&&b.user.trim()&&b.user.length<=128&&typeof b.password==='string'&&b.password&&b.password.length<=256){
 s.data={user:b.user.trim(),password:b.password}
 s.expires=Math.min(s.expires,Date.now()+20000)
 return finish(200,'{}')
 }
 if(b.action==='poll'&&s.key===b.key){
 if(s.data)sessions.delete(b.id)
 return finish(200,JSON.stringify(s.data||{}))
 }
 return finish(403)
}
