"""Verify file hashes, provenance consistency and preservation of a prior manifest.

Usage: python tools/verify_public_import.py --baseline path/to/SOURCES.before.json
Does not execute upstream research code or modify any imported file.
"""
import argparse,json,hashlib
from pathlib import Path
from datetime import datetime,timezone
from collections import Counter

ROOT=Path(__file__).resolve().parents[1]

def digest(path):
    with path.open('rb') as stream:return hashlib.file_digest(stream,'sha256').hexdigest()

def verify(baseline=None):
    manifest=json.loads((ROOT/'SOURCES.json').read_text(encoding='utf-8'))
    files=manifest['files'];by_path={f['path']:f for f in files}
    assert len(files)==len(by_path),'Duplicate manifest paths'
    hashes={}
    for f in files:
        path=ROOT/f['path'];assert path.resolve().is_relative_to(ROOT.resolve())
        assert path.is_file(),f['path']
        assert path.stat().st_size==f['bytes'],f['path']
        hashes[f['path']]=digest(path)
        assert hashes[f['path']]==f['sha256'],f['path']
    prior=[]
    if baseline:
        prior=json.loads(Path(baseline).read_text(encoding='utf-8'))['files']
        for f in prior:assert hashes[f['path']]==f['sha256'],f'Original changed: {f["path"]}'
    collections=[]
    for c in manifest['dataset_collections']:
        base=ROOT/'dataset'/c['id']
        raw=json.loads((base/'import.json').read_text(encoding='utf-8'))
        prepared=json.loads((base/'prepared.json').read_text(encoding='utf-8'))
        for f in prepared:
            sidecar=json.loads((ROOT/f['path']).with_suffix('.json').read_text(encoding='utf-8'))
            assert f==sidecar,f'Prepared sidecar mismatch: {f["path"]}'
            assert by_path[f['path']]==f,f'Prepared catalog mismatch: {f["path"]}'
            assert len(f['channel_names'])==len(f['channel_units'])==f['channels']
            for source in f['original_files']:assert hashes[source['path']]==source['sha256']
        collections.append(dict(id=c['id'],raw_files=len(raw['files']),raw_bytes=sum(f['bytes'] for f in raw['files']),
            matlab_files=len(prepared),matlab_bytes=sum(f['bytes'] for f in prepared),
            rows=[f['n'] for f in prepared],channels=sorted(set(f['channels'] for f in prepared)),
            crc_check=raw['crc_check'],publisher_hashes_checked=raw['publisher_hashes_checked']))
    catalog=json.loads((ROOT/'SOURCE_CATALOG.json').read_text(encoding='utf-8'))
    source_paths=[s['path'] for s in catalog['sources']]
    assert len(source_paths)==len(set(source_paths))
    assert len({(s['family'],s['version']) for s in catalog['sources']})==len(source_paths),'Ambiguous display labels'
    for source in catalog['sources']:
        assert source['path'] in by_path and source['authors'] and source['source']
    report=dict(verified_at_utc=datetime.now(timezone.utc).isoformat(),manifest_files=len(files),
        manifest_bytes=sum(f['bytes'] for f in files),hash_mismatches=0,
        original_files_checked=len(prior),original_bytes=sum(f['bytes'] for f in prior),
        source_catalog_entries=len(source_paths),matlab_source_files=sum(f['path'].startswith('src/') and f['path'].endswith('.m') for f in files),
        roles=dict(Counter(f.get('role','legacy_original') for f in files)),collections=collections)
    (ROOT/'ui/tests/import_integrity.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    print(json.dumps(report,indent=2))

if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('--baseline');args=parser.parse_args();verify(args.baseline)
