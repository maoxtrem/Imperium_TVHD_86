import {readFile} from 'node:fs/promises'
const {F1_DB_NAME:database,F1_DB_HOST:host,F1_DB_USER:user,F1_DB_PASSWORD:password}=process.env
if(!/^imperium_f1_lab_[a-z0-9_]+$/.test(database||'')||!host||!user||!password||process.argv[2]!=='--apply-lab')throw Error('lab_only')
const mysql=await import('mysql2/promise')
const db=await mysql.createConnection({database,host,user,password,charset:'utf8mb4_bin'})
try{
 const schema=await readFile(new URL('../bd/fase2.sql',import.meta.url),'utf8')
 for(const ddl of schema.split(';').map(x=>x.trim()).filter(Boolean)){
   await db.query(ddl+' ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin')
 }
}finally{await db.end()}
