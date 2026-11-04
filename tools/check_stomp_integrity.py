"""Read-only consistency audit of downloaded sources and integration hashes."""
import hashlib
import json
import re
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]


def main():
    manifest=json.loads((ROOT/'SOURCES.json').read_text(encoding='utf-8'))
    before=json.loads((ROOT/'results/before_stomp_ui/SOURCES.json').read_text(encoding='utf-8'))
    files={f['path']:f for f in manifest['files']}
    original={f['path']:f for f in before['files']}
    assert len(files)==len(manifest['files'])
    for path,entry in original.items():
        assert path in files and files[path]['sha256']==entry['sha256'],path
    source_count=0
    for path,entry in files.items():
        if path.startswith('src/'):
            data=(ROOT/path).read_bytes()
            assert len(data)==entry['bytes'],path
            assert hashlib.sha256(data).hexdigest()==entry['sha256'],path
            source_count+=1
    integration=json.loads((ROOT/'ui/integrations/manifest.json').read_text(encoding='utf-8'))
    for row in integration['files']:
        assert hashlib.sha256((ROOT/row['path']).read_bytes()).hexdigest()==row['integration_sha256'],row['path']
        for source in row['sources']:
            assert source['sha256']==files[source['path']]['sha256'],source['path']
    catalog=json.loads((ROOT/'SOURCE_CATALOG.json').read_text(encoding='utf-8'))
    assert catalog['families']==['MOMP','STAMP','STOMP']
    for row in catalog['sources']:
        assert row['path'] in files
        if row['family'].startswith('SCRIMP'):assert 'Lưu trữ' in row['status']
    stomp=[f for f in files.values() if f['path'].startswith('src/STOMP/')]
    assert len(stomp)==3
    assert all(f['commit']=='b40961528493d369bf03d8b0fbc4be48201b2594' for f in stomp)
    # UI callbacks are methods on the main app. Check their declarations;
    # this catches refactor omissions without claiming MATLAB execution.
    app=(ROOT/'ui/MotifDemoApp.m').read_text(encoding='utf-8')
    for callback in ['streamTick','stopStream','goToMotif','inspectResult','moveView','changeWindow']:
        assert re.search(r'function\s+(?:\w+=)?'+callback+r'\(app',app),callback
    for removed in ['ZoomCanvas','MotifAxesA','RuntimeAxes','ResultsTable']:
        assert removed not in app
    report=dict(passed=True,manifest_files=len(files),source_files_physically_hashed=source_count,
                original_manifest_hashes_unchanged=len(original),
                new_stomp_files=len(stomp),source_catalog_entries=len(catalog['sources']),
                integration_files_hashed=len(integration['files']),
                dataset_content_hashes_rerun=False,
                matlab_runtime_verified=False)
    (ROOT/'results/stomp_source_integrity.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    print(json.dumps(report))


if __name__=='__main__':main()
