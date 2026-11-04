"""Exercise the real catalog generator in isolation; publish only its catalog."""
import importlib
import json
from pathlib import Path
import shutil
import sys

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / 'tools'))
generator = importlib.import_module('refresh_public_catalogs')
fixture = OUT / 'catalog_fixture'
fixture.mkdir(exist_ok=False)
shutil.copy2(ROOT / 'SOURCES.json', fixture / 'SOURCES.json')
for collection in generator.COLLECTIONS:
    relative = Path('dataset') / collection['id']
    (fixture / relative).mkdir(parents=True)
    for name in ('import.json', 'prepared.json'):
        shutil.copy2(ROOT / relative / name, fixture / relative / name)

before = json.loads((ROOT / 'SOURCE_CATALOG.json').read_text(encoding='utf-8'))
generator.ROOT = fixture
generator.main()
generated = json.loads((fixture / 'SOURCE_CATALOG.json').read_text(encoding='utf-8'))
assert before.keys() == generated.keys()
assert all(before[key] == generated[key] for key in before if key != 'sources')
old = {row['path']: row for row in before['sources']}
new = {row['path']: row for row in generated['sources']}
assert old.keys() == new.keys()
changed = []
for path in old:
    differences = [key for key in old[path] if old[path][key] != new[path][key]]
    if differences:
        assert differences == ['status'], (path, differences)
        assert 'không chạy độc lập' in new[path]['status']
        changed.append(path)
assert set(changed) == generator.INTEGRATED_MOMP_HELPERS
assert [row['path'] for row in before['sources']] == [row['path'] for row in generated['sources']]

manifest_before = json.loads((ROOT / 'SOURCES.json').read_text(encoding='utf-8'))
manifest_after = json.loads((fixture / 'SOURCES.json').read_text(encoding='utf-8'))
manifest_before.pop('updated_at_utc', None)
manifest_after.pop('updated_at_utc', None)
assert manifest_before == manifest_after, 'Unexpected manifest change in generator fixture'

# The real SOURCES.json remains byte-for-byte unchanged, including its timestamp.
shutil.copy2(fixture / 'SOURCE_CATALOG.json', ROOT / 'SOURCE_CATALOG.json')
(OUT / 'catalog_generation.json').write_text(json.dumps({
    'generator_exercised_in_isolation': True,
    'source_rows': len(new),
    'changed_paths': changed,
    'only_changed_field': 'status',
    'ordering_unchanged': True,
    'manifest_unchanged_except_fixture_timestamp': True,
    'real_manifest_written': False,
}, indent=2, ensure_ascii=False), encoding='utf-8')
print(f'CATALOG_STATUSES_UPDATED={len(changed)} SOURCE_ROWS={len(new)}')
