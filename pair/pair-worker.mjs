import {verifyPublicHost,providerId,verifyProvider,loginProvider,recordLogin} from './public-host.mjs'
import * as phase2 from './phase2.mjs'
async function catalog(env){
 const row=await env.DB.prepare('SELECT config FROM tv_settings WHERE id=2').first()
 return JSON.parse(row?.config||env.INITIAL_SERVICES||'[]')
}
async function service(req,env){
 try{
 const body=await req.json()
 const id=(body.androidId||atob(body.device)).toLowerCase()
 if(!/^[0-9a-f]{8,32}$/.test(id)||id==='9774d56d682e549c')return json({error:'Dispositivo inválido'})
 const device=hex(await digest(env.PAIR_SECRET+':device:'+id))
 const mac=('02'+device.slice(0,10)).toUpperCase().match(/../g).join(':')
 const proof=String(100000+(parseInt(device.slice(10,20),16)%900000))
 const db=env.DB,now=Date.now()
 await db.prepare('INSERT INTO devices(mac,device,proof,seen) VALUES(?,?,?,?) ON CONFLICT(device) DO UPDATE SET seen=excluded.seen').bind(mac,device,proof,now).run()
 const row=await db.prepare('SELECT mac,proof,mode,expires,payload FROM devices WHERE device=?').bind(device).first()
 if(row&&['fire_tv','android_tv','phone','tablet'].includes(body.deviceType)){
  try{
   await db.prepare('INSERT INTO imperium_device_profiles(mac,device_type) VALUES(?,?) ON CONFLICT(mac) DO UPDATE SET device_type=excluded.device_type').bind(row.mac,body.deviceType).run()
  }catch{console.warn('Device type not saved')}
 }
 const deviceId=env.PHASE2?await phase2.register(db,device,mac,body.deviceType,now):null
 const cfg=await settings(db)
 const deviceLabel='MAC  '+mac+'    ·    Clave  '+proof
 if(body.action==='demo'){
 if(!validDemoLink(cfg.demoPlaylist))return json({error:await unavailableDemo(db,device,row,now)})
 const existing=await db.prepare('SELECT expires_at FROM demo_windows WHERE device=?').bind(device).first()
 if(expiredDemoWindow(existing,row,now))return json({error:demoExpired})
 if(!existing){
 const problem=await demoCatalogProblem(env,cfg.demoPlaylist)
 if(problem)return json({error:problem})
 }
 const window=existing||await demoWindow(db,device,row,now)
 if(window.expires_at<=now)return json({error:demoExpired})
 if(row.mode==='pending'){
 await db.prepare("UPDATE devices SET mode='demo',expires=? WHERE device=? AND mode='pending'").bind(window.expires_at,device).run()
 }
 return json({playlist:await demoSource(env,device,cfg),demoExpires:window.expires_at})
 }
 if(body.action==='open'||body.action==='watch'){
 const {urls}=await android(null,env,id)
 if(!urls.length&&body.action==='watch')return json({error:'Abre Listas para iniciar sesión, vincular la TV o ver la demo.'})
 if(!urls.length)return json({display:deviceLabel,error:'Sin lista activa. Guarda la MAC y la clave en el panel o inicia sesión.'})
 if(body.action==='watch'&&urls.length===1)return json({playlist:urls[0].url,...(urls[0].id==='imperium-demo'?{demoExpires:row.expires}:{})})
 return json({display:deviceLabel,lists:urls.map(x=>({label:x.name,link:x.url}))})
 }
 if(!row)return json({error:'Reabre la aplicación para registrar el equipo.'})
 const services=await catalog(env)
 if(typeof body.manual==='string'){
 const parsed=new URL(body.manual.trim())
 if(!['http:','https:'].includes(parsed.protocol)||body.manual.length>4096||parsed.username||parsed.password)return json({error:'Revisa el enlace M3U.'})
 const k='tv-'+crypto.randomUUID()
 const entry={id:k,name:'M3U · '+parsed.hostname,type:'general',url:parsed.href,is_protected:'0'}
 const val=await crypt(env.PAIR_SECRET,row.mac+k,entry)
 const r=await env.DB.prepare('INSERT INTO tv_lists SELECT ?,?,? WHERE (SELECT count(*) FROM tv_lists WHERE device=?)<20').bind(device,k,val,device).run()
 return r.meta.changes?json({saved:true,playlist:entry.url}):json({error:'Límite de listas alcanzado.'})
 }
 const choices=await Promise.all(services.map(async({name,id,url},i)=>({id:await providerId({id,url}),label:services.length===1?name:name+'   ·   '+(i+1)+'/'+services.length+'   ·   Cambiar',notice:(services.length>1?'Pulsa el nombre para cambiar de servicio. ':'')+(url.startsWith('http:')?'El proveedor usa HTTP sin cifrar.':'Conexión HTTPS al proveedor.')})))
 if(!body.service&&!body.user){
 if(env.PHASE2)choices.splice(0,choices.length,{id:'auto',label:'Acceso con usuario',notice:''})
 else if(services.length>1)choices.unshift({id:'auto',label:'Automático por usuario · Cambiar',notice:'Si es tu primer acceso, puedes elegir el servicio. Algunos proveedores usan HTTP sin cifrar.'})
 const {urls}=await android(null,env,id)
 const saved=urls.filter(x=>x.url!==root+'prueba.m3u')
 const date=row.mode==='live'&&row.expires>Date.now()?new Date(row.expires).toISOString().slice(0,10):''
 const expiry=saved.length>1?saved.length+' listas disponibles':date?'Usuario · Vence '+date.split('-').reverse().join('/'):(saved.length?'Lista guardada':row.mode==='demo'?'Demo · '+new Date(row.expires).toISOString().slice(0,10).split('-').reverse().join('/'):'Sin vincular')
 const sources=body.homeVersion==='58'?await Promise.all(saved.map(async x=>({name:x.name||'Imperium TVHD',url:x.url,key:hex(await digest(env.PAIR_SECRET+'|home|'+device+'|'+x.url)).slice(0,32)}))):undefined
 return json({sources,loginTheme:/^theme_[0-2]$/.test(cfg.loginTheme)?cfg.loginTheme:'theme_0',tvTheme:/^theme_([0-9]|1[0-6])$/.test(cfg.tvTheme)?cfg.tvTheme:'theme_1',agenda:[cfg.sport,cfg.agenda].filter(Boolean).join(' · ')||'Sin eventos publicados. Puedes consultar los canales deportivos de tu lista.',display:deviceLabel+'    ·    '+expiry,expiry,summary:saved.length?'Mis listas · '+saved.map(x=>x.name).join(' / '):'Entra en Listas para vincular tu TV',welcome:[cfg.title,cfg.welcome,cfg.subject,cfg.message].filter(Boolean).join(' · ')||'Imperium TVHD',services:choices})
 }
 const user=String(body.user||'').trim(),password=String(body.password||'')
 if(!user||!password||user.length>256||password.length>512)return json({error:'Revisa el usuario y la contraseña.'})
 const auto=!body.service||body.service==='auto'
 const server=env.PHASE2?await phase2.resolve(db,services,deviceId,user,body.service,now)
   :auto?await loginProvider(db,services,user):services[choices.findIndex(x=>x.id===body.service)]
 if(env.PHASE2&&server?.choices)return json({choices:server.choices,error:'Elige un servicio vinculado para continuar.'})
 if(env.PHASE2&&!server&&auto) {
   await phase2.pending(db,deviceId,user,now)
   return json({pending:true,error:'Tu cuenta aún no está vinculada a un proveedor. Contacta con el administrador y vuelve a iniciar sesión.'})
 }
 if(!server)return json({error:auto?'Escanea el QR y selecciona tu proveedor en el móvil para vincular la cuenta.':'Servicio cambiado. Actualiza los servidores.'})
 const check=await verifyProvider(server,user,password)
 if(!check.valid)return json({error:check.error})
 // Use the account as part of the key. Reuse the old key only for its original owner.
 const tvKey=async value=>'tv-'+(await digest(value)).slice(0,16).reduce((s,n,i)=>s+([4,6,8,10].includes(i)?'-':'')+n.toString(16).padStart(2,'0'),'')
 const legacy=await tvKey(device+'|'+server.id)
 const previous=await db.prepare('SELECT payload FROM tv_lists WHERE device=? AND id=?').bind(device,legacy).first()
 let k=await tvKey(JSON.stringify([device,server.id,user]))
 if(previous?.payload){
 const old=await crypt(env.PAIR_SECRET,row.mac+legacy,previous.payload,true)
 if(old.server===server.id&&new URL(old.url).searchParams.get('username')===user)k=legacy
 }
 const entry={id:k,until:check.until,name:server.name,type:'xc',is_protected:'0',server:server.id,origin:server.url,url:server.url.replace(/\/+$/,'')+'/get.php?username='+encodeURIComponent(user)+'&password='+encodeURIComponent(password)+'&type=m3u_plus&output=ts'}
 const val=await crypt(env.PAIR_SECRET,row.mac+k,entry)
 const persist=async tx=>{
   if(env.PHASE2)await phase2.confirm(tx,services,deviceId,user,server,k,check.until)
   await tx.prepare('INSERT OR REPLACE INTO tv_lists(device,id,payload) VALUES(?,?,?)').bind(device,k,val).run()
   await recordLogin(tx,'tv',row.mac,user,server.id,check.until)
 }
 if(env.PHASE2)await db.transaction(persist)
 else await persist(db)
 return json({saved:true,playlist:entry.url})
 }catch{return json({error:'No se pudo guardar el acceso. Intenta de nuevo.'})}
}
const demoExpired='La demo de 24 horas de este dispositivo terminó. Contacta a un proveedor de Imperium TVHD para seguir usando el servicio.'
const demoDuration=24*60*60*1000
async function hasExpiredDemo(db,device,row,now){
 const existing=await db.prepare('SELECT expires_at FROM demo_windows WHERE device=?').bind(device).first()
 return expiredDemoWindow(existing,row,now)
}
function expiredDemoWindow(existing,row,now){
 return existing?existing.expires_at<=now:row.mode==='demo'&&row.expires>0&&row.expires<=now
}
async function unavailableDemo(db,device,row,now){
 if(await hasExpiredDemo(db,device,row,now))return demoExpired
 return 'La lista de demostración no está disponible. Consulta con un proveedor de Imperium TVHD.'
}
function validDemoLink(value){
 if(typeof value!=='string'||!value||value.length>4096)return false
 try{const url=new URL(value);return ['http:','https:'].includes(url.protocol)&&Boolean(url.hostname)&&!url.username&&!url.password&&!url.hash}
 catch{return false}
}
async function demoWindow(db,device,row,now){
 const previous=Number(row.expires)||0
 const end=row.mode==='demo'&&previous>0 ? Math.min(previous,now+demoDuration) : now+demoDuration
 await db.prepare('INSERT INTO demo_windows(device,started_at,expires_at) VALUES(?,?,?) ON CONFLICT(device) DO NOTHING').bind(device,Math.min(now,end-demoDuration),end).run()
 return db.prepare('SELECT expires_at FROM demo_windows WHERE device=?').bind(device).first()
}
async function supportedDemoOrigin(url,env){
 if(url.username||url.password)return false
 return (await catalog(env)).some(item=>{
   try{return new URL(item.url).origin===url.origin}catch{return false}
 })
}

