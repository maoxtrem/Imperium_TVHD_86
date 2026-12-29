import mysql from 'mysql2/promise'
import fs from 'node:fs'
import path from 'node:path'

const schema = fs.readFileSync(path.resolve(import.meta.dirname, 'mariadb.sql'), 'utf8')
const pool = mysql.createPool({host:process.env.DB_HOST||'mariadb_prod',port:Number(process.env.DB_PORT||3306),user:process.env.DB_USER||'symfony',password:process.env.DB_PASSWORD||'',database:process.env.DB_NAME||'imperium_tvhd_86',waitForConnections:true,connectionLimit:Number(process.env.DB_CONNECTION_LIMIT||10),multipleStatements:true,charset:'utf8mb4'})
let ready
async function initialize(){let last;for(let n=1;n<=30;n++){try{await pool.query(schema);return}catch(e){last=e;await new Promise(r=>setTimeout(r,Math.min(n*1000,5000)))}}throw last}
ready=initialize()
function normalize(v){return v===undefined?null:typeof v==='boolean'?Number(v):v}
function mariaSql(sql){return sql.replace("json_extract(p.data,'$.mac')","JSON_UNQUOTE(JSON_EXTRACT(p.data,'$.mac'))").replace("json_extract(data,'$.username')","JSON_UNQUOTE(JSON_EXTRACT(data,'$.username'))").replace(/\browid\b/gi,'id').replace(/INSERT INTO panel_records VALUES\s*\(/i,'INSERT INTO panel_records (id, kind, data) VALUES(').replace(/INSERT OR IGNORE/gi,'INSERT IGNORE').replace(/INSERT OR REPLACE/gi,'REPLACE').replace(/\s+ON CONFLICT\(([^)]+)\)\s+DO UPDATE SET\s+([\s\S]*?)(?:\s+WHERE\s+[\s\S]*?)?$/i,(_,key,updates)=>' ON DUPLICATE KEY UPDATE '+updates.replace(/excluded\.([a-z_][a-z0-9_]*)/gi,'VALUES($1)')).replace(/\s+ON CONFLICT\(([^)]+)\)\s+DO NOTHING\s*$/i,' ON DUPLICATE KEY UPDATE id=id')}
function statement(sql,connection=pool){return{sql:mariaSql(sql),values:[],bind(...v){this.values=v.map(normalize);return this},async first(){await ready;const [rows]=await connection.execute(this.sql,this.values);return rows[0]||null},async all(){await ready;const [rows]=await connection.execute(this.sql,this.values);return{results:rows}},async run(){await ready;const [r]=await connection.execute(this.sql,this.values);return{meta:{changes:Number(r.affectedRows||0),last_row_id:Number(r.insertId||0)}}}}}
export const db={
  prepare(sql){return statement(sql)},
  async transaction(work){
    await ready
    const conn=await pool.getConnection()
    try {
      await conn.beginTransaction()
      const result=await work({prepare:sql=>statement(sql,conn)})
      await conn.commit()
      return result
    } catch(e) { await conn.rollback(); throw e }
    finally {conn.release()}
  }
}
