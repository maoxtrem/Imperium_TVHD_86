import './build90.mjs'
import {readFileSync,writeFileSync,renameSync} from 'node:fs'
import {inflateSync} from 'node:zlib'
import {createHash} from 'node:crypto'
const here=name=>new URL(name,import.meta.url)
const hash=bytes=>createHash('sha256').update(bytes).digest('hex')
const base=readFileSync(here('Imperium_TVHD_90.apk'))
if(hash(base)!=='5893670935a818aa57fa99f1c46db0b0cb8db41307efd47132f9b50b8e306bd6')throw Error('Se necesita el APK 90 original. Archivo base distinto.')
const parts=JSON.parse(inflateSync(Buffer.from(readFileSync(here('v91.delta'),'utf8'),'base64')))
const apk=Buffer.concat(parts.map(x=>typeof x==='string'?Buffer.from(x,'base64'):base.subarray(x[0],x[0]+x[1])))
if(hash(apk)!=='ed72dd53ae157a4d5b8a8fbb54d2e54079199cdf2dcd37d1acdb9b764d36b576')throw Error('APK 91 inválido')
writeFileSync(here('Imperium_TVHD_91.apk.tmp'),apk)
renameSync(here('Imperium_TVHD_91.apk.tmp'),here('Imperium_TVHD_91.apk'))
console.log('Imperium TVHD 91',apk.length,hash(apk))

