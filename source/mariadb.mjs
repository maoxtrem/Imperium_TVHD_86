import mysql from 'mysql2/promise'
import fs from 'node:fs'
import path from 'node:path'

const schema = fs.readFileSync(path.resolve(import.meta.dirname, 'mariadb.sql'), 'utf8')
const pool = mysql.createPool({
  host: process.env.DB_HOST || 'mariadb_prod',
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER || 'symfony',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'imperium_tvhd_86',
  waitForConnections: true,
  connectionLimit: Number(process.env.DB_CONNECTION_LIMIT || 10),
  multipleStatements: true,
  charset: 'utf8mb4'
})

let ready
async function initialize() {
  let lastError
  for (let attempt = 1; attempt <= 30; attempt++) {
    try { await pool.query(schema); return }
    catch (error) { lastError = error; await new Promise(resolve => setTimeout(resolve, Math.min(attempt * 1000, 5000))) }
  }
  throw lastError
}
ready = initialize()

function normalize(value) {
  return value === undefined ? null : typeof value === 'boolean' ? Number(value) : value
}

function mariaSql(sql) {
  let converted = sql
    .replace(/\browid\b/gi, 'id')
    .replace(/INSERT INTO panel_records VALUES\s*\(/i, 'INSERT INTO panel_records (id, kind, data) VALUES(')
    .replace(/FROM trials ORDER BY id/gi, 'FROM trials ORDER BY code')
    .replace(/json_extract\(([^,]+),\s*('[^']+')\)/gi, 'JSON_UNQUOTE(JSON_EXTRACT($1, $2))')
    .replace(/json_patch\(/gi, 'JSON_MERGE_PATCH(')
    .replace(/json\('false'\)/gi, 'false')
    .replace(/INSERT OR IGNORE/gi, 'INSERT IGNORE')
    .replace(/INSERT OR REPLACE/gi, 'REPLACE')

  converted = converted.replace(
    /\s+ON CONFLICT\(([^)]+)\)\s+DO UPDATE SET\s+([\s\S]*?)(?:\s+WHERE\s+[\s\S]*?)?(?:\s+RETURNING\s+[^\s]+)?$/i,
    (_, key, updates) => ' ON DUPLICATE KEY UPDATE ' + updates.replace(/excluded\.([a-z_][a-z0-9_]*)/gi, 'VALUES($1)')
  )
  converted = converted.replace(/\s+ON CONFLICT\(([^)]+)\)\s+DO NOTHING\s*$/i, ' ON DUPLICATE KEY UPDATE id=id')
  converted = converted.replace(/\s+RETURNING\s+[^\s]+\s*$/i, '')

  if (/attempts\s*=\s*attempts\s*\+\s*1/i.test(converted)) {
    const max = /attempts\s*<\s*20/i.test(sql) ? 20 : 12
    converted = converted.replace(/attempts\s*=\s*attempts\s*\+\s*1/gi, `attempts = IF(attempts < ${max}, attempts + 1, attempts)`)
  }
  return converted
}

function statement(sql) {
  const original = sql
  return {
    sql: mariaSql(sql), values: [],
    bind(...next) { this.values = next.map(normalize); return this },
    async first() {
      await ready
      const [rows] = await pool.execute(this.sql, this.values)
      if (original.includes('RETURNING attempts')) {
        const [limited] = await pool.execute('SELECT attempts FROM web_login_limits WHERE id=?', [this.values[0]])
        const max = original.includes('attempts<20') ? 20 : 12
        return limited[0]?.attempts < max ? limited[0] || null : null
      }
      if (original.includes('RETURNING data') && original.includes('panel_records')) {
        const [record] = await pool.execute("SELECT data FROM panel_records WHERE id='settings'")
        return record[0] || null
      }
      return rows[0] || null
    },
    async all() { await ready; const [rows] = await pool.execute(this.sql, this.values); return {results: rows} },
    async run() { await ready; const [result] = await pool.execute(this.sql, this.values); return {meta: {changes: Number(result.affectedRows || 0), last_row_id: Number(result.insertId || 0)}} }
  }
}

export const db = {prepare(sql) { return statement(sql) }}
