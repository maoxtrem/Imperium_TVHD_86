import {createHash, randomUUID} from 'node:crypto'
import {providerId,verifyPublicHost} from './public-host.mjs'

export const key=(...args)=>createHash('sha256').update(JSON.stringify(args)).digest('hex')
const provider=s=>key('dns',s.id)
const revision=s=>key(provider(s),new URL(s.url).href.replace(/\/+$/,''))
const catalogKey=list=>key(...list.map(revision).sort())
const all=async(db,sql,...args)=>(await db.prepare(sql).bind(...args).all()).results
const one=(db,sql,...args)=>db.prepare(sql).bind(...args).first()
const run=(db,sql,...args)=>db.prepare(sql).bind(...args).run()
const failed=()=>{throw Error('Catálogo cambiado. Sincroniza los DNS y vuelve a intentar.')}
const adminError=()=>{throw Error('Solicitud vencida o modificada. Actualiza la pantalla.')}

export async function register(db,device,mac,type,now){
  const id=key('device',device)
  const label=['fire_tv','android_tv','phone','tablet'].includes(type)?type:null
  await run(db,`INSERT INTO f1_devices(id,legacy_device,mac,device_type,last_seen,legacy_revision)
    VALUES(?,?,?,?,?,0) ON CONFLICT(id) DO UPDATE SET last_seen=excluded.last_seen,device_type=COALESCE(excluded.device_type,f1_devices.device_type)`,id,device,mac,label,now)
  const row=await one(db,'SELECT mac FROM f1_devices WHERE id=?',id)
  if(row?.mac!==mac)failed()
  return id
}

// Always compare the synchronized catalog with the panel before sending a password.
export async function checked(db,services){
  const rows=await all(db,"SELECT id,data FROM panel_records WHERE kind='dns'")
  const byId=new Map(rows.map(r=>[r.id,JSON.parse(r.data)]))
  if(services.length!==rows.length||new Set(services.map(s=>s.id)).size!==rows.length)failed()
  for(const s of services){
    const d=byId.get(s.id)
    if(!d||d.url.trim().replace(/\/+$/,'')!==s.url||(d.loginPrefix||'')!==(s.loginPrefix||''))failed()
  }
  return services
}

async function rememberProvider(db,s){
  await run(db,`INSERT INTO f1_providers(id,legacy_id,display_name) VALUES(?,?,?)
    ON CONFLICT(id) DO UPDATE SET display_name=excluded.display_name`,provider(s),s.id,s.name)
  await run(db,`INSERT INTO f1_endpoints(provider_id,revision_id,address) VALUES(?,?,?)
    ON CONFLICT(provider_id,revision_id) DO UPDATE SET address=excluded.address`,provider(s),revision(s),s.url)
}

export async function resolve(db,services,device,user,choice,now){
  await checked(db,services)
  const explicit=choice&&choice!=='auto'
  const routes=await all(db,`SELECT r.*,q.expires_ms,q.request_state FROM f2_routes r
    LEFT JOIN f1_login_requests q ON q.id=r.request_id WHERE r.device_id=? AND r.username_key=?`,device,user)
  const assigned=routes.filter(r=>r.request_state==='linked'||(r.request_state==='assigned'&&r.expires_ms>now))
  // Only live encrypted lists qualify. Migration may have left several revisions.
  const prior=await all(db,`SELECT DISTINCT a.provider_id,e.revision_id
    FROM f1_device_accounts l JOIN f1_accounts a ON a.id=l.account_id
    JOIN f1_sources f ON f.link_id=l.id AND f.device_id=l.device_id
    JOIN f1_devices d ON d.id=l.device_id
    JOIN tv_lists t ON t.device=d.legacy_device AND t.id=f.legacy_key
    JOIN f1_endpoints e ON e.provider_id=a.provider_id
    LEFT JOIN f2_routes r ON r.device_id=l.device_id AND r.username_key=a.username_key AND r.provider_id=a.provider_id
    WHERE l.device_id=? AND a.username_key=? AND f.source_kind='tv'
    AND (r.provider_id IS NULL OR (r.request_id IS NULL AND e.revision_id=r.revision_id))`,device,user)
  const manual=await all(db,`SELECT p.data FROM panel_records p JOIN f1_devices d ON d.id=?
    WHERE p.kind='user' AND json_extract(p.data,'$.mac')=d.mac`,device)
  const matching=manual.map(r=>JSON.parse(r.data)).filter(d=>d.username===user)
  const candidates=services.filter(s=>{
    const id=provider(s),existing=routes.find(r=>r.provider_id===id)
    if(existing?.request_state==='revoked')return false
    if([...assigned,...prior].some(r=>r.provider_id===id&&r.revision_id===revision(s)))return true
    return !existing&&matching.some(m=>m.direct?m.direct.replace(/\/+$/,'')===s.url:m.dns===s.id)
  })
  if(candidates.length>1){
    const choices=await Promise.all(candidates.map(async s=>({
      id:key('choice',device,user,revision(s)),name:s.name
    })))
    if(explicit)return candidates[choices.findIndex(x=>x.id===choice)]||null
    return {choices}
  }
  if(explicit)return null
  if(candidates.length)return candidates[0]
  if(routes.length||prior.length||matching.length)return null
  return directoryChoice(db,services,user,now)
}

