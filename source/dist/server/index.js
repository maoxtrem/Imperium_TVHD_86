const encoder = new TextEncoder()

function reply(data, status = 200) {
  return Response.json(data, {status, headers: {'Cache-Control':'no-store'}})
}

function providerUrl(base, username, password) {
  const url = new URL(base)
  if (!['https:', 'http:'].includes(url.protocol) || url.username || url.password || url.search || url.hash) {
    throw new Error('Invalid provider')
  }
  url.pathname = url.pathname.replace(/\/+$/, '') + '/get.php'
  url.search = new URLSearchParams({username, password, type:'m3u_plus', output:'ts'}).toString()
  return url.href
}

async function samePassword(secret, id, key, candidate) {
  if (!secret) return false
  try {
    const stored = await crypto.subtle.decrypt({
      name:'AES-GCM',
      iv:Uint8Array.from(secret.iv),
      additionalData:encoder.encode(id)
    }, key, Uint8Array.from(atob(secret.value), c => c.charCodeAt(0)))
    const hmac = await crypto.subtle.importKey('raw', new Uint8Array(stored), {name:'HMAC', hash:'SHA-256'}, false, ['sign'])
    const entered = await crypto.subtle.importKey('raw', encoder.encode(candidate), {name:'HMAC', hash:'SHA-256'}, false, ['verify'])
    const message = encoder.encode('Imperium TVHD Web')
    const signature = await crypto.subtle.sign('HMAC', hmac, message)
    return crypto.subtle.verify('HMAC', entered, signature, message)
  } catch {
    return false
  }
}

async function webProviders(env) {
  const providers=await panelProviders(env)
  return Promise.all(providers.map(async item=>({...item,dnsId:item.id,id:await providerId(item)})))
}

async function providerOptions(env) {
  try {
    const services=(await webProviders(env)).map(({id,name,url})=>({id,name,insecure:url.startsWith('http:')}))
    return reply({services})
  } catch { return reply({error:'No se pudieron consultar los servicios.'},503) }
}

async function playerAccess(request, env) {
  if (request.method !== 'POST') return reply({error:'Método no admitido.'}, 405)
  if (request.headers.get('origin') !== new URL(request.url).origin ||
      request.headers.get('content-type')?.split(';')[0] !== 'application/json') {
    return reply({error:'Petición inválida.'}, 403)
  }
  if (!env.PLAYLIST_KEY || !env.DB) return reply({error:'El acceso con cuenta no está configurado.'}, 503)
  let credentials
  try {
    const reader = request.body.getReader()
    let size = 0
    let body = ''
    const decoder = new TextDecoder()
    for (;;) {
      const {done, value} = await reader.read()
      if (done) break
      size += value.byteLength
      if (size > 8192) {
        await reader.cancel()
        return reply({error:'Petición demasiado grande.'}, 413)
      }
      body += decoder.decode(value, {stream:true})
    }
    credentials = JSON.parse(body + decoder.decode())
  } catch {
    return reply({error:'Petición inválida.'}, 400)
  }
  const {username, password} = credentials ?? {}
  if (typeof username !== 'string' || !username.trim() || username.length > 256 ||
      typeof password !== 'string' || !password || password.length > 512) {
    return reply({error:'Escribe tu usuario y contraseña.'}, 400)
  }

  try {
    const now = Date.now()
    const timeWindow = Math.floor(now / 600000)
    const database = env.DB
    const ip = request.headers.get('CF-Connecting-IP') || 'unknown'
    const ipKey = Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',
      encoder.encode(env.PLAYLIST_KEY + ':web:' + timeWindow + ':' + ip))),
      n => n.toString(16).padStart(2, '0')).join('')
    await database.prepare('DELETE FROM web_login_limits WHERE period < ?').bind(timeWindow - 1).run()
    const limit = await database.prepare(
      'INSERT INTO web_login_limits (id, period, attempts) VALUES (?, ?, 1) ' +
      'ON CONFLICT(id) DO UPDATE SET attempts = attempts + 1 WHERE attempts < 12 RETURNING attempts'
    ).bind(ipKey, timeWindow).first()
    if (!limit) return reply({error:'Demasiados intentos. Vuelve a intentarlo en unos minutos.'}, 429)

    // Legacy panel assignments remain available without sending their passwords to a DNS.
    const browserId=request.headers.get('cookie')?.match(/(?:^|;\s*)imperium_device=([a-f0-9-]{36})(?:;|$)/)?.[1]||crypto.randomUUID()
    const hash=await providerId({id:env.PLAYLIST_KEY,url:'web-device:'+browserId})
    const deviceMac=('02'+hash.slice(0,10)).toUpperCase().match(/../g).join(':')
    function granted(lists,session){
      const headers=new Headers({'Cache-Control':'no-store'})
      headers.append('Set-Cookie',sessionCookie(request,session,maximumPlaybackAge/1000))
      headers.append('Set-Cookie',sessionCookie(request,browserId,31536000).replace(/^[^=]+=/,'imperium_device='))
      return Response.json({lists},{headers})
    }
    if (credentials.service!=='' ) {
      const service=credentials.service
      const providers=await webProviders(env)
      const auto=service===undefined||service==='auto'
      const server=auto?await loginProvider(database,providers,username.trim()):providers.find(item=>item.id===service)
      if(auto&&!server)return reply({error:'Selecciona tu proveedor para iniciar sesión.'},400)
      if (!server) return reply({error:'Servicio no disponible. Actualiza la página.'},400)
      const result=await verifyProvider(server,username.trim(),password)
      if (!result?.valid) return reply({error:result?.error||'Proveedor no disponible.'},result?.denied?401:503)
      const link=allowedUpstream(providerUrl(server.url,username.trim(),password))
      const session=urlEncodeBytes(crypto.getRandomValues(new Uint8Array(24)))
      const expires=Math.min(result.until||Infinity,now+maximumPlaybackAge)
      const token=await sealMedia(link,expires,await playerKey(env),session,'catalog')
      await recordLogin(database,'web',deviceMac,username.trim(),server.dnsId,result.until)
      return granted([{name:server.name,url:token,...(credentials.personal===true?{directOrigin:server.origin}:{})}],session)
    }

    const {results} = await database.prepare(
      "SELECT id, data FROM panel_records WHERE kind='user' AND json_extract(data,'$.username')=?"
    ).bind(username.trim()).all()
    const key = await crypto.subtle.importKey('raw',
      await crypto.subtle.digest('SHA-256', encoder.encode(env.PLAYLIST_KEY)), 'AES-GCM', false, ['decrypt'])
    const lists = []
    const session = urlEncodeBytes(crypto.getRandomValues(new Uint8Array(24)))
    const mediaKey = await playerKey(env)
    let inactive = false
    let unsupported = false
    for (const row of results) {
      const user = JSON.parse(row.data)
      if (!await samePassword(user.secret, row.id, key, password)) continue
      const until = parsePanelDate(user.until)
      const from = user.from ? parsePanelDate(user.from) : -Infinity
      if (!(from <= now && now < until)) {
        inactive = true
        continue
      }
      const dns = user.direct ? null : await database.prepare(
        "SELECT data FROM panel_records WHERE kind='dns' AND id=?"
      ).bind(user.dns).first()
      const base = user.direct || (dns && JSON.parse(dns.data).url)
      if (!base) continue
      const link = providerUrl(base, user.username, password)
      const name = user.name || 'Mi lista'
      if (!await registeredOrigin(env,new URL(link).origin)) {
        unsupported = true
        continue
      }
      const expires = Math.min(until, now + maximumPlaybackAge)
      const token = await sealMedia(allowedUpstream(link), expires, mediaKey, session, 'catalog')
      const assigned=(await panelProviders(env)).find(s=>user.direct?s.url===base.trim().replace(/\/+$/,''):s.id===user.dns)
      if(assigned)await recordLogin(database,'web',deviceMac,user.username,assigned.id,until)
      lists.push({name, url:token})
    }
    if (lists.length) return granted(lists,session)
    if (unsupported) return reply({error:'El servidor asignado a esta cuenta aún no está habilitado para el reproductor Imperium.'}, 403)
    if (inactive) return reply({error:'Tu cuenta está fuera de vigencia. Contacta al administrador.'}, 403)
    return reply({error:'Usuario o contraseña incorrectos, o cuenta sin lista asignada.'}, 401)
  } catch {
    return reply({error:'No se pudo consultar el panel. Intenta de nuevo.'}, 503)
  }
}

function parsePanelDate(value) {
  if (typeof value !== 'string') return NaN
  return Date.parse(/(?:Z|[+-]\d{2}:\d{2})$/i.test(value) ? value : value + (value.includes('T') ? 'Z' : 'T00:00:00Z'))
}

function sessionCookie(request, value, age) {
  const url=new URL(request.url)
  const httpPlayer=url.protocol==='http:' && url.hostname==='webplayer.imperiumtvhd.com'
  const name=httpPlayer?'imperium_player_http':'imperium_player'
  return name+'='+value+'; Path=/reproductor; HttpOnly'+(httpPlayer?'':'; Secure')+'; SameSite=Strict; Max-Age='+age
}

function readPlayerSession(request) {
  const url=new URL(request.url)
  const name=url.protocol==='http:' && url.hostname==='webplayer.imperiumtvhd.com'?'imperium_player_http':'imperium_player'
  const cookie=request.headers.get('Cookie')?.split(';').map(v=>v.trim()).find(v=>v.startsWith(name+'='))
  const value=cookie?.slice(name.length+1)
  return value && /^[A-Za-z0-9_-]{32}$/.test(value)?value:undefined
}

function endPlayerSession(request) {
  if (request.method !== 'POST' || request.headers.get('Origin') !== new URL(request.url).origin) {
    return new Response(null,{status:403})
  }
  return new Response(null,{status:204,headers:{'Cache-Control':'no-store','Set-Cookie':sessionCookie(request, '',0)}})
}


// Decode a playlist one chunk at a time, including UTF-8 characters split across chunks.
async function* playlistLines(body, {signal, idle = 45000, onBytes} = {}) {
  if (!body) throw new Error('El servidor envió una lista vacía.')
  const reader = body.getReader()
  const decoder = new TextDecoder()
  const maxLine = 256 * 1024
  let pending = ''
  let oversized = false
  let bytes = 0
  const cancel = () => { reader.cancel().catch(() => {}) }
  signal?.addEventListener('abort', cancel, {once:true})
  try {
    for (;;) {
      signal?.throwIfAborted()
      let timer
      const stall = new Promise((_, reject) => {
        timer = setTimeout(() => reject(new Error('La descarga de la lista se interrumpió. Intenta de nuevo.')), idle)
      })
      const {done, value} = await Promise.race([reader.read(), stall]).finally(() => clearTimeout(timer))
      signal?.throwIfAborted()
      if (!done) {
        bytes += value.byteLength
        onBytes?.(bytes)
      }
      const pieces = (done ? decoder.decode() : decoder.decode(value,{stream:true})).split('\n')
      for (let i = 0; i < pieces.length; i++) {
        const piece = pieces[i]
        if (!oversized && pending.length + piece.length <= maxLine) pending += piece
        else oversized = true
        if (i + 1 < pieces.length || done) {
          if (!oversized) yield pending.trim()
          pending = ''
          oversized = false
        }
      }
      if (done) return
    }
  } finally {
    signal?.removeEventListener('abort', cancel)
    await reader.cancel().catch(() => {})
    reader.releaseLock()
  }
}


import {verifyPublicHost,publicAddress,providerId,verifyProvider,loginProvider,recordLogin} from '../../../pair/public-host.mjs'

// Read the panel on demand. No process-wide provider list or client-supplied URL.
function validWebAgent(value){
  return typeof value==='string'&&/^[\x20-\x7e]{0,200}$/.test(value)
}

async function panelProviders(env) {
  const {results}=await env.DB.prepare("SELECT id,data FROM panel_records WHERE kind='dns' ORDER BY rowid").all()
  const entries=[]
  for(const row of results){
    try{
      const {url,name,webAgent,loginPrefix}=JSON.parse(row.data)
      if(!validDNS(url)||!name?.trim())continue
      const base=mediaDestination(url.trim())
      if((base.hostname.startsWith('[')||/^\d+(?:\.\d+){3}$/.test(base.hostname))&&!publicAddress(base.hostname))continue
      entries.push({id:row.id,loginPrefix,webAgent:validWebAgent(webAgent)?webAgent.trim():'',name:name.trim(),url:url.trim().replace(/\/+$/,''),origin:base.origin})
    }catch{continue}
  }
  return entries
}
async function registeredOrigin(env,origin){
  return (await panelProviders(env)).some(item=>item.origin===origin)
}
const maxManifestBytes = 4 * 1024 * 1024
const maximumPlaybackAge = 6 * 60 * 60 * 1000

function allowedUpstream(value, base) {
  const url = new URL(value, base)
  if ((!['http:','https:'].includes(url.protocol) || (base && url.origin!==new URL(base).origin)) || url.username || url.password || url.href.length > 4096) {
    throw new Error('El enlace apunta a un servidor de video sin configurar.')
  }
  url.hash = ''
  return url
}

function mediaDestination(value, base) {
  const url = new URL(value, base)
  const host = url.hostname.toLowerCase()
  const port = Number(url.port || (url.protocol === 'https:' ? 443 : 80))
  if (!['http:','https:'].includes(url.protocol) || url.username || url.password || url.href.length > 4096 ||
      (port !== 80 && port !== 443 && port < 1024) || !host.includes('.') && !host.startsWith('[') ||
      /(?:^|\.)(?:localhost|local|internal|invalid|test|onion|home|lan|example)$/i.test(host.replace(/\.$/,''))) {
    throw new Error('Destino multimedia inválido.')
  }
  url.hash = ''
  return url
}

async function playerKey(env) {
  return crypto.subtle.importKey('raw', await crypto.subtle.digest('SHA-256',
    encoder.encode('imperium:web:media:v1:' + env.PLAYLIST_KEY)), 'AES-GCM', false, ['encrypt','decrypt'])
}

function urlEncodeBytes(bytes) {
  return btoa(String.fromCharCode(...bytes)).replaceAll('+','-').replaceAll('/','_').replace(/=+$/, '')
}

function urlDecodeBytes(value) {
  return Uint8Array.from(atob(value.replaceAll('-','+').replaceAll('_','/')), character => character.charCodeAt(0))
}

async function sealMedia(url, expires, key, session, scope = 'media') {
  const iv = crypto.getRandomValues(new Uint8Array(12))
  const encrypted = await crypto.subtle.encrypt({name:'AES-GCM', iv}, key, encoder.encode(JSON.stringify([url.href, expires, scope, session])))
  const match = url.pathname.match(/\.(m3u8|mp4|m4s|ts|aac|mp3|webm|vtt)$/i)
  const type = url.pathname.includes('/series/') ? 'series' : url.pathname.includes('/movie/') ? 'movie' : 'live'
  const token = urlEncodeBytes(iv) + '.' + urlEncodeBytes(new Uint8Array(encrypted))
  if (scope === 'catalog') return '/reproductor/catalogo/' + token
  if (scope === 'episodes') return '/reproductor/episodios/' + token
  if (scope === 'art') return '/reproductor/portada/' + token
  return '/reproductor/media/' + type + '/' + token +
    (match ? '.' + match[1].toLowerCase() : '')
}

async function openMedia(token, key, session, scope = 'media', env) {
  const match = token.match(/^([\w-]{16})\.([\w-]{20,8192})(?:\.[a-z0-9]{2,5})?$/)
  if (!match) throw new Error('Enlace inválido.')
  const decrypted = await crypto.subtle.decrypt({name:'AES-GCM', iv:urlDecodeBytes(match[1])}, key, urlDecodeBytes(match[2]))
  const [url, expires, tokenScope, tokenSession] = JSON.parse(new TextDecoder().decode(decrypted))
  if (!session || tokenScope !== scope || tokenSession !== session) throw new Error('Enlace inválido.')
  if (!(Date.now() < expires)) throw new Error('La sesión de video venció. Vuelve a iniciar sesión.')
  if ((scope==='catalog'||scope==='episodes')&&!await registeredOrigin(env,new URL(url).origin))throw Error('Servicio retirado.')
  return {url:scope === 'catalog' || scope === 'episodes' ? allowedUpstream(url) : mediaDestination(url), expires}
}

