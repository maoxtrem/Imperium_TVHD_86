import test from 'node:test'
import assert from 'node:assert/strict'
import {DatabaseSync} from 'node:sqlite'
import {readFileSync} from 'node:fs'
import {createCipheriv,createHash,randomBytes} from 'node:crypto'
import {migrate} from './fase1.mjs'

const sql=name=>readFileSync(new URL('../bd/'+name+'.sql',import.meta.url),'utf8')
const secret=randomBytes(32).toString('hex')
function packed(aad,obj){
  const iv=randomBytes(12)
  const cipher=createCipheriv('aes-256-gcm',createHash('sha256').update('data:'+secret).digest(),iv)
  cipher.setAAD(Buffer.from(aad))
  return iv.toString('base64')+'.'+Buffer.concat([cipher.update(JSON.stringify(obj)),cipher.final(),cipher.getAuthTag()]).toString('base64')
}
function fixture(t){
  const db=new DatabaseSync(':memory:')
  t.after(()=>db.close())
  db.exec(sql('esquema')+'\n'+sql('opcional_varias_listas'))
  db.exec('CREATE TABLE imperium_device_profiles(mac TEXT PRIMARY KEY,device_type TEXT NOT NULL)')
  const query=(s,args=[])=>db.prepare(s).all(...args)
  const panel=(id,kind,d)=>query('INSERT INTO panel_records(id,kind,data) VALUES(?,?,?)',[id,kind,JSON.stringify(d)])
  const mac='02:11:22:33:44:55'
  const service=(id,user)=>({id,server:id,origin:'https://'+id+'.invalid',type:'xc',
    url:'https://'+id+'.invalid/get.php?username='+user+'&password=FAKE_PASSWORD',until:1234})
  for(const dns of ['a','b'])panel(dns,'dns',{name:dns,url:'https://'+dns+'.invalid'})
  panel('owner','user',{username:'Alex',mac,dns:'a'})
  panel('waiting','user',{username:'Alex',mac,dns:'b'})
  panel('event','login',{username:'historical',deviceMac:mac,dns:'b'})
  const payload=packed(mac,{assignments:[{client:'owner',expires:4000,starts:1000,playlist:service('a','Alex')}]})
  query("INSERT INTO devices(mac,device,proof,seen,mode,payload) VALUES(?,'d','123456',55,'live',?)",[mac,payload])
  query("INSERT INTO imperium_device_profiles VALUES(?,'firetv')",[mac])
  query("INSERT INTO demo_windows VALUES('d',100,500)")
  for(const entry of [service('a','Alex'),service('b','Alex'),{id:'m',url:'https://m.invalid/FAKE_PASSWORD'}])
    query("INSERT INTO tv_lists VALUES('d',?,?)",[entry.id,packed(mac+entry.id,entry)])
  return {query,mac}
}

test('preview, stable IDs, distinct providers, manual list and pending assignment',async t=>{
  const {query,mac}=fixture(t)
  const before=query('SELECT * FROM devices')
  const preview=await migrate(query,secret)
  assert.equal(preview.status,'preview')
  assert.equal(query("SELECT name FROM sqlite_master WHERE name LIKE 'f1_%'").length,0)
  const r=await migrate(query,secret,true)
  assert.equal(r.status,'verified')
  assert.equal(r.counts.accounts,2)
  assert.equal(r.counts.device_accounts,2)
  assert.equal(r.counts.playlists,4)
  assert.equal(r.unassignedPanelUsers,1)
  assert.equal(query('SELECT * FROM f1_sources WHERE link_id IS NULL').length,1)
  assert.equal(query('SELECT * FROM f1_login_requests').length,0)
  assert.equal(query('SELECT * FROM f1_devices')[0].mac,mac)
  assert.equal(query('SELECT * FROM f1_demo_windows')[0].expires_ms,500)
  assert.equal((await migrate(query,secret,true)).inserted,0)
  assert.deepEqual(query('SELECT * FROM devices'),before)
  assert.deepEqual(query('PRAGMA foreign_key_check'),[])
  for(const name of Object.keys(r.counts))
    assert.doesNotMatch(JSON.stringify(query('SELECT * FROM f1_'+name)),/FAKE_PASSWORD|123456|get\.php/)
})
test('wrong key or damaged ciphertext blocks import without leaking data',async t=>{
  const {query}=fixture(t)
  const r=await migrate(query,'wrong',true)
  assert.equal(r.status,'blocked')
  assert.equal(r.issues.unreadable_pair_payload,4)
  assert.equal(query('SELECT * FROM f1_devices').length,0)
  assert.doesNotMatch(JSON.stringify(r),/Alex|FAKE_PASSWORD/)
})
test('provider change and orphaned list are not silently assigned',async t=>{
  const {query}=fixture(t)
  query("DELETE FROM panel_records WHERE id='b'")
  query("INSERT INTO tv_lists VALUES('missing','x','unreadable')")
  const r=await migrate(query,secret,true)
  assert.equal(r.issues.changed_endpoint,1)
  assert.equal(r.issues.orphan_list,1)
  assert.equal(r.status,'blocked')
})
test('legacy single assignment and independent expiry windows',async t=>{
  const {query,mac}=fixture(t)
  query("UPDATE devices SET client='owner',expires=1000,payload=?",[packed(mac,{url:'https://a.invalid/get.php?username=Alex'})])
  await migrate(query,secret,true)
  assert.equal(query("SELECT ends_ms FROM f1_sources WHERE source_kind='panel'")[0].ends_ms,1000)
  assert.equal(query("SELECT external_until_ms FROM f1_accounts WHERE provider_id=(SELECT id FROM f1_providers WHERE legacy_id='a')")[0].external_until_ms,1234)
})
test('source drift is reported and previous snapshot retained',async t=>{
  const {query}=fixture(t)
  await migrate(query,secret,true)
  query('UPDATE devices SET revision=42')
  await assert.rejects(migrate(query,secret,true),/projection_drift/)
  assert.equal(query('SELECT legacy_revision FROM f1_devices')[0].legacy_revision,0)
})
test('failure during insert rolls back all shadow rows',async t=>{
  const {query}=fixture(t)
  await assert.rejects(migrate((s,a)=>{
    if(s.startsWith('INSERT INTO f1_sources'))throw Error('simulated')
    return query(s,a)
  },secret,true),/simulated/)
  assert.equal(query('SELECT * FROM f1_devices').length,0)
  assert.equal(query('SELECT * FROM devices').length,1)
})

