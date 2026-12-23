import dns from 'node:dns/promises'
// Run after npm run build. No network or production data required.
import assert from 'node:assert/strict'
import test from 'node:test'
import site from '../source/dist/server/index.js'
import pair from '../pair/pair-worker.mjs'

test('Web and TV validate the same provider before granting access',async t=>{
  let saved=0, calls=0
  const servers=[{name:'Test',id:'test',url:'http://provider-one.example.org:8080'},{name:'Other',id:'other',url:'https://other.invalid'}]
  const DB={prepare(sql){return {
    bind(){return this},
    async first(){
      if(sql.includes('tv_settings'))return {config:JSON.stringify(servers)}
      if(sql.includes('devices'))return {mac:'02:00:00:00:00:01'}
      if(sql.includes('attempts'))return {attempts:1}
    },
    async all(){return {results:sql.includes("kind='dns'")?servers.map(s=>({id:s.id,data:JSON.stringify(s)})):[]}},
    async run(){if(sql.includes('INTO tv_lists'))saved++}
  }}}
  const env={DB,PAIR_SECRET:'test-key',PLAYLIST_KEY:'test-playlist',
    PAIR_FETCH:(url,init)=>pair.fetch(new Request(url,init),env)}
  t.mock.method(dns,'lookup',async host=>[{address:host==='private.example.org'?'10.0.0.2':'93.184.216.34'}])
  let origin='https://webplayer.imperiumtvhd.com'
  const request=(path,body)=>site.fetch(new Request(origin+path,body?{
    method:'POST',headers:{origin,'Content-Type':'application/json'},body:JSON.stringify(body)
  }:{}),env,{})
  t.mock.method(globalThis,'fetch',async (url,options)=>{
    if(typeof url==='string'){
      const endpoint=new URL(url)
      assert.equal(endpoint.origin,servers[0].url)
      assert.equal(options.redirect,'manual')
      const action=endpoint.searchParams.get('action')
      if(action?.endsWith('_categories'))return Response.json([{category_id:'1',category_name:'Demo'}])
      if(action==='get_series_info')return Response.json({episodes:{1:[{id:22,title:'Capítulo',episode_num:1,container_extension:'mp4'}]}})
      return Response.json([{category_id:'1',name:'Demo',stream_id:15,series_id:11,container_extension:'mp4'}])
    }
    calls++
    assert.equal(url.origin,'http://provider-one.example.org:8080')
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
  assert.match(success.headers.get('set-cookie'),/; Secure;/)
  origin='http://webplayer.imperiumtvhd.com'
  const login=await web('valid+&')
  const cookie=login.headers.get('set-cookie')
  assert.match(cookie,/^imperium_player_http=.*HttpOnly; SameSite=Strict/)
  assert.doesNotMatch(cookie,/Secure/)
  const logout=await request('/reproductor/salir',{})
  assert.match(logout.headers.get('set-cookie'),/^imperium_player_http=.*Max-Age=0/)
  const link=(await login.json()).lists[0].url
  const getCatalog=()=>site.fetch(new Request(origin+link,{headers:{cookie:cookie.split(';')[0]}}),env,{})
  const list=async()=> (await (await request('/reproductor/servicios')).json()).services
  const fetchList=path=>site.fetch(new Request(origin+path,{headers:{cookie:cookie.split(';')[0]}}),env,{})
  for(const section of ['live','movie','series']){
    const res=await fetchList(link+'?seccion='+section)
    assert.equal(res.status,200)
    const body=await res.text()
    assert.match(body,/Demo/)
    assert.doesNotMatch(body,/password=/)
    if(section==='series'){
      const path=body.split('\n').find(line=>line.startsWith('/reproductor/episodios/'))
      assert.ok(path)
      const episodes=await fetchList(path)
      assert.equal(episodes.status,200)
      assert.match(await episodes.text(),/Capítulo/)
    }
  }
  assert.equal((await request(link)).status,403)
  servers.push({id:'b',name:'Second',url:'https://second.example.org'})
  assert.equal((await list()).length,2)
  servers.shift()
  assert.equal((await list()).length,1)
  assert.equal((await web('valid+&')).status,400)
  assert.equal((await getCatalog()).status,403)
  servers.push({id:'c',name:'Private',url:'http://private.example.org'})
  assert.equal((await web('valid+&',(await list())[1].id)).status,503)
  assert.equal(calls,11)
})