export async function directoryChoice(db,services,user,now){
  const byId=new Map(services.map(s=>[provider(s),s]))
  const snap=await one(db,'SELECT * FROM f2_snapshot WHERE slot=1')
  if(snap&&(snap.catalog_hash!==catalogKey(services)||snap.expires_ms<=now))return null
  if(snap){
    const entries=await all(db,'SELECT provider_id FROM f2_directory WHERE generation=? AND username_key=? LIMIT 2',snap.generation,user)
    return entries.length===1?byId.get(entries[0].provider_id)||null:null
  }
  // Never reuse a stale directory. A past login only identifies a destination.
  // It cannot authorize the new device or supply credentials.
  const history=await all(db,`SELECT DISTINCT a.provider_id,r.revision_id,
    CASE WHEN a.identity_state='verified' AND (a.external_until_ms IS NULL OR a.external_until_ms>?)
      AND (f.ends_ms IS NULL OR f.ends_ms>?) THEN 1 ELSE 0 END AS usable
    FROM f1_accounts a JOIN f1_device_accounts l ON l.account_id=a.id
    JOIN f1_devices d ON d.id=l.device_id
    JOIN f1_sources f ON f.link_id=l.id AND f.device_id=d.id AND f.source_kind='tv'
    JOIN tv_lists t ON t.device=d.legacy_device AND t.id=f.legacy_key
    LEFT JOIN f2_routes r ON r.device_id=d.id AND r.username_key=a.username_key
      AND r.provider_id=a.provider_id AND r.request_id IS NULL
    WHERE a.username_key=? LIMIT 3`,now,now,user)
  const prefixes=services.filter(s=>s.loginPrefix?.length>=2&&user.startsWith(s.loginPrefix))
  if(history.length){
    if(new Set(history.map(x=>x.provider_id)).size!==1||prefixes.length>1)return null
    const target=byId.get(history[0].provider_id)
    if(!target||prefixes.length&&prefixes[0]!==target)return null
    if(history.some(x=>x.revision_id!==revision(target)))return null
    return history.some(x=>Number(x.usable)===1)?target:null
  }
  // A sole DNS is not itself an account association.
  return prefixes.length===1?prefixes[0]:null
}

export async function pending(db,device,user,now){
  // One active attempt per device and username. Serialize simultaneous retries.
  await db.transaction(async tx=>{
    await run(tx,'UPDATE f1_devices SET last_seen=last_seen WHERE id=?',device)
    await run(tx,"UPDATE f1_login_requests SET request_state='expired' WHERE device_id=? AND expires_ms<=? AND request_state IN ('pending','assigned')",device,now)
    if(await one(tx,"SELECT id FROM f1_login_requests WHERE device_id=? AND username_key=? AND request_state='pending'",device,user))return
    const count=await one(tx,"SELECT COUNT(*) AS n FROM f1_login_requests WHERE device_id=? AND request_state='pending'",device)
    if(count.n>=10)return
    await run(tx,`INSERT INTO f1_login_requests(id,device_id,username_key,request_state,expires_ms)
      VALUES(?,?,?,'pending',?)`,key(randomUUID()),device,user,now+600000)
  })
}

