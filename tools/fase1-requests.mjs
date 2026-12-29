// Persistence for explicit attempts only. Never infer a login from a device,
// a historical login, or a pending administrative assignment.
import {createHash} from 'node:crypto'

export async function requestLogin(query, attempt, now=Date.now()) {
  const {deviceId,operationId,username,providerId=null,expiresMs}=attempt
  const validId=value=>typeof value==='string' && /^[0-9a-f]{64}$/.test(value)
  if (!validId(deviceId) || (providerId!==null && !validId(providerId)) ||
      typeof operationId!=='string' || !/^[a-zA-Z0-9_-]{16,128}$/.test(operationId) ||
      typeof username!=='string' || !username.trim() || username.length>256 ||
      !Number.isSafeInteger(expiresMs) || expiresMs<=now ||
      Object.keys(attempt).some(k=>!['deviceId','operationId','username','providerId','expiresMs'].includes(k)))
    throw Error('invalid_attempt')
  const id=createHash('sha256').update(JSON.stringify(['request',deviceId,operationId])).digest('hex')
  const args=[id,deviceId,providerId,username.trim(),'pending',expiresMs]
  try {
    await query('INSERT INTO f1_login_requests (id,device_id,provider_id,username_key,request_state,expires_ms) VALUES (?,?,?,?,?,?)',args)
  } catch (e) {
    if (e.code!=='ER_DUP_ENTRY' && e.errcode!==1555) throw e
  }
  const [row]=await query('SELECT * FROM f1_login_requests WHERE id=?',[id])
  if (!row || row.device_id!==deviceId || row.username_key!==username.trim() ||
      row.provider_id!==providerId || row.expires_ms!==expiresMs) throw Error('attempt_conflict')
  return {id,state:row.request_state}
}

export async function expireRequests(query,now=Date.now()) {
  if (!Number.isSafeInteger(now)) throw Error('invalid_time')
  await query("UPDATE f1_login_requests SET request_state='expired' WHERE request_state='pending' AND expires_ms<=?",[now])
}
