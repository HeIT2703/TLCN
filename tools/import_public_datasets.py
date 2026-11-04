"""Download the five report datasets from verified publisher links.

Original archives are cached outside the project. Files in dataset/*/raw
retain upstream bytes/names. Per-collection import.json files are merged
into the project provenance manifest only after download and CRC validation.
"""
from __future__ import annotations

import concurrent.futures
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import shutil
import time
import urllib.request
import zipfile
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[1]
CACHE = Path(os.environ.get("LOCALAPPDATA", str(ROOT))) / "MompLab" / "downloads"
COLLECTIONS = [
    dict(id="MIT_BIH_Arrhythmia", name="MIT-BIH Arrhythmia", priority=10,
         creators=["George Moody", "Roger Mark"], publisher="PhysioNet",
         doi="10.13026/C2F305", license="Open Data Commons Attribution License v1.0",
         page="https://physionet.org/content/mitdb/1.0.0/",
         download="https://physionet.org/content/mitdb/get-zip/1.0.0/",
         citation="Moody GB, Mark RG. The impact of the MIT-BIH Arrhythmia Database. IEEE Engineering in Medicine and Biology 20(3):45-50, 2001.",
         fs=360, expected_records=48),
    dict(id="MIT_BIH_Long_Term_ECG", name="MIT-BIH Long-Term ECG", priority=40,
         creators=["George Moody"], publisher="PhysioNet",
         doi="10.13026/C2KS3F", license="Open Data Commons Attribution License v1.0",
         page="https://physionet.org/content/ltdb/1.0.0/",
         download="https://physionet.org/content/ltdb/get-zip/1.0.0/",
         citation="Moody G. MIT-BIH Long-Term ECG Database, version 1.0.0. PhysioNet, 1999.",
         fs=128, expected_records=7),
    dict(id="Electricity_Load_Diagrams", name="Electricity Load Diagrams 2011-2014", priority=50,
         creators=["Artur Trindade"], publisher="UCI Machine Learning Repository",
         doi="10.24432/C58C86", license="CC BY 4.0",
         page="https://archive.ics.uci.edu/dataset/321/electricityloaddiagrams20112014",
         download="https://archive.ics.uci.edu/static/public/321/electricityloaddiagrams20112014.zip",
         citation="Trindade A. ElectricityLoadDiagrams20112014 [Dataset]. UCI, 2015.",
         fs=1/900),
    dict(id="Household_Power", name="Household Electric Power", priority=60,
         creators=["Georges Hebrail", "Alice Berard"], publisher="UCI Machine Learning Repository",
         doi="10.24432/C58K54", license="CC BY 4.0",
         page="https://archive.ics.uci.edu/dataset/235/individual+household+electric+power+consumption",
         download="https://archive.ics.uci.edu/static/public/235/individual+household+electric+power+consumption.zip",
         citation="Hebrail G, Berard A. Individual Household Electric Power Consumption [Dataset]. UCI, 2006.",
         fs=1/60),
    dict(id="PAMAP2", name="PAMAP2 Physical Activity", priority=70,
         creators=["Attila Reiss"], paper_authors=["Attila Reiss", "Didier Stricker"],
         publisher="UCI Machine Learning Repository", doi="10.24432/C5NW2H", license="CC BY 4.0",
         page="https://archive.ics.uci.edu/dataset/231/pamap2+physical+activity+monitoring",
         download="https://archive.ics.uci.edu/static/public/231/pamap2+physical+activity+monitoring.zip",
         citation="Reiss A. PAMAP2 Physical Activity Monitoring [Dataset]. UCI, 2012. Introductory paper: Reiss A, Stricker D, ISWC 2012, doi:10.1109/ISWC.2012.13.",
         fs=100),
]


def sha256(path: Path) -> str:
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def download(collection: dict) -> tuple[Path, dict]:
    CACHE.mkdir(parents=True, exist_ok=True)
    target = CACHE / (collection["id"] + ".zip")
    record_path = target.with_suffix(".download.json")
    if target.exists() and record_path.exists():
        record = json.loads(record_path.read_text(encoding="utf-8"))
        if sha256(target) == record["sha256"]:
            print(f"CACHED {collection['id']} {record['bytes']} bytes", flush=True)
            return target, record
    request = urllib.request.Request(collection["download"], headers={"User-Agent": "MOMP-Lab-public-dataset-import"})
    partial = target.with_suffix(".partial")
    with urllib.request.urlopen(request, timeout=60) as response, partial.open("wb") as out:
        expected = int(response.headers.get("Content-Length", "0"))
        total = 0
        reported = time.monotonic()
        while block := response.read(1024 * 1024):
            out.write(block)
            total += len(block)
            if time.monotonic() - reported > 15:
                print(f"DOWNLOADING {collection['id']} {total/1e6:.1f}/{expected/1e6:.1f} MB", flush=True)
                reported = time.monotonic()
        if expected and total != expected:
            raise ValueError(f"Incomplete download {collection['id']}: {total}/{expected}")
        out.flush()
        record = dict(url=collection["download"], final_url=response.url, bytes=total,
                      sha256=sha256(partial), downloaded_at_utc=datetime.now(timezone.utc).isoformat())
    if not zipfile.is_zipfile(partial):
        raise ValueError(f"Expected ZIP archive: {collection['id']}")
    partial.replace(target)
    record_path.write_text(json.dumps(record, indent=2), encoding="utf-8")
    return target, record