async function route(db,device,user,s,request){
  await rememberProvider(db,s)
  await run(db,`INSERT INTO f2_routes(device_id,username_key,provider_id,revision_id,request_id) VALUES(?,?,?,?,?)
    ON CONFLICT(device_id,username_key,provider_id) DO UPDATE SET revision_id=excluded.revision_id,request_id=excluded.request_id`,
    device,user,provider(s),revision(s),request)
}

export async function admin(db,services,body,now){
  await checked(db,services)
  if(body.op==='phase2List'){
    const requests=await all(db,`SELECT q.id,q.username_key,q.expires_ms,q.request_state,d.mac,d.device_type
      FROM f1_login_requests q JOIN f1_devices d ON d.id=q.device_id
      WHERE q.expires_ms>? AND q.request_state IN ('pending','assigned') ORDER BY CASE WHEN q.request_state='pending' THEN 0 ELSE 1 END,q.expires_ms LIMIT 100`,now)
    const pending=await one(db,"SELECT COUNT(*) AS n FROM f1_login_requests WHERE request_state='pending' AND expires_ms>?",now)
    const links=await all(db,`SELECT d.mac,r.username_key AS username,p.display_name AS name,p.legacy_id AS dns
      FROM f2_routes r JOIN f1_devices d ON d.id=r.device_id
      JOIN f1_providers p ON p.id=r.provider_id LEFT JOIN f1_login_requests q ON q.id=r.request_id
      WHERE r.request_id IS NULL OR q.request_state='linked'
      ORDER BY d.last_seen DESC LIMIT 100`)
    return {links,pending:Number(pending.n),requests,choices:await Promise.all(services.map(async s=>({id:await providerId(s),dns:s.id,name:s.name})))}
  }
  const ids=await Promise.all(services.map(providerId)),s=services[ids.indexOf(body.service)]
  if(body.op==='phase2Link'||body.op==='phase2Unlink'){
    const {mac,username}=body
    if(!s||typeof username!=='string'||!username||username.length>256||username.trim()!==username||
       typeof mac!=='string'||!/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(mac))adminError()
    return db.transaction(async tx=>{
      await run(tx,'UPDATE f1_devices SET last_seen=last_seen WHERE mac=?',mac)
      const d=await one(tx,'SELECT id FROM f1_devices WHERE mac=?',mac)
      if(!d)adminError()
      const state=body.op==='phase2Link'?'linked':'revoked'
      const id=key(randomUUID())
      await rememberProvider(tx,s)
      await run(tx,`INSERT INTO f1_login_requests(id,device_id,username_key,provider_id,request_state,expires_ms)
        VALUES(?,?,?,?,?,?)`,id,d.id,username,provider(s),state,now)
      await route(tx,d.id,username,s,id)
      if(state==='linked')await run(tx,"UPDATE f1_login_requests SET request_state='resolved' WHERE device_id=? AND username_key=? AND request_state='pending'",d.id,username)
      return {ok:true}
    })
  }
  if(!s||typeof body.requestId!=='string')adminError()
  return db.transaction(async tx=>{
    const changed=await run(tx,"UPDATE f1_login_requests SET request_state='linked' WHERE id=? AND request_state='pending' AND expires_ms>?",body.requestId,now)
    if(changed.meta.changes!==1)adminError()
    const q=await one(tx,'SELECT * FROM f1_login_requests WHERE id=?',body.requestId)
    await route(tx,q.device_id,q.username_key,s,q.id)
    await run(tx,'UPDATE f1_login_requests SET provider_id=? WHERE id=?',provider(s),q.id)
    return {ok:true}
  })
}

