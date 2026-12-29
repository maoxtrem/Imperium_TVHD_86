from cryptography.hazmat.primitives.asymmetric import rsa,padding
from cryptography.hazmat.primitives import hashes,serialization as ser
from cryptography.hazmat.primitives.serialization import pkcs7
from cryptography import x509
from cryptography.x509.oid import NameOID
from pathlib import Path
import datetime as dt,base64,zipfile,hashlib,struct,re
der=ser.Encoding.DER
import sys,subprocess,tempfile,os
# Input: production signing key path via environment only. No key generation.
root=Path(__file__).resolve().parents[1]
orig_path=root/'android/Imperium_TVHD_93.apk'
if hashlib.sha256(orig_path.read_bytes()).hexdigest()!='c7643fe654540d7ffa596047bd1c20ef859eced16ecdcc21175fce58833cf7bf':
 raise SystemExit('Expected original APK 93')
orig=zipfile.ZipFile(orig_path)
cert=pkcs7.load_der_pkcs7_certificates(orig.read('META-INF/IMPERIUM.RSA'))[0]
k=ser.load_pem_private_key(Path(os.environ['IMPERIUM_KEY_FILE']).read_bytes(),None)
if k.public_key().public_numbers()!=cert.public_key().public_numbers():raise SystemExit('Signing key mismatch')
jars=str(Path(os.environ['SMALI_JARS']).resolve()/'*')
out=Path('Imperium_TVHD_0.0.4.apk').resolve()
work=tempfile.TemporaryDirectory()
os.chdir(work.name)
for number in ('','8'):
 name='classes'+number+'.dex'
 Path(name).write_bytes(orig.read(name))
 folder=Path('dex'+number)
 subprocess.run(['java','-cp',jars,'org.jf.baksmali.Main','d',name,'-o',str(folder)],check=True)
 for cl in (['Updates'] if number else ['apk','ServicePicker']):
  dest=folder/'com/ibopro/ultra'/(cl+'.smali')
  if number:dest.write_text(dest.read_text().replace('0.0.3','0.0.4'))
  else:dest.write_bytes((root/'android/smali/classes/com/ibopro/ultra'/dest.name).read_bytes())
 Path(name).unlink()
 subprocess.run(['java','-cp',jars,'org.jf.smali.Main','a',str(folder),'-o',name],check=True)
 if not Path(name).exists():raise SystemExit('Assembly failed')
m=orig.read('AndroidManifest.xml')
for a,b in [(struct.pack('<II',0x10000008,93),struct.pack('<II',0x10000008,94)),('0.0.3'.encode('utf-16le'),'0.0.4'.encode('utf-16le'))]:
 if m.count(a)!=1:raise SystemExit('Manifest mismatch')
 m=m.replace(a,b)
Path('AndroidManifest.xml').write_bytes(m)
Path('assets').mkdir()
for n in ['assets/home.html','assets/tv.html']:
 Path(n).write_bytes(orig.read(n).replace(b'0.0.3',b'0.0.4'))
h=lambda x:hashlib.sha256(x).digest()
digest=lambda x:base64.b64encode(h(x))
def section(n,v):
 s=b'Name: '+n.encode();return b'\r\n '.join(s[i:i+68] for i in range(0,len(s),68))+b'\r\nSHA-256-Digest: '+digest(v)+b'\r\n\r\n'
mf=b'Manifest-Version: 1.0\r\n\r\n';sf=b''
with zipfile.ZipFile('temp.zip','w') as z:

 for e in orig.infolist():
  n=e.filename
  if n in ['META-INF/MANIFEST.MF','META-INF/IMPERIUM.SF','META-INF/IMPERIUM.RSA'] or e.is_dir():continue
  path=Path(n);data=path.read_bytes() if path.exists() else orig.read(n);ent=section(n,data);mf+=ent;sf+=section(n,ent)
  zi=zipfile.ZipInfo(n,e.date_time);zi.compress_type=e.compress_type
  if n.endswith('.so') or n=='resources.arsc':zi.compress_type=0
  if not zi.compress_type:
   align=16384 if n.endswith('.so') else 4
   count=(-(z.fp.tell()+30+len(n.encode())+4))%align
   zi.extra=struct.pack('<HH',0xffff,count)+bytes(count)
  z.writestr(zi,data)
 sf=b'Signature-Version: 1.0\r\nX-Android-APK-Signed: 2\r\nSHA-256-Digest-Manifest: '+digest(mf)+b'\r\n\r\n'+sf
 sig=pkcs7.PKCS7SignatureBuilder().set_data(sf).add_signer(cert,k,hashes.SHA256()).sign(der,[pkcs7.PKCS7Options.Binary,pkcs7.PKCS7Options.DetachedSignature,pkcs7.PKCS7Options.NoAttributes])
 for n,v in [('MANIFEST.MF',mf),('IMPERIUM.SF',sf),('IMPERIUM.RSA',sig)]:z.writestr('META-INF/'+n,v)
I=lambda x:struct.pack('<I',x)
Q=lambda x:struct.pack('<Q',x)
L=lambda x:I(len(x))+x
d=Path('temp.zip').read_bytes();eo=d.rindex(b'PK\x05\x06');cd=struct.unpack_from('<I',d,eo+16)[0]
def content(parts):
 chunks=[h(b'\xa5'+L(p[i:i+1048576])) for p in parts for i in range(0,len(p),1048576)]
 return h(b'\x5a'+I(len(chunks))+b''.join(chunks))
alg=I(0x103);dg=content([d[:cd],d[cd:eo],d[eo:]])
sd=L(L(alg+L(dg)))+L(L(cert.public_bytes(der)))+L(b'')
signature=k.sign(sd,padding.PKCS1v15(),hashes.SHA256())
signer=L(sd)+L(L(alg+L(signature)))+L(k.public_key().public_bytes(der,ser.PublicFormat.SubjectPublicKeyInfo))
pair=I(0x7109871a)+L(L(signer));size=Q(len(pair)+32);block=size+Q(len(pair))+pair+size+b'APK Sig Block 42'
out.write_bytes(d[:cd]+block+d[cd:eo+16]+I(cd+len(block))+d[eo+20:])
with zipfile.ZipFile(out) as z:
 assert z.testzip() is None
 assert pkcs7.load_der_pkcs7_certificates(z.read('META-INF/IMPERIUM.RSA'))[0]==cert
 assert 'ServicePicker'.encode() in z.read('classes.dex')
print(out,hashlib.sha256(out.read_bytes()).hexdigest())
