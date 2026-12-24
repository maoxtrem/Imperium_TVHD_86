import assert from 'node:assert/strict'
import {mobile,redeemMobile} from '../source/mobile.mjs'
import {loginProvider} from '../pair/public-host.mjs'
import http from 'node:http'
const srv=http.createServer((req,res)=>mobile(req,res,new URL(req.url,'https://panel.imperiumtvhd.com')))
await new Promise(ok=>srv.listen(0,'127.0.0.1',ok))
try{
const url='http://127.0.0.1:'+srv.address().port+'/movil'
const post=(action,data={})=>fetch(url+'/'+action,{method:'POST',headers:{'Content-Type':'application/json',Origin:'https://panel.imperiumtvhd.com'},body:JSON.stringify({action,...data})})
const html=await (await fetch(url)).text()
new Function(html.split('<script nonce=')[1].split('">')[1].split('</script>')[0])
const {id,key,svg}=await(await post('start')).json()
assert(svg.includes('<svg'))
const data={user:'test',password:'x'}
assert.equal((await post('send',{id,...data})).status,200)
assert.equal((await post('send',{id,...data})).status,403)
assert.equal((await post('poll',{id,key:'wrong'})).status,403)
assert.deepEqual(await(await post('poll',{id,key})).json(),data)
assert.equal((await post('poll',{id,key})).status,410)
const androidId='0123456789abcdef'
const service=(body,fn)=>redeemMobile(new Request('https://panel.imperiumtvhd.com/api/services',{method:'POST',body:JSON.stringify(body)}),fn)
let calls=0
for(const valid of [true,false]){
 const tv=await(await post('start',{auto:true})).json()
 const {receipt}=await(await post('send',{id:tv.id,...data})).json()
 const status=async()=> (await(await post('status',{id:tv.id,receipt})).json()).state
 assert.equal(await status(),'pending')
 const qr={androidId,qrId:tv.id,qrKey:tv.key}
 const forward=async req=>{
  calls++
  assert.deepEqual(await req.json(),{androidId,homeVersion:'58',service:'auto',...data})
  return Response.json(valid?{saved:true,playlist:'test'}:{error:'invalid'})
 }
 assert.ok((await(await service(qr,forward)).json()).error)
 const ready=await(await post('poll',{id:tv.id,key:tv.key})).json()
 assert.deepEqual(ready,{ready:true,state:'pending'})
 assert.ok((await(await service({...qr,qrKey:'invalid'},forward)).json()).error)
 const reply=await(await service(qr,forward)).json()
 assert.equal(!!reply.saved,valid)
 assert.equal(await status(),valid?'success':'failed')
 assert.ok((await(await service(qr,forward)).json()).error)
 assert.equal((await post('send',{id:tv.id,...data})).status,403)
}
assert.equal(calls,2)
await service(data,async req=>assert.deepEqual(await req.json(),data))
const db={prepare:()=>({bind:()=>({all:async()=>({results:[{kind:'user',data:JSON.stringify({username:'test',dns:'b'})}]})})})}
const servers=[{id:'a'},{id:'b'}]
assert.equal((await loginProvider(db,servers,'test')).id,'b')
assert.equal(await loginProvider(db,servers,'unknown'),null)
console.log('OK')
}finally{srv.close()}