def extract(collection: dict, archive: Path, archive_record: dict) -> dict:
    base = ROOT / "dataset" / collection["id"]
    raw = base / "raw"
    raw.mkdir(parents=True, exist_ok=True)
    manifest_path = base / "import.json"
    if manifest_path.exists():
        previous = json.loads(manifest_path.read_text(encoding="utf-8"))
        if previous["archive"]["sha256"] == archive_record["sha256"] and all(
                (ROOT / f["path"]).is_file() and sha256(ROOT / f["path"]) == f["sha256"] for f in previous["files"]):
            print(f"ALREADY_IMPORTED {collection['id']}", flush=True)
            return previous
    files, skipped = [], []

    def unpack(archive_path: Path, chain: list[str]):
        with zipfile.ZipFile(archive_path) as z:
            members = [i for i in z.infolist() if not i.is_dir()]
            prefixes = [PurePosixPath(i.filename).parts[0] for i in members]
            strip_root = len(set(prefixes)) == 1 and all(len(PurePosixPath(i.filename).parts) > 1 for i in members)
            for info in members:
                member = PurePosixPath(info.filename)
                if member.is_absolute() or ".." in member.parts or "\\" in info.filename or ":" in info.filename:
                    raise ValueError(f"Unsafe archive path {info.filename}")
                if "__MACOSX" in member.parts or member.name.startswith("._") or member.name == ".DS_Store":
                    skipped.append(dict(member=info.filename, reason="OS metadata"))
                    continue
                if member.suffix.lower() == ".zip":
                    nested = CACHE / (collection["id"] + "_" + member.name)
                    with z.open(info) as source, nested.open("wb") as dest:
                        shutil.copyfileobj(source, dest, 1024 * 1024)
                    # Reading every member through ZipFile verifies CRC, including nested archives.
                    unpack(nested, chain + [info.filename])
                    continue
                relative = Path(*member.parts[1:]) if strip_root else Path(*member.parts)
                destination = (raw / relative).resolve()
                if not destination.is_relative_to(raw.resolve()):
                    raise ValueError(f"Escaping dataset directory: {destination}")
                destination.parent.mkdir(parents=True, exist_ok=True)
                with z.open(info) as source:
                    # Do not overwrite an existing path with different bytes.
                    if destination.exists():
                        data = source.read()
                        if hashlib.sha256(data).hexdigest() != sha256(destination):
                            raise ValueError(f"Existing file differs: {destination}")
                    else:
                        with destination.open("wb") as dest:
                            shutil.copyfileobj(source, dest, 1024 * 1024)
                files.append(dict(path=destination.relative_to(ROOT).as_posix(),
                                  original_name=member.name, archive_member="!".join(chain+[info.filename]),
                                  bytes=destination.stat().st_size, sha256=sha256(destination),
                                  archive_crc32=f"{info.CRC:08x}", role="raw_dataset", ui_enabled=False,
                                  collection=collection["name"], source_url=collection["page"],
                                  download_url=collection["download"], authors=collection["creators"],
                                  publisher=collection["publisher"], license=collection["license"],
                                  doi=collection["doi"], status="downloaded",
                                  downloaded_at_utc=archive_record["downloaded_at_utc"]))

    unpack(archive, [])
    # PhysioNet publishes a separate checksum manifest, checked against exact raw bytes.
    checksums = list(raw.rglob("SHA256SUMS.txt"))
    checked = 0
    for checksum_file in checksums:
        for line in checksum_file.read_text().splitlines():
            digest, name = line.split(maxsplit=1)
            candidate = checksum_file.parent / name.lstrip("*")
            if not candidate.resolve().is_relative_to(raw.resolve()):
                raise ValueError("Unsafe publisher checksum path")
            if candidate.is_file():
                if sha256(candidate) != digest:
                    raise ValueError(f"Publisher hash mismatch: {candidate}")
                checked += 1
    result = dict(collection=collection, archive=archive_record, crc_check="passed",
                  publisher_hashes_checked=checked, files=sorted(files,key=lambda f:f["path"]), excluded=skipped)
    manifest_path.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"IMPORTED {collection['id']} {len(files)} files; {checked} publisher hashes", flush=True)
    return result


def import_one(collection: dict):
    archive, record = download(collection)
    return extract(collection, archive, record)


if __name__ == "__main__":
    with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
        futures = {pool.submit(import_one, c): c["id"] for c in COLLECTIONS}
        for future in concurrent.futures.as_completed(futures):
            future.result()  # A failure remains visible and prevents a false successful import.
    print("PUBLIC_DATASET_DOWNLOADS_COMPLETE", flush=True)
