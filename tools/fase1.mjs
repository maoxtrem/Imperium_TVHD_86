import {createHash, createDecipheriv} from 'node:crypto'
import {readFileSync} from 'node:fs'
import {pathToFileURL} from 'node:url'

const id = (...values) => createHash('sha256').update(JSON.stringify(values)).digest('hex')
function check(ok, code) {
  if (!ok) throw Object.assign(new Error(code), {phase1: code})
}
function millis(value) {
  if (!value) return null
  check(Number.isSafeInteger(value) && value > 0, 'invalid_time')
  return value
}
function endpoint(value) {
  const u = new URL(value)
  check(/^https?:$/.test(u.protocol) && !u.username && !u.password && !u.search && !u.hash &&
    !u.href.includes('?') && !u.href.includes('#'), 'unsafe_dns')
  return u.href.replace(/\/+$/, '')
}

// Read the existing Pair envelope. No URLs, plaintext credentials or keys in reports.
function unpack(secret, context, encrypted) {
  check(secret, 'missing_pair_secret')
  try {
    const [iv, body] = encrypted.split('.').map(s => Buffer.from(s,'base64'))
    const key = createHash('sha256').update('data:'+secret).digest()
    const cipher = createDecipheriv('aes-256-gcm',key,iv)
    cipher.setAAD(Buffer.from(context))
    cipher.setAuthTag(body.subarray(-16))
    return JSON.parse(Buffer.concat([cipher.update(body.subarray(0,-16)),cipher.final()]).toString())
  } catch { check(false,'unreadable_pair_payload') }
}

export function project(input, secret) {
  const tables = Object.fromEntries(['devices','providers','endpoints','accounts','device_accounts',
    'sources','playlists','demo_windows','pending_assignments','legacy_map'].map(name=>[name,[]]))
  const issues = {}, warnings = {}, expiries = new Map()
  const issue = key => { issues[key]=(issues[key]||0)+1 }
  const inspect = fn => { try {fn()} catch(e) {issue(e.phase1||'invalid_record')} }
  const map = (source,key,target,ref) => tables.legacy_map.push({
    source_kind:source,source_ref:id(source,key),target_kind:target,target_id:ref
  })
  const devices = new Map(), profiles = new Map(), providers = new Map(), users = new Map()
  const byUrl = new Map(), accounts = new Map(), links = new Set(), assigned = new Set()
  for (const row of input.profiles) profiles.set(row.mac,row.device_type)
  for (const d of input.devices) {
    const device = id('device',d.device)
    devices.set(d.device,{...d,ref:device})
    tables.devices.push({id:device,legacy_device:d.device,mac:d.mac,device_type:profiles.get(d.mac)??null,
      last_seen:d.seen,legacy_revision:d.revision})
    profiles.delete(d.mac)
    map('devices',d.device,'device',device)
  }
  for (const _ of profiles) issue('orphan_profile')
  for (const row of input.records) inspect(()=>{
    const data=JSON.parse(row.data)
    if (row.kind==='user') { users.set(row.id,data); return }
    const address=endpoint(data.url), provider=id('dns',row.id)
    const entry={id:provider,address}
    providers.set(row.id,entry)
    byUrl.set(address,byUrl.has(address)?null:entry)
    tables.providers.push({id:provider,legacy_id:row.id,display_name:data.name})
    tables.endpoints.push({provider_id:provider,revision_id:id(provider,address),address})
    map('dns',row.id,'provider',provider)
  })

  function add(d,kind,key,item,provider,user,start,end) {
    let link=null
    if (kind!=='manual') {
      check(provider,'unknown_or_ambiguous_provider')
      const url=new URL(item.url)
      check(!url.username && !url.password && !url.hash &&
        endpoint(url.origin+url.pathname)===provider.address+'/get.php','changed_endpoint')
      const name=url.searchParams.get('username')
      check(name && name.trim()===name && name.length<=256 && (!user||name===user.username) &&
        url.searchParams.getAll('username').length===1,'account_mismatch')
      const account=id('account',provider.id,name)
      const prior=accounts.get(account)
      if (!prior) {
        const row={id:account,provider_id:provider.id,external_id:null,username_key:name,
          external_until_ms:null,identity_state:'provisional'}
        accounts.set(account,row)
        tables.accounts.push(row)
      }
      if (kind==='tv') {
        // An observation is tied to a source, not proof of the latest subscription.
        if (!expiries.has(account)) expiries.set(account,new Set())
        expiries.get(account).add(end)
      }
      link=id('link',d.ref,account)
      if (!links.has(link)) {
        tables.device_accounts.push({id:link,device_id:d.ref,account_id:account})
        links.add(link)
      }
    }
    const source=id('source',d.ref,kind,key), playlist=id('playlist',source)
    tables.sources.push({id:source,device_id:d.ref,link_id:link,source_kind:kind,legacy_key:key,
      starts_ms:start,ends_ms:end})
    tables.playlists.push({id:playlist,device_id:d.ref,source_id:source,list_type:kind==='manual'?'m3u':'xc'})
    map(kind,[d.device,key],'playlist',playlist)
  }
  for (const d of devices.values()) inspect(()=>{
    if (!d.payload) {check(d.mode!=='live','live_without_payload');return}
    check(d.mode==='live','inactive_assignment_payload')
    const payload=unpack(secret,d.mac,d.payload)
    const entries=payload.assignments??[{client:d.client,expires:d.expires,playlist:payload}]
    check(Array.isArray(entries)&&entries.length,'missing_assignments')
    for (const entry of entries) inspect(()=>{
      const user=users.get(entry.client)
      check(user && user.mac===d.mac,'panel_owner_mismatch')
      check(!assigned.has(entry.client),'duplicate_assignment')
      const provider=user.direct?byUrl.get(endpoint(user.direct)):providers.get(user.dns)
      add(d,'panel',entry.client,entry.playlist,provider,user,millis(entry.starts),millis(entry.expires))
      assigned.add(entry.client)
    })
  })
  for (const [legacy_id,user] of users) if (!assigned.has(legacy_id)) inspect(()=>{
    const provider=user.direct?byUrl.get(endpoint(user.direct)):providers.get(user.dns)
    check(user.username && user.mac,'invalid_pending')
    if (!provider) issue('unknown_pending_provider')
    tables.pending_assignments.push({legacy_id,provider_id:provider?.id??null,
      username_key:user.username,requested_mac:user.mac})
  })
  for (const row of input.lists) inspect(()=>{
    const d=devices.get(row.device)
    check(d,'orphan_list')
    const item=unpack(secret,d.mac+row.id,row.payload)
    check(item.id===row.id && typeof item.url==='string','list_mismatch')
    if (item.server) {
      const provider=providers.get(item.server)
      check(provider && endpoint(item.origin)===provider.address,'changed_endpoint')
      add(d,'tv',row.id,item,provider,null,null,millis(item.until))
    } else add(d,'manual',row.id,item,null,null,null,null)
  })
  for (const [account,values] of expiries) {
    const row=accounts.get(account)
    if (values.size===1) row.external_until_ms=values.values().next().value
    else {
      // Keep every source date. Neither MAX nor iteration order proves renewal.
      row.identity_state='needs_revalidation'
      warnings.expiry_revalidation=(warnings.expiry_revalidation||0)+1
    }
  }
  for (const w of input.demos) inspect(()=>{
    const d=devices.get(w.device)
    check(d,'orphan_demo')
    check(millis(w.started_at) && millis(w.expires_at)>w.started_at,'invalid_demo')
    tables.demo_windows.push({device_id:d.ref,started_ms:w.started_at,expires_ms:w.expires_at})
    map('demo_windows',w.device,'demo',d.ref)
  })
  // Unassigned panel rows and login history are not evidence of an active grant.
  return {tables,report:{issues,warnings,unassignedPanelUsers:tables.pending_assignments.length,
    counts:Object.fromEntries(Object.entries(tables).map(([k,v])=>[k,v.length]))}}
}

