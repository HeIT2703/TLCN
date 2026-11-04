"""Import author-distributed STOMP-based mSTAMP, preserving upstream bytes."""
import hashlib
import json
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
COMMIT = 'b40961528493d369bf03d8b0fbc4be48201b2594'
REPO = 'https://github.com/mcyeh/mstamp'
AUTHORS = ['Chin-Chia Michael Yeh', 'Nickolas Kavantzas', 'Eamonn Keogh']


def main():
    manifest_path = ROOT / 'SOURCES.json'
    manifest = json.loads(manifest_path.read_text(encoding='utf-8'))
    snapshot = ROOT / 'results' / 'before_stomp_ui'
    snapshot.mkdir(parents=True, exist_ok=True)
    if not (snapshot / 'SOURCES.json').exists():
        (snapshot / 'SOURCES.json').write_bytes(manifest_path.read_bytes())
    by_path = {f['path']: f for f in manifest['files']}
    for filename in ['mstamp.m', 'mstamp_par.m', 'README.txt']:
        url = f'https://raw.githubusercontent.com/mcyeh/mstamp/{COMMIT}/MATLAB/{filename}'
        request = urllib.request.Request(url, headers={'User-Agent': 'MOMP-Lab-source-import'})
        with urllib.request.urlopen(request, timeout=45) as response:
            content = response.read()
        if filename.endswith('.m') and b'STOMP Based mSTAMP' not in content:
            raise ValueError('Unexpected upstream source header')
        target = ROOT / 'src' / 'STOMP' / filename
        target.parent.mkdir(parents=True, exist_ok=True)
        if target.exists() and target.read_bytes() != content:
            raise ValueError(f'Existing source conflict: {target}')
        target.write_bytes(content)
        relative = target.relative_to(ROOT).as_posix()
        by_path[relative] = dict(
            path=relative, original_name=filename,
            sha256=hashlib.sha256(content).hexdigest(), bytes=len(content),
            status='downloaded', role='original_matlab' if filename.endswith('.m') else 'upstream_documentation',
            collection='STOMP', source_url=REPO, download_url=url, resolved_download_url=url,
            commit=COMMIT, authors=AUTHORS, code_authors=['Chin-Chia Michael Yeh'],
            repository_maintainer='Chin-Chia Michael Yeh',
            code_author_note='Source header credits Yeh; MATLAB helpers acknowledge Abdullah Mueen MASS.',
            retrieval_note='Author repository linked by https://sites.google.com/view/mstamp/; STOMP-based multidimensional code, integrated for a single column.',
            license='No repository-wide license declared; retain all upstream notices.',
            downloaded_at_utc=datetime.now(timezone.utc).isoformat())
        print(f'IMPORTED={relative} BYTES={len(content)} SHA256={by_path[relative]["sha256"]}')
    manifest['files'] = sorted(by_path.values(), key=lambda f: f['path'].casefold())
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False), encoding='utf-8')


if __name__ == '__main__':
    main()
