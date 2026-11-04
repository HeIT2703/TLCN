"""Regenerate provenance and reviewable patches after editing integration copies."""
import difflib
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TARGET = ROOT / "ui" / "integrations"
SOURCES = {
    "MOMP/momp_v9_ui.m": ["src/MOMP/momp_v9.m", "src/MOMP/momp_v9_score.m"],
    "MOMP/mpx_v2.m": ["src/MOMP/mpx_v2.m"],
    "MOMP/ktip_v1.m": ["src/MOMP/ktip_v1.m"],
    "MOMP/paa.m": ["src/MOMP/paa.m"],
    "STAMP/Time_series_Self_Join_Fast.m": ["src/STAMP/Time_series_Self_Join_Fast.m"],
    "SCRIMP/scrimp_core.m": ["src/SCRIMP_plus_plus/interactiveMatrixProfileVer3_website.m"],
    "MASS/MASS_V2.m": ["src/MASS/MASS_V2.m"],
    "MASS/MASS_V3.m": ["src/MASS/MASS_V3.m"],
    "MASS/MASS_V4.m": ["src/MASS/MASS_V4.m"],
    "MASS/zNorm.m": [],
}
records = []
patches = TARGET / "patches"
patches.mkdir(exist_ok=True)
for relative, sources in SOURCES.items():
    path = TARGET / relative
    data = path.read_bytes()
    records.append({
        "path": path.relative_to(ROOT).as_posix(),
        "integration_sha256": hashlib.sha256(data).hexdigest(),
        "sources": [
            {"path": source, "sha256": hashlib.sha256((ROOT / source).read_bytes()).hexdigest()}
            for source in sources
        ],
    })
    for source in sources:
        before = (ROOT / source).read_text(encoding="utf-8-sig").splitlines(keepends=True)
        after = path.read_text(encoding="utf-8-sig").splitlines(keepends=True)
        patch = "".join(difflib.unified_diff(before, after, fromfile=source,
                                           tofile=path.relative_to(ROOT).as_posix()))
        (patches / (relative.replace("/", "_") + "." + Path(source).stem + ".patch")).write_text(
            patch, encoding="utf-8")
(TARGET / "manifest.json").write_text(json.dumps(
    {"integration_version": "1.0.0", "files": records}, indent=2), encoding="utf-8")
print(f"Recorded {len(records)} integration files.")
