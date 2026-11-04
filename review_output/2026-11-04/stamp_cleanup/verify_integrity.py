"""Bounded post-change integrity and isolated importer-policy verification."""
from __future__ import annotations

import difflib
import hashlib
import importlib.util
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent
BACKUP = OUT / "backup_214747Z"


def read_json(path: Path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def sha256(path: Path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    protected = read_json(OUT / "protected_sources.json")
    for row in protected:
        assert sha256(ROOT / row["path"]) == row["sha256"], row["path"]
    backup_rows = read_json(BACKUP / "manifest.json")
    removed = {row["path"] for row in backup_rows if row["removed"]}
    assert len(removed) == 8
    for row in backup_rows:
        assert sha256(BACKUP / row["path"]) == row["sha256"], row["path"]
    for relative in removed:
        assert not (ROOT / relative).exists(), relative
    assert set(read_json(ROOT / "tools/excluded_variants.json")["paths"]) == removed

    old_sources = read_json(BACKUP / "SOURCES.json")
    sources = read_json(ROOT / "SOURCES.json")
    expected_files = [row for row in old_sources["files"] if row["path"] not in removed]
    assert sources["files"] == expected_files, "Source/dataset metadata changed outside removals"
    changed_top = {
        key for key in old_sources.keys() | sources.keys()
        if old_sources.get(key) != sources.get(key)
    }
    assert changed_top == {"files", "updated_at_utc", "selection_policy"}, changed_top
    old_catalog = read_json(BACKUP / "SOURCE_CATALOG.json")
    catalog = read_json(ROOT / "SOURCE_CATALOG.json")
    expected_catalog = dict(old_catalog)
    expected_catalog["sources"] = [row for row in old_catalog["sources"] if row["path"] not in removed]
    assert catalog == expected_catalog
    assert len(catalog["sources"]) == 30
    assert all((ROOT / row["path"]).is_file() for row in catalog["sources"])

    integrations = read_json(ROOT / "ui/integrations/manifest.json")
    assert integrations["integration_version"] == "2.2.0"
    assert len(integrations["files"]) == 18
    patch_count = 0
    for row in integrations["files"]:
        assert sha256(ROOT / row["path"]) == row["integration_sha256"], row["path"]
        assert row["active"] == (not row["path"].startswith("ui/integrations/SCRIMP/"))
        for source in row["sources"]:
            assert sha256(ROOT / source["path"]) == source["sha256"], source["path"]
            before = (ROOT / source["path"]).read_text(encoding="utf-8-sig").splitlines(keepends=True)
            after = (ROOT / row["path"]).read_text(encoding="utf-8-sig").splitlines(keepends=True)
            expected_patch = "".join(difflib.unified_diff(before, after, fromfile=source["path"], tofile=row["path"]))
            name = row["path"].removeprefix("ui/integrations/").replace("/", "_") + "." + Path(source["path"]).stem + ".patch"
            assert (ROOT / "ui/integrations/patches" / name).read_text(encoding="utf-8") == expected_patch, name
            patch_count += 1
    assert patch_count == 22

    # The importer runs only against this new fixture; no live source is imported.
    fixture = OUT / ("import_policy_fixture_" + datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ"))
    fixture.mkdir(exist_ok=False)
    assert fixture.resolve().is_relative_to(OUT.resolve())
    stage = fixture / "stage"
    findnn = "src/UCR_HundredQuestions/Have we ever seen a pattern that looks just like this/findNN.m"
    findnn_data = (ROOT / findnn).read_bytes()
    (fixture / findnn).parent.mkdir(parents=True)
    (fixture / findnn).write_bytes(findnn_data)
    (fixture / "docs").mkdir()
    (fixture / "SOURCES.json").write_text(json.dumps({"files": [
        {"path": findnn, "sha256": hashlib.sha256(findnn_data).hexdigest()}
    ]}), encoding="utf-8")
    (stage / "code/MASS").mkdir(parents=True)
    (stage / "code/MASS/findNN.html").write_text(
        "##### SOURCE BEGIN #####\n" + findnn_data.decode("utf-8") + "\n##### SOURCE END #####",
        encoding="utf-8",
    )
    staged = [{"status": "staged", "name": Path(relative).name} for relative in sorted(removed)]
    retained = "src/MOMP/github_699300b/momp_v2.m"
    retained_data = (ROOT / retained).read_bytes()
    (stage / "code/MOMP").mkdir()
    (stage / "code/MOMP/momp_v2.m").write_bytes(retained_data)
    staged.append({
        "status": "staged", "name": "momp_v2.m", "group": "MOMP",
        "sha256": hashlib.sha256(retained_data).hexdigest(),
        "url": "https://example.invalid/fixture/momp_v2.m",
        "final_url": "https://example.invalid/fixture/momp_v2.m",
    })
    (stage / "code_stage.json").write_text(json.dumps(staged), encoding="utf-8")
    spec = importlib.util.spec_from_file_location("stamp_cleanup_importer", ROOT / "tools/import_public_code.py")
    importer = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(importer)
    importer.ROOT = fixture
    assert importer.EXCLUDED_PATHS == removed
    importer.main(stage)
    fixture_sources = read_json(fixture / "SOURCES.json")
    assert {row["path"] for row in fixture_sources["files"]} == {findnn, retained}
    assert (fixture / retained).read_bytes() == retained_data
    assert all(not (fixture / relative).exists() for relative in removed)
    assert read_json(fixture / "docs/SOURCE_IMPORT.json")["added"] == [retained]

    evidence = {
        "passed": True,
        "protected_source_and_integration_hashes": len(protected),
        "backup_hashes": len(backup_rows),
        "removed_paths_absent": len(removed),
        "source_records": len(sources["files"]),
        "unchanged_dataset_metadata_records": sum(row["path"].startswith("dataset/") for row in sources["files"]),
        "source_catalog_rows": len(catalog["sources"]),
        "integration_records": len(integrations["files"]),
        "patches_verified": patch_count,
        "isolated_import_policy": {"skipped": len(removed), "retained_imported": 1, "fixture": str(fixture)},
        "checked_at_utc": datetime.now(timezone.utc).isoformat(),
    }
    (OUT / "integrity_verification.json").write_text(json.dumps(evidence, indent=2), encoding="utf-8")
    print(json.dumps(evidence, indent=2))


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