const queries={
  devices:'SELECT device,mac,seen,revision,mode,client,payload,expires FROM devices',
  profiles:'SELECT mac,device_type FROM imperium_device_profiles',
  records:"SELECT id,kind,data FROM panel_records WHERE kind IN ('dns','user')",
  lists:'SELECT device,id,payload FROM tv_lists',
  demos:'SELECT device,started_at,expires_at FROM demo_windows'
}
export async function migrate(query,secret,apply=false,maria=false) {
  const schema=readFileSync(new URL('../bd/fase1.sql',import.meta.url),'utf8')
    .replace(/^--.*$/gm,'').split(';').map(s=>s.trim()).filter(Boolean)
  if (apply) {
    // MariaDB DDL commits implicitly. Only empty additive structures may survive a failure.
    for (const ddl of schema) await query(ddl+(maria && ddl.startsWith('CREATE TABLE')?' ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin':''))
  }
  await query(maria?'START TRANSACTION WITH CONSISTENT SNAPSHOT':'BEGIN')
  try {
    const input={}
    for (const [key,sql] of Object.entries(queries)) input[key]=await query(sql)
    const {tables,report}=project(input,secret)
    if (!apply || Object.keys(report.issues).length) {
      await query('ROLLBACK')
      return {...report,status:Object.keys(report.issues).length?'blocked':'preview'}
    }
    const fingerprint=rows=>rows.map(row=>id(...Object.keys(row).sort().map(k=>[k,row[k]]))).sort().join('')
    let inserted=0
    for (const [name,rows] of Object.entries(tables)) {
      const dest='f1_'+name
      const existing=await query('SELECT * FROM '+dest)
      if (!existing.length) {
        for (const row of rows) {
          const columns=Object.keys(row)
          await query('INSERT INTO '+dest+' ('+columns.join(',')+') VALUES ('+columns.map(()=>'?').join(',')+')',Object.values(row))
          inserted++
        }
      }
      check(fingerprint(await query('SELECT * FROM '+dest))===fingerprint(rows),'projection_drift')
    }
    // Runtime requests are independent of the immutable legacy snapshot.
    report.loginRequests=Number((await query('SELECT COUNT(*) AS n FROM f1_login_requests'))[0].n)
    await query('COMMIT')
    return {...report,status:'verified',inserted}
  } catch(e) {await query('ROLLBACK');throw e}
}

async function main() {
  const {F1_DB_NAME:database,F1_DB_HOST:host,F1_DB_USER:user,F1_DB_PASSWORD:password,F1_PAIR_SECRET:secret}=process.env
  check(/^imperium_f1_lab_[a-z0-9_]+$/.test(database||'') && host && user && password,'lab_only')
  const option=process.argv[2]||'--preview'
  check(['--preview','--apply-lab'].includes(option),'invalid_option')
  const mysql=await import('mysql2/promise')
  const db=await mysql.createConnection({database,host,user,password,charset:'utf8mb4_bin'})
  try {
    const result=await migrate(async(sql,args)=> (await db.query(sql,args))[0],secret,option==='--apply-lab',true)
    console.log(JSON.stringify(result))
    if (result.status==='blocked') process.exitCode=2
  } finally {await db.end()}
}
if (process.argv[1] && import.meta.url===pathToFileURL(process.argv[1]).href) {
  main().catch(e=>{ console.error(e.phase1||'migration_failed');process.exitCode=1 })
}