export async function confirm(tx,services,device,user,s,list,until){
  await checked(tx,services)
  await run(tx,'UPDATE f1_devices SET last_seen=last_seen WHERE id=?',device)
  if(await revoked(tx,device,user,s))adminError()
  await route(tx,device,user,s,null)
  const account=key('account',provider(s),user),link=key('link',device,account)
  const source=key('source',device,'tv',list)
  await run(tx,`INSERT INTO f1_accounts(id,provider_id,username_key,external_until_ms,identity_state)
    VALUES(?,?,?,?,'verified') ON CONFLICT(id) DO UPDATE SET external_until_ms=excluded.external_until_ms,identity_state=excluded.identity_state`,
    account,provider(s),user,until||null)
  await run(tx,`INSERT INTO f1_device_accounts(id,device_id,account_id) VALUES(?,?,?)
    ON CONFLICT(id) DO UPDATE SET account_id=excluded.account_id`,link,device,account)
  await run(tx,`INSERT INTO f1_sources(id,device_id,link_id,source_kind,legacy_key,ends_ms) VALUES(?,?,?,'tv',?,?)
    ON CONFLICT(id) DO UPDATE SET ends_ms=excluded.ends_ms,link_id=excluded.link_id`,source,device,link,list,until||null)
  await run(tx,`INSERT INTO f1_playlists(id,device_id,source_id,list_type) VALUES(?,?,?,'xc')
    ON CONFLICT(id) DO UPDATE SET list_type=excluded.list_type`,key('playlist',source),device,source)
  await run(tx,"UPDATE f1_login_requests SET request_state='resolved',provider_id=? WHERE device_id=? AND username_key=? AND request_state IN ('pending','assigned') AND expires_ms>?",provider(s),device,user,Date.now())
}

// Trusted operator directory contract. Only complete, unexpired snapshots are eligible.
export async function importDirectory(db,services,input,now=Date.now()){
  await checked(db,services)
  if(!input||input.complete!==true||!Array.isArray(input.providers)||
    !Number.isSafeInteger(input.expiresMs)||input.expiresMs<=now||input.expiresMs>now+3600000||
    !services.length||input.providers.length!==services.length)failed()
  const byId=new Map(services.map(s=>[s.id,s])),generation=key(randomUUID())
  let count=0
  await db.transaction(async tx=>{
    for(const row of input.providers){
      const s=byId.get(row.id)
      if(!s||row.origin!==s.url||!Array.isArray(row.users)||row.complete!==true)failed()
      byId.delete(row.id)
      for(const name of row.users){
        if(typeof name!=='string'||!name||name.trim()!==name||name.length>256)failed()
        await run(tx,'INSERT INTO f2_directory(generation,username_key,provider_id) VALUES(?,?,?)',generation,name,provider(s))
        count++
      }
    }
    await run(tx,`INSERT INTO f2_snapshot(slot,generation,catalog_hash,expires_ms) VALUES(1,?,?,?)
      ON CONFLICT(slot) DO UPDATE SET generation=excluded.generation,catalog_hash=excluded.catalog_hash,expires_ms=excluded.expires_ms`,
      generation,catalogKey(services),input.expiresMs)
    await run(tx,'DELETE FROM f2_directory WHERE generation<>?',generation)
  })
  return {ok:true,count}
}

export async function refreshDirectory(db,services){
  const url=new URL(process.env.IMPERIUM_SNAPSHOT_URL)
  const token=process.env.IMPERIUM_SNAPSHOT_TOKEN
  if(url.protocol!=='https:'||!token||url.username||url.password||url.search||url.hash)failed()
  const signal=AbortSignal.timeout(5000)
  await verifyPublicHost(url,signal)
  const r=await fetch(url,{signal,redirect:'error',cache:'no-store',headers:{Authorization:'Bearer '+token}})
  if(r.status!==200)failed()
  let size=0
  const chunks=[]
  for await(const chunk of r.body){
    size+=chunk.length
    if(size>8*1024*1024)failed()
    chunks.push(chunk)
  }
  return importDirectory(db,services,JSON.parse(Buffer.concat(chunks).toString('utf8')))
}

export async function revoked(db,device,user,s){
  return !!await one(db,`SELECT 1 FROM f2_routes r JOIN f1_login_requests q ON r.request_id=q.id
    WHERE r.device_id=? AND r.username_key=? AND r.provider_id=? AND q.request_state='revoked'`,
    device,user,provider(s))
}

export async function blockedLists(db,device,services){
  const rows=await all(db,`SELECT r.provider_id,r.username_key FROM f2_routes r
    JOIN f1_login_requests q ON q.id=r.request_id WHERE r.device_id=? AND q.request_state='revoked'`,key('device',device))
  if(!rows.length)return ()=>false
  const blocked=new Set(rows.map(r=>key(r.provider_id,r.username_key)))
  return raw=>{
    const url=new URL(raw)
    const name=url.searchParams.get('username')
    return name&&services.some(s=>url.origin===new URL(s.url).origin&&url.href.startsWith(s.url+'/')&&blocked.has(key(provider(s),name)))
  }
}
