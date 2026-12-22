// Solo para desarrollo local. No conectar al proxy público.
import {DatabaseSync} from 'node:sqlite'
import {createServer} from 'node:http'
import {Readable} from 'node:stream'
import {readFileSync,existsSync,mkdirSync,writeFileSync} from 'node:fs'
import {randomBytes} from 'node:crypto'
import panel from '../source/dist/server/index.js'
import pair from '../pair/pair-worker.mjs'
process.umask(0o077)
mkdirSync('.local',{recursive:true})
if(!existsSync('.local/secrets.json'))writeFileSync('.local/secrets.json',JSON.stringify({PAIR_SECRET:randomBytes(32).toString('hex'),PLAYLIST_KEY:randomBytes(32).toString('hex')}),{flag:'wx'})
const db=new DatabaseSync('.local/pruebas.sqlite')
if(!db.prepare("select name from sqlite_master where name='devices'").get())db.exec(readFileSync('bd/esquema.sql','utf8'))
const env={...JSON.parse(readFileSync('.local/secrets.json')),DB:{prepare(sql){
 const stmt=db.prepare(sql);let args=[]
 return {bind(...v){args=v;return this},run(){return {meta:stmt.run(...args)}},first(){return stmt.get(...args)},all(){return {results:stmt.all(...args)}}}
}},ASSETS:{async fetch(req){
 let p=new URL(req.url).pathname
 if(p==='/vs_vps.apk')return new Response(readFileSync('android/vs_vps.apk'))
 if(!/^\/(catalogo|reproductor)\/[\w.-]+\.(css|js|webp|jpg|png)$/.test(p))return new Response(null,{status:404})
 const type={js:'text/javascript',css:'text/css',jpg:'image/jpeg',webp:'image/webp',png:'image/png'}[p.split('.').pop()]
 try{return new Response(readFileSync('source/dist/client'+p),{headers:{'Content-Type':type}})}catch{return new Response(null,{status:404})}
}}}
env.PAIR_FETCH=(url,init)=>pair.fetch(new Request(url,init),env)
const host='127.0.0.1:18787',base='http://'+host
createServer(async(q,r)=>{
 try{
 if(q.headers.host!==host || q.headers.origin && q.headers.origin!==base || !/^\/[^/]/.test(q.url)&&q.url!=='/'){r.writeHead(403).end();return}
 const init={method:q.method,headers:q.headers}
 if(!['GET','HEAD'].includes(q.method)){init.body=Readable.toWeb(q);init.duplex='half'}
 const response=await panel.fetch(new Request(base+q.url,init),{...env,ADMIN_AUTHENTICATED:true},{waitUntil:p=>p.catch(()=>{})})
 r.writeHead(response.status,Object.fromEntries(response.headers))
 if(response.body)Readable.fromWeb(response.body).pipe(r);else r.end()
 }catch{r.writeHead(500).end('Error local')}
}).listen(18787,'127.0.0.1',()=>console.log(base))
