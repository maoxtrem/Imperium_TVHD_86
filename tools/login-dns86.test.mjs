import {DatabaseSync} from 'node:sqlite'
import test from 'node:test'
import assert from 'node:assert/strict'
import dns from 'node:dns/promises'
import site from '../source/dist/server/index.js'
import pair from '../pair/pair-worker.mjs'

function fixture(t){
 const sql=new DatabaseSync(':memory:')
 t.after(()=>sql.close())
 sql.exec(`
 CREATE TABLE panel_records(id TEXT PRIMARY KEY,kind TEXT,data TEXT);
 CREATE TABLE web_login_limits(id TEXT PRIMARY KEY,period INTEGER,attempts INTEGER);
 CREATE TABLE tv_settings(id INTEGER PRIMARY KEY,config TEXT);
 CREATE TABLE devices(mac TEXT,device TEXT PRIMARY KEY,proof TEXT,seen INTEGER,mode TEXT DEFAULT 'pending',expires INTEGER DEFAULT 0,payload TEXT,client TEXT,revision INTEGER DEFAULT 0);
 CREATE TABLE tv_lists(device TEXT,id TEXT,payload TEXT,PRIMARY KEY(device,id));`)
 const DB={prepare(q){
  const st=sql.prepare(q)
  let params=[]
  return {bind(...p){params=p;return this},first:()=>st.get(...params),all:()=>({results:st.all(...params)}),run:()=>({meta:st.run(...params)})}
 }}
 const env={DB,PAIR_SECRET:'pair-test',PLAYLIST_KEY:'web-test',PAIR_FETCH:(url,init)=>pair.fetch(new Request(url,init),env)}
 const servers=['a','b'].map(id=>({id,name:id,url:'https://'+id+'.example.org'}))
 const add=sql.prepare('INSERT INTO panel_records VALUES(?,?,?)')
 for(const s of servers)add.run(s.id,'dns',JSON.stringify(s))
 sql.prepare('INSERT INTO tv_settings VALUES(2,?)').run(JSON.stringify(servers))
 const records=()=>sql.prepare("SELECT data FROM panel_records WHERE kind='login'").all().map(r=>JSON.parse(r.data))
 const contacts=[]
 t.mock.method(dns,'lookup',async()=>[{address:'93.184.216.34'}])
 t.mock.method(globalThis,'fetch',async url=>{
  contacts.push(url.origin)
  return Response.json({user_info:{auth:url.searchParams.get('password')==='test-secret'?1:0,status:'Active'}})
 })
 const origin='https://webplayer.imperiumtvhd.com'
 const post=(path,data,cookie='')=>site.fetch(new Request(origin+path,{method:'POST',headers:{origin,cookie,'content-type':'application/json'},body:JSON.stringify(data)}),env,{})
 const tv=(data={})=>post('/api/services',{androidId:'1234567890abcdef',...data}).then(r=>r.json())
 return {tv,sql,env,post,contacts,servers,add,records}
}
test('TV and browser share verified DNS associations without sharing device identifiers',async t=>{
 const {tv,sql,env,post,contacts,servers,add,records}=fixture(t)
 const account={user:'Alice',password:'test-secret',service:'auto'}
 const web=(cookie='')=>post('/reproductor/acceso',{username:'Alice',password:account.password,service:'auto'},cookie)
 const menu=await tv()
 assert.equal(menu.services[0].id,'auto')
 assert.ok((await tv(account)).error)
 assert.equal((await web()).status,400)
 assert.equal(contacts.length,0)
 const service=menu.services[2].id
 assert.ok((await tv({...account,service,password:'bad'})).error)
 assert.equal(records().length,0)
 assert.equal((await tv({...account,service})).saved,true)
 assert.equal((await tv(account)).saved,true)
 assert.equal(records().length,1)
 assert.ok(menu.display.includes(records()[0].deviceMac))
 assert.equal((await tv({...account,user:'Bob',service})).saved,true)
 const saved=await tv({action:'open'})
 assert.equal(saved.lists.length,2)
 assert.equal(new Set(saved.lists.map(x=>x.label)).size,2)
 const res=await web()
 assert.equal(res.status,200)
 const cookie=res.headers.getSetCookie().find(x=>x.startsWith('imperium_device=')).split(';')[0]
 assert.equal((await web(cookie)).status,200)
 assert.equal(records().length,3)
 assert.equal(new Set(records().map(x=>x.deviceMac)).size,2)
 assert.ok(records().every(x=>x.dns==='b'&&['Alice','Bob'].includes(x.username)))
 assert.ok(!JSON.stringify(records()).includes(account.password))
 assert.deepEqual(contacts,Array(6).fill(servers[1].url))
 add.run('manual','user',JSON.stringify({username:'Alice',dns:'a'}))
 assert.equal((await tv(account)).saved,true)
 assert.equal(contacts.at(-1),servers[0].url)
 add.run('manual2','user',JSON.stringify({username:'Alice',dns:'b'}))
 assert.equal((await web()).status,400)
 assert.equal(contacts.length,7)
})

