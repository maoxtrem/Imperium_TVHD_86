import './build91.mjs'
import {readFileSync,writeFileSync,renameSync} from 'node:fs'
import {inflateSync} from 'node:zlib'
import {createHash} from 'node:crypto'
const here=name=>new URL(name,import.meta.url)
const hash=bytes=>createHash('sha256').update(bytes).digest('hex')
const base=readFileSync(here('Imperium_TVHD_91.apk'))
if(hash(base)!=='ed72dd53ae157a4d5b8a8fbb54d2e54079199cdf2dcd37d1acdb9b764d36b576')throw Error('Se necesita el APK 91 original. Archivo base distinto.')
const parts=JSON.parse(inflateSync(Buffer.from(readFileSync(here('v92.delta'),'utf8'),'base64')))
const apk=Buffer.concat(parts.map(x=>typeof x==='string'?Buffer.from(x,'base64'):base.subarray(x[0],x[0]+x[1])))
if(hash(apk)!=='1669db311f3f10ea00ae53a95e8bbc984ab424e065de946da4f53b57516f5dad')throw Error('APK 92 inválido')
writeFileSync(here('Imperium_TVHD_92.apk.tmp'),apk)
renameSync(here('Imperium_TVHD_92.apk.tmp'),here('Imperium_TVHD_92.apk'))
console.log('Imperium TVHD 92',apk.length,hash(apk))

