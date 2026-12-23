import {timingSafeEqual, scryptSync} from 'node:crypto'

function header(request,name){return request.headers?.get?request.headers.get(name):request.headers?.[name.toLowerCase()]}
function unauthorized(){return new Response('Autenticación requerida',{status:401,headers:{'WWW-Authenticate':'Basic realm="Imperium TVHD", charset="UTF-8"','Cache-Control':'no-store'}})}

export function requireAdmin(request){
  const expectedUser=process.env.ADMIN_USER
  const encoded=header(request,'authorization')||''
  if(!expectedUser||!process.env.ADMIN_PASSWORD_HASH||!encoded.startsWith('Basic '))return false
  let decoded
  try{decoded=Buffer.from(encoded.slice(6),'base64').toString('utf8')}catch{return false}
  const split=decoded.indexOf(':')
  if(split<1)return false
  const user=decoded.slice(0,split),password=decoded.slice(split+1)
  if(user!==expectedUser)return false
  const encodedHash=process.env.ADMIN_PASSWORD_HASH
  const parts=encodedHash.includes('$')?encodedHash.split('$'):encodedHash.split(':')
  if(parts.length!==6||parts[0]!=='scrypt')return false
  const [,n,r,p,salt,stored]=parts
  try{
    const derived=scryptSync(password,Buffer.from(salt,'base64'),Buffer.from(stored,'base64').length,{N:Number(n),r:Number(r),p:Number(p),maxmem:64*1024*1024})
    const hash=Buffer.from(stored,'base64')
    return hash.length===derived.length&&timingSafeEqual(hash,derived)
  }catch{return false}
}

export function adminOr401(request){return requireAdmin(request)?null:unauthorized()}
