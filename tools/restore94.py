"""Restore the signed 94 test artifact from the original 93, without any signing keys."""
import hashlib,struct,zlib
from pathlib import Path
folder=Path(__file__).resolve().parents[1]/'android'
base=(folder/'Imperium_TVHD_93.apk').read_bytes()
if hashlib.sha256(base).hexdigest()!='c7643fe654540d7ffa596047bd1c20ef859eced16ecdcc21175fce58833cf7bf':
 raise SystemExit('Base APK 93 incorrecta')
delta=zlib.decompress((folder/'94.delta').read_bytes())
out=bytearray()
i=0
while i<len(delta):
 start,size=struct.unpack_from('<II',delta,i)
 i+=8
 if start==0xffffffff:
  out+=delta[i:i+size]
  i+=size
 else:
  out+=base[start:start+size]
if hashlib.sha256(out).hexdigest()!='afe359570c01af981c4d5fd890af75d24f9dec62e83e27626117c0b9b58e94e4':
 raise SystemExit('SHA-256 inválido')
dest=folder/'Imperium_TVHD_94.apk'
if dest.exists() and dest.read_bytes()!=out:raise SystemExit('El destino contiene otra compilación')
dest.write_bytes(out)
print(dest)
