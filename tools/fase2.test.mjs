import assert from 'node:assert/strict'
import {DatabaseSync} from 'node:sqlite'
import dns from 'node:dns/promises'
import pair from '../pair/pair-worker.mjs'
import {mobile,redeemMobile} from '../source/mobile.mjs'
import {loginProvider} from '../pair/public-host.mjs'
import {Readable} from 'node:stream'
const sql=new DatabaseSync(':memory:')
sql.exec(`CREATE TABLE panel_records(id TEXT PRIMARY KEY,kind TEXT,data TEXT);
CREATE TABLE devices(mac TEXT,device TEXT PRIMARY KEY,proof TEXT,seen INTEGER,mode TEXT,expires INTEGER,client TEXT,payload TEXT);
CREATE TABLE tv_settings(id INTEGER PRIMARY KEY, config TEXT);
CREATE TABLE tv_lists(device TEXT,id TEXT,payload TEXT,PRIMARY KEY(device,id));`)
const db={prepare(q){const st=sql.prepare(q);let args=[];return {bind(...values){args=values;return this},first:()=>st.get(...args),all:()=>({results:st.all(...args)}),run:()=>({meta:st.run(...args)})}}}
import {readFileSync} from 'node:fs'
import panel from '../source/dist/server/index.js'
import {importDirectory} from '../pair/phase2.mjs'
process.env.IMPERIUM_PHASE2='1'
sql.exec('CREATE TABLE imperium_device_profiles(mac TEXT PRIMARY KEY,device_type TEXT)')
for(const file of ['fase1','fase2'])sql.exec(readFileSync(new URL('../bd/'+file+'.sql',import.meta.url),'utf8'))
db.transaction=async work=>{
 sql.exec('BEGIN')
 try{const r=await work(db);sql.exec('COMMIT');return r}
 catch(e){sql.exec('ROLLBACK');throw e}
}
const servers=Array.from({length:100},(_,i)=>({id:'p'+i,name:'P'+i,url:'https://p'+i+'.provider.org'}))
for(const s of servers)sql.prepare("INSERT INTO panel_records VALUES (?,'dns',?)").run(s.id,JSON.stringify(s))
sql.prepare('INSERT INTO tv_settings VALUES(2,?)').run(JSON.stringify(servers))
dns.lookup=async()=>[{address:'8.8.8.8'}]
const calls=[]
global.fetch=async url=>{
 calls.push(url.hostname)
 return Response.json({user_info:{auth:url.searchParams.get('password')==='ok'?1:0}})
}
const origin='https://panel.imperiumtvhd.com'
const env={DB:db,PAIR_SECRET:'test',PHASE2:true,ADMIN_AUTHENTICATED:true,PAIR_FETCH:(url,init)=>pair.fetch(new Request(url,init),env)}
const forward=req=>panel.fetch(req,env,{})
const admin=async(action,id,service)=>(await forward(new Request(origin+'/panel',{method:'POST',headers:{origin,'content-type':'application/json'},body:JSON.stringify({action,id,data:typeof service==='object'?service:{service}})}))).json()
const make=data=>new Request(origin+'/api/services',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({androidId:'abcd1234',deviceType:'fire_tv',...data})})
const login=async(user,password='ok',more={})=>(await forward(make({service:'auto',user,password,...more}))).json()
const count=t=>sql.prepare('SELECT count(*) n FROM '+t).get().n
assert.equal((await login('unknown')).pending,true)
await login('unknown')
assert.equal(count('f1_login_requests'),1)
assert.equal(calls.length,0)
const unauthorized=await panel.fetch(new Request(origin+'/panel',{method:'POST',headers:{origin,'content-type':'application/json'},body:JSON.stringify({action:'phase2List'})}),{...env,ADMIN_AUTHENTICATED:false},{})
assert.equal(unauthorized.status,403)
const {requests,choices}=await admin('phase2List')
assert.equal((await admin('phase2List')).pending,1)
assert.equal(requests[0].device_type,'fire_tv')
assert.equal(choices.length,100)
assert.ok((await admin('phase2Assign',requests[0].id,choices[17].id)).ok)
assert.ok((await admin('phase2Assign',requests[0].id,choices[2].id)).error)
assert.ok((await login('unknown','bad')).error)
assert.equal(count('tv_lists'),0)
assert.ok((await login('unknown')).saved)
assert.ok((await login('unknown')).saved)
assert.equal(count('tv_lists'),1)
sql.exec("DELETE FROM f2_routes; UPDATE f1_accounts SET identity_state='provisional'")
assert.ok((await login('unknown')).saved)
assert.equal(count('tv_lists'),1)
const other={androidId:'abcd1235'}
sql.exec("UPDATE f1_accounts SET external_until_ms=1")
assert.ok((await login('unknown','ok',other)).pending)
sql.exec("UPDATE f1_accounts SET external_until_ms=NULL")
assert.ok((await login('unknown','bad',other)).error)
assert.equal(count('tv_lists'),1)
assert.ok((await login('unknown','ok',other)).saved)
assert.equal((await admin('phase2List')).pending,0)
assert.equal(count('f1_accounts'),1)
assert.equal(count('f1_device_accounts'),2)
assert.equal(count('tv_lists'),2)
assert.deepEqual(calls,Array(6).fill('p17.provider.org'))
const mobileDevice=await post('start',{auto:true})
assert.ok((await post('send',{id:mobileDevice.id,user:'unknown',password:'ok'})).receipt)
assert.ok((await post('poll',{id:mobileDevice.id,key:mobileDevice.key})).ready)
assert.ok((await (await redeemMobile(make({androidId:'abcd1237',qrId:mobileDevice.id,qrKey:mobileDevice.key}),forward)).json()).saved)
assert.equal(calls.pop(),'p17.provider.org')
assert.equal(count('tv_lists'),3)
const now=Date.now()
const input={complete:true,expiresMs:now+60000,providers:servers.map(s=>({id:s.id,origin:s.url,complete:true,users:s.id==='p42'?['shared','unique','rollback']:['shared']}))}
await importDirectory(db,servers,input,now)
await assert.rejects(importDirectory(db,servers,{...input,complete:false},now))
assert.ok((await login('shared')).pending)
assert.equal(calls.length,6)
assert.ok((await login('unique')).saved)
assert.equal(calls.at(-1),'p42.provider.org')
sql.exec("CREATE TRIGGER fail BEFORE INSERT ON panel_records WHEN NEW.kind='login' BEGIN SELECT RAISE(ABORT,'fail'); END")
assert.ok((await login('rollback')).error)
assert.equal(count('tv_lists'),4)
assert.equal(count('f1_accounts'),2)
sql.exec('DROP TRIGGER fail')
async function post(action,data){
 const req=Readable.from([JSON.stringify({action,...data})])
 Object.assign(req,{method:'POST',headers:{origin,'content-type':'application/json'}})
 let result
 await mobile(req,{writeHead(status){assert.equal(status,200)},end(body){result=JSON.parse(body)}},new URL(origin+'/movil/'+action),db)
 return result
}
const {id,key}=await post('start',{auto:true})
const data={id,user:'unknown',password:'ok'}
const link={mac:requests[0].mac,username:'unknown',service:choices[3].id}
const beforeSelect=calls.length
assert.ok((await login('unknown','ok',{service:choices[3].id})).error)
assert.ok((await admin('phase2Link',null,link)).ok)
const menu=(await login('unknown')).choices
assert.deepEqual(menu.map(x=>x.name),['P3','P17'])
assert.equal(calls.length,beforeSelect)
assert.ok((await login('unknown','ok',{...other,service:menu[0].id})).error)
assert.ok((await login('other','ok',{service:menu[0].id})).error)
assert.equal(calls.length,beforeSelect)
const {receipt}=await post('send',data)
assert.ok(receipt)
assert.ok((await post('poll',{id,key})).ready)
const redeem=async qrKey=>(await redeemMobile(make({qrId:id,qrKey}),forward)).json()
assert.ok((await redeem('wrong')).error)
assert.ok((await redeem(key)).error)
const status=await post('status',{id,receipt})
assert.deepEqual(status.choices,menu)
assert.equal(calls.length,beforeSelect)
await post('status',{id,receipt,service:menu[0].id})
assert.ok((await post('poll',{id,key})).ready)
assert.ok((await redeem(key)).saved)
assert.equal(calls.at(-1),'p3.provider.org')
assert.ok((await redeem(key)).error)
assert.equal(count('tv_lists'),5)
assert.equal((await login('unknown')).choices.length,2)
assert.ok((await login('unknown','ok',{service:menu[1].id})).saved)
assert.equal(calls.at(-1),'p17.provider.org')
const visible=async()=> (await forward(make({homeVersion:'58'}))).json()
const beforeUnlink=await visible()
assert.equal(beforeUnlink.services.length,1)
assert.equal(beforeUnlink.services[0].id,'auto')
assert.equal(beforeUnlink.sources.length,3)
assert.ok((await admin('phase2Unlink',null,link)).ok)
assert.equal((await visible()).sources.length,2)
assert.ok((await login('unknown','ok',{service:menu[0].id})).error)
assert.ok((await login('unknown')).saved)
assert.ok((await admin('phase2Link',null,link)).ok)
assert.equal((await login('unknown')).choices.length,2)
const second=await post('start',{auto:true})
assert.ok((await post('send',{id:second.id,user:'unique',password:'ok'})).receipt)
assert.ok((await post('poll',{id:second.id,key:second.key})).ready)
assert.ok((await (await redeemMobile(make({qrId:second.id,qrKey:second.key}),forward)).json()).saved)
assert.equal(calls.at(-1),'p42.provider.org')
sql.exec("UPDATE f2_snapshot SET expires_ms=1")
assert.ok((await login('unique','ok',{androidId:'abcd1235'})).pending)
sql.exec("UPDATE f1_login_requests SET expires_ms=1")
assert.equal((await admin('phase2List')).requests.length,0)
sql.exec('DELETE FROM f2_snapshot')
const previous=calls.length
assert.ok((await login('unknown','ok',{androidId:'abcd1236'})).pending)
assert.equal(calls.length,previous)
const before=calls.length
sql.exec("DELETE FROM panel_records WHERE id='p17'")
assert.ok((await login('unknown')).error)
assert.equal(calls.length,before)
sql.prepare("INSERT INTO panel_records VALUES (?,'dns',?)").run('p17',JSON.stringify(servers[17]))
sql.prepare('UPDATE tv_settings SET config=? WHERE id=2').run(JSON.stringify([servers[0]]))
sql.exec("DELETE FROM panel_records WHERE kind='dns' AND id<>'p0'")
assert.ok((await login('single')).pending)
const req=(await admin('phase2List')).requests.find(x=>x.username_key==='single')
assert.ok((await admin('phase2Assign',req.id,choices[0].id)).ok)
assert.ok((await login('single')).saved)
assert.equal(calls.at(-1),'p0.provider.org')
assert.equal(count('tv_lists'),6)
assert.equal(count('f1_devices'),4)
const html=readFileSync(new URL('../source/page.html',import.meta.url),'utf8')
const stats=Function(html.slice(html.indexOf('function accountStats'),html.indexOf('function metricRows'))+';return accountStats')()
const row={username:'u',dns:'a',mac:'a',source:'tv'}
const totals=stats([row,{...row,mac:'b'},{...row,source:'web',mac:'c'},{...row,dns:'b',until:'2021'}],'2026')
assert.equal(totals.accounts.length,2)
assert.equal(totals.apk,2)
assert.equal(totals.web,1)
assert.deepEqual(totals.accounts.map(x=>x.state),[2,0])
sql.close()
console.log('OK F2 · 100 DNS, MAC, asignación, duplicados, directorio, rollback, QR')
