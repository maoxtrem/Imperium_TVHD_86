import {releaseCode,apk} from '../android/release.mjs'
import http from 'node:http'
import {Readable} from 'node:stream'
import fs from 'node:fs'
import path from 'node:path'
import site from './pair-worker.mjs'
import {db} from './mariadb.mjs'

const port=Number(process.env.PORT||8788),clientDir=path.resolve(import.meta.dirname,'../source/dist/client/reproductor'),root=((process.env.PUBLIC_BASE_URL||'https://pair.imperiumtvhd.com/').replace(/\/+$/,''))+'/'
const assets={async fetch(request){const url=new URL(request.url);let relative=decodeURIComponent(url.pathname).replace(/^\/+/,''),file=path.resolve(clientDir,relative);if(relative==='fire.apk'||relative==='vs_vps.apk'){
 if(!fs.existsSync(apk))return new Response(null,{status:404})
 return new Response(request.method==='HEAD'?null:fs.createReadStream(apk),{headers:{'Content-Type':'application/vnd.android.package-archive','Content-Length':String(fs.statSync(apk).size),'X-Imperium-Version-Code':String(releaseCode),'Cache-Control':'no-store'}})
}
if(!file.startsWith(clientDir+path.sep))return new Response(null,{status:404});if(!fs.existsSync(file)||!fs.statSync(file).isFile())return new Response(null,{status:404});const types={'.html':'text/html;charset=utf-8','.js':'text/javascript','.css':'text/css','.png':'image/png','.webp':'image/webp','.apk':'application/vnd.android.package-archive','.txt':'text/plain;charset=utf-8'};return new Response(request.method==='HEAD'?null:fs.createReadStream(file),{headers:{'Content-Type':types[path.extname(file)]||'application/octet-stream'}})}}
const env={DB:db,ASSETS:assets,PAIR_SECRET:process.env.PAIR_SECRET||process.env.IMPERIUM_PAIR_SECRET,PLAYLIST_KEY:process.env.PLAYLIST_KEY||process.env.IMPERIUM_PLAYLIST_KEY,PUBLIC_BASE_URL:root}
http.createServer(async(incoming,outgoing)=>{try{const protocol=String(incoming.headers['x-forwarded-proto']||'http').split(',')[0],url=new URL(incoming.url||'/',`${protocol}://${incoming.headers.host||`localhost:${port}`}`),chunks=[];if(!['GET','HEAD'].includes(incoming.method))for await(const chunk of incoming)chunks.push(chunk);const headers=new Headers();for(const [name,value] of Object.entries(incoming.headers))if(value!=null)headers.set(name,Array.isArray(value)?value.join(', '):value);const init={method:incoming.method,headers};if(!['GET','HEAD'].includes(incoming.method))init.body=Buffer.concat(chunks);const response=await site.fetch(new Request(url,init),env);const responseHeaders=Object.fromEntries(response.headers),cookies=response.headers.getSetCookie?.();if(cookies?.length)responseHeaders['set-cookie']=cookies;outgoing.writeHead(response.status,responseHeaders);if(incoming.method==='HEAD'||!response.body)return outgoing.end();Readable.fromWeb(response.body).pipe(outgoing)}catch(error){console.error(error);if(!outgoing.headersSent)outgoing.writeHead(500,{'content-type':'application/json'});outgoing.end(JSON.stringify({error:'Server error.'}))}}).listen(port,'0.0.0.0',()=>console.log(`Imperium TVHD Pair ${releaseCode} listening on :${port}`))
