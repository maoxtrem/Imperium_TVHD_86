import fs from 'node:fs'
import {createHash} from 'node:crypto'
import {fileURLToPath} from 'node:url'

// Each build must be verified offline and bundled in both images. Keep 91 as the bootstrap.
export const builds=[
 {code:91,name:'0.0.1',sha:'ed72dd53ae157a4d5b8a8fbb54d2e54079199cdf2dcd37d1acdb9b764d36b576',notes:'Versionado semántico y limpieza del instalador al abrir la aplicación actualizada.'},
 {code:92,name:'0.0.2',sha:'1669db311f3f10ea00ae53a95e8bbc984ab424e065de946da4f53b57516f5dad',notes:'Detección de Fire TV, Android TV, teléfono y tableta. Modo automático o manual y tipo de equipo junto a la MAC.'},
 {code:93,name:'0.0.3',sha:'c7643fe654540d7ffa596047bd1c20ef859eced16ecdcc21175fce58833cf7bf',notes:'Acceso con QR renovado y botón para mostrar u ocultar la contraseña en TV y móvil.'},
 {code:94,name:'0.0.4',sha:'afe359570c01af981c4d5fd890af75d24f9dec62e83e27626117c0b9b58e94e4',restoreOf:93,notes:'Vinculación administrativa de proveedores, selector dinámico de servicios, mejoras de inicio de sesión mediante QR y conservación de listas y dispositivos.'}
]
export const releaseCode=builds.at(-1).code
const paths=new Map()
let previous=0
for(const b of builds){
 const file=fileURLToPath(new URL('./Imperium_TVHD_'+b.code+'.apk',import.meta.url))
 if(!Number.isSafeInteger(b.code)||b.code<=previous||b.restoreOf!=null&&(!Number.isSafeInteger(b.restoreOf)||b.restoreOf>=b.code||b.restoreOf<=0)||!/^\d+\.\d+\.\d+$/.test(b.name)||createHash('sha256').update(fs.readFileSync(file)).digest('hex')!==b.sha)throw Error('Compilación inválida '+b.code)
 previous=b.code
 paths.set(b.code,file)
}
const headers={'Cache-Control':'no-store'}
const json=(data,status=200)=>Response.json(data,{status,headers})
export function releases(db){
 const run=(sql,...params)=>db.prepare(sql).bind(...params).run()
 let init
 async function history(){
  if(!init)init=(async()=>{
   await run('CREATE TABLE IF NOT EXISTS imperium_releases (code INT PRIMARY KEY, name VARCHAR(40) NOT NULL, sha CHAR(64) NOT NULL, notes TEXT NOT NULL, mandatory TINYINT NOT NULL, published BIGINT NOT NULL, revision INT NOT NULL DEFAULT 1) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4')
   const b=builds[0]
   await run('INSERT IGNORE INTO imperium_releases (code,name,sha,notes,mandatory,published) VALUES (?,?,?,?,?,?)',b.code,b.name,b.sha,b.notes,0,Date.now())
  })().catch(e=>{init=null;throw e})
  await init
  const {results}=await db.prepare('SELECT code,name,sha,notes,mandatory,published,revision FROM imperium_releases ORDER BY code DESC').all()
  return results
 }
 async function download(request){
  const [active]=await history()
  const build=builds.find(b=>b.code===active?.code&&b.sha===active.sha&&b.name===active.name)
  if(!build)return new Response(null,{status:503,headers})
  const file=paths.get(build.code)
  return new Response(request.method==='HEAD'?null:fs.createReadStream(file),{headers:{...headers,
   'X-Imperium-Version-Code':String(build.code),'X-Imperium-Version-Name':build.name,
   'X-Imperium-Required':active.mandatory?'1':'0','Content-Length':String(fs.statSync(file).size),
   'Content-Type':'application/vnd.android.package-archive','Content-Disposition':'attachment; filename="vs_vps.apk"'}})
 }
 async function admin(req){
  const rows=await history(),active=rows[0]
  const staged=builds.filter(b=>b.code>active.code)
  if(req.method==='GET')return json({rows,staged})
  if(req.method!=='POST'||req.headers.get('origin')!=='https://panel.imperiumtvhd.com'||req.headers.get('content-type')!=='application/json')return json({error:'Solicitud no permitida.'},403)
  const d=await req.json().catch(()=>null)
  if(!d||typeof d.notes!=='string'||!d.notes.trim()||d.notes.length>1500||typeof d.mandatory!=='boolean')return json({error:'Revisa los datos.'},400)
  if(d.current!==active.code||d.revision!==active.revision)return json({error:'El panel cambió. Recarga la página.'},409)
  let result
  if(d.action==='publish'){
   const b=staged.find(x=>x.code===d.code)
   if(!b)return json({error:'Selecciona una compilación superior verificada.'},400)
   result=await run('INSERT IGNORE INTO imperium_releases (code,name,sha,notes,mandatory,published) SELECT ?,?,?,?,?,? FROM imperium_releases WHERE code=? AND revision=? AND code=(SELECT MAX(code) FROM imperium_releases)',b.code,b.name,b.sha,(b.restoreOf?'Restauración del código '+b.restoreOf+'. ':'')+d.notes.trim(),Number(d.mandatory),Date.now(),active.code,active.revision)
  }else if(d.action==='save'&&d.code===active.code){
   result=await run('UPDATE imperium_releases SET notes=?,mandatory=?,revision=revision+1 WHERE code=? AND revision=?',d.notes.trim(),Number(d.mandatory),active.code,active.revision)
  }else return json({error:'Operación inválida.'},400)
  return result.meta.changes===1?json({ok:true}):json({error:'Recarga la página antes de guardar.'},409)
 }
 return {admin,download}
}

