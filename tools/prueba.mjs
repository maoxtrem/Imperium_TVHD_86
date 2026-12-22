import {DatabaseSync} from 'node:sqlite'
import {readFileSync} from 'node:fs'
import {createHash,randomBytes} from 'node:crypto'
import assert from 'node:assert/strict'
import panel from '../source/dist/server/index.js'
import pair from '../pair/pair-worker.mjs'
const db=new DatabaseSync(':memory:')
db.exec(readFileSync('bd/esquema.sql','utf8'))
const env={PAIR_SECRET:randomBytes(32).toString('hex'),PLAYLIST_KEY:randomBytes(32).toString('hex'),DB:{prepare(sql){
 const st=db.prepare(sql);let args=[]
 return {bind(...a){args=a;return this},first(){return st.get(...args)},run(){return {meta:st.run(...args)}},all(){return {results:st.all(...args)}}}
}},ASSETS:{fetch:async req=>new Response(readFileSync('android/vs_vps.apk'))}}
env.PAIR_FETCH=(u,o)=>pair.fetch(new Request(u,o),env)
const call=(p,o)=>panel.fetch(new Request('https://panel.imperiumtvhd.com'+p,o),env,{})
for(const path of ['/','/panel','/trial'])assert.equal((await call(path)).status,403)
env.ADMIN_AUTHENTICATED=true
assert.match(await (await call('/')).text(),/vs_vps.apk/)
assert.match(await (await call('/reproductor/')).text(),/Reproductor web/i)
assert.equal((await panel.fetch(new Request('https://webplayer.imperiumtvhd.com/'),env)).status,302)
assert.equal((await pair.fetch(new Request('https://apk.imperiumtvhd.com/'),env)).headers.get('location'),'https://panel.imperiumtvhd.com/vs_vps.apk')
assert.equal(createHash('sha256').update(Buffer.from(await (await call('/vs_vps.apk')).arrayBuffer())).digest('hex'),'946d76ffedf629d68f7be20a71212052bb322a48c0f317b7a4b5fe9e3221069e')
for(let i=0;i<2;i++){
 const r=await call('/api/services',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({androidId:'1234567890abcdef',action:'status'})})
 assert.equal(r.status,200)
}
assert.equal(db.prepare('SELECT count(*) n FROM devices').get().n,1)
db.exec(readFileSync('bd/opcional_varias_listas.sql','utf8'))
assert.equal(db.prepare('pragma integrity_check').get().integrity_check,'ok')
db.close()
console.log('OK — rutas, permisos, APK, registro repetido y esquema SQLite temporal')
