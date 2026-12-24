// node android/build93.mjs && node tools/releases91.test.mjs
import {DatabaseSync} from 'node:sqlite'
import assert from 'node:assert/strict'
import {createHash} from 'node:crypto'
import {builds,releases} from '../android/release.mjs'
const sql=new DatabaseSync(':memory:')
const db={prepare(q){
 const stmt=sql.prepare(q.replace(/ ENGINE=InnoDB.*/,'').replace('INSERT IGNORE','INSERT OR IGNORE'))
 return {bind:(...args)=>({run:()=>({meta:stmt.run(...args)})}),all:()=>({results:stmt.all()})}
}}
const panel=releases(db), pair=releases(db)
const origin='https://panel.imperiumtvhd.com'
const read=async()=> (await panel.admin(new Request(origin+'/admin/releases'))).json()
const write=(data,from=origin)=>panel.admin(new Request(origin+'/admin/releases',{method:'POST',headers:{origin:from,'Content-Type':'application/json'},body:JSON.stringify(data)}))
const download=(service,method='HEAD')=>service.download(new Request(origin+'/vs_vps.apk',{method}))
const {rows}=await read()
assert.equal(rows[0].name,'0.0.1')
assert.equal(rows[0].code,91)
for(const service of [panel,pair]){
 const r=await download(service)
 assert.equal(r.headers.get('X-Imperium-Version-Code'),'91')
 assert.equal(r.headers.get('X-Imperium-Version-Name'),'0.0.1')
 assert.equal(r.headers.get('X-Imperium-Required'),'0')
 assert.equal(r.body,null)
 const full=await download(service,'GET')
 assert.equal(createHash('sha256').update(Buffer.from(await full.arrayBuffer())).digest('hex'),builds[0].sha)
}
const changes={action:'save',current:91,revision:1,code:91,mandatory:true,notes:'Prueba'}
assert.equal((await write(changes,'https://example.invalid')).status,403)
assert.equal((await write({...changes,action:'publish',code:90})).status,400)
assert.equal((await write(changes)).status,200)
assert.equal((await write(changes)).status,409)
assert.equal((await download(pair)).headers.get('X-Imperium-Required'),'1')
assert.equal((await read()).rows[0].notes,'Prueba')
assert.equal((await write({...changes,revision:2,action:'publish',code:92})).status,200)
assert.deepEqual((await read()).rows.map(x=>x.code),[92,91])
assert.equal((await download(pair)).headers.get('X-Imperium-Version-Name'),'0.0.2')
const response=await download(panel,'GET')
assert.equal(createHash('sha256').update(Buffer.from(await response.arrayBuffer())).digest('hex'),builds[1].sha)
assert.equal((await write({...changes,current:92,revision:(await read()).rows[0].revision,action:'publish',code:93})).status,200)
assert.equal((await download(pair)).headers.get('X-Imperium-Version-Code'),'93')
assert.equal((await download(panel)).headers.get('X-Imperium-Version-Name'),'0.0.3')
sql.close()
console.log('Releases 91 → 92 → 93 OK')

