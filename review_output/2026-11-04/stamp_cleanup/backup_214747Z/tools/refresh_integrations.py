"""Refresh hashes/diffs of project adapters without touching upstream sources."""
import difflib
import hashlib
import json
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]


def main():
    path=ROOT/'ui/integrations/manifest.json'
    manifest=json.loads(path.read_text(encoding='utf-8'))
    rows=manifest['files']
    if not any(f['path']=='ui/integrations/STOMP/stomp_mstamp_ui.m' for f in rows):
        rows.append(dict(path='ui/integrations/STOMP/stomp_mstamp_ui.m',sources=[dict(path='src/STOMP/mstamp.m')]))
    manifest['integration_version']='2.0.0'
    for row in rows:
        content=(ROOT/row['path']).read_bytes()
        row['integration_sha256']=hashlib.sha256(content).hexdigest()
        row['active']=not row['path'].startswith('ui/integrations/SCRIMP/')
        for source in row['sources']:
            original=(ROOT/source['path']).read_bytes()
            source['sha256']=hashlib.sha256(original).hexdigest()
            name=Path(row['path']).parent.name+'_'+Path(row['path']).name+'.'+Path(source['path']).stem+'.patch'
            diff=difflib.unified_diff(original.decode('utf-8-sig').splitlines(True),
                                     content.decode('utf-8-sig').splitlines(True),
                                     fromfile=source['path'],tofile=row['path'])
            (ROOT/'ui/integrations/patches'/name).write_text(''.join(diff),encoding='utf-8')
    path.write_text(json.dumps(manifest,indent=2,ensure_ascii=False),encoding='utf-8')
    print('INTEGRATION_MANIFEST_REFRESHED=1')


if __name__=='__main__':main()
