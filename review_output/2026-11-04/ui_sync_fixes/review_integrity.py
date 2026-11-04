"""Review the approved non-Git patch against the verified manual baseline."""
import difflib
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

protected = json.loads((OUT / 'protected_files.json').read_text(encoding='utf-8'))
changed_protected = [record['path'] for record in protected
                     if digest(ROOT / record['path']) != record['sha256']]
assert not changed_protected, changed_protected
protected_source_paths = {record['path'] for record in protected
                          if record['path'].startswith(('src/', 'ui/integrations/'))}
current_source_paths = {path.relative_to(ROOT).as_posix()
                        for folder in ('src', 'ui/integrations')
                        for path in (ROOT / folder).rglob('*') if path.is_file()}
assert current_source_paths == protected_source_paths

backup = json.loads((OUT / 'backup/manifest.json').read_text(encoding='utf-8'))
diff = []
changed = []
for record in backup:
    relative = record['path']
    before = OUT / 'backup' / relative
    after = ROOT / relative
    assert digest(before) == record['sha256'], relative
    if digest(after) != record['sha256']:
        changed.append(relative)
    old_bytes, new_bytes = before.read_bytes(), after.read_bytes()
    assert (b'\r\n' in old_bytes) == (b'\r\n' in new_bytes), relative
    diff.extend(difflib.unified_diff(
        old_bytes.decode('utf-8').splitlines(keepends=True),
        new_bytes.decode('utf-8').splitlines(keepends=True),
        fromfile='before/' + relative, tofile='after/' + relative,
    ))

new_test = 'ui/tests/testUIState.m'
diff.extend(difflib.unified_diff(
    [], (ROOT / new_test).read_text(encoding='utf-8').splitlines(keepends=True),
    fromfile='/dev/null', tofile='after/' + new_test,
))
(OUT / 'reviewed_changes.diff').write_text(''.join(diff), encoding='utf-8', newline='')
report = {
    'protected_files_checked': len(protected),
    'protected_files_changed': changed_protected,
    'source_and_integration_file_set_unchanged': True,
    'verified_backup_files': len(backup),
    'changed_existing_files': changed,
    'new_test_file': new_test,
    'existing_newline_styles_preserved': True,
}
(OUT / 'integrity_verification.json').write_text(
    json.dumps(report, indent=2, ensure_ascii=False), encoding='utf-8',
)
print(json.dumps(report, ensure_ascii=False))
