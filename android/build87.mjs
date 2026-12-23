// Reassemble the signed 87 release from the original 86. No signing key is needed.
import {readFileSync,writeFileSync,renameSync} from 'node:fs'
import {inflateSync} from 'node:zlib'
import {createHash} from 'node:crypto'
const here=name=>new URL(name,import.meta.url)
const hash=bytes=>createHash('sha256').update(bytes).digest('hex')
const base=readFileSync(here('vs_vps.apk'))
if(hash(base)!=='946d76ffedf629d68f7be20a71212052bb322a48c0f317b7a4b5fe9e3221069e')throw Error('Se necesita el APK 86 original. Archivo base distinto.')
const parts=JSON.parse(inflateSync(Buffer.from(readFileSync(here('v87.delta'),'utf8'),'base64')))
const apk=Buffer.concat(parts.map(x=>typeof x==='string'?Buffer.from(x,'base64'):base.subarray(x[0],x[0]+x[1])))
if(hash(apk)!=='6159e68b70810d790c0b7a1aa81bb99cc787233e74b9ea62d8dd1af1f48f3218')throw Error('APK 87 inválido')
writeFileSync(here('Imperium_TVHD_87.apk.tmp'),apk)
renameSync(here('Imperium_TVHD_87.apk.tmp'),here('Imperium_TVHD_87.apk'))
console.log('Imperium TVHD 87',apk.length,hash(apk))
