import {mobile,redeemMobile} from './mobile.mjs'
import http from 'node:http'
import {Readable} from 'node:stream'
import fs from 'node:fs'
import path from 'node:path'
import {readFile} from 'node:fs/promises'
import site from './dist/server/index.js'
import {db} from './mariadb.mjs'
import {adminOr401} from '../production/security.mjs'

const port=Number(process.env.PORT||8787)
const root=path.resolve(import.meta.dirname,'..')
const clientDir=path.resolve(import.meta.dirname,'dist/client')
// The signed artifact and its advertised release always use the same version code.
import {releaseCode,releases} from '../android/release.mjs'
const versions=releases(db)
const assets={async fetch(request){
  const url=new URL(request.url)
  if(url.pathname==='/vs_vps.apk')return versions.download(request)
  const relative=decodeURIComponent(url.pathname).replace(/^\/+/,''),file=path.resolve(clientDir,relative)
  if(!file.startsWith(clientDir+path.sep)||!fs.existsSync(file)||!fs.statSync(file).isFile())return new Response(null,{status:404})
  const types={'.html':'text/html;charset=utf-8','.js':'text/javascript','.css':'text/css','.png':'image/png','.webp':'image/webp','.txt':'text/plain;charset=utf-8'}
  return new Response(request.method==='HEAD'?null:fs.createReadStream(file),{headers:{'Content-Type':types[path.extname(file)]||'application/octet-stream'}})
}}
function envFor(request,admin){return {PHASE2:process.env.IMPERIUM_PHASE2==='1',DB:db,ASSETS:assets,PLAYLIST_KEY:process.env.PLAYLIST_KEY||process.env.IMPERIUM_PLAYLIST_KEY,PAIR_SECRET:process.env.PAIR_SECRET||process.env.IMPERIUM_PAIR_SECRET,PAIR_ENDPOINT:process.env.PAIR_ENDPOINT||process.env.IMPERIUM_PAIR_ENDPOINT,ADMIN_AUTHENTICATED:admin,PAIR_FETCH:(url,init)=>fetch(new URL('/pair',process.env.PAIR_INTERNAL_URL||'http://imperium-tvhd-86-pair:8788'),init)}}
http.createServer(async(incoming,outgoing)=>{try{
  const protocol=String(incoming.headers['x-forwarded-proto']||'http').split(',')[0],url=new URL(incoming.url||'/',`${protocol}://${incoming.headers.host||`localhost:${port}`}`)
  const host=String(incoming.headers.host||'').split(':')[0].toLowerCase()
  if(host==='panel.imperiumtvhd.com' && ['/movil','/movil/start','/movil/send','/movil/poll','/movil/status'].includes(url.pathname))return await mobile(incoming,outgoing,url,db)
  const admin=host==='panel.imperiumtvhd.com'&&!['/vs_vps.apk','/api/services'].includes(url.pathname)
  if(admin){const denied=adminOr401(incoming);if(denied){outgoing.writeHead(denied.status,Object.fromEntries(denied.headers));return outgoing.end(await denied.text())}}
  const manage=host==='panel.imperiumtvhd.com'&&url.pathname==='/admin/releases'
  if(manage&&Number(incoming.headers['content-length']||0)>12000){outgoing.writeHead(413);return outgoing.end()}
  const chunks=[];if(!['GET','HEAD'].includes(incoming.method))for await(const chunk of incoming)chunks.push(chunk)
  const headers=new Headers();for(const [name,value] of Object.entries(incoming.headers))if(value!=null)headers.set(name,Array.isArray(value)?value.join(', '):value)
  const init={method:incoming.method,headers};if(!['GET','HEAD'].includes(incoming.method))init.body=Buffer.concat(chunks)
  const request=new Request(url,init)
  const forward=req=>site.fetch(req,envFor(incoming,admin),{})
  const response=manage?await versions.admin(request):host==='panel.imperiumtvhd.com'&&url.pathname==='/api/services'&&incoming.method==='POST'
   ?await redeemMobile(request,forward):await forward(request)
  const responseHeaders=Object.fromEntries(response.headers),cookies=response.headers.getSetCookie?.();if(cookies?.length)responseHeaders['set-cookie']=cookies
  outgoing.writeHead(response.status,responseHeaders);if(incoming.method==='HEAD'||!response.body)return outgoing.end();Readable.fromWeb(response.body).pipe(outgoing)
}catch(error){console.error(error);if(!outgoing.headersSent)outgoing.writeHead(500,{'content-type':'application/json'});outgoing.end(JSON.stringify({error:'Server error.'}))}}).listen(port,'0.0.0.0',()=>console.log(`Imperium TVHD ${releaseCode} listening on :${port}`))
