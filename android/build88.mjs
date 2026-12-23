import './build87.mjs'
import {readFileSync,writeFileSync,renameSync} from 'node:fs'
import {inflateSync} from 'node:zlib'
import {createHash} from 'node:crypto'
const here=name=>new URL(name,import.meta.url)
const hash=bytes=>createHash('sha256').update(bytes).digest('hex')
const base=readFileSync(here('Imperium_TVHD_87.apk'))
if(hash(base)!=='cfe0a63e337663f83e13001562f91e814804114150e27a0d8d34c61962d1f552')throw Error('Se necesita el APK 87 original. Archivo base distinto.')
const parts=JSON.parse(inflateSync(Buffer.from(readFileSync(here('v88.delta'),'utf8'),'base64')))
const apk=Buffer.concat(parts.map(x=>typeof x==='string'?Buffer.from(x,'base64'):base.subarray(x[0],x[0]+x[1])))
if(hash(apk)!=='e8fcd64f8447b1172afb22dd50164398931eea4335f9e8fb87b7fc272d851930')throw Error('APK 88 inválido')
writeFileSync(here('Imperium_TVHD_88.apk.tmp'),apk)
renameSync(here('Imperium_TVHD_88.apk.tmp'),here('Imperium_TVHD_88.apk'))
console.log('Imperium TVHD 88',apk.length,hash(apk))