test('actual Pair registers a second TV, writes a manual list, and reads it after projection',async t=>{
  const {default:pair}=await import('../pair/pair-worker.mjs')
  const {query}=fixture(t)
  const env={PAIR_SECRET:secret,DB:{prepare(sql){
    let params=[]
    return {bind(...args){params=args;return this},
      first(){return query(sql,params)[0]},all(){return {results:query(sql,params)}},
      run(){query(sql,params);return {meta:{changes:query('SELECT changes() n')[0].n}}}}
  }}}
  const call=async data=>(await pair.fetch(new Request('https://pair.invalid/api/services',{
    method:'POST',body:JSON.stringify({androidId:'abcdef1234567890',deviceType:'fire_tv',homeVersion:'58',...data})
  }),env)).json()
  assert.equal((await call({manual:'https://media.invalid/example.m3u'})).saved,true)
  const before=await call({})
  assert.equal(before.sources.length,1)
  const result=await migrate(query,secret,true)
  assert.equal(result.status,'verified')
  assert.equal(result.counts.devices,2)
  assert.equal(result.counts.playlists,5)
  assert.equal(query("SELECT * FROM f1_devices WHERE device_type='fire_tv'").length,1)
  const after=await call({})
  assert.deepEqual(after.sources,before.sources)
  assert.equal(after.display,before.display)
})

test('foreign keys reject a playlist linked to another device',async t=>{
  const {query}=fixture(t)
  query("INSERT INTO devices(mac,device,proof,seen) VALUES('02:11:22:33:44:66','other','654321',55)")
  await migrate(query,secret,true)
  assert.throws(()=>query("UPDATE f1_playlists SET device_id=(SELECT id FROM f1_devices WHERE legacy_device='other')"),/FOREIGN KEY/)
})

test('MariaDB: isolated empty lab only',{skip:process.env.F1_MARIA_TEST!=='yes'},async t=>{
  const {F1_DB_HOST:host,F1_DB_USER:user,F1_DB_PASSWORD:password,F1_DB_NAME:database}=process.env
  assert.match(database||'',/^imperium_f1_lab_test_[a-z0-9_]+$/)
  assert.ok(host&&user&&password)
  const mysql=await import('mysql2/promise')
  const conn=await mysql.createConnection({host,user,password,database,charset:'utf8mb4_bin'})
  t.after(()=>conn.end())
  const run=async (s,args)=>(await conn.query(s,args))[0]
  assert.equal((await run('SHOW TABLES')).length,0,'A fresh empty database is required')
  for (const file of ['source','pair']){
    const ddl=readFileSync(new URL('../'+file+'/mariadb.sql',import.meta.url),'utf8')
    for (const part of ddl.replace(/^--.*$/gm,'').split(';')) if(part.trim()) await run(part)
  }
  const {query}=fixture(t)
  for (const name of ['devices','imperium_device_profiles','demo_windows','panel_records','tv_lists']){
    for(const row of query('SELECT * FROM '+name)){
      const keys=Object.keys(row).filter(k=>k!=='mac_key')
      await run('INSERT INTO '+name+' ('+keys.join(',')+') VALUES ('+keys.map(()=>'?').join(',')+')',keys.map(k=>row[k]))
    }
  }
  await threeTVs(run,[3000,1000,2000])
  const first=await migrate(run,secret,true,true)
  assert.equal(first.status,'verified')
  assert.equal(first.counts.playlists,7)
  await verifyShared(run,true)
  await verifyRequests(run,true)
  assert.equal((await migrate(run,secret,true,true)).inserted,0)
  assert.equal((await run('SELECT * FROM devices')).length,4)
})

