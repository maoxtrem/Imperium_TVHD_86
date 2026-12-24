import './build89.mjs'
import {readFileSync,writeFileSync,renameSync} from 'node:fs'
import {inflateSync} from 'node:zlib'
import {createHash} from 'node:crypto'
const here=name=>new URL(name,import.meta.url)
const hash=bytes=>createHash('sha256').update(bytes).digest('hex')
const base=readFileSync(here('Imperium_TVHD_89.apk'))
if(hash(base)!=='733e70d1b8ef1cee470ae7e36aead3fd7f64fe54d97902b469c6d3a4ae515fbe')throw Error('Se necesita el APK 89 original. Archivo base distinto.')
const parts=JSON.parse(inflateSync(Buffer.from(readFileSync(here('v90.delta'),'utf8'),'base64')))
const apk=Buffer.concat(parts.map(x=>typeof x==='string'?Buffer.from(x,'base64'):base.subarray(x[0],x[0]+x[1])))
if(hash(apk)!=='5893670935a818aa57fa99f1c46db0b0cb8db41307efd47132f9b50b8e306bd6')throw Error('APK 90 inválido')
writeFileSync(here('Imperium_TVHD_90.apk.tmp'),apk)
renameSync(here('Imperium_TVHD_90.apk.tmp'),here('Imperium_TVHD_90.apk'))
console.log('Imperium TVHD 90',apk.length,hash(apk))

