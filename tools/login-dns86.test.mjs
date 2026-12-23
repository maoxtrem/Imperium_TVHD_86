import {DatabaseSync} from 'node:sqlite'
import test from 'node:test'
import assert from 'node:assert/strict'
import dns from 'node:dns/promises'
import site from '../source/dist/server/index.js'
import pair from '../pair/pair-worker.mjs'

test('TV and browser share verified DNS associations without sharing device identifiers',async t=>{
 const sql=new DatabaseSync(':memory:')
 t.after(()=>sql.close())
 sql.exec(`
 CREATE TABLE panel_records(id TEXT PRIMARY KEY,kind TEXT,data TEXT);
 CREATE TABLE web_login_limits(id TEXT PRIMARY KEY,period INTEGER,attempts INTEGER);
 CREATE TABLE tv_settings(id INTEGER PRIMARY KEY,config TEXT);
 CREATE TABLE devices(mac TEXT,device TEXT PRIMARY KEY,proof TEXT,seen INTEGER,mode TEXT DEFAULT 'pending',expires INTEGER,payload TEXT);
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
 const res=await web()
 assert.equal(res.status,200)
 const cookie=res.headers.getSetCookie().find(x=>x.startsWith('imperium_device=')).split(';')[0]
 assert.equal((await web(cookie)).status,200)
 assert.equal(records().length,2)
 assert.equal(new Set(records().map(x=>x.deviceMac)).size,2)
 assert.ok(records().every(x=>x.dns==='b'&&x.username==='Alice'))
 assert.ok(!JSON.stringify(records()).includes(account.password))
 assert.deepEqual(contacts,Array(5).fill(servers[1].url))
 add.run('manual','user',JSON.stringify({username:'Alice',dns:'a'}))
 assert.equal((await tv(account)).saved,true)
 assert.equal(contacts.at(-1),servers[0].url)
 add.run('manual2','user',JSON.stringify({username:'Alice',dns:'b'}))
 assert.equal((await web()).status,400)
 assert.equal(contacts.length,6)
})
