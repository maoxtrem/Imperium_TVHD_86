import './build88.mjs'
import {readFileSync,writeFileSync,renameSync} from 'node:fs'
import {inflateSync} from 'node:zlib'
import {createHash} from 'node:crypto'
const here=name=>new URL(name,import.meta.url)
const hash=bytes=>createHash('sha256').update(bytes).digest('hex')
const base=readFileSync(here('Imperium_TVHD_88.apk'))
if(hash(base)!=='e8fcd64f8447b1172afb22dd50164398931eea4335f9e8fb87b7fc272d851930')throw Error('Se necesita el APK 88 original. Archivo base distinto.')
const parts=JSON.parse(inflateSync(Buffer.from(readFileSync(here('v89.delta'),'utf8'),'base64')))
const apk=Buffer.concat(parts.map(x=>typeof x==='string'?Buffer.from(x,'base64'):base.subarray(x[0],x[0]+x[1])))
if(hash(apk)!=='733e70d1b8ef1cee470ae7e36aead3fd7f64fe54d97902b469c6d3a4ae515fbe')throw Error('APK 89 inválido')
writeFileSync(here('Imperium_TVHD_89.apk.tmp'),apk)
renameSync(here('Imperium_TVHD_89.apk.tmp'),here('Imperium_TVHD_89.apk'))
console.log('Imperium TVHD 89',apk.length,hash(apk))

