// Run after npm run build. No network or production data required.
import assert from 'node:assert/strict'
import test from 'node:test'
import site from '../source/dist/server/index.js'
import pair from '../pair/pair-worker.mjs'

test('Web and TV validate the same provider before granting access',async t=>{
  let saved=0, calls=0
  const servers=[{name:'Test',id:'test',url:'https://imperium-tv.us'},{name:'Other',id:'other',url:'https://other.invalid'}]
  const DB={prepare(sql){return {
    bind(){return this},
    async first(){
      if(sql.includes('tv_settings'))return {config:JSON.stringify(servers)}
      if(sql.includes('devices'))return {mac:'02:00:00:00:00:01'}
      if(sql.includes('attempts'))return {attempts:1}
    },
    async all(){return {results:[]}},
    async run(){if(sql.includes('INTO tv_lists'))saved++}
  }}}
  const env={DB,PAIR_SECRET:'test-key',PLAYLIST_KEY:'test-playlist',
    PAIR_FETCH:(url,init)=>pair.fetch(new Request(url,init),env)}
  const origin='https://webplayer.imperiumtvhd.com'
  const request=(path,body)=>site.fetch(new Request(origin+path,body?{
    method:'POST',headers:{origin,'Content-Type':'application/json'},body:JSON.stringify(body)
  }:{}),env,{})
  t.mock.method(globalThis,'fetch',async (url,options)=>{
    calls++
    assert.equal(url.origin,'https://imperium-tv.us')
    assert.equal(url.pathname,'/player_api.php')
    assert.equal(options.redirect,'error')
    assert.equal(url.searchParams.get('username'),'test')
    const password=url.searchParams.get('password')
    assert.ok(['valid+&','bad','blocked','expired','offline'].includes(password))
    if(password==='offline')throw Error('network')
    return Response.json({user_info:{auth:password==='bad'?0:1,status:password==='blocked'?'Disabled':'Active',exp_date:password==='expired'?1:null}})
  })
  const options=await (await request('/reproductor/servicios')).json()
  assert.equal(options.services.length,1)
  assert.equal(options.services[0].url,undefined)
  const service=options.services[0].id
  const web=(password,id=service)=>request('/reproductor/acceso',{username:'test',password,service:id})
  const tv=async password=>(await request('/api/services',{androidId:'1234567890abcdef',user:'test',password,service})).json()
  assert.equal((await web('bad','unknown')).status,400)
  assert.equal((await web('bad','')).status,401)
  assert.equal(calls,0)
  for(const password of ['bad','blocked','expired','offline']){
    assert.equal((await web(password)).status,password==='offline'?503:401)
    assert.ok((await tv(password)).error)
  }
  assert.equal(saved,0)
  const success=await web('valid+&')
  assert.equal(success.status,200)
  assert.ok(success.headers.get('set-cookie'))
  const {lists}=await success.json()
  assert.equal(lists.length,1)
  assert.ok(!lists[0].url.includes('password='))
  assert.equal((await tv('valid+&')).saved,true)
  assert.equal(saved,1)
  assert.equal(calls,10)
})