test('Panel keeps two independent lists per MAC and removes only the selected one',async t=>{
 const {tv,sql,env,post}=fixture(t)
 env.ADMIN_AUTHENTICATED=true
 await tv()
 const {mac,proof}=sql.prepare('SELECT mac,proof FROM devices').get()
 const panel=async body=>(await post('/panel',body)).json()
 const save=(name,dns,pairCode=proof,id,until='2099-01-01T12:00')=>panel({action:'save',kind:'user',id,data:{
   name,username:name,mac,dns,password:'secret',protect:'0',pairCode,until
 }})
 const lists=async()=> (await tv({action:'open'})).lists?.map(x=>x.label).sort()||[]
 const first=await save('Ana','a')
 assert.equal(first.tvLink,'active',first.warning||first.error)
 const id=first.rows.find(r=>r.kind==='user').id
 const second=await save('Ben','b',proof==='111111'?'111112':'111111')
 assert.equal(second.tvLink,'failed')
 assert.deepEqual(await lists(),['Ana'])
 const other=second.rows.find(r=>r.kind==='user'&&r.id!==id).id
 assert.equal((await save('Ben','b',proof,other)).tvLink,'active')
 assert.deepEqual(await lists(),['Ana','Ben'])
 assert.match((await save('Ana','a')).error,/ya está/)
 const devices=await panel({action:'tv',data:{op:'list'}})
 assert.equal(devices.rows[0].clients.length,2)
 assert.equal(devices.rows[0].payload,undefined)
 await save('Ana','a','',id,'2020-01-01T12:00')
 assert.deepEqual(await lists(),['Ben'])
 await save('Ana','a','',id)
 assert.deepEqual(await lists(),['Ana','Ben'])
 await panel({action:'delete',id})
 assert.deepEqual(await lists(),['Ben'])
 await panel({action:'tv',data:{op:'revoke',mac}})
 assert.deepEqual(await lists(),[])
})

test('An older encrypted assignment survives a second activation and concurrent updates',async t=>{
 const {tv,sql,env}=fixture(t)
 await tv()
 const {mac,proof}=sql.prepare('SELECT mac,proof FROM devices').get()
 const enc=new TextEncoder()
 const raw=await crypto.subtle.digest('SHA-256',enc.encode('data:'+env.PAIR_SECRET))
 const key=await crypto.subtle.importKey('raw',raw,'AES-GCM',false,['encrypt'])
 const iv=crypto.getRandomValues(new Uint8Array(12))
 const original={name:'Original',id:'1',url:'https://a.example.org/first'}
 const payload=await crypto.subtle.encrypt({name:'AES-GCM',iv,additionalData:enc.encode(mac)},key,enc.encode(JSON.stringify(original)))
 const encrypted=Buffer.from(iv).toString('base64')+'.'+Buffer.from(payload).toString('base64')
 const expires=Date.now()+86400000
 sql.prepare("UPDATE devices SET mode='live',client='first',payload=?,expires=? WHERE mac=?").run(encrypted,expires,mac)
 const activate=async client=>(await pair.fetch(new Request('https://pair.imperiumtvhd.com/pair',{
   method:'POST',headers:{'X-Imperium':env.PAIR_SECRET,'Content-Type':'application/json'},
   body:JSON.stringify({op:'live',client,mac,proof,expires,playlist:{name:client,url:'https://a.example.org/'+client}})
 }),env)).json()
 const changes=await Promise.all(['second','third'].map(activate))
 assert.ok(changes.every(x=>x.linked))
 assert.deepEqual((await tv({action:'open'})).lists.map(x=>x.label).sort(),['Original','second','third'])
 assert.equal((await tv({homeVersion:'58'})).sources.length,3)
 const other=await env.PAIR_FETCH('https://pair.imperiumtvhd.com/api/services',{method:'POST',body:JSON.stringify({androidId:'abcdef1234567890',action:'open'})})
 assert.equal((await other.json()).lists,undefined)
})
