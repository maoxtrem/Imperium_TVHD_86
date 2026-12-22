import os,sys,hashlib,subprocess as sp,json,re,shutil,tempfile,time
from pathlib import Path
conf=Path('/root/projects/config/nginx/global/31-imperium-tvhd.conf')
apk=Path(__file__).resolve().with_name('vs_vps.apk')
sha='946d76ffedf629d68f7be20a71212052bb322a48c0f317b7a4b5fe9e3221069e'
domain='imperiumtvhd.com'
panel='panel.'+domain
web='webplayer.'+domain
short='apk.'+domain
pair='pair.'+domain
url='https://'+panel+'/vs_vps.apk'
def check(ok,msg):
 if not ok:raise RuntimeError(msg)
def digest(data):return hashlib.sha256(data).hexdigest()
def run(*cmd):return sp.check_output(cmd,stderr=sp.PIPE)
def proxy(*args):return run('docker','exec','proxy',*args)
def routes(src,asset):
 check('vs_vps.apk' not in src,'Ya hay una regla para la APK. Revisar antes de modificar.')
 counts=[0,0,0]
 def edit(m):
  block=m[0]
  if not re.search(r'(?m)^\s*listen\s+443\s+ssl\b',block):return block
  names=re.findall(r'(?m)^\s*server_name\s+([^;]+);',block)
  if len(names)!=1:return block
  names=set(names[0].split())
  if names=={short,pair}:
   counts[2]+=1
   return block.replace('{','{\n    set $imperium86_route "$request_method:$host:$uri";\n    if ($imperium86_route ~ "^(GET|HEAD):apk[.]imperiumtvhd[.]com:/$") { return 302 https://panel.imperiumtvhd.com/vs_vps.apk; }',1)
  if names not in ({web},{panel}):return block
  n=int(web in names)
  counts[n]+=1
  loc=list(re.finditer(r'(?m)^[ \t]*location\s+/\s*\{',block))
  check(len(loc)==1 and 'sub_filter ' not in block and 'Accept-Encoding' not in block,'Reglas personalizadas. Se requiere revisión.')
  i=loc[0]
  extra='''
    location = /vs_vps.apk {
        alias "'''+asset+'''";
        types { application/vnd.android.package-archive apk; }
        default_type application/vnd.android.package-archive;
        add_header Content-Disposition 'attachment; filename="vs_vps.apk"';
        add_header Cache-Control "no-store";
    }
'''
  if n:
   check(not re.search(r'location\s+=\s+/\s*\{',block),'El reproductor ya tiene una ruta raíz.')
   extra+='    location = / { return 302 /reproductor/; }\n'
  # Conservar las cabeceras proxy heredadas si existen.
  if 'proxy_set_header' not in block[i.end():].split('}')[0] and 'include ' not in block[i.end():].split('}')[0]:
   raise RuntimeError('Faltan cabeceras locales en location /. Revisar herencia.')
  return block[:i.start()]+extra+block[i.start():i.end()]+'''
        proxy_set_header Accept-Encoding "";
        sub_filter_once off;
        sub_filter 'href="/reproductor/Imperium_TVHD_76.apk"' 'href="https://panel.imperiumtvhd.com/vs_vps.apk"';
        sub_filter 'Descargar APK 76' 'Descargar APK';
        sub_filter 'http://webplayer.imperiumtvhd.com' 'https://webplayer.imperiumtvhd.com';
'''+block[i.end():]
 # Solo bloques server completos
 pattern=r'(?m)^[ \t]*server\s*\{(?:[^{}]|\{(?:[^{}]|\{[^{}]*\})*\})*\}'
 result=re.sub(pattern,edit,src)
 check(counts==[1,1,1],'Los bloques HTTPS no coinciden con las capturas.')
 return result
def get(u,origin=False):
 args=['curl','-fsSL','--proto','=https','--max-redirs','3','--max-time','60','--noproxy','*']
 if origin:
  for h in [panel,web,short]:args+=['--resolve',h+':443:127.0.0.1']
 return run(*args,u)
def validate(origin):
 for u in [url,'https://'+short+'/']:
  check(digest(get(u,origin))==sha,'Descarga distinta en '+u)
 for h,title in [(panel,b'Administraci'),(web,b'Reproductor web')]:
  html=get('https://'+h+'/',origin)
  check(title in html and url.encode() in html,'Revisar enlace en '+h)
def reload():
 proxy('nginx','-t')
 proxy('nginx','-s','reload')
 time.sleep(3)
def main():
 check(os.geteuid()==0 and conf.is_file() and not conf.is_symlink(),'Revisa usuario y ruta de configuración.')
 check(digest(apk.read_bytes())==sha,'APK incorrecta')
 info=json.loads(run('docker','inspect','proxy'))[0]
 check(info['State']['Running'] and info['NetworkSettings']['Ports'].get('443/tcp'),'proxy no publica 443')
 mounts=[m for m in info['Mounts'] if m['Type']=='bind' and conf.is_relative_to(m['Source'])]
 check(mounts,'El proxy no comparte la ruta de configuración.')
 mount=max(mounts,key=lambda m:len(m['Source']))
 check(Path(mount['Source'])!=conf,'La configuración está montada como archivo individual.')
 inside=Path(mount['Destination'])/conf.relative_to(mount['Source'])
 asset=inside.with_name('imperium-v86.apk')
 check(re.fullmatch('/[a-zA-Z0-9_./-]+',str(asset)),'Ruta no compatible')
 orig=conf.read_bytes()
 check(proxy('cat',str(inside))==orig and ('# configuration file '+str(inside)+':').encode() in proxy('nginx','-T'),'Configuración inactiva en proxy')
 check(b'--with-http_sub_module' in run('docker','exec','proxy','sh','-c','nginx -V 2>&1'),'Falta sub_filter en Nginx')
 new=routes(orig.decode(),str(asset)).encode()
 dest=conf.with_name(asset.name)
 check(not dest.is_symlink() and (not dest.exists() or digest(dest.read_bytes())==sha),'Existe otra APK en destino')
 backup=Path(tempfile.mkdtemp(prefix='respaldo-imperium-',dir='/root'))/conf.name
 shutil.copy2(conf,backup)
 print('Respaldo',backup,flush=True)
 created=not dest.exists()
 def write(data):
  with tempfile.NamedTemporaryFile(dir=conf.parent,delete=False) as tmp:tmp.write(data)
  shutil.copystat(backup,tmp.name)
  os.chown(tmp.name,backup.stat().st_uid,backup.stat().st_gid)
  os.replace(tmp.name,conf)
 try:
  if created:
   with dest.open('xb') as f:f.write(apk.read_bytes())
   dest.chmod(0o644)
  check(digest(proxy('cat',str(asset)))==sha,'APK no visible en proxy')
  check(conf.read_bytes()==orig,'Configuración modificada durante la ejecución')
  write(new)
  reload()
  validate(True)
  validate(False)
 except BaseException:
  if conf.read_bytes()==new:
   write(orig)
   reload()
   print('Se restauró la configuración inicial.')
  if created and dest.exists() and digest(dest.read_bytes())==sha:dest.unlink()
  raise
 print('VERIFICADO: APK 86, panel y Web Player. No se modificó la base de datos.')
if __name__=='__main__':
 try:main()
 except sp.CalledProcessError as e:sys.exit('Error: '+e.stderr.decode()[:350])
 except Exception as e:sys.exit('Detenido: '+str(e))
