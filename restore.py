"""Restore large assets safely, then verify the original project inventory."""
from pathlib import Path
import hashlib, json, os, tempfile
base=Path(__file__).resolve().parent
inventory=json.loads((base/'project-sha256.json').read_text())
def checksum(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for chunk in iter(lambda:f.read(1024*1024),b''): h.update(chunk)
    return h.hexdigest()
bad=[]
for key,want in inventory.items():
    p=base/key
    parts=Path(str(p)+'.parts')
    if not p.exists() and parts.is_dir():
        with tempfile.NamedTemporaryFile(dir=p.parent,delete=False) as temp:
            tmp=Path(temp.name)
            for part in sorted(parts.glob('[0-9][0-9][0-9]')):
                temp.write(part.read_bytes())
        try:
            if checksum(tmp)!=want: raise SystemExit('Corrupt parts for '+key)
            os.link(tmp,p)
            print('Restored',key)
        finally: tmp.unlink(missing_ok=True)
    if not p.is_file() or checksum(p)!=want: bad.append(key)
if bad: raise SystemExit('Missing or modified files (preserved): '+', '.join(bad))
print('Verified',len(inventory),'original project files.')