import {requestLogin,expireRequests} from './fase1-requests.mjs'

async function threeTVs(run,ends,manual=false){
  for(const n of [1,2,3]){
    const device='test-device-'+n,mac='02:AA:BB:CC:DD:0'+n
    const entry={id:'shared',server:'a',origin:'https://a.invalid',type:'xc',
      url:'https://a.invalid/get.php?username=shared&password=FAKE_PASSWORD',until:ends[n-1]}
    const client='client-'+n
    const payload=manual?packed(mac,{assignments:[{client,playlist:entry,expires:entry.until}]}):null
    await run('INSERT INTO devices(mac,device,proof,seen,mode,payload) VALUES(?,?,?,?,?,?)',
      [mac,device,'555555',123,manual?'live':'pending',payload])
    if(manual) await run('INSERT INTO panel_records(id,kind,data) VALUES(?,?,?)',
      [client,'user',JSON.stringify({username:'shared',dns:'a',mac})])
    else await run('INSERT INTO tv_lists(device,id,payload) VALUES(?,?,?)',[device,entry.id,packed(mac+entry.id,entry)])
  }
}

async function verifyShared(run,maria=false,manual=false){
  const result=await migrate(run,secret,true,maria)
  assert.equal(result.status,'verified')
  const accounts=await run("SELECT * FROM f1_accounts WHERE username_key='shared'")
  assert.equal(accounts.length,1)
  const [account]=accounts
  const links=await run('SELECT * FROM f1_device_accounts WHERE account_id=?',[account.id])
  assert.equal(new Set(links.map(l=>l.device_id)).size,3)
  const rows=await run('SELECT s.ends_ms FROM f1_device_accounts a JOIN f1_sources s ON s.link_id=a.id JOIN f1_playlists p ON p.source_id=s.id WHERE a.account_id=? ORDER BY s.ends_ms',[account.id])
  assert.deepEqual(rows.map(r=>r.ends_ms),[1000,2000,3000])
  assert.equal(account.external_until_ms,null)
  if(!manual){
    assert.equal(result.warnings.expiry_revalidation,1)
    assert.equal(account.identity_state,'needs_revalidation')
  }
  assert.equal((await migrate(run,secret,true,maria)).inserted,0)
}

for(const manual of [true,false])test('one account, three devices and distinct windows: '+(manual?'panel':'TV'),async t=>{
  const {query}=fixture(t)
  await threeTVs(query,[3000,1000,2000],manual)
  await verifyShared(query,false,manual)
})

test('three devices with identical external evidence keep one shared expiry',async t=>{
  const {query}=fixture(t)
  await threeTVs(query,[3000,3000,3000])
  const result=await migrate(query,secret,true)
  assert.deepEqual(result.warnings,{})
  assert.equal(query("SELECT external_until_ms FROM f1_accounts WHERE username_key='shared'")[0].external_until_ms,3000)
})

async function verifyRequests(query,maria=false){
  const devices=await query('SELECT id FROM f1_devices ORDER BY id')
  const attempt={deviceId:devices[0].id,username:'shared',operationId:'fake-operation-001',expiresMs:1000}
  const first=await requestLogin(query,attempt,100)
  assert.deepEqual(await requestLogin(query,attempt,200),first)
  await assert.rejects(requestLogin(query,{...attempt,username:'other'},200),/attempt_conflict/)
  await assert.rejects(requestLogin(query,{...attempt,password:'FAKE'},200),/invalid_attempt/)
  const second=await requestLogin(query,{...attempt,deviceId:devices[1].id},200)
  assert.notEqual(first.id,second.id)
  await expireRequests(query,1000)
  const result=await migrate(query,secret,true,maria)
  assert.equal(result.loginRequests,2)
  assert.equal(result.inserted,0)
  assert.equal((await query("SELECT * FROM f1_login_requests WHERE request_state='expired'")).length,2)
}

test('explicit requests, replay protection, expiry and no implicit grants',async t=>{
  const {query}=fixture(t)
  await threeTVs(query,[3000,1000,2000])
  await migrate(query,secret,true)
  await verifyRequests(query)
})

test('a copied administrative assignment cannot authorize another MAC',async t=>{
  const {query}=fixture(t)
  await threeTVs(query,[1000,2000,3000],true)
  query("UPDATE panel_records SET data=json_set(data,'$.mac','02:AA:BB:CC:DD:01') WHERE id='client-2'")
  const result=await migrate(query,secret,true)
  assert.equal(result.status,'blocked')
  assert.equal(result.issues.panel_owner_mismatch,1)
  assert.equal(query('SELECT * FROM f1_device_accounts').length,0)
})

test('unknown and known expiry cannot silently grant the known date',async t=>{
  const {query}=fixture(t)
  await threeTVs(query,[0,3000,0])
  const r=await migrate(query,secret,true)
  assert.equal(r.warnings.expiry_revalidation,1)
  assert.equal(query("SELECT external_until_ms FROM f1_accounts WHERE username_key='shared'")[0].external_until_ms,null)
})
