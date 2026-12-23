from pathlib import Path
import struct as s,zipfile
p=Path('AndroidManifest.xml')
d=bytearray(p.read_bytes())
u=lambda k:s.unpack_from('<I',d,k)[0]
def attr(name,value,t=3):
 return s.pack('<5I',128,name,value if t==3 else 0xffffffff,8+(t<<24),value)
def start(tag,*attrs):
 return s.pack('<9I',0x100102,36+len(attrs)*20,1,0xffffffff,0xffffffff,tag,0x140014,len(attrs),0)+b''.join(attrs)
def end(tag):return s.pack('<6I',0x100103,24,1,0xffffffff,0xffffffff,tag)
k=8+u(12)
while k<len(d):
 if u(k)==0x100103 and u(k+20)==73:break
 k+=u(k+4)
assert k<len(d)
d[k:k]=start(140,attr(3,68),attr(7,0,18),attr(10,121),attr(11,0xffffffff,18))+start(133,attr(3,65),attr(15,0x7f170000,1))+end(133)+end(140)
s.pack_into('<I',d,4,len(d));p.write_bytes(d)
d=bytearray(zipfile.ZipFile('base.apk').read('res/xml/provider_paths.xml'))
assert u(16)==8 and u(24)&256
k=8+u(12);strings=bytearray()
for i,x in enumerate(['updates/','android','cache-path','updates','http://schemas.android.com/apk/res/android','name','path','paths']):
 s.pack_into('<I',d,36+4*i,len(strings))
 strings+=bytes([len(x),len(x)])+x.encode()+bytes(1)
strings+=bytes(-len(strings)%4)
d[8+u(28):k]=strings
s.pack_into('<I',d,12,u(28)+len(strings));s.pack_into('<I',d,4,len(d))
p=Path('res/xml/provider_paths.xml');p.parent.mkdir(exist_ok=True,parents=True);p.write_bytes(d)
