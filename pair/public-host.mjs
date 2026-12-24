import dns from 'node:dns/promises'

export function publicAddress(address) {
  const ip = address.replace(/^\[|\]$/g,'').toLowerCase()
  if (ip.includes(':')) {
    return /^[23][0-9a-f]{3}:/.test(ip) && !/^(?:2001:(?:0|db8|10|20):|2002:|3fff:)/.test(ip)
  }
  if (!/^\d{1,3}(?:\.\d{1,3}){3}$/.test(ip)) return false
  const [a,b,c,d] = ip.split('.').map(Number)
  return [a,b,c,d].every(value=>value<=255) &&
    ![0,10,127].includes(a) && a < 224 && !(a === 169 && b === 254) && !(a === 100 && b >= 64 && b <= 127) && !(a === 172 && b >= 16 && b <= 31) &&
    !(a === 192 && (b === 168 || b === 0 || (b === 88 && c === 99))) &&
    !(a === 198 && (b === 18 || b === 19 || b === 51 && c === 100)) &&
    !(a === 203 && b === 0 && c === 113)
}


export async function verifyPublicHost(url, signal) {
  signal?.throwIfAborted()
  const host=url.hostname.replace(/^\[|\]$/g,'')
  if(!['http:','https:'].includes(url.protocol)||url.username||url.password||
      /(?:^|\.)(localhost|internal|invalid|local|onion|lan|home|test|example)\.?$/i.test(host)||
      (!host.includes('.')&&!host.includes(':')))throw Error('Servidor no permitido.')
  const addresses=await dns.lookup(host,{all:true})
  signal?.throwIfAborted()
  if(!addresses.length||!addresses.every(({address})=>publicAddress(address)))throw Error('Destino de red reservado.')
}

// Both clients use the same provider identity and credential check.
export async function providerId({id,url}) {
 const bytes=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(id+'|'+url))
 return Array.from(new Uint8Array(bytes),byte=>byte.toString(16).padStart(2,'0')).join('')
}
export async function verifyProvider(server,user,password) {
 const unavailable={error:'No se pudo validar la cuenta con el proveedor. Intenta de nuevo.'}
 if(typeof user!=='string'||!user.trim()||user.length>256||typeof password!=='string'||!password||password.length>512)
   return {error:'Revisa el usuario y la contraseña.'}
 try {
   const url=new URL(server.url)
   if(!['https:','http:'].includes(url.protocol)||url.username||url.password||url.search||url.hash)return unavailable
   url.pathname=url.pathname.replace(/\/+$/,'')+'/player_api.php'
   url.search=new URLSearchParams({username:user.trim(),password})
   await verifyPublicHost(url)
   const response=await fetch(url,{redirect:'error',cache:'no-store',signal:AbortSignal.timeout(6000)})
   const denied={error:'Usuario o contraseña incorrectos, o cuenta inactiva.',denied:true}
   if([401,403].includes(response.status))return denied
   if(!response.ok)return unavailable
   const info=(await response.json())?.user_info
   if(info?.auth==null)return unavailable
   if(![true,1,'1'].includes(info.auth)|| (info.status && String(info.status).toLowerCase()!=='active'))return denied
   const until=Number(info.exp_date||0)*1000
   if(!Number.isFinite(until))return unavailable
   if(until && until<=Date.now())return denied
   return {valid:true,until}
 }catch{return unavailable}
}

// Only route to a current panel service. An observation never grants access.
export async function loginProvider(db,services,username) {
 if(services.length===1)return services[0]
 const {results}=await db.prepare("SELECT kind,data FROM panel_records WHERE kind IN ('user','login') AND json_extract(data,'$.username')=?").bind(username).all()
 const assigned=new Set(), learned=new Set()
 for(const row of results){
  const item=JSON.parse(row.data)
  if(item.username!==username)continue
  if(row.kind==='login' && item.until && Date.parse(item.until+'Z')<=Date.now())continue
  for(const server of services){
   const match=item.direct?item.direct.trim().replace(/\/+$/,'')===server.url:item.dns===(server.dnsId??server.id)
   if(match)(row.kind==='user'?assigned:learned).add(server)
  }
 }
 const matches=assigned.size?assigned:learned
 if(matches.size)return matches.size===1?[...matches][0]:null
 if(!services.length)return null
 // Prefixes are exclusive namespaces declared by the panel owner.
 const prefixes=services.filter(s=>typeof s.loginPrefix==='string'&&s.loginPrefix.length>=2&&username.startsWith(s.loginPrefix))
 if(prefixes.length)return prefixes.length===1?prefixes[0]:null
 return directoryProvider(services,username)
}

// Optional operator-controlled routing API. Never send account passwords or follow redirects.
async function directoryProvider(services,username){
 const endpoint=process.env.IMPERIUM_DIRECTORY_URL
 const token=process.env.IMPERIUM_DIRECTORY_TOKEN
 if(!endpoint||!token)return null
 try{
  const url=new URL(endpoint)
  if(url.protocol!=='https:'||url.search||url.hash||url.username||url.password)return null
  const signal=AbortSignal.timeout(3000)
  await verifyPublicHost(url,signal)
  const response=await fetch(url,{method:'POST',redirect:'error',cache:'no-store',signal,
   headers:{'Content-Type':'application/json',Authorization:'Bearer '+token},body:JSON.stringify({username})})
  if(response.status!==200)return null
  let raw=''
  for await(const chunk of response.body){
   raw+=Buffer.from(chunk).toString('utf8')
   if(raw.length>2048)return null
  }
  const {dns}=JSON.parse(raw)
  if(typeof dns!=='string')return null
  const found=services.filter(s=>s.url===dns.replace(/\/+$/,''))
  return found.length===1?found[0]:null
 }catch{return null}
}

export async function recordLogin(db,source,deviceMac,username,dns,expires){
 const lastSeen=new Date().toISOString()
 const until=expires?new Date(expires).toISOString().slice(0,19):''
 const id='login-'+await providerId({id:source,url:JSON.stringify([deviceMac,username,dns])})
 const data=JSON.stringify({source,deviceMac,username,dns,lastSeen,until})
 await db.prepare('INSERT INTO panel_records (id,kind,data) VALUES(?,?,?) ON CONFLICT(id) DO UPDATE SET data=excluded.data').bind(id,'login',data).run()
}