async function providerFetch(input, {signal, range, cdn = false, env} = {}) {
  let url = cdn ? mediaDestination(input) : allowedUpstream(input)
  const headers = new Headers({
    'User-Agent':'Imperium TVHD Web',
    'Accept':cdn ? 'video/*,audio/*,application/vnd.apple.mpegurl,*/*;q=0.8' : '*/*'
  })
  if (range && /^bytes=(?:\d+-\d*|-\d+)$/.test(range)) headers.set('Range', range)
  const providers=env?(await panelProviders(env)).sort((a,b)=>b.url.length-a.url.length):[]
  const originCookies = new Map()
  for (let step = 0; step < 4; step++) {
    {
      try { await verifyPublicHost(url,signal) }
      catch { throw Object.assign(new Error('El CDN no pudo verificarse.'), {relayStatus:421}) }
    }
    const requestHeaders = new Headers(headers)
    // Resolve again after redirects so the configured value stays on its own DNS.
    const provider=providers.find(s=>{
      if(s.origin!==url.origin)return false
      const prefix=new URL(s.url).pathname.replace(/\/+$/,'')
      return url.pathname===prefix||url.pathname.startsWith(prefix+'/')
    })
    if(provider?.webAgent)requestHeaders.set('User-Agent',provider.webAgent)
    // Keep temporary cookies from the media service scoped to their exact origin.
    const cookies = originCookies.get(url.origin)
    if (cookies) {
      const pairs = cookies.filter(cookie=>url.pathname === cookie.path || url.pathname.startsWith(cookie.path.endsWith('/') ? cookie.path : cookie.path + '/')).map(cookie=>cookie.pair)
      if (pairs.length) requestHeaders.set('Cookie',pairs.join('; '))
    }
    const response = await fetch(url.href, {headers:requestHeaders, redirect:'manual', signal})
    if (![301,302,303,307,308].includes(response.status)) return {response,url}
    for (const raw of response.headers.getSetCookie?.() || []) {
      const [pair,...attributes] = raw.split(';')
      if (!/^[!#$%&'*+.^_`|~0-9A-Za-z-]+=[^\r\n;]*$/.test(pair) || pair.length > 1024) continue
      const flags = attributes.map(attribute=>attribute.trim())
      if (url.protocol !== 'https:' && flags.some(flag=>/^secure$/i.test(flag))) continue
      const path = flags.find(flag=>/^path=\//i.test(flag))?.slice(5) || url.pathname.slice(0,url.pathname.lastIndexOf('/')+1)
      const previous = originCookies.get(url.origin) || []
      if (previous.length < 12) originCookies.set(url.origin,[...previous,{pair,path}])
    }
    const location = response.headers.get('Location')
    await response.body?.cancel()
    if (!location) throw new Error('El proveedor envió una redirección incompleta.')
    try {
      url = cdn ? mediaDestination(location,url) : allowedUpstream(location,url)
    } catch {
      throw Object.assign(new Error('Redirección a un origen no habilitado.'), {relayStatus:421})
    }
  }
  throw new Error('El proveedor envió demasiadas redirecciones.')
}

async function providerText(response) {
  if (Number(response.headers.get('Content-Length')) > maxManifestBytes) throw new Error('El manifiesto HLS de esta señal es demasiado grande.')
  if (!response.body) throw new Error('El proveedor envió una lista vacía.')
  const reader = response.body.getReader()
  const decoder = new TextDecoder()
  const chunks = []
  let size = 0
  for (;;) {
    const {done, value} = await reader.read()
    if (done) return chunks.join('') + decoder.decode()
    size += value.byteLength
    if (size > maxManifestBytes) {
      await reader.cancel()
      throw new Error('El manifiesto HLS de esta señal es demasiado grande.')
    }
    chunks.push(decoder.decode(value, {stream:true}))
  }
}

async function rewriteManifest(text, original, expires, key, session) {
  const output = []
  for (const raw of text.replace(/^\uFEFF/, '').split(/\r?\n/)) {
    const line = raw.trim()
    if (!line) continue
    if (line.startsWith('#')) {
      const match = line.match(/\bURI="([^"]+)"/)
      output.push(match ? line.replace(match[0], 'URI="' + await sealMedia(mediaDestination(match[1], original), expires, key, session) + '"') : line)
    } else {
      output.push(await sealMedia(mediaDestination(line, original), expires, key, session))
    }
  }
  return output.join('\n')
}

function catalogStream(lines, url, expires, key, session) {
  let pending = ''
  let skipped = 0
  let finished = false
  return new ReadableStream({
    start(controller) { controller.enqueue(encoder.encode('#EXTM3U\n')) },
    async pull(controller) {
      try {
        let chunk = ''
        for (let i = 0; i < 128 || !chunk; i++) {
          const {value:line,done} = await lines.next()
          if (done) {
            finished = true
            controller.enqueue(encoder.encode(chunk + '#IMPERIUM-SKIPPED:' + skipped + '\n'))
            controller.close()
            return
          }
          if (!line) continue
          if (line.startsWith('#')) {
            if (/^#(?:EXTINF|EXTGRP):/i.test(line)) {
              const art = line.match(/\s+tvg-logo="([^"]*)"/i)
              const protectedArt = art ? await catalogArt(art[1],url,{expires},key,session) : ''
              pending += (art ? line.replace(art[0],protectedArt ? ' tvg-logo="' + protectedArt + '"' : '') : line) + '\n'
            }
            if (pending.length > 256 * 1024) pending = ''
            continue
          }
          try {
            const media = mediaDestination(line, url)
            chunk += pending + await sealMedia(media, expires, key, session) + '\n'
          } catch {
            skipped++
          }
          pending = ''
        }
        if (chunk) controller.enqueue(encoder.encode(chunk))
      } catch (error) {
        controller.error(error)
      }
    },
    async cancel() { if (!finished) await lines.return() }
  })
}

async function relayCatalog(request, env, token) {
  const fail = (error,status) => reply({error},status)
  if (request.method !== 'GET') return fail('Método no admitido.',405)
  if (!env.PLAYLIST_KEY) return fail('El acceso con cuenta no está configurado.',503)
  let key
  let target
  try {
    key = await playerKey(env)
    target = await openMedia(token, key, readPlayerSession(request), 'catalog', env)
  } catch {
    return fail('La sesión de la lista venció. Vuelve a iniciar sesión.',403)
  }
  const controller = new AbortController()
  const timer = setTimeout(() => controller.abort(), 20000)
  try {
    const section = new URL(request.url).searchParams.get('seccion')
    if (Object.hasOwn(sections, section)) return await xtreamSection(request,target,key,readPlayerSession(request),section,env)
    const {response,url} = await providerFetch(target.url, {env,signal:controller.signal})
    clearTimeout(timer)
    if (!response.ok) {
      await response.body?.cancel()
      return fail('El proveedor rechazó la descarga de la lista (HTTP ' + response.status + ').',502)
    }
    const lines = playlistLines(response.body)
    let first
    do { first = await lines.next() } while (!first.done && !first.value)
    if (first.done || !/^#EXTM3U\b/i.test(first.value)) {
      await lines.return()
      return fail('El proveedor no devolvió una lista M3U válida.',502)
    }
    return new Response(catalogStream(lines,url,target.expires,key,readPlayerSession(request)), {
      headers:{'Content-Type':'audio/x-mpegurl;charset=utf-8','Cache-Control':'private,no-store'}
    })
  } catch {
    return fail('El proveedor no respondió al descargar la lista. Intenta de nuevo.',502)
  } finally {
    clearTimeout(timer)
  }
}

// Direct routes return only the configured origin and numeric channel ID.
// Never return an authenticated Xtream path, query, redirect or opaque token.
async function directLive(request,env,target,headers){
  const unavailable=()=>new Response(null,{status:204,headers})
  const url=target.url
  const personal=new URL(request.url).searchParams.get('cuenta')==='1'
  const match=url.pathname.match(/^\/live\/(\d{1,12})\.ts$/)
    ||(personal&&url.pathname.match(/^\/live\/[^/]+\/[^/]+\/(\d{1,12})\.ts$/))
  if(request.method!=='GET'||!match||url.search||url.username||url.password)return unavailable()
  if(new URL(request.url).protocol==='https:'&&url.protocol!=='https:')return unavailable()
  if(!await registeredOrigin(env,url.origin))return unavailable()
  try{await verifyPublicHost(url,request.signal)}catch{return unavailable()}
  const account=url.pathname!=='/live/'+match[1]+'.ts'
  return Response.json({base:url.origin,id:match[1],...(account?{account:true}:{})},{headers})
}

async function relayMedia(request, env, token) {
  if (request.method !== 'GET' && request.method !== 'HEAD') return new Response(null, {status:405})
  if (!env.PLAYLIST_KEY) return new Response(null, {status:503})
  const headers = new Headers({'Cache-Control':'private,no-store','X-Content-Type-Options':'nosniff'})
  let target
  let key
  try {
    key = await playerKey(env)
    target = await openMedia(token, key, readPlayerSession(request))
  } catch {
    return new Response('La sesión de video no está disponible.', {status:403,headers})
  }
  const controller = new AbortController()
  const timer = setTimeout(() => controller.abort(), 35000)
  try {
    const mode = new URL(request.url).searchParams.get('formato')
    if(mode==='directo')return await directLive(request,env,target,headers)
    const upstream = new URL(target.url)
    const live = upstream.pathname.match(/^(.*\/live\/[^/]+\/[^/]+\/\d+)(?:\.(?:ts|m3u8))?$/i)
    const shortLive = upstream.pathname.match(/^(\/[^/]+\/[^/]+\/\d+)(?:\.(?:ts|m3u8))?$/i)
    const canonical = live?.[1] || (shortLive && '/live' + shortLive[1])
    if (canonical && ['ts','hls','legacy-ts'].includes(mode) && await registeredOrigin(env,upstream.origin)) {
      upstream.pathname = mode === 'legacy-ts' ? canonical.replace(/\/live\/(?=[^/]+\/[^/]+\/\d+$)/i,'/') : canonical + (mode === 'hls' ? '.m3u8' : '.ts')
    }
    const {response,url} = await providerFetch(upstream, {env,signal:controller.signal,range:request.headers.get('Range'),cdn:true})
    if (!response.ok) {
      await response.body?.cancel()
      const status = [401,403].includes(response.status) ? 424
        : [404,410,416,429].includes(response.status) ? response.status : 502
      headers.set('X-Imperium-Estado',String(response.status))
      return new Response(null, {status,headers})
    }
    const rawType = response.headers.get('Content-Type') || ''
    const isTransport = /^video\/(?:mp2t|mpeg-ts)\b/i.test(rawType) || /\.ts$/i.test(url.pathname)
    if (mode?.endsWith('hls') && isTransport) {
      await response.body?.cancel()
      return new Response(null,{status:415, headers})
    }
    if (/mpegurl/i.test(rawType) || (!isTransport && (mode?.endsWith('hls') || /\.m3u8$/i.test(url.pathname)))) {
      if (mode?.endsWith('ts')) {
        await response.body?.cancel()
        return new Response(null,{status:415,headers})
      }
      const body = await providerText(response)
      if (!/^\s*#EXTM3U\b/i.test(body)) throw new Error('Invalid manifest')
      const playlist = await rewriteManifest(body, url, target.expires, key, readPlayerSession(request))
      headers.set('Content-Type','application/vnd.apple.mpegurl')
      return new Response(request.method === 'HEAD' ? null : playlist,{headers})
    }
    if (/html|xml|javascript|json/i.test(rawType)) {
      await response.body?.cancel()
      return new Response(null, {status:502,headers})
    }
    for (const name of ['Content-Range','Accept-Ranges','Content-Length']) {
      if (response.headers.has(name)) headers.set(name, response.headers.get(name))
    }
    const extension=url.pathname.match(/\.(mp4|m4v|webm|ts|aac|mp3)$/i)?.[1]?.toLowerCase()
    const inferred={mp4:'video/mp4',m4v:'video/mp4',webm:'video/webm',ts:'video/mp2t',aac:'audio/aac',mp3:'audio/mpeg'}[extension]
    headers.set('Content-Type', /^(?:video|audio)\/[\w.+-]+/i.test(rawType) ? rawType.split(';')[0] : inferred || 'application/octet-stream')
    if (request.method === 'HEAD') await response.body?.cancel()
    return new Response(request.method === 'HEAD' ? null : response.body, {status:response.status,headers})
  } catch (error) {
    return new Response('No se pudo abrir la señal del proveedor.', {status:error.relayStatus || (controller.signal.aborted ? 504 : 502),headers})
  } finally {
    clearTimeout(timer)
  }
}

function artType(bytes) {
  if (bytes[0] === 255 && bytes[1] === 216 && bytes[2] === 255) return 'image/jpeg'
  if (bytes[0] === 137 && bytes[1] === 80 && bytes[2] === 78 && bytes[3] === 71 &&
      bytes[4] === 13 && bytes[5] === 10 && bytes[6] === 26 && bytes[7] === 10) return 'image/png'
  const start = new TextDecoder().decode(bytes.subarray(0,12))
  if (/^GIF8[79]a/.test(start)) return 'image/gif'
  if (/^RIFF....WEBP/s.test(start)) return 'image/webp'
  if (/^....ftypavi[fs]/s.test(start)) return 'image/avif'
  return null
}

async function relayArt(request, env, token) {
  if (request.method !== 'GET') return new Response(null,{status:405})
  const signal = AbortSignal.timeout(25000)
  try {
    const target = await openMedia(token,await playerKey(env),readPlayerSession(request),'art')
    const {response} = await providerFetch(target.url,{signal,cdn:true})
    const max = 5000000
    if (!response.ok || !response.body || Number(response.headers.get('Content-Length')) > max) {
      await response.body?.cancel()
      return new Response(null,{status:404})
    }
    const reader = response.body.getReader()
    const parts = []
    let size = 0
    try {
      while (size < 12) {
        const {value,done} = await reader.read()
        if (done) break
        size += value.byteLength
        if (size > max) return new Response(null,{status:404})
        parts.push(value)
      }
      const sample = new Uint8Array(size)
      let offset = 0
      for (const chunk of parts) { sample.set(chunk,offset); offset += chunk.length }
      const type = artType(sample)
      if (!type) return new Response(null,{status:404})
      while (true) {
        const {value,done} = await reader.read()
        if (done) break
        size += value.byteLength
        if (size > max) return new Response(null,{status:404})
        parts.push(value)
      }
      return new Response(new Blob(parts),{headers:{'Content-Type':type,'Cache-Control':'private,max-age=300','X-Content-Type-Options':'nosniff'}})
    } finally {
      await reader.cancel().catch(()=>{})
      reader.releaseLock()
    }
  } catch { return new Response(null,{status:404}) }
}


const sections = {
  live: ['get_live_categories','get_live_streams','live'],
  movie: ['get_vod_categories','get_vod_streams','movie'],
  series: ['get_series_categories','get_series','series']
}

function apiLink(source, action, extra = {}) {
  const url = allowedUpstream(source)
  url.pathname = url.pathname.replace(/\/get\.php$/i,'/player_api.php')
  const params = new URLSearchParams()
  for (const field of ['username','password']) params.set(field,url.searchParams.get(field) || '')
  url.search = new URLSearchParams({...Object.fromEntries(params),action,...extra}).toString()
  return url
}

function itemLink(source, section, id, extension) {
  if (!/^\d+$/.test(String(id))) throw new Error('Identificador de video inválido.')
  const url = allowedUpstream(source)
  const user = encodeURIComponent(url.searchParams.get('username') || '')
  const pass = encodeURIComponent(url.searchParams.get('password') || '')
  const ext = /^[a-z0-9]{1,8}$/i.test(extension || '') ? extension : 'mp4'
  url.pathname = url.pathname.replace(/\/(?:get|player_api)\.php$/i,'') + '/' + section + '/' + user + '/' + pass + '/' + id + '.' + ext
  url.search = ''
  return url
}

async function fetchCatalogApi(url,env) {
  const control = new AbortController()
  const timer = setTimeout(()=>control.abort(),20000)
  try {
    const {response} = await providerFetch(url,{env,signal:control.signal})
    if (!response.ok) {
      await response.body?.cancel()
      throw new Error('El proveedor rechazó la API (HTTP ' + response.status + ').')
    }
    return response
  } finally { clearTimeout(timer) }
}

// Read one element at a time from large Xtream JSON arrays.
async function* jsonArray(body) {
  for await (const chunk of jsonChunks(body)) {
    for (const object of chunk) yield object
  }
}

async function* jsonChunks(body) {
  if (!body) throw new Error('Catálogo vacío.')
  const reader = body.getReader()
  const decoder = new TextDecoder()
  let started = false, closed = false, depth = 0, quoted = false, escaped = false
  let item = ''
  try {
    for (;;) {
      let timer
      const {done,value} = await Promise.race([reader.read(),new Promise((_,reject)=>{
        timer=setTimeout(()=>reject(new Error('El catálogo dejó de responder.')),45000)
      })]).finally(()=>clearTimeout(timer))
      const text = done ? decoder.decode() : decoder.decode(value,{stream:true})
      const rows = []
      for (const ch of text) {
        if (!started) {
          if (/\s/.test(ch)) continue
          if (ch !== '[') throw new Error('La API no devolvió un catálogo.')
          started = true
        } else if (!depth) {
          if (/\s|,/.test(ch)) continue
          if (ch === ']') { closed = true; break }
          if (ch !== '{') throw new Error('Entrada de catálogo inválida.')
          depth = 1
          item = ch
        } else {
          item += ch
          if (item.length > 512 * 1024) throw new Error('Entrada de catálogo demasiado grande.')
          if (escaped) escaped = false
          else if (quoted && ch === '\\') escaped = true
          else if (ch === '"') quoted = !quoted
          else if (!quoted && ch === '{') depth++
          else if (!quoted && ch === '}') {
            if (--depth === 0) { rows.push(JSON.parse(item)); item = '' }
          }
        }
      }
      if (rows.length) yield rows
      if (closed) return
      if (done) throw new Error('El catálogo quedó incompleto.')
    }
  } finally {
    await reader.cancel().catch(()=>{})
    reader.releaseLock()
  }
}

function playlistAttribute(value) {
  return String(value || '').replace(/[\r\n"]/g,' ').trim()
}

function suppliedMedia(value, base) {
  if (typeof value !== 'string' || !value.trim()) return null
  try { return mediaDestination(value, base) } catch { return null }
}

async function catalogArt(value, base, target, key, session) {
  if (!value || typeof value !== 'string') return ''
  try {
    const url = mediaDestination(value, base)
    if (url.hostname === 'image.tmdb.org') url.protocol = 'https:'
    return await sealMedia(url, target.expires, key, session, 'art')
  } catch { return '' }
}

async function xtreamSection(request, target, key, session, section, env) {
  const [categoryAction, contentAction, path] = sections[section]
  const categories = new Map()
  try {
    const lookup = await fetchCatalogApi(apiLink(target.url,categoryAction),env)
    for await (const row of jsonArray(lookup.body)) categories.set(String(row.category_id),row.category_name)
  } catch {
    // Titles remain visible even if the provider omits category metadata.
  }
  const response = await fetchCatalogApi(apiLink(target.url,contentAction),env)
  const rows = jsonArray(response.body)
  const initial = await rows.next()
  let pending = initial
  const stream = new ReadableStream({
    start(controller) { controller.enqueue(encoder.encode('#EXTM3U\n')) },
    async pull(controller) {
      try {
        let output = ''
        for (let n = 0; n < 64 || !output; n++) {
          const result = pending || await rows.next()
          pending = null
          if (result.done) {
            if (output) controller.enqueue(encoder.encode(output))
            controller.close()
            return
          }
          const row = result.value
          const id = section === 'series' ? row.series_id : row.stream_id
          if (!/^\d+$/.test(String(id))) continue
          const title = playlistAttribute(row.name || row.title || 'Sin título')
          const group = playlistAttribute(categories.get(String(row.category_id)) || 'Sin categoría')
          const poster = await catalogArt(row.cover || row.cover_big || row.stream_icon || row.movie_image || row.backdrop_path?.[0],target.url,target,key,session)
          const destination = section === 'series'
            ? apiLink(target.url,'get_series_info',{series_id:String(id)})
            : suppliedMedia(row.direct_source,target.url) || itemLink(target.url,path,id,section === 'live' ? 'ts' : row.container_extension)
          const link = await sealMedia(destination,target.expires,key,session,section === 'series' ? 'episodes' : 'media')
          output += '#EXTINF:-1 imperium-kind="' + section + '" group-title="' + group + '"' +
            (poster ? ' tvg-logo="' + poster + '"' : '') + ',' + title + '\n' + link + '\n'
        }
        controller.enqueue(encoder.encode(output))
      } catch (error) { controller.error(error) }
    },
    async cancel() { await rows.return() }
  })
  return new Response(stream,{headers:{'Content-Type':'audio/x-mpegurl;charset=utf-8','Cache-Control':'private,no-store'}})
}

async function relayEpisodes(request, env, token) {
  if (request.method !== 'GET') return reply({error:'Método no admitido.'},405)
  const session = readPlayerSession(request)
  let key, target
  try {
    key = await playerKey(env)
    target = await openMedia(token,key,session,'episodes',env)
  } catch { return reply({error:'La sesión de la serie venció.'},403) }
  try {
    const data = JSON.parse(await providerText(await fetchCatalogApi(target.url,env)))
    const episodes = []
    for (const [season, rows] of Object.entries(data.episodes || {})) {
      if (!Array.isArray(rows)) continue
      for (const [index,row] of rows.entries()) {
        if (!/^\d+$/.test(String(row.id))) continue
        const link = suppliedMedia(row.direct_source,target.url) || itemLink(target.url,'series',row.id,row.container_extension)
        episodes.push({season:Number(row.season || season),episode:Number(row.episode_num || index+1),
          name:playlistAttribute(row.title),url:await sealMedia(link,target.expires,key,session)})
      }
    }
    const rawTrailer=String(data.info?.youtube_trailer||'').trim()
    let trailer=/^[A-Za-z0-9_-]{11}$/.test(rawTrailer)?rawTrailer:''
    if(!trailer)try{
      const video=new URL(rawTrailer)
      const host=video.hostname
      const id=host==='youtu.be'?video.pathname.split('/')[1]:['youtube.com','www.youtube.com','m.youtube.com'].includes(host)?video.searchParams.get('v'):''
      if(/^[A-Za-z0-9_-]{11}$/.test(id||''))trailer=id
    }catch{}
    return reply({episodes,trailer})
  } catch { return reply({error:'No se pudieron cargar los episodios del proveedor.'},502) }
}


const PLAYER_PAGE="<!doctype html>\n<html lang=\"es\">\n<head>\n<meta charset=\"utf-8\">\n<meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">\n<meta name=\"referrer\" content=\"no-referrer\">\n<link rel=\"icon\" type=\"image/png\" href=\"/reproductor/imperium-favicon.png\">\n<title>Imperium TVHD · Reproductor web</title>\n<link rel=\"stylesheet\" href=\"/reproductor/player.css?v=13\">\n<script src=\"/reproductor/hls.min.js\" defer></script>\n<script src=\"/reproductor/mpegts.js?v=1.8.0\" defer></script>\n<script src=\"/reproductor/lines.js?v=5\" defer></script>\n<script src=\"/reproductor/player.js?v=18\" defer></script>\n</head>\n<body>\n<header class=\"top\">\n  <button class=\"brand\" type=\"button\" id=\"home-link\" aria-label=\"Inicio de Imperium TVHD\">\n    <img src=\"/reproductor/imperium-logo.png\" alt=\"Imperium TVHD\" width=\"112\" height=\"63\">\n  </button>\n  <nav id=\"tabs\" aria-label=\"Secciones\" hidden>\n    <button type=\"button\" data-view=\"home\">Inicio</button>\n    <button type=\"button\" data-view=\"live\">En vivo</button>\n    <button type=\"button\" data-view=\"movie\">Películas</button>\n    <button type=\"button\" data-view=\"series\">Series</button>\n  </nav>\n  <div class=\"top-actions\">\n    <a class=\"download\" href=\"https://panel.imperiumtvhd.com/vs_vps.apk\">Descargar APK</a>\n    <button id=\"clear\" type=\"button\" hidden>Salir</button>\n  </div>\n</header>\n<main>\n  <section id=\"sources\" aria-labelledby=\"source-title\">\n    <img class=\"hero-mark\" src=\"/reproductor/imperium-logo.png\" alt=\"Imperium TVHD\" width=\"186\" height=\"105\">\n    <h1 id=\"source-title\">Inicia sesión</h1>\n    <p class=\"muted\">Usa tu cuenta de Imperium TVHD para abrir tus canales, películas y series.</p>\n    <form id=\"account-form\" method=\"post\" action=\"/reproductor/acceso\">\n      <label>Servicio<select id=\"provider\" disabled><option value=\"\">Consultando servicios…</option></select></label>\n      <label>Usuario<input id=\"username\" name=\"username\" autocomplete=\"username\" maxlength=\"256\" required></label>\n      <label>Contraseña<input id=\"password\" name=\"password\" type=\"password\" autocomplete=\"current-password\" maxlength=\"512\" required></label>\n      <label>TV en vivo<select id=\"live-route\">\n        <option value=\"relay\">Servidor de Imperium</option>\n        <option value=\"direct\">Directa para señales públicas con respaldo de Imperium</option>\n        <option value=\"personal\">Directa con mi cuenta y respaldo de Imperium</option>\n      </select></label>\n      <small id=\"route-warning\" hidden>Solo en dispositivos personales. La URL de vídeo incluirá tu usuario y contraseña. Con HTTP viajan sin cifrar. El proveedor verá tu IP.</small>\n      <button class=\"primary\">Iniciar sesión</button>\n    </form>\n  </section>\n  <button id=\"cancel-load\" type=\"button\" hidden>Cancelar carga</button>\n  <p id=\"status\" class=\"status\" role=\"status\" aria-live=\"polite\" hidden></p>\n\n  <section id=\"dashboard\" aria-label=\"Inicio de Imperium TVHD\" hidden>\n    <img class=\"hero-mark\" src=\"/reproductor/imperium-logo.png\" alt=\"Imperium TVHD\" width=\"226\" height=\"127\">\n    <div class=\"tiles\">\n      <button class=\"tile live-tile\" type=\"button\" data-view=\"live\"><span aria-hidden=\"true\">▣</span>En vivo<strong id=\"count-live\"></strong></button>\n      <button class=\"tile\" type=\"button\" data-view=\"movie\"><span aria-hidden=\"true\">▷</span>Películas<strong id=\"count-movie\"></strong></button>\n      <button class=\"tile\" type=\"button\" data-view=\"series\"><span aria-hidden=\"true\">▤</span>Series<strong id=\"count-series\"></strong></button>\n    </div>\n  </section>\n\n  <section id=\"workspace\" aria-label=\"Reproductor y catálogo\" hidden>\n    <aside id=\"categories\" class=\"panel\" aria-labelledby=\"categories-title\">\n      <h2 id=\"categories-title\">Categorías</h2>\n      <select id=\"group\" aria-label=\"Categoría\" hidden></select>\n      <div id=\"group-links\"></div>\n    </aside>\n    <section class=\"catalog panel\" aria-labelledby=\"catalog-title\">\n      <div class=\"panel-title\"><h2 id=\"catalog-title\">En vivo</h2><span id=\"results\" class=\"muted\"></span></div>\n      <input type=\"search\" id=\"query\" aria-label=\"Buscar en la categoría\" placeholder=\"Buscar en la categoría\">\n      <select id=\"kind\" hidden><option value=\"live\">En vivo</option><option value=\"movie\">Películas</option><option value=\"series\">Series</option></select>\n      <ul id=\"entries\"></ul>\n      <div class=\"page-actions\">\n        <button type=\"button\" id=\"previous\" hidden>Anterior</button>\n        <button type=\"button\" id=\"more\" hidden>Siguiente</button>\n      </div>\n    </section>\n    <section class=\"screen panel\" aria-labelledby=\"now\">\n      <div id=\"watch-frame\" class=\"watch-frame\">\n        <video id=\"video\" controls playsinline preload=\"none\" disablepictureinpicture aria-label=\"Reproductor de video\"></video>\n        <div id=\"web-tracks\" class=\"web-tracks\" hidden>\n          <label>Audio <select id=\"web-audio\"></select></label>\n          <label>Subtítulos <select id=\"web-subtitles\"></select></label>\n        </div>\n        <button id=\"restore-screen\" type=\"button\" hidden>Volver al catálogo</button>\n      </div>\n      <div class=\"now-playing\">\n        <h2 id=\"now\">Selecciona un canal</h2>\n        <p id=\"playing-group\" class=\"muted\"></p>\n        <div class=\"playback-actions\">\n          <button type=\"button\" id=\"expand\" disabled>Pantalla completa</button>\n          <button type=\"button\" id=\"retry\" hidden>Reintentar</button>\n          <button type=\"button\" id=\"stop\" disabled>Detener</button>\n        </div>\n        <div id=\"episodes\" hidden></div>\n      </div>\n    </section>\n  </section>\n</main>\n</body>\n</html>\n\n"
async function pushDNS(env){
 const rows=(await env.DB.prepare("SELECT id,data FROM panel_records WHERE kind='dns' ORDER BY rowid").all()).results
 const config=rows.map(({id,data})=>{
 const {name,url,loginPrefix}=JSON.parse(data)
 if(!validDNS(url)||!name.trim())throw Error('Revisa el nombre y la URL del servidor.')
 return {id,loginPrefix:loginPrefix||'',name:name.trim(),url:url.trim().replace(/\/+$/,'')}
 })
 return bridge(env,{op:'dns',config})
}
async function bridge(env,body){
 if(!env.PAIR_SECRET)throw Error('Falta configurar la conexión al servidor.')
 const r=await (env.PAIR_FETCH||fetch)(env.PAIR_ENDPOINT||'https://pair.imperiumtvhd.com/pair',{method:'POST',redirect:'manual',signal:AbortSignal.timeout(body.op==='demoInventory'?23000:body.op==='demoStatus'?11000:8000),headers:{'Content-Type':'application/json','X-Imperium':env.PAIR_SECRET},body:JSON.stringify(body)})
 if(!r.ok)throw Error('Servidor de equipos no disponible ('+r.status+').')
 const j=await r.json()
 if(j.error&&body.op!=='services')throw Error(j.error)
 return j
}
async function assign(env,client,user,op,proof){
 if(!user.secret)throw Error('Guarda la contraseña del usuario antes de vincular.')
 const enc=new TextEncoder(),bytes=text=>Uint8Array.from(atob(text),c=>c.charCodeAt(0))
 const key=await crypto.subtle.importKey('raw',await crypto.subtle.digest('SHA-256',enc.encode(env.PLAYLIST_KEY)),'AES-GCM',false,['decrypt'])
 const password=new TextDecoder().decode(await crypto.subtle.decrypt({name:'AES-GCM',iv:new Uint8Array(user.secret.iv),additionalData:enc.encode(client)},key,bytes(user.secret.value)))
 const base=user.direct||JSON.parse((await env.DB.prepare("SELECT data FROM panel_records WHERE id=? AND kind='dns'").bind(user.dns).first())?.data||'{}').url
 if(!validDNS(base))throw Error('Revisa la dirección del servidor.')
 const url=base.replace(/\/+$/,'')+'/get.php?username='+encodeURIComponent(user.username)+'&password='+encodeURIComponent(password)+'&type=m3u_plus&output=ts'
 const expires=Date.parse(user.until+'Z')
 if(op==='live'){
 if(expires<=Date.now())throw Error('Renueva el vencimiento antes de activar.')
 if(user.from&&Date.parse(user.from+'T00:00:00Z')>Date.now())throw Error('La fecha de inicio del servicio aún no ha llegado.')
 }
 return bridge(env,{op,mac:user.mac,proof,client,expires,starts:user.from?Date.parse(user.from+'T00:00:00Z'):0,playlist:{id:'panel-'+client,name:user.name,type:'xc',url,is_protected:String(user.protect)}})
}
async function settingsForTV(env,data){
 const config=Object.fromEntries(['sport','agenda','tvTheme','loginTheme','message','subject','title','welcome','url','version'].map(k=>[k,data[k]]))
 config.hours=24
 if(data.demoPlaylistSecret){
  const enc=new TextEncoder(),dec=new TextDecoder(),secret=data.demoPlaylistSecret
  const key=await crypto.subtle.importKey('raw',await crypto.subtle.digest('SHA-256',enc.encode(env.PLAYLIST_KEY)),'AES-GCM',false,['decrypt'])
  config.demoPlaylist=dec.decode(await crypto.subtle.decrypt({name:'AES-GCM',iv:new Uint8Array(secret.iv),additionalData:enc.encode('demoPlaylist')},key,Uint8Array.from(atob(secret.value),c=>c.charCodeAt(0))))
 }else config.demoPlaylist=''
 return config
}
async function syncPanelSettings(env,data,stored=JSON.stringify(data)){
 const config=await settingsForTV(env,data)
 const expected=Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',new TextEncoder().encode(config.demoPlaylist))),b=>b.toString(16).padStart(2,'0')).join('')
 const receipt=await bridge(env,{op:'settings',config})
 if(receipt.demoRevision!==expected)throw Error('La TV todavía no confirmó la lista enviada.')
 await env.DB.prepare("UPDATE panel_records SET data=json_set(data,'$.tvSyncPending',json('false'),'$.tvSyncedAt',?) WHERE id='settings' AND data=?").bind(new Date().toISOString(),stored).run()
}
async function retrySettings(env){
 for(const delay of [1000,3000]){
  await new Promise(resolve=>setTimeout(resolve,delay))
  const record=await env.DB.prepare("SELECT data FROM panel_records WHERE id='settings'").first()
  const latest=JSON.parse(record?.data||'{}')
  if(!latest.tvSyncPending)return
  try{await syncPanelSettings(env,latest,record.data);return}catch{}
 }
}
const page="<!doctype html><html lang=\"es\"><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><link rel=\"icon\" type=\"image/png\" href=\"/reproductor/imperium-favicon.png\"><title>Imperium TVHD · Administración</title>\n<style>\n*{box-sizing:border-box}body{margin:0;color:#f2f3f5;background:#101216;font:16px system-ui;--gold:#ebc277;--blue:#286fba}aside{width:242px;background:#191c22;height:100vh;overflow:auto;position:fixed;border-right:1px solid #333740;padding:14px}img{width:155px;display:block;margin:auto;border-radius:10px}main{margin-left:242px;padding:32px 3vw}button,input,select,a{color:inherit;border:1px solid #393e49;background:#212631;border-radius:8px;padding:11px 14px;font:inherit;text-decoration:none}button,a{cursor:pointer}button:hover,a:hover{border-color:var(--gold)}nav button{display:block;width:100%;border-color:transparent;text-align:left;margin:3px 0;background:none;font-size:15px;color:#c5cad4}nav b{display:inline-block;width:28px;color:var(--gold)}nav .active{background:#3c3325;color:#ffda92;border-color:#6d5633}nav small{display:block;margin:22px 12px 7px;font-size:12px;text-transform:uppercase;letter-spacing:1.6px}.bar,.line,section{display:flex;gap:12px;align-items:center;flex-wrap:wrap}.bar{justify-content:space-between}h1{font-size:29px;margin:10px 0}h2{font-size:20px}small,p,label{color:#b6becb;line-height:1.55}small{display:block;font-size:14px}label{font-size:15px}input,select{width:100%;margin:6px 0 15px;background:#10131a}article,section form,dialog,.card{background:#1b1f26;border:1px solid #323843;border-radius:14px;padding:20px;margin:16px 0;color:inherit}section form,.card{flex:1;min-width:200px}.card strong{font-size:29px;display:block;margin-top:6px}.gold,form button[type=submit]{background:var(--gold);color:#21180b;font-weight:600}.blue{background:var(--blue)}.red{color:#ff958a;background:#402628}table{border-collapse:collapse;width:100%;white-space:nowrap;font-size:15px}td,th{text-align:left;padding:15px 12px;border-bottom:1px solid #343946}th{background:#242932;color:#cbd0da;font-size:14px}td button,.line button{font-size:14px;padding:8px 11px;margin-right:6px}td small{margin-top:5px}code{display:block;color:var(--gold);font-size:17px}.line{padding:12px 0;border-top:1px solid #343946}.line div{margin-right:auto}dialog{margin:auto;width:510px;max-width:94vw}dialog::backdrop{background:#000b}#search{max-width:420px}#menu{display:none}output{display:block;color:#91e1bd;margin:10px 0}#stats{display:grid;grid-template-columns:repeat(3,1fr);gap:14px}.card{min-width:0}.card:first-child strong{color:var(--gold)}.card:nth-child(2) strong{color:#76dab6}.card:last-child strong{color:#8dbfee}#preview{background:black;padding:30px;text-align:center;border-radius:10px;margin-bottom:20px}#preview img{max-width:100%}aside img{margin-top:6px}#status{color:#efc782}a{display:inline-block}#pages{margin-top:14px}#pages button{margin:3px}.light{filter:brightness(1.18)}@media(max-width:930px){aside{display:none;z-index:3;box-shadow:0 0 0 100vw #0009}aside.open{display:block}main{margin:0;padding:16px}#menu{display:block}.card{padding:11px}#stats{gap:6px}article{padding:12px}h1{font-size:23px}}\ndialog.mac{width:740px;max-height:94dvh;padding:22px 26px}dialog h2{margin:0 0 12px}.extract{padding:15px;background:#10151d;border-radius:12px;margin:10px 0 18px;border:1px solid #344052}.extract label{color:var(--gold);font-weight:650}.pair{display:flex;align-items:stretch;gap:0;margin:6px 0 9px}.pair input{margin:0;min-width:0;border-radius:8px 0 0 8px}.pair button{border-radius:0 8px 8px 0}#extract{background:#087964;font-weight:650}#closeForm{font-size:22px;padding:2px 10px;margin-bottom:12px}.formgrid{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr);gap:0 18px}.wide{grid-column:1/-1}.formgrid label{min-width:0}dialog input,dialog select{background:#292f39;color:#fff}dialog input::placeholder{color:#aab3c3}dialog button.blue[type=submit]{background:#216eb9;color:white}@media(max-width:610px){.formgrid{display:block}dialog.mac{padding:15px}.extract{padding:10px}}\n.demo-form fieldset{margin:.7rem 0 1rem;padding:0;border:0;min-width:0}.demo-form [hidden]{display:none!important}\n.demo-actions{justify-content:flex-start;gap:.8rem;flex-wrap:wrap}.demo-actions output{color:#f7d58a}.demo-actions output[data-error]{color:#ffaaa3}.demo-list-status small{display:block;margin:.4rem 0}\n.panel-links{display:flex;flex-wrap:wrap;gap:10px}\n.panel-links a{display:inline-flex;align-items:center;justify-content:center;white-space:nowrap}\n.panel-links .web-link{color:var(--gold);border-color:var(--gold);font-weight:600}\n.panel-links .web-link:hover{background:#372c1b}\n.panel-links a:focus-visible{outline:3px solid white;outline-offset:3px}\n@media(max-width:500px){.panel-links{width:100%}.panel-links a{flex:1;padding:10px 6px;font-size:14px}}\n</style>\n<style>\n.dash-metrics,.dash-grid{display:grid;gap:1rem;margin-bottom:1rem}\n.dash-metrics{grid-template-columns:repeat(auto-fit,minmax(155px,1fr))}\n.dash-grid{grid-template-columns:repeat(auto-fit,minmax(min(100%,360px),1fr))}\n.dash-metrics article,.dash-grid article{margin:0}\n.dash-metrics small,.dash-grid small{color:#adbacb}\n.dash-metrics strong{display:block;font-size:2.1rem;line-height:1.25;font-variant-numeric:tabular-nums;color:#f7d98f}\n.dash-grid h2{margin:0 0 1rem}\n.dash-split{display:grid;grid-template-columns:auto 1fr;align-items:center;gap:1.2rem}\n.dash-ring{display:grid;place-items:center;border-radius:50%;width:98px;aspect-ratio:1;background:conic-gradient(#70cea7 0 var(--active),#ed8981 var(--active) var(--expired),#be954c var(--expired) 100%)}\n.dash-ring strong{display:grid;place-items:center;width:72%;aspect-ratio:1;border-radius:50%;background:#191d26;font-size:1.35rem}\n.dash-row{display:grid;grid-template-columns:minmax(90px,1.2fr) minmax(45px,1fr) auto;align-items:center;gap:.55rem;margin:.58rem 0;font-size:.87rem}\n.dash-row span{overflow-wrap:anywhere}\n.dash-track{height:7px;border-radius:9px;overflow:hidden;background:#344051}\n.dash-track i{display:block;width:var(--value);height:100%;border-radius:inherit}.dash-track .active{background:#70cea7}.dash-track .expired{background:#ed8981}.dash-track .scheduled{background:#e2bc71}\n.dash-content{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:.65rem;margin:0 0 1rem}.dash-content div{border-top:1px solid #475367;padding-top:.55rem}.dash-content dd{margin:.25rem 0 0;font-size:1.45rem;font-weight:700;color:#f7d98f}\n#dash-demo{margin-top:.75rem}.demo-account{border:1px solid #3a4353;padding:1rem;margin:0 0 1rem;border-radius:12px}.demo-account legend{color:#f6cb79}\n@media(max-width:450px){.dash-split{grid-template-columns:1fr}.dash-ring{width:78px}.dash-row{grid-template-columns:minmax(90px,1fr) minmax(38px,.9fr) auto}}\n</style>\n<aside><img src=\"/reproductor/imperium-logo.png\" alt=\"Imperium TVHD\"><nav></nav></aside>\n<main><header class=\"bar\"><button id=\"menu\">☰ Menú</button><small>Imperium TVHD &nbsp; / &nbsp; Panel de pruebas</small><div class=\"panel-links\"><a class=\"web-link\" href=\"http://webplayer.imperiumtvhd.com/reproductor/\" target=\"_blank\" rel=\"noopener noreferrer\">▶ Web Player</a><a href=\"https://panel.imperiumtvhd.com/vs_vps.apk\" class=\"gold\">↓ Descargar APK</a></div></header><p id=\"status\"></p><div class=\"bar\"><h1></h1><div id=\"tools\"></div></div>\n<div id=\"content\"></div><div id=\"trials\" hidden><p>Este código vincula el navegador. Para Android usa Activar TV.</p>\n<section><form id=\"create\"><h2>1. Crear código</h2><label>Nombre de prueba<input name=\"name\" value=\"Sala TV\" required maxlength=\"48\"></label><label>Duración<select name=\"hours\"><option value=\"24\">24 horas</option><option value=\"168\">7 días</option><option value=\"1\">1 hora</option></select></label><button>Generar código</button></form>\n<form id=\"activate\"><h2>2. Vincular navegador</h2><label>Código de prueba<input name=\"code\" placeholder=\"Código de 12 caracteres\" required maxlength=\"12\" autocomplete=\"off\"></label><small id=\"device\"></small><output id=\"result\" aria-live=\"polite\"></output><button>Activar prueba</button></form></section>\n<article><h2>Equipos y códigos</h2><div id=\"list\">Cargando…</div></article>\n</div></main><dialog><form id=\"editor\"></form></dialog>\n<script>\nconst $=s=>document.querySelector(s),random=()=>Array.from(crypto.getRandomValues(new Uint8Array(6)),n=>n.toString(16).padStart(2,'0')).join('').toUpperCase()\nlet device=random()\ntry{device=localStorage.imperiumDevice||device;localStorage.imperiumDevice=device}catch{}\n$('#device').textContent='Este navegador · '+device\nasync function api(body){const r=await fetch('/trial',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(body)});if(!r.ok)throw Error('No se pudo conectar al panel.');return r.json()}\nasync function run(action,code,extra={}){\n try{\n let r=await api({action,code,device,...extra})\n $('#result').textContent=r.message||''\n if(r.code)$('[name=code]').value=r.code\n const list=$('#list');list.replaceChildren()\n if(!r.rows.length)list.textContent='Todavía no hay códigos. Genera el primero arriba.'\n for(const x of r.rows){\n const row=document.createElement('div');row.className='line'\n const info=document.createElement('div');info.textContent=x.name;row.append(info)\n const c=document.createElement('code');c.textContent=x.code;info.append(c)\n const s=document.createElement('small');s.textContent=(x.expires<=Date.now()?'Vencido':!x.enabled?'Suspendido':x.device?'Activo · '+x.device:'Disponible')+' · Hasta '+new Date(x.expires).toLocaleString();info.append(s)\n function button(label,fn){const b=document.createElement('button');b.textContent=label;b.onclick=fn;row.append(b)}\n if(!x.device)button('Usar código',()=>{$('[name=code]').value=x.code;$('[name=code]').focus()})\n button(x.enabled?'Suspender':'Reanudar',()=>run('toggle',x.code))\n button('Eliminar',()=>{if(confirm('¿Eliminar este código?'))run('delete',x.code)})\n list.append(row)\n }\n }catch(e){$('#result').textContent=e.message}\n}\n$('#create').onsubmit=e=>{e.preventDefault();run('create','',Object.fromEntries(new FormData(e.target)))}\n$('#activate').onsubmit=e=>{e.preventDefault();run('activate',$('[name=code]').value.trim().toUpperCase())}\nrun('list')\nconst esc=x=>String(x??'').replace(/[&<>\"']/g,c=>'&#'+c.charCodeAt(0)+';')\nconst groups=['Equipos','Reproductor','Sistema']\nconst names=['Usuarios MAC','Servidores DNS','Códigos de activación','Vencimientos','Configurar demo','Notificaciones','Longitud MAC','Temas','Inicio de sesión','Anuncios','Deportes','TMDB','Actualización remota','Configuración','Versiones de la app','Activar TV','Diseño automático','Marcos de anuncios','Anuncios de menú','Ligas','Clasificaciones','Licencia','Cuenta del panel','Actividad']\nconst icons='▦ ◎ ⚿ ◷ ◴ ◉ # ◇ ◫ ▣ ⚽ ▤ ↻ ⚙ ↓ ▣ ▤ ▥ ◈ ⚽ ☷ ⚿ ◎ ▥'.split(' ')\nconst specs={5:{subject:'Título del aviso',message:'Mensaje del panel'},6:{length:'Cantidad de caracteres hexadecimales|number'},7:{tvTheme:'Tema del reproductor|select'},8:{loginTheme:'Tema de inicio|select',title:'Título de bienvenida',welcome:'Mensaje de inicio'},9:{adsMode:'Modo de anuncios|select',ad:'Banner HTTPS|url',link:'Destino del anuncio|url'},10:{sport:'Título de la sección',agenda:'Eventos y horarios para la TV',schedule:'Guía deportiva|url'},11:{tmdbKey:'Clave de API TMDB|password',lang:'Idioma de las películas',region:'Región'},12:{version:'Versión ofrecida',url:'Enlace de actualización|url'},16:{autoLayout:'Distribución automática|select'},17:{frame:'Marco|select'},21:{license:'Clave de licencia|password'},13:{brand:'Nombre del panel',limit:'Filas por página|number',support:'Enlace de soporte|url'}}\nlet tab=location.pathname==='/configurar-demo'?4:location.pathname==='/activar'?15:location.pathname==='/descarga'?14:location.pathname==='/usuarios'?0:23,prefs={},users=[],servers=[],page=0\nconst host=$('#content'),editor=$('#editor'),dialog=$('dialog')\nconst date=hours=>new Date(Date.now()+hours*3600000).toISOString().slice(0,16)\nconst fields=(spec,obj)=>Object.entries(spec).map(([k,v])=>{\n const [label,type='text']=v.split('|')\n const counts={tvTheme:17,loginTheme:3,autoLayout:14,frame:6}\n const options=counts[k]?Array.from({length:counts[k]},(_,i)=>[(k.includes('Theme')?'theme_':'layout_')+i,(k.includes('Theme')?'Tema ':'Diseño ')+(i+1)]):k==='demoClear'?[['0','Conservar la lista'],['1','Quitar la lista']]:k==='adsMode'?[['auto','Automático'],['manual','Manual']]:k==='dns'?[['','Sin servidor'],...servers.map(x=>[x.id,x.name])]:[['1','Sí'],['0','No']]\n return '<label>'+label+(type==='select'?'<select name=\"'+k+'\">'+options.map(([val,title])=>'<option value=\"'+esc(val)+'\" '+(val===obj[k]?'selected':'')+'>'+esc(title)+'</option>').join('')+'</select>':'<input name=\"'+k+'\" type=\"'+type+'\" value=\"'+esc(obj[k])+'\" maxlength=\"'+(k==='demoPlaylist'?4096:250)+'\" '+(['name','mac','until','hours','length','limit'].includes(k)?'required ':'')+(type==='number'?'min=\"1\" max=\"'+(k==='length'?32:k==='limit'?100:8760)+'\"':'')+'>')+'</label>'\n}).join('')\nconst deviceNames=new Map([['fire_tv','Fire TV'],['android_tv','Android TV'],['phone','Teléfono'],['tablet','Tableta']])\nlet phase2Enabled=false,profiles=new Map()\nconst deviceName=x=>x.source==='web'?'Web Player':deviceNames.get(x.deviceType||profiles.get(x.mac))||'Sin identificar'\nasync function sync(body={action:'list'}){\n const r=await fetch('/panel',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(body)})\n if(!r.ok)throw Error('No se pudo guardar. Revisa la conexión.')\n const j=await r.json();if(j.error)throw Error(j.error)\n const items=k=>j.rows.filter(x=>x.kind===k).map(x=>({...JSON.parse(x.data),id:x.id}))\n phase2Enabled=j.phase2===true\n profiles=new Map((j.profiles||[]).map(p=>[p.mac,p.device_type]))\n users=items('user');servers=items('dns')\n const signature=x=>JSON.stringify([x.mac,x.username,x.dns])\n const manual=new Map(users.map(u=>[signature(u),u]))\n const logins=items('login').sort((a,b)=>b.lastSeen.localeCompare(a.lastSeen))\n for(const item of logins){\n  if(!servers.some(s=>s.id===item.dns))continue\n  const entry={...item,mac:item.deviceMac,autoLogin:true,name:item.source==='web'?'Web · MAC virtual':'TV · APK'}\n  const original=manual.get(signature(entry))\n  if(original)original.lastSeen=item.lastSeen\n  else users.push(entry)\n }\n prefs={tvTheme:'theme_1',length:12,limit:10,hours:24,color:'#ebc277',brand:'Imperium TVHD',...items('settings')[0]}\n document.body.style.setProperty('--gold','#e6bb64')\n $('#status').textContent=j.warning||''\n $('header small').textContent=prefs.brand+' / Panel de pruebas'\n render()\n return j\n}\nfunction parseM3U(value){\n const u=new URL(value.trim())\n if(!['http:','https:'].includes(u.protocol))throw Error()\n const params=new URLSearchParams()\n u.searchParams.forEach((v,k)=>params.set(k.toLowerCase(),v))\n let username=params.get('username')||decodeURIComponent(u.username),password=params.get('password')||decodeURIComponent(u.password)\n let path=u.pathname.replace(/\\/(get|player_api|xmltv)\\.php$/i,'').replace(/\\/$/,'')\n const m=path.match(/^(.*?)\\/(?:live|movie|series)\\/([^/]+)\\/([^/]+)\\/[^/]+$/i)\n if(m){path=m[1];username=decodeURIComponent(m[2]);password=decodeURIComponent(m[3])}\n if(!username||!password)throw Error()\n return {username,password,url:u.origin+path,host:u.hostname}\n}\nfunction edit(x={}){\n const dns=tab===1,existing=servers.find(s=>s.id===x.dns)\n const vals={from:'',until:'',protect:'1',...x}\n const serverFields=fields({name:'Nombre del servidor',url:'DNS (HTTP o HTTPS)|url'},vals)+`<label>Prefijo exclusivo de usuarios (opcional)<input name=\"loginPrefix\" maxlength=\"64\" placeholder=\"Ej. norte_\" value=\"${esc(x.loginPrefix)}\"></label><small>Solo para nombres que siempre empiezan igual en este proveedor. Distingue mayúsculas. Si no hay un prefijo exclusivo, déjalo vacío.</small><label>User-Agent del Web Player (opcional)<input name=\"webAgent\" maxlength=\"200\" placeholder=\"Imperium TVHD Web\" value=\"${esc(x.webAgent)}\"></label><small>Solo para las solicitudes del catálogo y vídeo desde el VPS. Usa el valor indicado por tu proveedor.</small>`\n const form=`<div class=\"extract\"><label for=\"m3u\">Extractor M3U</label><div class=\"pair\"><input type=\"password\" autocomplete=\"off\" id=\"m3u\" placeholder=\"Pega el enlace M3U\"><button type=\"button\" id=\"extract\">Extraer</button></div><small id=\"feedback\" role=\"status\">El enlace se procesa en este navegador.</small></div>\n <div class=\"formgrid\">\n ${fields({mac:'Dirección MAC',protect:'Proteger esta lista|select'},vals)}\n <label class=\"wide\">Nombre del servidor<input name=\"name\" required maxlength=\"250\" placeholder=\"Ej. Sala principal\" value=\"${esc(x.name)}\"></label>\n <label class=\"wide\">DNS<input type=\"url\" name=\"direct\" list=\"known\" required placeholder=\"https://servidor.com:8443\" value=\"${esc(existing?.url||x.direct)}\"><datalist id=\"known\">${servers.map(s=>'<option value=\"'+esc(s.url)+'\">'+esc(s.name)+'</option>').join('')}</datalist></label>\n <label>Usuario<input name=\"username\" autocomplete=\"off\" required placeholder=\"Usuario de la lista\" value=\"${esc(x.username)}\"></label>\n <label>Contraseña<div class=\"pair\"><input name=\"password\" type=\"password\" autocomplete=\"new-password\" ${x.hasPassword?'':'required'} placeholder=\"${x.hasPassword?'Conservar la actual':'Contraseña'}\"><button type=\"button\" id=\"show\">Ver</button></div></label>\n <label>Inicio del servicio<input name=\"from\" type=\"date\" value=\"${esc(vals.from)}\"></label><label>Vencimiento (UTC)<input name=\"until\" type=\"datetime-local\" required value=\"${esc(vals.until)}\"></label><div class=\"wide pair\"><button type=\"button\" id=\"lookupDates\">Consultar fechas del proveedor</button><small id=\"dateFeedback\" role=\"status\">Las fechas que indique el proveedor se llenan en UTC.</small></div><label class=\"wide\">Clave de la TV para vincular el usuario<input name=\"pairCode\" inputmode=\"numeric\" pattern=\"[0-9]{6}\" maxlength=\"6\" autocomplete=\"off\" placeholder=\"6 cifras junto a la MAC\"><small>En la TV abre Listas. Para vincular este usuario, usa la clave junto a la MAC de ese equipo.</small></label></div>`\n dialog.classList.toggle('mac',!dns)\n editor.innerHTML='<div class=\"bar\"><h2>'+(x.id?'Editar ':'Nuevo ')+(dns?'servidor DNS':'usuario MAC')+'</h2><button type=\"button\" aria-label=\"Cerrar\" id=\"closeForm\">×</button></div>'+(dns?serverFields:form)+'<div class=\"bar\"><button type=\"button\" id=\"cancelForm\">Cancelar</button><button class=\"blue\" type=\"submit\">'+(x.id?'Guardar cambios':'Guardar')+'</button></div>'\n $('#closeForm').onclick=$('#cancelForm').onclick=()=>dialog.close()\n const f=editor.elements\n if(!dns){\n const lookup=$('#lookupDates'), status=$('#dateFeedback')\n const dates=[f.from,f.until], fields=[f.direct,f.username,f.password]\n const filled=new Map()\n let pending=null\n async function loadDates(){\n  pending?.abort()\n  const {value:direct}=f.direct,{value:username}=f.username,{value:password}=f.password\n  if(!direct.trim()||!username.trim()||!password){\n   status.textContent='Escribe el DNS, el usuario y la contraseña para consultar las fechas.'\n   return\n  }\n  const current=new AbortController()\n  pending=current\n  lookup.disabled=true\n  status.textContent='Consultando las fechas del proveedor…'\n  const original=dates.map(field=>field.value)\n  try{\n   const response=await fetch('/panel',{method:'POST',headers:{'Content-Type':'application/json'},signal:current.signal,\n    body:JSON.stringify({action:'accountDates',data:{direct:direct.trim(),username,password}})})\n   if(!response.ok)throw Error('La consulta de fechas no está disponible.')\n   const result=await response.json()\n   if(result.error)throw Error(result.error)\n   if(current.signal.aborted)return\n   dates.forEach((field,index)=>{\n    if(!result[field.name]||field.value!==original[index])return\n    field.value=result[field.name]\n    filled.set(field,field.value)\n   })\n   status.textContent=result.from&&result.until?'El proveedor devolvió la fecha de inicio y vencimiento.'\n    :result.expiryDay?'Fecha de vencimiento indicada: '+result.expiryDay+'. Completa la hora según el proveedor.'\n    :result.from?'El proveedor devolvió la fecha de inicio. No informó un vencimiento con hora válida.'\n    :result.until?'El proveedor devolvió el vencimiento. No informó una fecha de inicio.'\n    :'El proveedor no informó fechas válidas. Puedes ingresarlas manualmente.'\n  }catch(error){\n   if(!current.signal.aborted)status.textContent=error.message\n  }finally{\n   if(pending===current){pending=null;lookup.disabled=false}\n  }\n }\n function accountEdited(){\n  pending?.abort()\n  for(const [field,value] of filled){\n   if(field.value===value)field.value=''\n  }\n  filled.clear()\n }\n fields.forEach(field=>{\n  field.addEventListener('input',accountEdited)\n  field.addEventListener('change',()=>{\n   if(fields.every(input=>input.value.trim()))loadDates()\n  })\n })\n dates.forEach(field=>field.addEventListener('input',()=>filled.delete(field)))\n lookup.onclick=loadDates\n dialog.addEventListener('close',()=>pending?.abort(),{once:true})\n f.mac.placeholder=+prefs.length===12?'AA:BB:CC:DD:EE:FF':prefs.length+' caracteres hexadecimales'\n f.mac.onblur=()=>{const v=f.mac.value.trim().replace(/[:. -]/g,'').toUpperCase();if(/^[A-F0-9]+$/.test(v))f.mac.value=v.match(/.{1,2}/g).join(':')}\n $('#show').onclick=()=>{const show=f.password.type==='password';f.password.type=show?'text':'password';$('#show').textContent=show?'Ocultar':'Ver'}\n $('#extract').onclick=()=>{\n try{\n const p=parseM3U($('#m3u').value)\n accountEdited()\n f.direct.value=p.url;f.username.value=p.username;f.password.value=p.password\n if(!f.namedItem('name').value.trim())f.namedItem('name').value=servers.find(s=>s.url===p.url)?.name||p.host\n $('#m3u').value='';$('#feedback').textContent='DNS, usuario y contraseña extraídos. Revisa la MAC antes de guardar.';f.mac.focus();loadDates()\n }catch{$('#feedback').textContent='Usa un enlace HTTP o HTTPS que incluya usuario y contraseña.'}\n }\n $('#m3u').onkeydown=e=>{if(e.key==='Enter'){e.preventDefault();$('#extract').click()}}\n }\n editor.onsubmit=async e=>{\n e.preventDefault()\n const data=Object.fromEntries(new FormData(editor))\n if(!dns){\n if($('#m3u').value.trim()){alert('Pulsa Extraer o borra el enlace antes de guardar.');return}\n data.dns=servers.find(s=>s.url.replace(/\\/$/,'')===data.direct.replace(/\\/$/,''))?.id||''\n if(data.dns)data.direct=''\n }\n const btn=editor.querySelector('[type=submit]');btn.disabled=true\n try{\n const saved=await sync({action:'save',kind:dns?'dns':'user',id:x.id,data})\n dialog.close()\n if(dns)$('#status').textContent=saved.warning||'DNS guardado y enviado a la TV.'\n else if(saved.tvLink==='active')$('#status').textContent='Usuario vinculado a la TV. En la app, pulsa Recargar o abre Mis listas.'\n else $('#status').textContent=saved.warning||'Usuario guardado. Puedes vincularlo en Activar TV.'\n }catch(err){alert(err.message)}finally{btn.disabled=false}\n }\n dialog.onclose=()=>editor.replaceChildren()\n dialog.showModal()\n}\nfunction draw(){\n const dns=tab===1,filter=$('#search').value.toLowerCase().replace(/[:-]/g,'')\n const all=(dns?servers:users).filter(x=>[x.name,x.username,x.mac,deviceName(x),x.url,x.direct,servers.find(s=>s.id===x.dns)?.url].join(' ').toLowerCase().replace(/[:-]/g,'').includes(filter))\n if(tab===3)all.sort((a,b)=>a.until.localeCompare(b.until))\n const limit=+prefs.limit;page=Math.min(page,Math.max(0,Math.ceil(all.length/limit)-1))\n const rows=$('tbody');rows.replaceChildren()\n for(const x of all.slice(page*limit,(page+1)*limit)){\n const tr=rows.insertRow(),server=servers.find(s=>s.id===x.dns)\n for(const v of (dns?[x.name,x.url,accountStats(users.filter(u=>u.dns===x.id),date(0)).accounts.length]:[x.name,x.mac,deviceName(x),x.username||'—',x.protect==='1'?'Sí':'No',server?.url||x.direct||'—',x.until?x.until.slice(0,10).split('-').reverse().join('/')+' '+x.until.slice(11,16):'Sin vencimiento']))tr.insertCell().textContent=v\n if(!dns)tr.lastChild.style.color=x.until&&x.until<=date(0)?'#ff9388':'#81dfbb'\n const actions=tr.insertCell()\n if(!dns&&x.lastSeen)actions.textContent='Acceso UTC '+x.lastSeen.slice(0,16).replace('T',' ')+' '\n function btn(t,fn,color){const b=document.createElement('button');b.className=color;b.textContent=t;b.onclick=fn;actions.append(b)}\n if(!dns&&x.source!=='web')btn('Agregar lista',()=>edit({mac:x.mac}),'blue')\n if(!dns&&x.autoLogin)continue\n btn('Editar',()=>edit(x),'blue')\n if(!dns)btn('+'+prefs.hours+' h',()=>{const {id,...data}=x;data.until=new Date(Math.max(Date.now(),Date.parse(x.until+'Z'))+prefs.hours*3600000).toISOString().slice(0,16);sync({action:'save',kind:'user',id,data}).catch(e=>alert(e.message))},'blue')\n btn('Eliminar',()=>{if(x.protect==='1')return alert('Desactiva la protección para eliminar este registro.');if(confirm('¿Eliminar '+x.name+'?'))sync({action:'delete',id:x.id}).catch(e=>alert(e.message))},'red')\n }\n $('#pages').textContent=all.length?all.length+' registros   ':'Sin registros. Agrega un servidor DNS o un usuario MAC.'\n for(let i=0;i<Math.ceil(all.length/limit);i++){const b=document.createElement('button');b.textContent=i+1;b.className=page===i?'gold':'';b.onclick=()=>{page=i;draw()};$('#pages').append(b)}\n}\nasync function tv(body){\n const r=await fetch('/panel',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({action:'tv',data:body})})\n if(!r.ok)throw Error('No se pudo comunicar con el servidor Android.')\n const j=await r.json();if(j.error)throw Error(j.error);return j\n}\nasync function showTV(){\n $('#tools').innerHTML='<button class=\"blue\">Actualizar equipos</button>'\n $('#tools button').onclick=()=>sync().catch(e=>alert(e.message))\n host.innerHTML='<article><p>Abre Listas en la TV. Busca la MAC del equipo e introduce su clave de seis cifras para vincularle un usuario. Después pulsa Recargar en la TV y abre En vivo.</p><a href=\"https://panel.imperiumtvhd.com/vs_vps.apk\">Descargar APK</a></article><div id=\"devices\">Consultando equipos…</div>'\n const target=$('#devices')\n try{\n const {rows}=await tv({op:'list'})\n target.textContent=rows.length?'':'Sin conexiones recientes. Abre la app actualizada y pulsa Actualizar equipos.'\n for(const row of rows){\n const assigned=users.filter(u=>!u.autoLogin&&u.mac===row.mac)\n const linked=row.clients||[row.client]\n const observed=users.filter(u=>u.autoLogin&&u.source==='tv'&&u.mac===row.mac)\n const pending=assigned.filter(u=>!linked.includes(u.id)).length\n const box=document.createElement('article')\n const status=pending?pending+' por vincular · '+(assigned.length-pending)+' vinculadas':row.mode==='pending'?(observed.length?'Acceso desde APK':'Pendiente'):row.expires<=Date.now()?'Vencida':row.mode==='demo'?'Demo activa':'Lista activa'\n box.innerHTML='<div class=\"bar\"><code>'+esc(row.mac)+'</code><span>'+esc(deviceName(row))+'</span><strong>'+status+'</strong></div><p>Última conexión · '+new Date(row.seen).toLocaleString()+(row.mode!=='pending'?'<br>Vence · '+new Date(row.expires).toLocaleString():'')+'</p><label>Clave del equipo<input maxlength=\"6\" inputmode=\"numeric\" autocomplete=\"off\" placeholder=\"6 cifras de la TV\"></label><div class=\"bar\"></div>'\n const field=box.querySelector('input'),actions=box.lastElementChild\n function add(label,op,x){\n const b=document.createElement('button');b.textContent=label;b.className=op==='revoke'?'red':'blue';actions.append(b)\n b.onclick=async()=>{\n if(op==='edit'){edit(x);return}\n if(op==='new'){edit({mac:row.mac});editor.elements.pairCode.value=field.value;return}\n if(op!=='revoke'&&!/^[0-9]{6}$/.test(field.value)){field.focus();alert('Escribe la clave que muestra tu equipo.');return}\n if(op==='revoke'&&!confirm('¿Desvincular todas las listas del panel de este equipo?'))return\n b.disabled=true\n try{await tv({op,mac:row.mac,proof:field.value,client:x?.id});await showTV();$('#status').textContent='Cambio registrado. Pulsa Abrir mis listas en la TV.'}catch(e){alert(e.message)}finally{b.disabled=false}\n }\n }\n add('Demo '+prefs.hours+' h','demo')\n for(const x of observed){\n const info=document.createElement('p')\n info.textContent='Acceso desde APK · '+x.username+' · '+(servers.find(s=>s.id===x.dns)?.name||'')+' · Último acceso '+new Date(x.lastSeen).toLocaleString()\n actions.append(info)\n }\n for(const x of assigned){\n const info=document.createElement('p')\n info.textContent=(linked.includes(x.id)?'Vinculada':'Pendiente')+' · '+x.name+' · '+x.username+' · '+(x.direct||servers.find(s=>s.id===x.dns)?.name||'Sin servidor')+' · Vence '+x.until.slice(0,10)\n actions.append(info)\n add('Editar · '+x.name,'edit',x)\n if(!linked.includes(x.id))add('Activar · '+x.name,'live',x)\n }\n add(assigned.length?'Agregar otra lista':'Crear usuario MAC','new')\n if(row.mode!=='pending')add('Desvincular todas las listas del panel','revoke')\n target.append(box)\n }\n }catch(e){target.textContent=e.message}\n}\nfunction extraView(){\n const key=tab===18?'banners':tab===19?'leagues':'standings'\n const ads=key==='banners'\n const rows=prefs[key]||[]\n host.innerHTML='<article><form id=\"extra\">'+fields(ads?{name:'Título',url:'Imagen del anuncio|url',target:'Destino|url'}:{name:'Nombre de la liga',leagueId:'Identificador de la liga',url:'Enlace de consulta|url'}, {})+'<button type=\"submit\">Agregar</button></form></article><article id=\"records\"></article><p>Catálogo del panel. Falta conectar la visualización en el reproductor.</p>'\n async function save(items){try{await sync({action:'save',kind:'settings',data:{...prefs,[key]:items}})}catch(e){alert(e.message)}}\n $('#extra').onsubmit=e=>{e.preventDefault();const obj=Object.fromEntries(new FormData(e.target));if(!(ads?obj.url:obj.leagueId))return alert('Faltan datos.');save([...rows,obj])}\n $('#records').textContent=rows.length?'':'Todavía no hay registros.'\n rows.forEach((x,i)=>{\n const row=document.createElement('div');row.className='line';row.innerHTML='<div>'+esc(x.name)+'<small>'+esc(x.leagueId||x.url)+'</small></div>'\n const editRow=document.createElement('button');editRow.textContent='Editar';editRow.onclick=()=>{const form=$('#extra');for(const [k,v] of Object.entries(x))if(form.elements.namedItem(k))form.elements.namedItem(k).value=v;form.querySelector('button').textContent='Guardar cambios';form.onsubmit=e=>{e.preventDefault();const obj=Object.fromEntries(new FormData(form));if(!(ads?obj.url:obj.leagueId))return alert('Faltan datos.');save(rows.map((v,n)=>n===i?obj:v))};form.scrollIntoView()};row.append(editRow)\n const b=document.createElement('button');b.textContent='Eliminar';b.onclick=()=>{if(confirm('¿Eliminar el registro?'))save(rows.filter((_,n)=>n!==i))};row.append(b);$('#records').append(row)\n })\n}\nconst imperiumPalettes=[\n ['#73511e','#271b0d','#ffd98d'],['#61431e','#22190d','#f4cf89'],\n ['#784426','#2e1810','#ffbe91'],['#265477','#112231','#a5dcff'],\n ['#5c416e','#261a31','#e4bdf8'],['#406046','#18291e','#c4e6a0'],\n ['#2a6870','#122a2d','#a9f1eb'],['#4d527a','#202338','#c8cdff'],\n ['#7a3c57','#321626','#ffc0dc'],['#5e605e','#272927','#ebede4'],\n ['#8a3f31','#311a13','#ffc5ac'],['#245b4b','#122921','#9be8bd'],\n ['#4a4667','#21192f','#cfc2fc'],['#345872','#152735','#a8e1fb'],\n ['#80582a','#33240e','#ffe0a2'],['#57467d','#251937','#decaff'],\n ['#465c30','#1a2814','#d5efa6']\n]\n\nfunction gallery(){\n const spec=({7:['theme',17,'tvTheme','Tema'],8:['login',3,'loginTheme','Inicio'],16:['ads',14,'autoLayout','Diseño'],17:['frame',6,'frame','Marco']})[tab]\n if(!spec)return\n const [file,count,key,title]=spec,sel=$('#settings').elements[key]\n const g=document.createElement('article');g.innerHTML='<h2>Galería · '+count+' opciones</h2><p>Selecciona una imagen y guarda los cambios. '+(tab===7?'En la APK 73 pulsa Recargar. La imagen muestra la distribución y las muestras de color muestran la paleta aplicada.':'')+'</p><div style=\"display:grid;grid-template-columns:repeat(auto-fit,minmax(min(210px,100%),1fr));gap:16px\"></div>'\n host.append(g)\n for(let i=0;i<count;i++){\n const b=document.createElement('button');b.type='button';b.style='height:auto;padding:8px;background:#11151c;color:white'\n b.innerHTML='<img style=\"display:block;width:100%;aspect-ratio:16/9;object-fit:contain;margin-bottom:8px\" loading=\"lazy\" src=\"/catalogo/'+file+i+'.png\" alt=\"\">'+title+' '+(i+1)\n if(tab===7){\n const swatches=document.createElement('span')\n swatches.style.cssText='display:flex;gap:4px;justify-content:center;margin-top:6px'\n for(const color of imperiumPalettes[i]){\n const sample=document.createElement('i')\n sample.style.cssText='width:19px;height:9px;border-radius:4px;border:1px solid #ffffff50;background:'+color\n swatches.append(sample)\n }\n b.append(swatches)\n }\n b.onclick=()=>{sel.selectedIndex=i;sel.onchange()};g.lastChild.append(b)}\n sel.onchange=()=>Array.from(g.lastChild.children).forEach((b,i)=>{b.style.outline=sel.selectedIndex===i?'3px solid #efbc57':'none';b.setAttribute('aria-pressed',sel.selectedIndex===i)})\n sel.onchange()\n\n}\nfunction accountStats(rows,now){\n const accounts=new Map(),apk=new Set(),web=new Set()\n for(const x of rows){\n  const mac=String(x.mac||'').trim().toUpperCase()\n  if(mac)(x.source==='web'?web:apk).add(mac)\n  if(!x.username||!(x.dns||x.direct))continue\n  const key=JSON.stringify([x.dns||x.direct,x.username])\n  const state=x.until&&x.until<=now?0:x.from&&x.from>now.slice(0,10)?1:2\n  if(!accounts.has(key)||accounts.get(key).state<state)accounts.set(key,{...x,state})\n }\n return {accounts:[...accounts.values()],apk:apk.size,web:web.size}\n}\nfunction metricRows(){\n const {accounts,apk,web}=accountStats(users,date(0))\n return [['Cuentas únicas',accounts.length],['Cuentas vigentes',accounts.filter(x=>x.state===2).length],['Servidores DNS',servers.length],['Dispositivos vinculados',apk+web],['TV / Android',apk],['Web · MAC virtuales',web]]\n}\nfunction renderActivity(){\n const now=date(0)\n const {accounts}=accountStats(users,now)\n const expired=accounts.filter(x=>x.state===0).length\n const scheduled=accounts.filter(x=>x.state===1).length\n const active=accounts.filter(x=>x.state===2).length\n const period=users.filter(x=>x.until>now&&x.until<=date(7*24)).length\n const values=[...metricRows(),['Cuentas vencidas',expired],['Registros que vencen en 7 días',period]]\n const total=accounts.length||1\n const activeEnd=100*active/total, expiredEnd=100*(active+expired)/total\n const chart=(lines,total)=>lines.map(([label,count,style])=>'<div class=\"dash-row\"><span>'+esc(label)+'</span><div class=\"dash-track\"><i class=\"'+style+'\" style=\"--value:'+Math.round(100*count/(total||1))+'%\"></i></div><strong>'+count+'</strong></div>').join('')\n host.innerHTML='<div class=\"dash-metrics\">'+values.map(([label,count])=>'<article><small>'+label+'</small><strong>'+count+'</strong></article>').join('')+'</div>'\n +'<div class=\"dash-grid\"><article><h2>Estado de las cuentas</h2><div class=\"dash-split\"><div class=\"dash-ring\" style=\"--active:'+activeEnd+'%;--expired:'+expiredEnd+'%\" aria-hidden=\"true\"><strong>'+accounts.length+'</strong></div><div>'\n +chart([['Activos',active,'active'],['Vencidos',expired,'expired'],['Programados',scheduled,'scheduled']],total)+'</div></div></article>'\n +'<article><h2>Cuentas por DNS</h2><div id=\"dash-dns\"></div></article>'\n +'<article><h2>Equipos de TV</h2><div id=\"dash-tv\" role=\"status\">Consultando equipos…</div></article>'\n +'<article><h2>Contenido de la demo</h2><div id=\"dash-catalog\" role=\"status\">Consultando catálogo…</div><button type=\"button\" id=\"dash-demo\">Configurar demo</button></article></div>'\n $('#dash-demo').onclick=()=>{tab=4;history.replaceState(null,'','/configurar-demo');render()}\n const dns=servers.map(server=>[server.name,accounts.filter(u=>u.dns===server.id).length,'active']).sort((a,b)=>b[1]-a[1]).slice(0,6)\n const direct=accounts.filter(u=>!u.dns).length\n if(direct)dns.push(['DNS directo',direct,'scheduled'])\n $('#dash-dns').innerHTML=dns.length?chart(dns,total):'<p>Agrega un servidor DNS para ver sus usuarios.</p>'\n const devices=$('#dash-tv'), catalog=$('#dash-catalog')\n tv({op:'list'}).then(({rows})=>{\n const counts=[['Con lista activa',rows.filter(x=>x.mode==='live'&&x.expires>Date.now()).length,'active'],['Demo activa',rows.filter(x=>x.mode==='demo'&&x.expires>Date.now()).length,'scheduled'],['Pendientes',rows.filter(x=>x.mode==='pending').length,'scheduled'],['Vencidos',rows.filter(x=>x.mode!=='pending'&&x.expires<=Date.now()).length,'expired']]\n devices.innerHTML=chart(counts,rows.length)+'<small>'+rows.length+' equipos en la consulta</small>'\n }).catch(()=>{devices.textContent='El servidor de equipos no respondió.'})\n fetch('/panel',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({action:'demoInventory'})}).then(r=>r.json()).then(({state,counts,complete,code})=>{\n if(!counts){catalog.textContent=state==='unset'?'Configura una lista para ver su contenido.':state==='upstream'?'El proveedor respondió HTTP '+Number(code)+'.':state==='direct'?'La TV consulta directamente este DNS.':'No se pudo leer el catálogo de la demo.';return}\n catalog.innerHTML='<dl class=\"dash-content\">'+[['Canales',counts.live],['Películas',counts.movies],['Episodios',counts.episodes]].map(([label,count])=>'<div><dt>'+label+'</dt><dd>'+(!complete?'≥ ':'')+Number(count).toLocaleString('es')+'</dd></div>').join('')+'</dl>'\n if(!complete)catalog.insertAdjacentHTML('beforeend','<small>Conteo parcial de la lista.</small>')\n }).catch(()=>{catalog.textContent='El catálogo de la demo no respondió.'})\n $('#tools').innerHTML='<button id=\"refresh-activity\" type=\"button\">Actualizar</button>'\n $('#refresh-activity').onclick=()=>sync().catch(error=>{$('#status').textContent=error.message})\n}\nasync function renderVersions(){\n host.innerHTML='<article id=\"releaseBox\">Consultando versiones…</article>'\n const box=document.getElementById('releaseBox')\n try{\n  const url='/admin/releases'\n  const response=await fetch(url,{cache:'no-store'})\n  if(!response.ok)throw Error('No se pudo consultar la versión publicada.')\n  const {rows,staged}=await response.json()\n  const current=rows[0],builds=[current,...staged]\n  const date=r=>new Date(Number(r.published)).toLocaleString('es')\n  box.innerHTML='<h2>Imperium TVHD '+esc(current.name)+'</h2><p>Código Android '+current.code+' · Publicada el '+date(current)+'</p>'+\n   '<a class=\"gold\" href=\"/vs_vps.apk\" download>Descargar APK</a>'+\n   '<form id=\"releaseForm\"><label>Versión<select id=\"releaseSelect\">'+builds.map((r,i)=>'<option value=\"'+i+'\">'+esc(r.name)+' · '+r.code+(i?(r.restoreOf?' · Recuperar código '+r.restoreOf:' · Lista para publicar'):' · En uso')+'</option>').join('')+'</select></label>'+\n   '<label>Actualización<select id=\"releasePolicy\"><option value=\"0\">Opcional</option><option value=\"1\">Obligatoria</option></select></label>'+\n   '<label style=\"grid-column:1/-1\">Cambios<textarea id=\"releaseNotes\" rows=\"4\" maxlength=\"1500\" required style=\"width:100%\"></textarea></label>'+\n   '<button id=\"saveRelease\">Guardar cambios</button><button id=\"publishRelease\" disabled>Publicar versión</button></form>'+\n   '<p role=\"status\" id=\"releaseMessage\"></p><p>La actualización obligatoria funciona desde 0.0.1. Fire TV requiere confirmar la instalación.</p>'+\n   (staged.length?'':'<p>No hay compilaciones nuevas. Para publicar o recuperar una versión anterior, prepara una APK firmada con código superior a '+current.code+' y despliega ambos servicios.</p>')+\n   '<h3>Historial de publicaciones</h3>'+rows.map(r=>'<article><strong>'+esc(r.name)+' · Código '+r.code+'</strong><p>'+date(r)+' · '+(r.mandatory?'Obligatoria':'Opcional')+'</p><p style=\"white-space:pre-wrap\">'+esc(r.notes)+'</p><details><summary>SHA-256</summary><code style=\"overflow-wrap:anywhere\">'+esc(r.sha)+'</code></details></article>').join('')\n  const q=id=>box.querySelector('#'+id),select=q('releaseSelect'),notes=q('releaseNotes'),policy=q('releasePolicy')\n  const save=q('saveRelease'),publish=q('publishRelease')\n  select.onchange=()=>{\n   const r=builds[select.selectedIndex]\n   publish.textContent=r.restoreOf?'Publicar restauración':'Publicar versión'; notes.value=r.notes||''\n   policy.value=r.mandatory?'1':'0'\n   save.disabled=r!==current\n   publish.disabled=r===current\n  }\n  select.onchange()\n  q('releaseForm').onsubmit=async e=>{\n   e.preventDefault()\n   const r=builds[select.selectedIndex],mandatory=policy.value==='1'\n   if((r!==current||mandatory)&&!confirm('¿Aplicar la versión '+r.name+' como '+(mandatory?'obligatoria':'opcional')+'?'))return\n   save.disabled=publish.disabled=true\n   try{\n    const reply=await fetch(url,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({action:r===current?'save':'publish',code:r.code,current:current.code,revision:current.revision,notes:notes.value,mandatory})})\n    const result=await reply.json()\n    if(!reply.ok)throw Error(result.error||'No se pudo guardar.')\n    if(box.isConnected){await renderVersions();$('#status').textContent=r===current?'Cambios guardados.':'Versión publicada.'}\n   }catch(err){q('releaseMessage').textContent=err.message;save.disabled=r!==current;publish.disabled=r===current}\n  }\n }catch(err){box.textContent=err.message}\n}\n\nfunction renderDemo(){\n host.innerHTML='<article><form class=\"demo-form\" id=\"demo-form\" autocomplete=\"off\">'\n +'<label id=\"source-label\">Fuente de la demo<select name=\"source\"><option value=\"m3u\">Enlace M3U</option><option value=\"account\">Cuenta del proveedor para la demo</option></select></label>'\n +'<fieldset id=\"demo-m3u\"><label>Enlace M3U de la demo<input name=\"demoPlaylist\" type=\"password\" inputmode=\"url\" autocomplete=\"new-password\" maxlength=\"4096\" placeholder=\"https://…\" required></label></fieldset>'\n +'<fieldset id=\"demo-account\" hidden disabled><label>DNS de la demo<input name=\"demoBase\" type=\"url\" autocomplete=\"off\" placeholder=\"https://…\" required></label>'\n +'<label>Usuario de la demo<input name=\"demoUser\" autocomplete=\"off\" maxlength=\"256\" required></label>'\n +'<label>Contraseña de la demo<input name=\"demoPassword\" type=\"password\" autocomplete=\"new-password\" maxlength=\"512\" required></label></fieldset>'\n +'<div class=\"bar demo-actions\"><button type=\"submit\">Guardar cambios</button><output id=\"demo-feedback\" role=\"status\" aria-live=\"polite\"></output></div></form></article>'\n const form=$('#demo-form'),m3u=$('#demo-m3u'),account=$('#demo-account')\n form.elements.source.onchange=()=>{\n const usesAccount=form.elements.source.value==='account'\n account.hidden=account.disabled=!usesAccount\n m3u.hidden=m3u.disabled=usesAccount\n $('#demo-feedback').textContent=''\n }\n const remove=()=>{\n const clear=document.createElement('button')\n clear.type='button'\n clear.textContent='Quitar lista de demo'\n clear.onclick=()=>{if(confirm('¿Quitar la lista que usa la demo en la TV?'))save({source:'remove'})}\n return clear\n }\n async function save(data){\n const button=form.querySelector('[type=submit]'),feedback=$('#demo-feedback')\n if(button.disabled)return\n button.disabled=true\n button.textContent='Guardando…'\n feedback.removeAttribute('data-error')\n feedback.textContent='Guardando la configuración de la demo…'\n try{\n const state=await sync({action:'saveDemo',data})\n const current=$('#demo-feedback')\n if(current){\n current.textContent=state.warning||(state.demoOutcome==='removed'?'Lista de demo retirada y confirmada por la TV.':'Lista de demo guardada y confirmada por la TV.')\n current.removeAttribute('data-error')\n }\n $('#status').textContent=''\n }catch(error){\n feedback.setAttribute('data-error','true')\n feedback.textContent=error.message\n }finally{\n button.disabled=false;button.textContent='Guardar cambios'\n }\n }\n form.addEventListener('invalid',()=>{\n const feedback=$('#demo-feedback')\n feedback.setAttribute('data-error','true')\n feedback.textContent=form.elements.source.value==='account'\n ?'Completa el DNS, el usuario y la contraseña de la demo.'\n :'Pega el enlace M3U de la demo.'\n },true)\n form.onsubmit=event=>{event.preventDefault();save(Object.fromEntries(new FormData(form)))}\n const card=document.createElement('article')\n card.setAttribute('aria-labelledby','demo-list-title')\n card.innerHTML='<h2 id=\"demo-list-title\">Lista activa de la demo</h2><div class=\"demo-list-status\"></div><p>La demo dura 24 horas por MAC desde la primera activación. No requiere iniciar sesión.</p>'\n const status=card.querySelector('.demo-list-status')\n const line=document.createElement('strong')\n line.textContent=prefs.demoPlaylistSaved?'Lista M3U guardada':'Sin lista M3U guardada'\n status.append(line)\n if(prefs.demoPlaylistHost){\n const server=document.createElement('p')\n server.textContent='Servidor de la lista · '+prefs.demoPlaylistHost\n status.append(server)\n }\n if(prefs.demoPlaylistDisplay){\n const address=document.createElement('code')\n address.textContent=prefs.demoPlaylistDisplay\n address.style.overflowWrap='anywhere'\n status.append(address)\n }\n const detail=document.createElement('p')\n detail.textContent=prefs.tvSyncPending?'El panel enviará los cambios de nuevo automáticamente.'\n :prefs.demoPlaylistHost?(prefs.tvSyncedAt?'Lista guardada y confirmada por el servidor de TV.':'Lista guardada. Falta una confirmación reciente de la TV.')\n :prefs.demoPlaylistSaved?'El panel no pudo leer el enlace guardado. Vuelve a introducirlo y guarda los cambios.'\n :'Agrega el enlace M3U que usarán los dispositivos al abrir la demo.'\n status.append(detail)\n if(prefs.tvSyncedAt&&!prefs.tvSyncPending){const at=document.createElement('small');at.textContent='Confirmación de la TV · '+new Date(prefs.tvSyncedAt).toLocaleString('es');status.append(at)}\n if(prefs.demoPlaylistHost&&!prefs.tvSyncPending){\n const result=document.createElement('p')\n result.setAttribute('role','status')\n result.textContent='Comprobando si el proveedor entrega contenido…'\n status.append(result)\n fetch('/panel',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({action:'demoStatus'})})\n .then(r=>r.json()).then(({state,code})=>{\n const messages={ready:'El servidor comprobó que la lista contiene entradas. La demo muestra una selección de ese catálogo.',direct:'Este servidor entrega la lista directamente a la TV.',format:'El proveedor respondió con un formato que no es M3U.',empty:'El proveedor devolvió una lista sin entradas.',timeout:'El proveedor tardó demasiado en responder a la comprobación.',network:'El servidor de la demo no pudo conectar con el proveedor.',unset:'La lista todavía no está disponible en el servidor de la TV.',unavailable:'La comprobación de contenido no está disponible en este momento.'}\n result.textContent=state==='upstream'?'El proveedor respondió con HTTP '+(Number(code)||'desconocido')+' al solicitar la lista.':messages[state]||messages.unavailable\n }).catch(()=>{result.textContent='La comprobación de contenido no está disponible en este momento.'})\n }\n host.append(card)\n if(prefs.demoPlaylistSaved)card.append(remove())\n}\nasync function accessDesk(){\n const box=document.createElement('article')\n host.prepend(box)\n const send=async body=>{\n   const r=await fetch('/panel',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(body)})\n   const result=await r.json()\n   if(!r.ok||result.error)throw Error(result.error||'Operación no disponible.')\n   return result\n }\n async function load(){\n   box.textContent='Consultando solicitudes…'\n   try{\n     const {requests,choices,pending,links=[]}=await send({action:'phase2List'})\n     box.innerHTML='<h3>Vinculación de TV</h3><p>Asignar el servicio permite al usuario volver a iniciar sesión. El proveedor valida la contraseña al iniciar sesión.</p><button type=\"button\">Actualizar solicitudes</button> <button type=\"button\">Sincronizar directorio API</button><p role=\"status\"></p>'\n     box.querySelector('h3').textContent='Vinculación de TV · Pendientes '+pending\n     const [reload,refresh]=box.querySelectorAll('button')\n     const status=box.querySelector('[role=status]')\n     const manage=document.createElement('form')\n     manage.innerHTML='<h4>Servicios por dispositivo y usuario</h4><label>MAC de la TV<input name=\"mac\" required placeholder=\"02:00:00:00:00:00\"></label><label>Usuario<input name=\"username\" required maxlength=\"256\"></label><label>Proveedor<select name=\"service\" required><option value=\"\">Elegir servicio</option></select></label><button class=\"blue\">Vincular servicio</button> <button type=\"button\">Desvincular</button>'\n     for(const c of choices)manage.elements.service.add(new Option(c.name,c.id))\n     const update=async action=>{\n       if(!manage.reportValidity())return\n       const data=Object.fromEntries(new FormData(manage))\n       data.mac=data.mac.trim().toUpperCase()\n       data.username=data.username.trim()\n       if(action==='phase2Unlink'&&!confirm('¿Desvincular este servicio de '+data.username+' en '+data.mac+'?'))return\n       try{\n         await send({action,data})\n         await load()\n         box.querySelector('[role=status]').textContent=action==='phase2Link'?'Servicio vinculado. Inicia sesión en la TV.':'Servicio desvinculado. Actualiza las listas en la TV.'\n       }catch(e){status.textContent=e.message}\n     }\n     manage.onsubmit=e=>{e.preventDefault();update('phase2Link')}\n     manage.querySelector('button[type=button]').onclick=()=>update('phase2Unlink')\n     const recent=document.createElement('details')\n     recent.innerHTML='<summary>Vínculos recientes · Hasta 100</summary>'\n     for(const link of links){\n       const dns=servers.find(x=>x.id===link.dns)\n       if(!dns)continue\n       const pick=document.createElement('button')\n       pick.type='button'\n       pick.textContent=link.mac+' · '+link.username+' · '+dns.name\n       pick.onclick=()=>{\n         manage.elements.mac.value=link.mac\n         manage.elements.username.value=link.username\n         manage.elements.service.value=choices.find(c=>c.dns===dns.id)?.id||''\n         manage.elements.service.focus()\n       }\n       recent.append(pick)\n     }\n     box.append(manage,recent)\n     reload.onclick=load\n     refresh.onclick=async()=>{\n       refresh.disabled=true\n       try{const result=await send({action:'phase2Refresh'});status.textContent='Directorio sincronizado · '+result.count+' registros'}\n       catch(e){status.textContent=e.message}\n       finally{refresh.disabled=false}\n     }\n     if(!requests.length)status.textContent='Sin solicitudes pendientes.'\n     for(const row of requests){\n       const item=document.createElement('p')\n       item.textContent=row.username_key+' · '+row.mac+' · '+(deviceNames.get(row.device_type)||'TV')+' · hasta '+new Date(row.expires_ms).toLocaleTimeString()+' '\n       box.append(item)\n       if(row.request_state==='assigned'){item.append('Asignada · esperando inicio de sesión');continue}\n       const select=document.createElement('select')\n       select.setAttribute('aria-label','Servicio para '+row.username_key)\n       select.add(new Option('Elegir servicio',''))\n       for(const s of choices)select.add(new Option(s.name,s.id))\n       const assign=document.createElement('button')\n       assign.textContent='Vincular'\n       assign.disabled=true\n       select.onchange=()=>{assign.disabled=!select.value}\n       assign.onclick=async()=>{\n         assign.disabled=true\n         try{await send({action:'phase2Assign',id:row.id,data:{service:select.value}});await load()}\n         catch(e){status.textContent=e.message;assign.disabled=false}\n       }\n       item.append(select,assign)\n     }\n   }catch(e){box.textContent='Error al consultar las solicitudes. '+e.message}\n }\n await load()\n}\nfunction render(){\n $('nav').innerHTML=names.map((n,i)=>([0,7,12].includes(i)?'<small>'+groups[[0,7,12].indexOf(i)]+'</small>':'')+'<button class=\"'+(tab===i?'active':'')+'\"><b>'+icons[i]+'</b>'+n+'</button>').join('')\n document.querySelectorAll('nav button').forEach((b,i)=>b.onclick=()=>{$('aside').classList.remove('open');tab=i;page=0;history.replaceState(null,'',i===15?'/activar':i===14?'/descarga':i===0?'/usuarios':i===4?'/configurar-demo':'/');render()})\n const nav=$('nav'), activity=nav.lastElementChild;nav.prepend(activity);nav.insertBefore(nav.lastElementChild,activity.nextSibling); $('h1').textContent=names[tab];$('#trials').hidden=tab!==2;host.innerHTML='';$('#tools').innerHTML=''\n if(tab===23){renderActivity();return}\n if(tab===4){renderDemo();return}\n if(tab===15){showTV();return}\n if(tab!==4&&prefs.tvSyncPending){$('#tools').innerHTML='<button type=\"button\" id=\"retry-settings\">Sincronizar ajustes con la TV</button>';$('#retry-settings').onclick=async()=>{try{const state=await sync({action:'settingsSync'});$('#status').textContent=state.warning||'Ajustes sincronizados'}catch(e){$('#status').textContent=e.message}}}\n if([18,19,20].includes(tab)){extraView();return}\n if(tab===22){host.innerHTML='<article><h2>Administración privada</h2><p>El administrador del VPS debe proteger el acceso al panel. La descarga y la conexión de Android son públicas.</p></article>';host.querySelector('article').append($('header .panel-links').cloneNode(true));return}\n if(tab===2)return\n if(tab===14){renderVersions();return}\n if(specs[tab]){\n host.innerHTML='<article><form autocomplete=\"off\" id=\"settings\">'+fields(specs[tab],prefs)+'<button type=\"submit\">Guardar cambios</button></form><p>'+([9,11,16,17,21].includes(tab)?'Ajuste guardado en el panel. Integración externa pendiente. '+((tab===11&&prefs.tmdbKeySaved)||(tab===21&&prefs.licenseSaved)?'Clave guardada. Déjala en blanco para conservarla.':''):'Desde la versión 58, la agenda de la TV consulta ESPN cada minuto. La agenda manual queda para versiones anteriores. Las portadas proceden de la lista activa.')+'</p></article>'\n gallery();$('#settings').onsubmit=async e=>{e.preventDefault();try{const state=await sync({action:'save',kind:'settings',data:{...prefs,...Object.fromEntries(new FormData(e.target))}});$('#status').textContent=state.warning||'Cambios guardados y sincronizados'}catch(e){$('#status').textContent=e.message}};return}\n $('#tools').innerHTML='<button class=\"blue\">＋ Nuevo '+(tab===1?'DNS':'usuario MAC')+'</button>';$('#tools button').onclick=()=>edit()\n host.innerHTML='<div id=\"stats\">'+metricRows().map(([t,n])=>'<div class=\"card\"><small>'+t+'</small><strong>'+n+'</strong></div>').join('')+'</div><article><input type=\"search\" id=\"search\" placeholder=\"Buscar por MAC, dispositivo, título, usuario o DNS\"><div style=\"overflow:auto\"><table><thead><tr>'+(tab===1?['Nombre','DNS','Cuentas','Acciones']:['Título','Dirección MAC','Dispositivo','Usuario','Protección','DNS','Vence (UTC)','Acciones']).map(v=>'<th>'+v+'</th>').join('')+'</tr></thead><tbody></tbody></table></div><div id=\"pages\"></div></article>'\n if(tab===1){\n const btn=document.createElement('button');btn.textContent='Reenviar a la TV';$('#tools').prepend(btn)\n btn.onclick=async()=>{btn.disabled=true;try{const res=await fetch('/panel',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({action:'dnsSync'})});const j=await res.json();if(!j.ok)throw Error(j.error);$('#status').textContent='DNS enviados a la TV · '+j.count}catch(e){$('#status').textContent=e.message}finally{btn.disabled=false}}\n const info=document.createElement('p');info.textContent='Al guardar, el panel envía el DNS automáticamente. La app recibe los servicios al abrir el inicio de sesión. Si hay uno, se selecciona automáticamente. Usa la URL base del proveedor. Los cambios de dirección requieren un nuevo inicio de sesión.';host.prepend(info)\n }\n $('#search').oninput=()=>{page=0;draw()};draw()\n if(phase2Enabled&&tab===0)accessDesk()\n}\n$('#menu').onclick=()=>$('aside').classList.toggle('open')\n$('main').addEventListener('click',e=>{if(e.target!==$('#menu'))$('aside').classList.remove('open')})\nsync().catch(e=>{$('#status').textContent=e.message;if(tab===14)render()})\n</script></html>\n"
function validDNS(value){
 try{const u=new URL(value);return ['http:','https:'].includes(u.protocol)&&!u.username&&!u.password&&!u.search&&!u.hash&&!/\s/.test(value)}catch{return false}
}
function demoLink(data){
 if(data?.source==='remove')return null
 let link
 if(data?.source==='m3u'){
  link=String(data.demoPlaylist||'').trim()
  if(!link)throw Error('Pega el enlace M3U de la demo.')
 }else if(data?.source==='account'){
  const base=String(data.demoBase||'').trim(),user=String(data.demoUser||'').trim(),password=String(data.demoPassword||'')
  if(!validDNS(base)||!user||!password||user.length>256||password.length>512)throw Error('Completa el DNS, el usuario y la contraseña de la demo.')
  const url=new URL(base)
  url.pathname=url.pathname.replace(/\/get\.php$/i,'').replace(/\/+$/,'')+'/get.php'
  url.search=new URLSearchParams({username:user,password,type:'m3u_plus',output:'ts'})
  link=url.href
 }else throw Error('Selecciona la fuente de la demo.')
 try{
  const url=new URL(link)
  if(!['http:','https:'].includes(url.protocol)||!url.hostname||url.username||url.password||url.hash||link.length>4096)throw Error()
  return url.href
 }catch{throw Error('Ingresa un enlace M3U válido que empiece con HTTP o HTTPS.')}
}
async function storeDemo(env,link){
 let secret=null
 if(link){
  if(!env.PLAYLIST_KEY)throw Error('Falta el cifrado de la demo.')
  const encoder=new TextEncoder(),iv=crypto.getRandomValues(new Uint8Array(12))
  const cipher=await crypto.subtle.importKey('raw',await crypto.subtle.digest('SHA-256',encoder.encode(env.PLAYLIST_KEY)),'AES-GCM',false,['encrypt'])
  const encrypted=await crypto.subtle.encrypt({name:'AES-GCM',iv,additionalData:encoder.encode('demoPlaylist')},cipher,encoder.encode(link))
  secret={iv:Array.from(iv),value:btoa(String.fromCharCode(...new Uint8Array(encrypted)))}
 }
 const update=JSON.stringify({demoPlaylistSecret:secret,tvSyncPending:true,tvSyncedAt:null})
 return env.DB.prepare(
  "INSERT INTO panel_records VALUES('settings','settings',json_patch('{}',?)) ON CONFLICT(id) DO UPDATE SET data=json_patch(panel_records.data,?) WHERE panel_records.kind='settings' RETURNING data"
 ).bind(update,update).first()
}
function accountDate(value,dateOnly=false){
 if(value==null||value==='')return ''
 const input=String(value).trim()
 if(/^\d{4}-\d{2}-\d{2}$/.test(input)){
  if(!dateOnly)return ''
  const day=new Date(input+'T00:00:00Z')
  return Number.isFinite(+day)&&day.toISOString().slice(0,10)===input?input:''
 }
 let timestamp
 if(/^\d{9,13}$/.test(input)){
  const amount=Number(input)
  timestamp=input.length<=10?amount*1000:amount
 }else if(/^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}(?::\d{2}(?:\.\d+)?)?(?:Z|[+-]\d{2}:?\d{2})$/i.test(input)){
  timestamp=Date.parse(input.replace(' ','T'))
 }else return ''
 const date=new Date(timestamp)
 if(!Number.isFinite(+date)||date.getUTCFullYear()<1990||date.getUTCFullYear()>9999)return ''
 return date.toISOString().slice(0,dateOnly?10:16)
}

async function lookupAccountDates(req,env,data){
 const fail=error=>Response.json({error},{headers:{'Cache-Control':'no-store'}})
 const {direct,username,password}=data||{}
 if(typeof direct!=='string'||!validDNS(direct)||typeof username!=='string'||!username.trim()||username.length>256||
    typeof password!=='string'||!password||password.length>512)return fail('Escribe el DNS, el usuario y la contraseña para consultar las fechas.')
 const url=new URL(direct)
 if(!await registeredOrigin(env,url.origin))return fail('Selecciona un servidor registrado en el panel.')
 if(!env.PLAYLIST_KEY)return fail('La consulta de fechas no está disponible.')
 try{
  const period=Math.floor(Date.now()/600000)
  const ip=req.headers.get('CF-Connecting-IP')||'unknown'
  const encoded=encoder.encode(env.PLAYLIST_KEY+':account-dates:'+period+':'+ip)
  const key=Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',encoded)),n=>n.toString(16).padStart(2,'0')).join('')
  await env.DB.prepare('DELETE FROM web_login_limits WHERE period < ?').bind(period-1).run()
  const limit=await env.DB.prepare(
   'INSERT INTO web_login_limits (id, period, attempts) VALUES (?, ?, 1) '+
   'ON CONFLICT(id) DO UPDATE SET attempts=attempts+1 WHERE attempts<20 RETURNING attempts'
  ).bind(key,period).first()
  if(!limit)return fail('Se alcanzó el límite de consultas. Vuelve a intentarlo en unos minutos.')
  url.pathname=url.pathname.replace(/\/+$/,'')+'/player_api.php'
  url.search=new URLSearchParams({username:username.trim(),password})
  await verifyPublicHost(url)
  const response=await fetch(url.href,{redirect:'manual',signal:AbortSignal.timeout(9000),headers:{'Accept':'application/json','User-Agent':'Imperium TVHD Panel'}})
  if(!response.ok){await response.body?.cancel();return fail('El servidor respondió HTTP '+response.status+' al consultar las fechas.')}
  const {user_info:info}=JSON.parse(await providerText(response))
  if(!info)return fail('El proveedor no devolvió información de esta cuenta.')
  if(info.auth===false||String(info.auth)==='0')return fail('El proveedor rechazó las credenciales de la lista.')
  const from=[info.start_date,info.starts_at,info.created_at].map(x=>accountDate(x,true)).find(Boolean)||''
  const expiry=[info.exp_date,info.expires_at,info.expiration]
  const until=expiry.map(x=>accountDate(x)).find(Boolean)||''
  const expiryDay=!until?expiry.map(x=>accountDate(x,true)).find(Boolean):undefined
  return Response.json({from,until,expiryDay},{headers:{'Cache-Control':'no-store'}})
 }catch{return fail('No se pudieron consultar las fechas con el proveedor. Reintenta o ingrésalas manualmente.')}
}

async function videoOrigins(env,request){
 try{
  const secure=new URL(request.url).protocol==='https:'
  const origins=(await panelProviders(env)).map(s=>s.origin)
  return [...new Set(origins.filter(o=>/^https?:\/\/[a-z0-9.-]+(:\d+)?$/i.test(o)&&(!secure||o.startsWith('https:'))))].join(' ')
 }catch{return ''}
}
export default {async fetch(req,env,ctx){
 const path=new URL(req.url).pathname

 const host=new URL(req.url).hostname
 if(host==='webplayer.imperiumtvhd.com' && ['GET','HEAD'].includes(req.method) &&
    (path==='/' || (['/reproductor','/reproductor/'].includes(path)&&new URL(req.url).protocol==='https:'))){
   return Response.redirect('http://webplayer.imperiumtvhd.com/reproductor/',302)
 }
 if(path==='/vs_vps.apk' && ['GET','HEAD'].includes(req.method)){
  const a=await env.ASSETS.fetch(req)
  if(!a.ok||/html/i.test(a.headers.get('content-type')||''))return new Response(null,{status:404})
  const headers=new Headers(a.headers)
  headers.set('Content-Type','application/vnd.android.package-archive')
  headers.set('Content-Disposition','attachment; filename="vs_vps.apk"')
  headers.set('Cache-Control','no-store')
  return new Response(req.method==='HEAD'?null:a.body,{headers,status:a.status})
 }
 if((path==='/'||path==='/panel'||path==='/trial') && env.ADMIN_AUTHENTICATED!==true)return new Response('Acceso privado',{status:403})
 // APK setup sends the Android ID here. Forward it through the authenticated
 // pairing bridge so the pairing service can register the device and return
 // its MAC together with the DNS services configured in the panel.
 if(path==='/api/services'){
  if(req.method!=='POST'||!/^application\/json(?:\s*;|$)/i.test(req.headers.get('content-type')||''))return new Response(null,{status:405,headers:{'Allow':'POST','Cache-Control':'no-store'}})
  try{
   const request=await req.json()
   if(!request||typeof request!=='object'||Array.isArray(request))return Response.json({error:'Solicitud inválida.'},{status:400,headers:{'Cache-Control':'no-store'}})
   const data=await bridge(env,{op:'services',request})
   return Response.json(data,{headers:{'Cache-Control':'no-store','X-Content-Type-Options':'nosniff'}})
  }catch(error){return Response.json({error:error.message||'El servicio de equipos no respondió.'},{status:502,headers:{'Cache-Control':'no-store','X-Content-Type-Options':'nosniff'}})}
 }

 if(path.startsWith('/reproductor/episodios/'))return relayEpisodes(req,env,path.split('/').at(-1))
 if(path.startsWith('/reproductor/portada/'))return relayArt(req,env,path.split('/').at(-1))
 if(path.startsWith('/reproductor/catalogo/'))return relayCatalog(req,env,path.split('/').at(-1))
 if(path.startsWith('/reproductor/media/'))return relayMedia(req,env,path.split('/').at(-1))
 if(path==='/reproductor/salir')return endPlayerSession(req)
 if(path.startsWith('/reproductor/demo/')||path==='/reproductor/prueba.m3u')return new Response(null,{status:404})
 if(path==='/reproductor/servicios'&&req.method==='GET')return providerOptions(env)
 if(path==='/reproductor/acceso')return playerAccess(req,env)
 if(path==='/reproductor'||path==='/reproductor/')return req.method==='GET'
   ?new Response(PLAYER_PAGE,{headers:{
     'Content-Type':'text/html;charset=utf-8',
     'Cache-Control':'no-cache',
     'Referrer-Policy':'no-referrer',
     'X-Content-Type-Options':'nosniff',
     'Content-Security-Policy':"default-src 'none'; script-src 'self'; style-src 'self'; img-src 'self' https://image.tmdb.org; connect-src 'self' "+await videoOrigins(env,req)+"; media-src 'self' blob:; worker-src blob:; base-uri 'none'; form-action 'self'; frame-ancestors 'self'"
   }})
   :new Response(null,{status:405})
 if(/^\/reproductor\/(player\.(css|js)|lines\.js|hls\.min\.js|hls-LICENSE\.txt|mpegts(?:-LICENSE)?\.(?:js|txt)|imperium\.webp|imperium-(?:logo|favicon)\.png)$/.test(path))
   return env.ASSETS?env.ASSETS.fetch(req):new Response(null,{status:404})
 if(path.startsWith('/catalogo/')&&env.ASSETS)return env.ASSETS.fetch(req)
 if(path==='/panel'&&req.method==='POST'){
 if(req.headers.get('content-type')!=='application/json'||req.headers.get('origin')!==new URL(req.url).origin)return new Response('',{status:403})
 const {action,id,kind,data}=await req.json()
 const db=env.DB, fail=error=>Response.json({error})
 let warning,tvLink,pairCode,demoOutcome
 if(['phase2List','phase2Assign','phase2Link','phase2Unlink','phase2Refresh'].includes(action)){
   if(!env.PHASE2||!env.ADMIN_AUTHENTICATED||host!=='panel.imperiumtvhd.com')return new Response(null,{status:403})
   try{return Response.json(await bridge(env,{op:action,requestId:id,service:data?.service,mac:data?.mac,username:data?.username}),{headers:{'Cache-Control':'no-store'}})}
   catch{return fail('No se pudo completar la operación de vinculación. Actualiza el panel.')}
 }
 if(action==='accountDates')return lookupAccountDates(req,env,data)
 if(action==='demoStatus'||action==='demoInventory'){
 try{return Response.json(await bridge(env,{op:action}),{headers:{'Cache-Control':'no-store'}})}
 catch{return Response.json({state:'unavailable'},{headers:{'Cache-Control':'no-store'}})}
 }
 if(action==='settingsSync'){
 const raw=(await db.prepare("SELECT data FROM panel_records WHERE id='settings'").first())?.data||'{}'
 try{await syncPanelSettings(env,JSON.parse(raw),raw)}catch{warning='Los cambios siguen guardados. El servidor de la TV no respondió para sincronizarlos.'}
 }
 if(action==='saveDemo'){
 let record,link
 try{link=demoLink(data)}catch(e){return fail(e.message)}
 try{record=await storeDemo(env,link)}
 catch{return fail('No se pudo guardar la configuración de la demo. Reintenta.')}
 if(!record)return fail('No se pudo guardar la configuración de la demo.')
 try{await syncPanelSettings(env,JSON.parse(record.data),record.data);demoOutcome=link?'saved':'removed'}
 catch{
 demoOutcome='pending'
 warning='El cambio quedó guardado en el panel. La TV todavía no lo confirma.'
 if(ctx)ctx.waitUntil(retrySettings(env))
 }
 }
 if(action==='list'&&env.DATE_FIX_45){
 const f=JSON.parse(env.DATE_FIX_45)
 await db.prepare("UPDATE panel_records SET data=json_set(data,'$.from',?,'$.until',?,'$.dateFixed45',1) WHERE kind='user' AND id=? AND json_extract(data,'$.until')=? AND json_extract(data,'$.dateFixed45') IS NULL").bind(f.from,f.until,f.id,f.previous).run()
 }
 if(action==='dnsSync'){try{return Response.json(await pushDNS(env))}catch{return fail('No se pudo sincronizar. Reintenta.')}}
 if(action==='tv'){
 try{
 const {op,mac,proof,client}=data
 if(['list','demo','revoke'].includes(op))return Response.json(await bridge(env,{op,mac,proof}))
 if(op!=='live')return fail('Acción desconocida.')
 const user=JSON.parse((await db.prepare("SELECT data FROM panel_records WHERE kind='user' AND id=?").bind(client).first())?.data||'{}')
 if(!user.mac||user.mac!==mac)return fail('Comprueba la MAC del usuario.')
 await assign(env,client,user,'live',proof);return Response.json({ok:true})
 }catch(e){return fail(e.message)}
 }
 let oldMac
 if(action==='save'){
 if(!['user','dns','settings'].includes(kind)||!data||JSON.stringify(data).length>15000)return fail('Datos inválidos')
 const key=kind==='settings'?'settings':id||crypto.randomUUID()
 if(kind==='user'){
 const previous=id?JSON.parse((await db.prepare("SELECT data FROM panel_records WHERE kind='user' AND id=?").bind(id).first())?.data||'{}'):{}
 if(id&&!previous.mac)return fail('Usuario no encontrado.')
 oldMac=previous.mac
 pairCode=String(data.pairCode||'').trim()
 delete data.pairCode
 if(pairCode&&!/^\d{6}$/.test(pairCode))return fail('Escribe la clave de seis cifras que muestra la TV.')
 const password=data.password
 delete data.password;delete data.hasPassword;delete data.secret
 if(password){
 if(!env.PLAYLIST_KEY)return fail('No se pudo habilitar el cifrado. Intenta de nuevo.')
 const encoder=new TextEncoder(),iv=crypto.getRandomValues(new Uint8Array(12))
 const cipher=await crypto.subtle.importKey('raw',await crypto.subtle.digest('SHA-256',encoder.encode(env.PLAYLIST_KEY)),'AES-GCM',false,['encrypt'])
 const encrypted=await crypto.subtle.encrypt({name:'AES-GCM',iv,additionalData:encoder.encode(key)},cipher,encoder.encode(password))
 data.secret={iv:Array.from(iv),value:btoa(String.fromCharCode(...new Uint8Array(encrypted)))}
 }else if(previous.secret)data.secret=previous.secret
 else if(!id)return fail('Indica la contraseña de la lista.')
 if(data.direct&&!validDNS(data.direct))return fail('El DNS debe ser una dirección HTTP o HTTPS sin credenciales ni parámetros.')
 if(!id&&(!data.username?.trim()||(!data.direct&&!data.dns)))return fail('Completa el DNS y el usuario.')

 const prefs=JSON.parse((await db.prepare("SELECT data FROM panel_records WHERE id='settings'").first())?.data||'{}')
 const mac=data.mac.toUpperCase().replace(/[:-]/g,'')
 if(!/^[0-9A-F]+$/.test(mac)||mac.length!==Number(prefs.length||12))return fail('Revisa la longitud y los caracteres de la MAC.')
 data.mac=mac.match(/.{1,2}/g).join(':')
 data.username=String(data.username||'').trim()
 delete data.autoLogin
 delete data.lastSeen
 const sameMac=(await db.prepare("SELECT id,data FROM panel_records WHERE kind='user' AND json_extract(data,'$.mac')=?").bind(data.mac).all()).results
 if(sameMac.some(r=>{
   const other=JSON.parse(r.data)
   return r.id!==key&&other.username===data.username&&(other.dns||other.direct)===(data.dns||data.direct)
 }))return fail('Esta cuenta ya está guardada para esa MAC y servidor. Edita la lista existente.')
 if(data.dns&&!(await db.prepare("SELECT id FROM panel_records WHERE kind='dns' AND id=?").bind(data.dns).first()))return fail('Selecciona un servidor válido.')
 if(data.from&&data.from>data.until.slice(0,10))return fail('El inicio debe ser anterior al vencimiento.')
 if(!data.name.trim()||!Number.isFinite(Date.parse(data.until)))return fail('Revisa el título y la fecha.')
 }
 if(kind==='settings'){
 data.hours=24
 data.color='#e6bb64'
 data.tvSyncPending=true
 delete data.tvSyncedAt
 delete data.demoPlaylistHost
 delete data.demoPlaylistDisplay
 if(data.url&&!data.url.startsWith('https://'))return fail('La actualización requiere HTTPS.')
 let link=String(data.demoPlaylist||'').trim()
 const demoBase=String(data.demoBase||'').trim()
 const demoUser=String(data.demoUser||'').trim()
 const demoPassword=String(data.demoPassword||'')
 delete data.demoBase;delete data.demoUser;delete data.demoPassword
 if(data.demoClear!=='1'&&(demoBase||demoUser||demoPassword)){
 if(link)return fail('Elige un enlace M3U o completa el DNS, usuario y contraseña.')
 if(!validDNS(demoBase)||!demoUser||!demoPassword||demoUser.length>256||demoPassword.length>512)return fail('Completa el DNS, usuario y contraseña de la cuenta de demo.')
 const url=new URL(demoBase)
 url.pathname=url.pathname.replace(/\/+$/,'')+'/get.php'
 url.search=new URLSearchParams({username:demoUser,password:demoPassword,type:'m3u_plus',output:'ts'})
 link=url.href
 }
 if(data.demoClear==='1')link=''

 if(link){
 try{
 const url=new URL(link)
 if(!['http:','https:'].includes(url.protocol)||!url.hostname||url.username||url.password||url.hash||link.length>4096)throw Error()
 }catch{return fail('Usa un enlace M3U HTTP o HTTPS válido para la demo.')}
 }
 delete data.demoPlaylistSaved
 const before=JSON.parse((await db.prepare("SELECT data FROM panel_records WHERE id='settings'").first())?.data||'{}')
 data.demoPlaylist=link
 if(data.demoClear==='1')delete data.demoPlaylist
 for(const k of ['license','tmdbKey','demoPlaylist']){
 delete data[k+'Secret']
 if(data[k]){
 if(!env.PLAYLIST_KEY)return fail('El cifrado de claves no está configurado en el panel.')
 const enc=new TextEncoder(),iv=crypto.getRandomValues(new Uint8Array(12))
 const cipher=await crypto.subtle.importKey('raw',await crypto.subtle.digest('SHA-256',enc.encode(env.PLAYLIST_KEY)),'AES-GCM',false,['encrypt'])
 const encrypted=await crypto.subtle.encrypt({name:'AES-GCM',iv,additionalData:enc.encode(k)},cipher,enc.encode(data[k]))
 data[k+'Secret']={iv:Array.from(iv),value:btoa(String.fromCharCode(...new Uint8Array(encrypted)))}
 }else if(before[k+'Secret']&&!(k==='demoPlaylist'&&data.demoClear==='1'))data[k+'Secret']=before[k+'Secret']
 delete data[k]
 }
 delete data.demoClear
 }
 if(kind==='dns'){
 data.loginPrefix=String(data.loginPrefix||'').trim()
 if(data.loginPrefix&&!/^[a-zA-Z0-9_.@+-]{2,64}$/.test(data.loginPrefix))return fail('El prefijo debe tener entre 2 y 64 caracteres, sin espacios.')
 if(data.webAgent!=null&&!validWebAgent(data.webAgent))return fail('El User-Agent admite hasta 200 caracteres ASCII sin saltos de línea.')
 data.webAgent=(data.webAgent||'').trim()
 if(typeof data.name!=='string'||!data.name.trim())return fail('Indica el nombre del servidor.')
 if(typeof data.url!=='string'||!validDNS(data.url.trim())||/\/(get|player_api|live_connections)\.php/i.test(data.url))return fail('Indica la dirección base HTTP o HTTPS del servidor.')
 data.name=data.name.trim()
 data.url=data.url.trim().replace(/\/+$/,'')
 }
 try{
 if(kind==='user'){
 if(oldMac&&oldMac!==data.mac){
 try{await bridge(env,{op:'remove',client:key,mac:oldMac})}
 catch{return fail('No se pudo desvincular la MAC anterior. No se cambió el usuario.')}
 }
 if(id)await db.prepare("UPDATE panel_records SET data=? WHERE id=? AND kind='user'").bind(JSON.stringify(data),key).run()
 else await db.prepare('INSERT INTO panel_records (id,kind,data) VALUES(?,?,?)').bind(key,kind,JSON.stringify(data)).run()
 }else await db.prepare('INSERT INTO panel_records VALUES(?,?,?) ON CONFLICT(id) DO UPDATE SET data=excluded.data WHERE kind=excluded.kind').bind(key,kind,JSON.stringify(data)).run()}catch(e){if(String(e).includes('UNIQUE'))return fail('Esta MAC ya está registrada.');throw e}
 if(kind==='settings'){
 try{await syncPanelSettings(env,data)}
 catch{
 warning='Cambios guardados. El panel volverá a enviar la configuración automáticamente.'
 if(ctx)ctx.waitUntil(retrySettings(env))
 }
 }

 if(kind==='dns'){
 try{
 await pushDNS(env)
 if(id){
 const customers=(await db.prepare("SELECT id,data FROM panel_records WHERE kind='user' AND json_extract(data,'$.dns')=?").bind(id).all()).results
 for(const r of customers){const user=JSON.parse(r.data);if(user.secret)await assign(env,r.id,user,'sync')}
 }
 }catch{
 warning='DNS guardado en el panel. El envío a la TV quedó pendiente.'
 }
 }
 if(kind==='user'){
 try{
 const result=await assign(env,key,data,pairCode?'live':'sync',pairCode)
 tvLink=result.linked?'active':'pending'
 if(tvLink==='pending')warning='Usuario guardado. Vincúlalo con la clave de seis cifras de esa TV.'
 }catch(e){
 tvLink='failed'
 warning='Usuario guardado. Vinculación pendiente. '+e.message
 }
 }
 }

 if(action==='delete'){
 if(await db.prepare("SELECT id FROM panel_records WHERE id=? AND kind='user' AND json_extract(data,'$.protect')='1'").bind(id).first())return fail('Desactiva la protección antes de eliminar.')
 if(await db.prepare("SELECT id FROM panel_records WHERE kind='user' AND json_extract(data,'$.dns')=?").bind(id).first())return fail('Este servidor todavía tiene usuarios asignados.')
 const removing=await db.prepare("SELECT data FROM panel_records WHERE id=? AND kind='user'").bind(id).first()
 if(removing){
 try{await bridge(env,{op:'remove',client:id,mac:JSON.parse(removing.data).mac})}catch{return fail('No se pudo revocar la lista. Inténtalo otra vez.')}
 }
 const deletingDNS=await db.prepare("SELECT id FROM panel_records WHERE id=? AND kind='dns'").bind(id).first()
 await db.prepare("DELETE FROM panel_records WHERE id=? AND kind!='settings'").bind(id).run()
 if(deletingDNS){try{await pushDNS(env)}catch{warning='DNS eliminado en el panel. El envío a la TV quedó pendiente.'}}
 }
 if(kind==='user'&&action==='save'||action==='delete'||action==='list'){
 const users=(await db.prepare("SELECT data FROM panel_records WHERE kind='user'").all()).results
 const config=users.map(r=>{const {mac,until}=JSON.parse(r.data);return {mac,until}})
 try{await bridge(env,{op:'dates',config})}catch{if(action!=='list'&&!warning)warning='Los cambios se guardaron. Quedó pendiente actualizar los vencimientos en la TV.'}
 }
 if(action==='list'&&ctx){
 const settings=await db.prepare("SELECT data FROM panel_records WHERE id='settings'").first()
 if(JSON.parse(settings?.data||'{}').tvSyncPending)ctx.waitUntil(retrySettings(env))
 }
 const records=(await db.prepare('SELECT * FROM panel_records ORDER BY rowid DESC').all()).results
 for(const row of records){
 if(row.kind==='settings'){
 const obj=JSON.parse(row.data)
 delete obj.demoPlaylistHost
 delete obj.demoPlaylistDisplay
 if(obj.demoPlaylistSecret){
 try{
 const url=new URL((await settingsForTV(env,obj)).demoPlaylist)
 obj.demoPlaylistHost=url.host
 obj.demoPlaylistDisplay=url.origin+(/\/get\.php$/i.test(url.pathname)?'/get.php?username=••••&password=••••':'/••••')
 }catch{}
 }
 for(const k of ['tmdbKey','license','demoPlaylist']){obj[k+'Saved']=!!obj[k+'Secret'];delete obj[k+'Secret'];delete obj[k]}
 row.data=JSON.stringify(obj)
 }
 if(row.kind==='user'){const obj=JSON.parse(row.data);obj.hasPassword=!!obj.secret;delete obj.secret;delete obj.password;row.data=JSON.stringify(obj)}
 }
 let profiles=[]
 try{profiles=(await db.prepare('SELECT mac,device_type FROM imperium_device_profiles').all()).results}catch{}
 return Response.json({phase2:!!env.PHASE2,warning,tvLink,demoOutcome,profiles,rows:records},{headers:{'Cache-Control':'no-store'}})
 }
 if(path==='/'&&req.method==='GET')return new Response(page,{headers:{'Content-Type':'text/html;charset=utf-8','Cache-Control':'no-store'}})
 if(req.method!=='POST'||new URL(req.url).pathname!='/trial'||req.headers.get('content-type')!=='application/json'||req.headers.get('origin')!==new URL(req.url).origin)return new Response('',{status:403})
 let {action,code,name,hours,device}=await req.json()
 const q=(s,...v)=>env.DB.prepare(s).bind(...v)
 let message='',selected=''
 if(action==='create'&&[1,24,168].includes(+hours)&&name?.trim()){
 selected=crypto.randomUUID().replaceAll('-','').slice(0,12).toUpperCase()
 await q('INSERT INTO trials(code,name,expires) VALUES(?,?,?)',selected,name.slice(0,48),Date.now()+hours*3600000).run()
 message='Código listo para activar.'
 }
 if(action==='activate'&&/^[A-F0-9]{12}$/.test(device)){
 const r=await q('UPDATE trials SET device=? WHERE code=? AND device IS NULL AND enabled=1 AND expires>?',device,code,Date.now()).run()
 message=r.meta.changes?'Prueba activa en este navegador.':'Código inválido, usado, suspendido o vencido.'
 }
 if(action==='toggle')await q('UPDATE trials SET enabled=1-enabled WHERE code=?',code).run()
 if(action==='delete')await q('DELETE FROM trials WHERE code=?',code).run()
 return Response.json({message,code:selected,rows:(await env.DB.prepare('SELECT * FROM trials ORDER BY rowid DESC LIMIT 100').all()).results})
}}
