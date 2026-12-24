import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {runInNewContext} from 'node:vm'
import {DatabaseSync} from 'node:sqlite'
const read=p=>readFileSync(new URL('../'+p,import.meta.url),'utf8')
const tv=read('android/assets/tv.html'),page=read('source/page.html')
const modes=tv.slice(tv.indexOf('const profileNames ='),tv.indexOf('function savePrefs()'))
const row=tv.slice(tv.indexOf('  row(tr("Tipo de dispositivo"'),tv.indexOf('  });',tv.indexOf('  row(tr("Tipo de dispositivo"'))+5)
const names=page.slice(page.indexOf('const deviceNames='),page.indexOf('async function sync('))
for(const [kind,touch,label] of [['fire_tv',false,'Fire TV'],['android_tv',false,'Android TV'],['tablet',true,'Tableta'],['phone',true,'Teléfono']]){
 let mobile,click
 const ctx={bridge:{deviceType:()=>kind},prefs:{},tr:a=>a,hint:{},savePrefs(){},document:{body:{classList:{toggle:(k,v)=>{mobile=v}}}},row:(k,title,fn)=>{click=()=>fn({lastChild:{}})}}
 runInNewContext(modes+';applyDeviceMode();'+row,ctx)
 assert.equal(mobile,touch)
 for(const value of [false,true,touch]){click();assert.equal(mobile,value)}
 assert.equal(runInNewContext(names+';profiles.set("id",kind);deviceName({mac:"id"})',{kind}),label)
 ctx.prefs={device:1}
 runInNewContext(modes+';applyDeviceMode()', {...ctx})
 assert.equal(mobile,true)
}
const db=new DatabaseSync(':memory:')
db.exec(read('pair/mariadb.sql').split('CREATE TABLE IF NOT EXISTS imperium_device_profiles')[1].split(' ENGINE')[0].replace(/^/,'CREATE TABLE imperium_device_profiles'))
const sql=read('pair/pair-worker.mjs').match(/INSERT INTO imperium_device_profiles[^']+/)[0]
for(const type of ['tablet','fire_tv'])db.prepare(sql).run('mac',type)
assert.equal(db.prepare('SELECT device_type FROM imperium_device_profiles WHERE mac=?').get('mac').device_type,'fire_tv')
assert.equal(db.prepare('SELECT count(*) AS n FROM imperium_device_profiles').get().n,1)
db.close()
console.log('Device profiles OK')