async function requestDemoCatalog(env,source,timeout){
 const original=new URL(source)
 if(!await supportedDemoOrigin(original,env))return {state:'direct'}
 let url=original
 const controller=new AbortController()
 const timer=setTimeout(()=>controller.abort(),timeout)
 let reader
 try{
  let response
  for(let hops=0;hops<4;hops++){
   await verifyPublicHost(url,controller.signal)
   response=await fetch(url.href,{redirect:'manual',signal:controller.signal,headers:{
    'Accept':'audio/x-mpegurl, application/vnd.apple.mpegurl, text/plain, */*',
    'User-Agent':'Imperium TVHD/71'
   }})
   if(![301,302,303,307,308].includes(response.status))break
   await response.body?.cancel()
   const location=response.headers.get('Location')
   if(!location)return {state:'response'}
   const next=new URL(location,url)
   if(!await supportedDemoOrigin(next,env)||next.origin!==original.origin)return {state:'direct'}
   if(next.protocol==='http:'&&url.protocol==='https:')return {state:'direct'}
   url=next
  }
  if(!response.ok||!response.body){
   await response.body?.cancel()
   return {state:'upstream',code:response.status}
  }
  reader=response.body.getReader()
  const decoder=new TextDecoder()
  let initial='',complete=false,size=0
  while(!complete&&size<65536){
   const chunk=await reader.read()
   complete=chunk.done
   size+=chunk.value?.byteLength||0
   initial+=complete?decoder.decode():decoder.decode(chunk.value,{stream:true})
   const line=initial.trimStart().split(/\r?\n/,1)[0]
   if((initial.includes('\n')||complete)&&!line.startsWith('#EXTM3U')){
    await reader.cancel()
    return {state:'format'}
   }
   if(/^\s*(?!#|\s)\S[^\n]*\n/m.test(initial))break
  }
  const sample=initial.trimStart()
  if(!sample.startsWith('#EXTM3U')||!sample.split(/\r?\n/).some(line=>{
   const value=line.trim()
   if(!value||value.startsWith('#'))return false
   try{return ['http:','https:'].includes(new URL(value,url).protocol)}catch{return false}
  })){
   await reader.cancel()
   return {state:'empty'}
  }
  return {state:'ready',reader,decoder,initial,complete,url}
 }catch{
  await reader?.cancel().catch(()=>{})
  return {state:controller.signal.aborted?'timeout':'network'}
 }finally{clearTimeout(timer)}
}

async function openDemoCatalog(env,source){
 const original=new URL(source)
 if(!await supportedDemoOrigin(original,env))return {state:'direct'}
 const deadline=Date.now()+8500
 const result=await requestDemoCatalog(env,original.href,3200)
 if(result.state==='ready'||result.state==='direct'||[401,403,429].includes(result.code))return result
 const targets=[]
 if(original.protocol==='http:'){
  const secure=new URL(original.href)
  secure.protocol='https:'
  targets.push(secure)
 }
 if(/\/get\.php$/i.test(original.pathname)&&original.searchParams.has('output')){
  const alternates=[new URL(original.href),...targets.map(url=>new URL(url.href))]
  for(const url of alternates){
   url.searchParams.set('output',url.searchParams.get('output')==='m3u8'?'ts':'m3u8')
   targets.push(url)
  }
 }
 for(const target of targets){
  const remaining=deadline-Date.now()
  if(remaining<250)break
  const alternative=await requestDemoCatalog(env,target.href,Math.min(remaining,2200))
  if(alternative.state==='ready')return alternative
  if([401,403,429].includes(alternative.code))break
 }
 return result
}

let demoProbe
async function inspectDemoCatalog(env,link){
 if(demoProbe?.link===link&&demoProbe.time>Date.now())return demoProbe.result
 const result=(async()=>{
  const {state,code,reader}=await openDemoCatalog(env,link)
  await reader?.cancel().catch(()=>{})
  return {state,code}
 })()
 demoProbe={link,time:Date.now()+30000,result}
 return result
}
async function demoCatalogProblem(env,link){
 if(!await supportedDemoOrigin(new URL(link),env))return ''
 const {state,code}=await inspectDemoCatalog(env,link)
 if(state==='upstream'&&[401,403,404,410].includes(code)){
  return 'El proveedor no entregó la lista de demostración (HTTP '+code+'). Solicita al administrador un enlace de demo vigente.'
 }
 if(state==='empty'||state==='format'){
  return 'El proveedor no entregó canales en una lista M3U válida. Solicita al administrador un enlace de demo vigente.'
 }
 return ''
}

function demoPlaylistStream(catalog){
 const {reader,decoder,url}=catalog
 const encoder=new TextEncoder()
 let pending=catalog.initial,complete=catalog.complete
 function absolute(line){
  const value=line.trim()
  if(!value||value.startsWith('#'))return line
  try{
   const target=new URL(value,url)
   return ['http:','https:'].includes(target.protocol)?target.href:''
  }catch{return ''}
 }
 return new ReadableStream({
  async pull(stream){
   while(!pending.includes('\n')&&!complete){
    const chunk=await reader.read()
    complete=chunk.done
    pending+=complete?decoder.decode():decoder.decode(chunk.value,{stream:true})
    if(pending.length>262144){await reader.cancel();stream.error(new Error('Entrada M3U inválida'));return}
   }
   const lines=pending.split('\n')
   pending=complete?'':lines.pop()
   if(lines.length)stream.enqueue(encoder.encode(lines.map(absolute).join('\n')+'\n'))
   if(complete)stream.close()
  },
  cancel:reason=>reader.cancel(reason)
 })
}

let demoInventoryCache
async function demoInventory(env,link){
 if(demoInventoryCache?.link===link&&demoInventoryCache.until>Date.now())return demoInventoryCache.result
 const result=countDemoEntries(env,link)
 demoInventoryCache={link,until:Date.now()+60000,result}
 return result
}
async function countDemoEntries(env,link){
 const catalog=await openDemoCatalog(env,link)
 if(catalog.state!=='ready')return {state:catalog.state,code:catalog.code}
 const reader=demoPlaylistStream(catalog).getReader()
 const decoder=new TextDecoder()
 const counts={live:0,movies:0,episodes:0}
 const series=new Set()
 let bytes=0,rest='',info='',complete=false
 const deadline=Date.now()+10000
 function line(raw){
  const text=raw.trim()
  if(text.startsWith('#EXTINF')){info=text;return}
  if(!text||text.startsWith('#')||!info)return
  const category=info.match(/group-title=["']([^"']+)/i)?.[1]||''
  const name=info.substring(info.lastIndexOf(',')+1).trim()
  const episode=name.match(/^(.*?)\s*(?:S\d+\s*E\d+|\d+x\d+)/i)
  if(episode||/\/series\//i.test(text)||/\bseries\b/i.test(category)){
   counts.episodes++
   if(episode?.[1])series.add(episode[1].trim().toLowerCase())
  }else if(/\/movie\/|\.(mp4|mkv|avi|mov)(\?|$)/i.test(text)||/\b(vod|pel[ií]culas?|movies?)\b/i.test(category))counts.movies++
  else counts.live++
  info=''
 }
 try{
  while(bytes<64*1024*1024&&Date.now()<deadline){
   let timer
   const piece=await Promise.race([reader.read(),new Promise(resolve=>{
    timer=setTimeout(()=>resolve(null),Math.max(0,deadline-Date.now()))
   })]).finally(()=>clearTimeout(timer))
   if(!piece)break
   if(piece.done){complete=true;line(rest+decoder.decode());break}
   bytes+=piece.value.byteLength
   const lines=(rest+decoder.decode(piece.value,{stream:true})).split('\n')
   rest=lines.pop()
   lines.forEach(line)
  }
 }catch{}finally{if(!complete)void reader.cancel().catch(()=>{})}
 return {state:'ready',complete,counts:{...counts,series:series.size}}
}

function demoPreviewStream(catalog){
 const reader=demoPlaylistStream(catalog).getReader()
 const decoder=new TextDecoder(), encoder=new TextEncoder()
 const counts=[0,0,0],groups=new Map()
 const deadline=Date.now()+20000
 let info='',pending='',size=0,finished=false
 function collect(raw){
  const line=raw.trim()
  if(line.startsWith('#EXTM3U'))return line+'\n'
  if(line.startsWith('#EXTINF')){info=line;return ''}
  if(!line||line.startsWith('#'))return ''
  let metadata=info
  info=''
  if(!metadata||!/^https?:\/\//i.test(line))return ''
  const category=metadata.match(/group-title=["']([^"']+)/i)?.[1]||''
  const title=metadata.slice(metadata.lastIndexOf(',')+1)
  const kind=/\/series\/|S\d+\s*E\d+|\bseries\b/i.test(line+' '+title+' '+category)?2
   :/\/movie\/|\.(mp4|mkv|avi|mov)(\?|$)|\b(vod|pel[ií]culas?|movies?)\b/i.test(line+' '+category)?1:0
  const group=kind+'|'+category, used=groups.get(group)||0
  if(counts[kind]>=1500||used>=32)return ''
  counts[kind]++;groups.set(group,used+1)
  return metadata+'\n'+line+'\n'
 }
 return new ReadableStream({
  async pull(stream){
   if(finished){stream.close();return}
   let timer
   try{
    const remaining=deadline-Date.now()
    if(remaining<=0||size>=96*1024*1024||counts.every(x=>x>=1500)){
     finished=true;void reader.cancel().catch(()=>{});stream.close();return
    }
    const chunk=await Promise.race([reader.read(),new Promise(resolve=>{timer=setTimeout(()=>resolve(null),remaining)})])
    if(!chunk||chunk.done){
     finished=true
     if(!chunk)void reader.cancel().catch(()=>{})
     const last=collect(pending+decoder.decode())
     if(last)stream.enqueue(encoder.encode(last))
     stream.close();return
    }
    size+=chunk.value.byteLength
    const lines=(pending+decoder.decode(chunk.value,{stream:true})).split('\n')
    pending=lines.pop()
    stream.enqueue(encoder.encode(lines.map(collect).join('')||'# Imperium demo\n'))
   }catch{stream.close();void reader.cancel().catch(()=>{})}
   finally{clearTimeout(timer)}
  },
  cancel:reason=>reader.cancel(reason)
 })
}

async function demoSource(env,device,settings){
 if(new URL(settings.demoPlaylist).protocol==='http:'&&!await supportedDemoOrigin(new URL(settings.demoPlaylist),env))return settings.demoPlaylist
 const token=hex(await digest(env.PAIR_SECRET+':demo:'+device))
 return root+'demo/list/'+device+'.'+token
}
async function redirectDemo(req,env,token){
 if(!['GET','HEAD'].includes(req.method))return json({},405)
 const match=token.match(/^([a-f0-9]{64})\.([a-f0-9]{64})$/)
 if(!match||!env.PAIR_SECRET||!env.DB)return json({},404)
 const [,device,proof]=match
 if(proof!==hex(await digest(env.PAIR_SECRET+':demo:'+device)))return json({},404)
 const row=await env.DB.prepare('SELECT expires_at FROM demo_windows WHERE device=?').bind(device).first()
 if(!row||row.expires_at<=Date.now())return json({error:demoExpired},410)
 const cfg=await settings(env.DB)
 if(!validDemoLink(cfg.demoPlaylist))return json({error:'La lista de demo no está configurada.'},404)
 if(req.method==='GET'&&await supportedDemoOrigin(new URL(cfg.demoPlaylist),env)){
 const catalog=await openDemoCatalog(env,cfg.demoPlaylist)
 if(catalog.state==='upstream'&&[401,403,404,410].includes(catalog.code))return json({error:'El proveedor no entregó la lista demo.',status:catalog.code},502)
 if(catalog.state==='ready'&&/(^|\n)\s*#EXT-X-/.test(catalog.initial)){
 await catalog.reader.cancel().catch(()=>{})
 return new Response(null,{status:302,headers:{Location:catalog.url.href,'Cache-Control':'private,no-store'}})
 }
 if(catalog.state==='ready')return new Response(demoPreviewStream(catalog),{headers:{
  'Content-Type':'audio/x-mpegurl;charset=utf-8',
  'Cache-Control':'private,no-store',
  'X-Content-Type-Options':'nosniff'
 }})
 }
 return new Response(null,{status:302,headers:{Location:cfg.demoPlaylist,'Cache-Control':'private,no-store'}})
}
const root='https://pair.imperiumtvhd.com/'
const enc=new TextEncoder(),abc='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890'
const binary=bytes=>btoa(String.fromCharCode(...new Uint8Array(bytes)))
const bytes=str=>Uint8Array.from(atob(str),c=>c.charCodeAt(0))
const hex=b=>Array.from(new Uint8Array(b),n=>n.toString(16).padStart(2,'0')).join('')
const digest=async text=>new Uint8Array(await crypto.subtle.digest('SHA-256',enc.encode(text)))
const json=(obj,status=200)=>Response.json(obj,{status,headers:{'Cache-Control':'private,no-store'}})
function unpack(data){
 if(typeof data!=='string'||data.length>9000)throw Error()
 const pos=abc.indexOf(data.at(-2)),n=abc.indexOf(data.at(-1))
 if(pos<0||n<0||pos+n>data.length-2)throw Error()
 const raw=data.slice(0,pos)+data.slice(pos+n,-2)
 return JSON.parse(new TextDecoder().decode(bytes(raw)))
}
function pack(obj){return binary(enc.encode(JSON.stringify(obj)))+'aa'}
async function crypt(key,mac,value,decrypt=false){
 const k=await crypto.subtle.importKey('raw',await digest('data:'+key),'AES-GCM',false,['encrypt','decrypt'])
 const iv=decrypt?bytes(value.split('.')[0]):crypto.getRandomValues(new Uint8Array(12))
 const alg={name:'AES-GCM',iv,additionalData:enc.encode(mac)}
 if(decrypt)return JSON.parse(new TextDecoder().decode(await crypto.subtle.decrypt(alg,k,bytes(value.split('.')[1]))))
 return binary(iv)+'.'+binary(await crypto.subtle.encrypt(alg,k,enc.encode(JSON.stringify(value))))
}
async function lists(req,env,remove){
 try{
 const p=unpack((await req.json()).data)
 const id=atob(p.mac_address).trim().toLowerCase()
 if(!/^[0-9a-f]{8,32}$/.test(id)||id==='9774d56d682e549c')return json({},400)
 const device=hex(await digest(env.PAIR_SECRET+':device:'+id))
 const row=await env.DB.prepare('SELECT mac FROM devices WHERE device=?').bind(device).first()
 if(!row)return json({},403)
 const previous=String(p.playlist_id||'')
 if(remove){
 if(!/^tv-[a-f0-9-]{36}$/.test(previous))return json({},403)
 const r=await env.DB.prepare('DELETE FROM tv_lists WHERE device=? AND id=?').bind(device,previous).run()
 return json({status:r.meta.changes===1})
 }
 const parsed=new URL(p.playlist_url)
 if(!['http:','https:'].includes(parsed.protocol)||p.playlist_url.length>4096)return json({},400)
 const edit=/^tv-[a-f0-9-]{36}$/.test(previous)
 const entry={id:edit?previous:'tv-'+crypto.randomUUID(),name:String(p.playlist_name||'Mi lista').slice(0,90),url:p.playlist_url,type:String(p.playlist_type||'general').slice(0,32),is_protected:'0'}
 const encrypted=await crypt(env.PAIR_SECRET,row.mac+entry.id,entry)
 const r=edit?await env.DB.prepare('UPDATE tv_lists SET payload=? WHERE device=? AND id=?').bind(encrypted,device,entry.id).run():await env.DB.prepare('INSERT INTO tv_lists SELECT ?,?,? WHERE (SELECT count(*) FROM tv_lists WHERE device=?)<20').bind(device,entry.id,encrypted,device).run()
 return r.meta.changes?json(entry):json({},409)
 }catch{return json({},400)}
}
async function settings(db){return JSON.parse((await db.prepare('SELECT config FROM tv_settings WHERE id=1').first())?.config||'{}')}
// Accept the original single encrypted playlist and upgrade only on a successful write.
async function assignments(secret,mac,row){
 if(row.mode!=='live'||!row.payload)return []
 const value=await crypt(secret,mac,row.payload,true)
 return value.assignments||[{client:row.client,expires:row.expires,starts:0,playlist:value}]
}
async function changeAssignments(env,mac,body){
 const {op,client,expires,playlist,proof,starts=0}=body
 const db=env.DB
 for(let attempt=0;attempt<4;attempt++){
 const row=await db.prepare('SELECT proof,client,mode,expires,payload,revision FROM devices WHERE mac=?').bind(mac).first()
 if(!row)return json(op==='live'?{error:'Abre la aplicación en el televisor.'}:{ok:true,linked:false})
 if(op==='live'&&row.proof!==proof)return json({error:'La clave del equipo no coincide.'})
 const entries=await assignments(env.PAIR_SECRET,mac,row)
 const index=entries.findIndex(e=>e.client===client)
 if(index<0&&op!=='live')return json({ok:true,linked:false})
 if(op==='remove')entries.splice(index,1)
 else{
 if(!client||!playlist?.url||!Number.isFinite(expires)||!Number.isFinite(starts))return json({error:'Lista inválida'})
 const entry={client,expires,starts,playlist:{...playlist,id:'panel-'+client}}
 if(index<0)entries.push(entry)
 else entries[index]=entry
 }
 const value=entries.length?await crypt(env.PAIR_SECRET,mac,{assignments:entries}):null
 const until=Math.max(0,...entries.map(e=>e.expires))
 const write=await db.prepare('UPDATE devices SET mode=?,expires=?,payload=?,client=?,revision=revision+1 WHERE mac=? AND revision=?')
 .bind(value?'live':'pending',until,value,entries[0]?.client||null,mac,row.revision).run()
 if(write.meta.changes)return json({ok:true,linked:op!=='remove'})
 }
 return json({error:'El equipo cambió durante la operación. Intenta nuevamente.'})
}
async function android(req,env,directId){
 const db=env.DB,secret=env.PAIR_SECRET,now=Date.now()
 if(!secret||!db)return json({error:'Servicio sin configurar'},503)
 let d=directId
 if(!directId)try{
 const payload=unpack((await req.json()).data)
 d=atob(payload.app_device_id).trim().toLowerCase()
 if(!/^[0-9a-f]{8,32}$/.test(d)||d==='9774d56d682e549c')throw Error()
 }catch{return json({error:'Formato incompatible'},400)}
 const hash=await digest(secret+':device:'+d),device=hex(hash)
 const mac=('02'+device.slice(0,10)).toUpperCase().match(/../g).join(':')
 const proof=String(100000+(parseInt(device.slice(10,20),16)%900000))
 await db.prepare('INSERT INTO devices(mac,device,proof,seen) VALUES(?,?,?,?) ON CONFLICT(device) DO UPDATE SET seen=excluded.seen').bind(mac,device,proof,now).run()
 const row=await db.prepare('SELECT mode,expires,payload,client FROM devices WHERE device=?').bind(device).first()
 const cfg=await settings(db)
 const demo=row.mode==='demo'&&validDemoLink(cfg.demoPlaylist)?await demoWindow(db,device,row,now):null
 const enabled=row.mode==='demo'?Boolean(demo&&demo.expires_at>now):row.expires>now&&row.mode!=='pending'
 const urls=[]
 const services=await catalog(env)
 const blocked=env.PHASE2?await phase2.blockedLists(db,device,services):()=>false
 if(enabled&&row.mode==='demo')urls.push({id:'imperium-demo',name:'Imperium TVHD Demo',url:await demoSource(env,device,cfg),type:'m3u',is_protected:'1'})
 if(enabled&&row.mode==='live'){
 for(const entry of await assignments(secret,mac,row)){
 if(entry.expires>now&&!blocked(entry.playlist.url)&&(!entry.starts||entry.starts<=now)&&!urls.some(u=>u.url===entry.playlist.url))urls.push(entry.playlist)
 }
 }
 const own=(await db.prepare('SELECT id,payload FROM tv_lists WHERE device=? ORDER BY rowid').bind(device).all()).results
 for(const item of own){
 const x=await crypt(secret,mac+item.id,item.payload,true)
 if(x.server){
 if(x.until&&x.until<=now)continue
 delete x.until
 const found=services.find(s=>s.id===x.server&&s.url===x.origin)
 if(!found)continue
 if(blocked(x.url))continue
 x.name=found.name
 if(own.length>1){
 const account=new URL(x.url).searchParams.get('username')
 if(account)x.name+=' · '+account
 }
 delete x.server;delete x.origin
 }
 if(!urls.some(u=>u.url===x.url))urls.push(x)
 }
 if(directId)return {urls}
 const data={mac_address:mac,device_key:proof,mac_registered:enabled,expire_date:new Date(row.expires||now+7*86400000).toISOString().slice(0,10),is_trial:row.mode==='live'?0:1,urls,languages:[],app_version:'3.9',apk_link:root+'Imperium_TVHD.apk',app_themes:'theme_0',log_themes:'theme_0',login_tital:'Imperium TVHD',login_content:'Vincula tu dispositivo en el panel',notification_tital:'Imperium TVHD',notification_content:'',parent_synced:0,lock:0,price:'0',plan_id:'1',android_testing:{ibo:false,vu:false}}
 Object.assign(data,{login_tital:cfg.title||data.login_tital,login_content:cfg.welcome||data.login_content,notification_tital:cfg.subject||data.notification_tital,notification_content:cfg.message||'',app_themes:cfg.tvTheme||'theme_0',log_themes:cfg.loginTheme||'theme_0',app_version:cfg.version||'3.9',apk_link:cfg.url||data.apk_link})
 return json({data:pack(data)})
}
async function manage(req,env){
 const secret=env.PAIR_SECRET,db=env.DB
 if(!secret||!req.headers.has('X-Imperium')||hex(await digest(req.headers.get('X-Imperium')))!==hex(await digest(secret)))return json({},403)
 const body=await req.json()
 const {op,mac,proof,client,config}=body
 if(op==='webProviders'||op==='webVerify'){
  const servers=await catalog(env)
  const choices=await Promise.all(servers.map(async server=>({id:await providerId(server),name:server.name,url:server.url})))
  if(op==='webProviders')return json({choices})
  const server=choices.find(item=>item.id===body.service)
  if(!server)return json({result:{error:'Servicio cambiado. Actualiza la página.'}})
  return json({result:await verifyProvider(server,body.username,body.password)})
 }
 if(env.PHASE2&&['phase2List','phase2Assign','phase2Link','phase2Unlink','phase2Refresh'].includes(op)){
   try{
     const servers=await catalog(env)
     return json(op==='phase2Refresh'?await phase2.refreshDirectory(db,servers):await phase2.admin(db,servers,body,Date.now()))
   }catch{return json({error:'No fue posible completar la operación. Revisa el catálogo, el directorio y la vigencia de la solicitud.'})}
 }
 if(op==='services'){
  if(!body.request||typeof body.request!=='object'||Array.isArray(body.request))return json({error:'Solicitud de servicios inválida.'},400)
  return service(new Request('https://internal.invalid/api/services',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(body.request)}),env)
 }
 if(op==='dates'){
 await db.prepare('INSERT OR REPLACE INTO tv_settings VALUES(3,?)').bind(JSON.stringify(config)).run()
 return json({ok:true})
 }
 if(op==='dns'){
 if(!Array.isArray(config)||config.some(x=>!x.name||!x.id||!/^https?:\/\//i.test(x.url)))return json({error:'Servidores inválidos'})
 await db.prepare('INSERT OR REPLACE INTO tv_settings VALUES(2,?)').bind(JSON.stringify(config)).run()
 return json({ok:true,count:config.length})
 }
 if(op==='settings'){
 if(config?.demoPlaylist&&!validDemoLink(config.demoPlaylist))return json({error:'La dirección de la demo no es válida.'})
 await db.prepare('INSERT OR REPLACE INTO tv_settings VALUES(1,?)').bind(JSON.stringify(config)).run()
 const saved=await settings(db)
 return json({ok:true,demoRevision:hex(await digest(saved.demoPlaylist||''))})
 }
 if(op==='demoStatus'){
 const saved=await settings(db)
 if(!validDemoLink(saved.demoPlaylist))return json({state:'unset'})
 return json(await inspectDemoCatalog(env,saved.demoPlaylist))
 }
 if(op==='demoInventory'){
 const saved=await settings(db)
 if(!validDemoLink(saved.demoPlaylist))return json({state:'unset'})
 return json(await demoInventory(env,saved.demoPlaylist))
 }
 if(op==='list'){
 const rows=(await db.prepare('SELECT mac,seen,mode,expires,client,payload,(SELECT p.device_type FROM imperium_device_profiles p WHERE p.mac=devices.mac) AS deviceType FROM devices WHERE seen>? OR mode!=? ORDER BY seen DESC LIMIT 200').bind(Date.now()-86400000,'pending').all()).results
 for(const row of rows){
 row.clients=(await assignments(secret,row.mac,row)).map(e=>e.client)
 delete row.payload
 }
 return json({rows})
 }
 if(op==='remove'&&!mac&&client){
 const old=await db.prepare('SELECT mac FROM devices WHERE client=?').bind(client).first()
 return old?changeAssignments(env,old.mac,body):json({ok:true,linked:false})
 }
 if(['live','sync','remove'].includes(op))return mac&&client?changeAssignments(env,mac,body):json({error:'Falta la MAC o el usuario.'})
 const row=await db.prepare('SELECT proof,client,device,mode,expires,revision FROM devices WHERE mac=?').bind(mac).first()
 if(!row)return json({error:'Vuelve a abrir la aplicación en el televisor.'})
 if(op==='revoke'){
 await db.prepare("UPDATE devices SET mode='pending',expires=0,payload=NULL,client=NULL,revision=revision+1 WHERE mac=?").bind(mac).run()
 return json({ok:true})
 }
 if(op!=='demo')return json({},400)
 if(row.proof!==proof)return json({error:'La clave del equipo no coincide.'})
 const now=Date.now()
 if(row.mode==='live'&&row.expires>now)return json({error:'El dispositivo ya tiene un servicio activo.'})
 const cfg=await settings(db)
 if(!validDemoLink(cfg.demoPlaylist))return json({error:await unavailableDemo(db,row.device,row,now)})
 if(await hasExpiredDemo(db,row.device,row,now))return json({error:demoExpired})
 const problem=await demoCatalogProblem(env,cfg.demoPlaylist)
 if(problem)return json({error:problem})
 const window=await demoWindow(db,row.device,row,now)
 if(window.expires_at<=now)return json({error:demoExpired})
 const write=await db.prepare("UPDATE devices SET mode='demo',expires=?,payload=NULL,client=NULL,revision=revision+1 WHERE mac=? AND revision=?").bind(window.expires_at,mac,row.revision).run()
 return json(write.meta.changes?{ok:true}:{error:'El equipo cambió. Actualiza la página.'})
}
export default {async fetch(req,env){
 const url=new URL(req.url)
 if(url.pathname.startsWith('/demo/list/'))return redirectDemo(req,env,url.pathname.split('/').at(-1))
 if(req.method==='POST'&&url.pathname==='/api/services')return service(req,env)
 if(req.method==='POST'&&url.pathname.toLowerCase()==='/api/getappuser.php')return android(req,env)
 if(req.method==='POST'&&['/api/update_playlist.php','/api/delete_playlist.php'].includes(url.pathname))return lists(req,env,url.pathname.includes('delete'))
 if(req.method==='POST'&&url.pathname==='/pair')return manage(req,env)
 if(url.pathname==='/prueba.m3u')return new Response('#EXTM3U\n#EXTINF:-1 group-title="Imperium",Imperium TVHD Demo\n'+root+'prueba.mp4\n',{headers:{'Content-Type':'audio/x-mpegurl'}})
 if(['GET','HEAD'].includes(req.method) && (url.hostname==='apk.imperiumtvhd.com' && url.pathname==='/' || ['/fire.apk','/vs_vps.apk','/92','/91','/90','/89','/88','/86'].includes(url.pathname)))return Response.redirect('https://panel.imperiumtvhd.com/vs_vps.apk',302)
 return new Response(null,{status:404})
}}
