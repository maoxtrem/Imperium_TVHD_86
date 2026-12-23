import dns from 'node:dns/promises'
// Run after npm run build. No network or production data required.
import assert from 'node:assert/strict'
import test from 'node:test'
import site from '../source/dist/server/index.js'
import pair from '../pair/pair-worker.mjs'

test('Web and TV validate the same provider before granting access',async t=>{
  let saved=0, calls=0
  const servers=[{name:'Test',id:'test',webAgent:'TestPlayer/18',url:'http://provider-one.example.org:8080'},{name:'Other',id:'other',url:'https://other.invalid'}]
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
      assert.equal(options.headers.get('User-Agent'),'TestPlayer/18')
      if(endpoint.pathname.endsWith('/15.m3u8'))return new Response('#EXTM3U\n#EXTINF:5,\npart.ts',{headers:{'Content-Type':'application/vnd.apple.mpegurl'}})
      if(endpoint.pathname.endsWith('/part.ts'))return new Response('sample',{headers:{'Content-Type':'video/mp2t'}})
      const action=endpoint.searchParams.get('action')
      if(action?.endsWith('_categories'))return Response.json([{category_id:'1',category_name:'Demo'}])
      if(action==='get_series_info')return Response.json({episodes:{1:[{id:22,title:'Capítulo',episode_num:1,container_extension:'mp4'}]}})
      const rows=[{category_id:'1',name:'Demo',stream_id:15,series_id:11,container_extension:'mp4'}]
      if(action==='get_live_streams')rows.push({...rows[0],stream_id:16,direct_source:'/live/16.ts'},{...rows[0],stream_id:17,direct_source:'/live/17.ts?token=secret'})
      return Response.json(rows)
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
  const login=await request('/reproductor/acceso',{username:'test',password:'valid+&',service,personal:true})
  const cookie=login.headers.get('set-cookie')
  assert.match(cookie,/^imperium_player_http=.*HttpOnly; SameSite=Strict/)
  assert.doesNotMatch(cookie,/Secure/)
  const logout=await request('/reproductor/salir',{})
  assert.match(logout.headers.get('set-cookie'),/^imperium_player_http=.*Max-Age=0/)
  const [selected]=(await login.json()).lists
  assert.equal(selected.directOrigin,servers[0].url)
  const link=selected.url
  const getCatalog=()=>site.fetch(new Request(origin+link,{headers:{cookie:cookie.split(';')[0]}}),env,{})
  const list=async()=> (await (await request('/reproductor/servicios')).json()).services
  const fetchList=path=>site.fetch(new Request(origin+path,{headers:{cookie:cookie.split(';')[0]}}),env,{})
  for(const section of ['live','movie','series']){
    const res=await fetchList(link+'?seccion='+section)
    assert.equal(res.status,200)
    const body=await res.text()
    assert.match(body,/Demo/)
    assert.doesNotMatch(body,/password=/)
    if(section==='live'||section==='movie'){
      const path=body.split('\n').find(line=>line.startsWith('/reproductor/media/'))+'?formato=directo'
      assert.equal((await request(path)).status,403)
      assert.equal((await fetchList(path)).status,204)
      if(section==='live'){
        const personal=await fetchList(path+'&cuenta=1')
        assert.deepEqual(await personal.json(),{id:'15',base:servers[0].url,account:true})
        const paths=body.split('\n').filter(line=>line.startsWith('/reproductor/media/'))
        const manifest=await fetchList(paths[0]+'?formato=hls')
        assert.equal(manifest.status,200)
        const segment=(await manifest.text()).split('\n').at(-1)
        assert.match(segment,/^\/reproductor\/media\//)
        assert.equal(await (await fetchList(segment)).text(),'sample')
        const direct=await fetchList(paths[1]+'?formato=directo')
        assert.equal((await fetchList(paths[2]+'?formato=directo')).status,204)
        assert.equal(direct.status,200)
        assert.deepEqual(await direct.json(),{base:servers[0].url,id:'16'})
        const page=await request('/reproductor/')
        assert.ok(page.headers.get('content-security-policy').includes(servers[0].url))
        assert.ok((await page.text()).includes('live-route'))
      }
    }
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

test('Direct TV falls back to the sealed VPS URL after a browser rejection',async()=>{
  const {readFileSync}=await import('node:fs')
  const {runInNewContext}=await import('node:vm')
  const js=readFileSync(new URL('../source/dist/client/reproductor/player.js',import.meta.url),'utf8')
  const urls=[]
  let onError
  const engine={Events:{ERROR:'error'},isSupported:()=>true,createPlayer({url}){
    urls.push(url)
    return {on(_,cb){onError=cb},attachMediaElement(){},load(){},destroy(){}}
  }}
  const context={URL,AbortSignal,location:{protocol:'http:'},window:{mpegts:engine},video:{},
    $:()=>({addEventListener(){}}),message(){},setTimeout(){},requestPlayback(){},playbackAttempt:0,
    resetPlaybackEngine(){context.playbackAttempt++},active:{kind:'live'},transport:null,playbackTimer:0,
    fetch:async()=>Response.json({base:'http://media.example.org',id:'15'})}
  const source=js.slice(js.indexOf('let personalStream'),js.indexOf('async function clear()'))
  await runInNewContext(source+`
    tryDirect(active,new URL('http://webplayer.imperiumtvhd.com/reproductor/media/live/token.ts'),['original-ts'])
  `,context)
  assert.equal(urls[0],'http://media.example.org/live/15.ts')
  const reject=onError
  reject('network','cors',{code:0})
  reject('network','late',{code:403})
  assert.deepEqual(urls.slice(1),['http://webplayer.imperiumtvhd.com/reproductor/media/live/token.ts?formato=original-ts'])

  context.fetch=async()=>Response.json({base:'http://media.example.org',id:'15',account:true})
  await runInNewContext(`
    personalStream={origin:'http://media.example.org',path:'demo/a%2Fb/'}
    tryDirect(active,new URL('http://webplayer.imperiumtvhd.com/reproductor/media/live/token.ts'),['original-ts'])
  `,context)
  assert.equal(urls.at(-1),'http://media.example.org/live/demo/a%2Fb/15.ts')
  context.fetch=async()=>Response.json({base:'http://other.example.org',id:'15',account:true})
  await runInNewContext("tryDirect(active,new URL('http://webplayer.imperiumtvhd.com/reproductor/media/live/token.ts'),['original-ts'])",context)
  assert.equal(urls.at(-1),urls[1])

  let hlsError
  context.Hls=context.window.Hls=class {
    static isSupported(){return true}
    static DefaultConfig={manifestLoadPolicy:{default:{}}}
    static Events={ERROR:'error',MANIFEST_PARSED:'parsed'}
    on(event,fn){if(event==='error')hlsError=fn}
    loadSource(url){urls.push(url)}
    attachMedia(){}
  }
  context.hls=null
  context.video.canPlayType=()=>''
  context.fetch=async()=>Response.json({base:'http://media.example.org',id:'15',account:true})
  await runInNewContext("tryDirect(active,new URL('http://webplayer.imperiumtvhd.com/reproductor/media/live/token.ts'),['hls','original-ts'])",context)
  assert.equal(urls.at(-1),'http://media.example.org/live/demo/a%2Fb/15.m3u8')
  hlsError(null,{fatal:true,response:{code:403}})
  assert.equal(urls.at(-1),'http://media.example.org/live/demo/a%2Fb/15.ts')
  onError('network','denied',{code:403})
  assert.equal(urls.at(-1),'http://webplayer.imperiumtvhd.com/reproductor/media/live/token.ts?formato=hls')
  hlsError(null,{fatal:true,response:{code:424}})
  assert.equal(urls.at(-1),urls[1])
})
