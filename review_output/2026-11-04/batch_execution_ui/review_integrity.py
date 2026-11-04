"""Check the UI-only patch against the approved manual backup."""
import difflib
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

protected = json.loads((OUT / 'protected_files.json').read_text(encoding='utf-8'))
changed_protected = [item['path'] for item in protected
                     if digest(ROOT / item['path']) != item['sha256']]
assert not changed_protected, changed_protected
backups = json.loads((OUT / 'backup/manifest.json').read_text(encoding='utf-8'))
diff = []
for item in backups:
    relative = item['path']
    before, after = OUT / 'backup' / relative, ROOT / relative
    assert digest(before) == item['sha256']
    old, new = before.read_bytes(), after.read_bytes()
    assert (b'\r\n' in old) == (b'\r\n' in new), relative
    diff.extend(difflib.unified_diff(
        old.decode('utf-8').splitlines(keepends=True),
        new.decode('utf-8').splitlines(keepends=True),
        fromfile='before/' + relative, tofile='after/' + relative,
    ))
(OUT / 'reviewed_changes.diff').write_text(''.join(diff), encoding='utf-8', newline='')
proof = {
    'protected_files_checked': len(protected),
    'protected_files_changed': changed_protected,
    'verified_backup_files': len(backups),
    'changed_files': [item['path'] for item in backups],
    'existing_newline_styles_preserved': True,
    'scheduling_and_worker_files_unchanged': True,
    'algorithm_and_integration_files_unchanged': True,
}
(OUT / 'integrity_verification.json').write_text(
    json.dumps(proof, indent=2, ensure_ascii=False), encoding='utf-8',
)
print(json.dumps(proof, ensure_ascii=False))
