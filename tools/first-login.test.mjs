import assert from 'node:assert/strict'
import {DatabaseSync} from 'node:sqlite'
import dns from 'node:dns/promises'
import pair from '../pair/pair-worker.mjs'
import {mobile,redeemMobile} from '../source/mobile.mjs'
import {loginProvider} from '../pair/public-host.mjs'
import {Readable} from 'node:stream'
const sql=new DatabaseSync(':memory:')
sql.exec(`CREATE TABLE panel_records(id TEXT PRIMARY KEY,kind TEXT,data TEXT);
CREATE TABLE devices(mac TEXT,device TEXT PRIMARY KEY,proof TEXT,seen INTEGER,mode TEXT,expires INTEGER,payload TEXT);
CREATE TABLE tv_settings(id INTEGER PRIMARY KEY, config TEXT);
CREATE TABLE tv_lists(device TEXT,id TEXT,payload TEXT,PRIMARY KEY(device,id));`)
const db={prepare(q){const st=sql.prepare(q);let args=[];return {bind(...values){args=values;return this},first:()=>st.get(...args),all:()=>({results:st.all(...args)}),run:()=>st.run(...args)}}}
const servers=['a','b'].map(id=>({id,name:id,url:'https://'+id+'.provider.org',loginPrefix:id+'_'}))
for(const s of servers)sql.prepare("INSERT INTO panel_records VALUES (?,'dns',?)").run(s.id,JSON.stringify(s))
sql.prepare('INSERT INTO tv_settings VALUES(2,?)').run(JSON.stringify(servers))
dns.lookup=async()=>[{address:'8.8.8.8'}]
const calls=[]
delete process.env.IMPERIUM_DIRECTORY_URL
global.fetch=async(url,opts)=>{
 if(url.hostname==='directory.provider.org'){
 assert.deepEqual(JSON.parse(opts.body),{username:'new'})
 return Response.json({dns:servers[1].url})
 }
 calls.push(url.hostname)
 return Response.json({user_info:{auth:url.searchParams.get('password')==='ok'?1:0}})
}
const origin='https://panel.example.org'
const forward=req=>pair.fetch(req,{DB:db,PAIR_SECRET:'test'})
const make=data=>new Request(origin+'/api/services',{method:'POST',body:JSON.stringify({androidId:'abcd1234',...data})})
const login=async(user,password='ok')=>(await forward(make({service:'auto',user,password}))).json()
assert.ok((await login('unknown')).error)
assert.equal(calls.length,0)
assert.ok((await login('b_first','bad')).error)
const count=()=>sql.prepare('SELECT count(*) n FROM tv_lists').get().n
assert.equal(count(),0)
assert.equal(sql.prepare("SELECT count(*) n FROM panel_records WHERE kind='login'").get().n,0)
assert.equal((await login('b_first')).saved,true)
const saved=JSON.parse(sql.prepare("SELECT data FROM panel_records WHERE kind='login'").get().data)
assert.equal(saved.deviceMac,sql.prepare('SELECT mac FROM devices').get().mac)
assert.equal(saved.dns,'b')
assert.equal(await loginProvider(db,servers.map(x=>({...x,loginPrefix:'x_'})),'x_1'),null)
process.env.IMPERIUM_DIRECTORY_URL='https://directory.provider.org/find'
process.env.IMPERIUM_DIRECTORY_TOKEN='fake'
assert.equal((await login('new')).saved,true)
delete process.env.IMPERIUM_DIRECTORY_URL
async function post(action,data){
 const req=Readable.from([JSON.stringify({action,...data})])
 Object.assign(req,{method:'POST',headers:{origin,'content-type':'application/json'}})
 let result
 await mobile(req,{writeHead(status){assert.equal(status,200)},end(body){result=JSON.parse(body)}},new URL(origin+'/movil/'+action),db)
 return result
}
const {id,key}=await post('start',{auto:true})
const data={id,user:'unknown',password:'ok'}
const {choices}=await post('send',data)
assert.equal(choices.length,2)
assert.ok((await post('send',{...data,service:choices[1].id})).receipt)
assert.ok((await post('poll',{id,key})).ready)
assert.ok((await (await redeemMobile(make({qrId:id,qrKey:key}),forward)).json()).saved)
assert.equal((await login('unknown')).saved,true)
assert.equal(count(),3)
assert.deepEqual(calls,Array(5).fill('b.provider.org'))
sql.close()
console.log('OK: first login, MAC, directory, QR, routing, failure and playlist retention')
