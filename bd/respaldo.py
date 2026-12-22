"""Ejecutar solo en el VPS. El respaldo contiene información privada."""
from pathlib import Path
import sqlite3,os,subprocess as sp,tempfile,sys,shutil
def main():
 if len(sys.argv)<3:sys.exit('Uso: python3 respaldo.py sqlite /ruta/base.sqlite | postgres CONTENEDOR [BD] | mysql CONTENEDOR [BD]')
 os.umask(0o077)
 mode,src=sys.argv[1:3]
 name=sys.argv[3] if len(sys.argv)>3 else 'imperium_tvhd'
 folder=Path(tempfile.mkdtemp(prefix='imperium-privado-',dir=Path.home()))
 out=folder/('copia.sqlite' if mode=='sqlite' else 'copia.sql')
 try:
  if mode=='sqlite':
   a=sqlite3.connect(Path(src).resolve(strict=True).as_uri()+'?mode=ro',uri=True)
   b=sqlite3.connect(out)
   a.backup(b)
   if b.execute('pragma integrity_check').fetchone()!=('ok',):raise RuntimeError('Revisar integridad')
   print('Tablas',b.execute("select count(*) from sqlite_master where type='table'").fetchone()[0])
   a.close();b.close()
  else:
   scripts={'postgres':'exec pg_dump --no-owner --no-privileges -U "${POSTGRES_USER:-postgres}" -d "$1"',
   'mysql':'''export MYSQL_PWD="${MYSQL_ROOT_PASSWORD:-${MARIADB_ROOT_PASSWORD:-}}"
tool=$(command -v mariadb-dump || command -v mysqldump) || exit 1
exec "$tool" --single-transaction --quick --no-tablespaces -uroot "$1"'''}
   with out.open('xb') as f:sp.run(['docker','exec',src,'sh','-c',scripts[mode],'sh',name],stdout=f,check=True)
  if not out.stat().st_size:raise RuntimeError('Sin datos')
 except BaseException:
  shutil.rmtree(folder);raise
 print('Copia privada',out,'Bytes',out.stat().st_size)
if __name__=='__main__':main()
