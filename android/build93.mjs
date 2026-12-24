import './build92.mjs'
import {readFileSync,writeFileSync,renameSync} from 'node:fs'
import {inflateSync} from 'node:zlib'
import {createHash} from 'node:crypto'
const here=name=>new URL(name,import.meta.url)
const hash=bytes=>createHash('sha256').update(bytes).digest('hex')
const base=readFileSync(here('Imperium_TVHD_92.apk'))
if(hash(base)!=='1669db311f3f10ea00ae53a95e8bbc984ab424e065de946da4f53b57516f5dad')throw Error('Se necesita el APK 92 original. Archivo base distinto.')
const parts=JSON.parse(inflateSync(Buffer.from(readFileSync(here('v93.delta'),'utf8'),'base64')))
const apk=Buffer.concat(parts.map(x=>typeof x==='string'?Buffer.from(x,'base64'):base.subarray(x[0],x[0]+x[1])))
if(hash(apk)!=='c7643fe654540d7ffa596047bd1c20ef859eced16ecdcc21175fce58833cf7bf')throw Error('APK 93 inválido')
writeFileSync(here('Imperium_TVHD_93.apk.tmp'),apk)
renameSync(here('Imperium_TVHD_93.apk.tmp'),here('Imperium_TVHD_93.apk'))
console.log('Imperium TVHD 93',apk.length,hash(apk))


