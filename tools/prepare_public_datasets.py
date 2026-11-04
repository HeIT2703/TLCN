"""Create lossless MATLAB views of downloaded records, preserving raw files.

Run with tools/dataset-requirements.txt in an isolated Python environment.
No smoothing, interpolation, row deletion, normalization or session joining.
MATLAB v7.3 allows the UI to load only the requested channel and segment.
"""
from __future__ import annotations

import json
import platform
from pathlib import Path
import h5py
import hdf5storage
import numpy as np
import pandas as pd
import wfdb
from import_public_datasets import ROOT, COLLECTIONS, sha256


def first_finite_run(values, length=4096):
    """Suggest, but never remove, leading missing values for the default channel."""
    finite = np.isfinite(values)
    edges = np.flatnonzero(np.diff(np.r_[False, finite, False]))
    lengths = edges[1::2] - edges[::2]
    possible = np.flatnonzero(lengths >= length)
    return int(edges[2 * possible[0]] + 1) if len(possible) else 1


def write_mat(collection, relative, values, channel_names, units, sources,
              label, *, extra=None, default_column=1, priority=None, notes="", suggested_m=None):
    base = ROOT / "dataset" / collection["id"]
    target = base / "matlab" / relative
    target.parent.mkdir(parents=True, exist_ok=True)
    source_files = [dict(path=p.relative_to(ROOT).as_posix(), sha256=sha256(p)) for p in sources]
    signature = dict(schema=1, source_files=source_files, channel_names=channel_names,
                     units=units, notes=notes)
    sidecar = target.with_suffix(".json")
    selection = dict(default_column=default_column,
                     suggested_first=first_finite_run(values[:,default_column-1]),
                     suggested_m=suggested_m or [],
                     ui_priority=collection["priority"] if priority is None else priority)
    if target.exists() and sidecar.exists():
        old = json.loads(sidecar.read_text(encoding="utf-8"))
        if old.get("conversion") == signature and old["sha256"] == sha256(target):
            # Selection recommendations can change without rewriting signal data.
            if any(old.get(key) != value for key,value in selection.items()):
                old.update(selection)
                sidecar.write_text(json.dumps(old,indent=2,ensure_ascii=False),encoding="utf-8")
            print(f"PREPARED_ALREADY {relative}", flush=True)
            return old
        raise ValueError(f"A prepared file differs; review before replacing: {target}")
    metadata = dict(dataset=collection["name"], creators=collection["creators"],
                    source=collection["page"], doi=collection["doi"],
                    sampling_hz=collection["fs"], channel_names=channel_names,
                    channel_units=units, conversion=notes, source_files=source_files)
    payload = dict(T=values, metadata_json=json.dumps(metadata, ensure_ascii=False))
    payload.update(extra or {})
    hdf5storage.savemat(target, payload, fmt="7.3", oned_as="column", store_python_metadata=False,
                       action_for_matlab_incompatible="error", compress=True)
    # MATLAB matrices are transposed on HDF5 storage; inspect bounded slices.
    with h5py.File(target) as saved:
        if saved["T"].shape != values.shape[::-1]:
            raise ValueError(f"Unexpected MAT matrix orientation: {target}")
        indices = np.unique(np.r_[np.arange(min(8,len(values))), len(values)//2, len(values)-1])
        for col in range(values.shape[1]):
            np.testing.assert_array_equal(saved["T"][col,indices], values[indices,col])
    record = dict(path=target.relative_to(ROOT).as_posix(), bytes=target.stat().st_size,
                  sha256=sha256(target), status="prepared", role="matlab_dataset", ui_enabled=True,
                  source_url=collection["page"], authors=collection["creators"], publisher=collection["publisher"],
                  doi=collection["doi"], license=collection["license"], collection=collection["name"],
                  ui_label=label, default_variable="T", allowed_variables=["T"], **selection,
                  sampling_hz=collection["fs"], n=int(values.shape[0]), channels=int(values.shape[1]),
                  channel_names=channel_names, channel_units=units,
                  missing_per_channel=np.count_nonzero(~np.isfinite(values),axis=0).tolist(),
                  conversion=signature, original_files=source_files,
                  preparation=dict(python=platform.python_version(), wfdb=wfdb.__version__,
                                   hdf5storage=hdf5storage.__version__, pandas=pd.__version__))
    sidecar.write_text(json.dumps(record,indent=2,ensure_ascii=False),encoding="utf-8")
    print(f"PREPARED {label}: {values.shape}, default column {default_column}, first {record['suggested_first']}",flush=True)
    return record


def prepare_ecg(c):
    raw=ROOT/'dataset'/c['id']/'raw'
    records=(raw/'RECORDS').read_text().splitlines()
    if len(records)!=c['expected_records']:raise ValueError('Unexpected ECG record count')
    results=[]
    for name in records:
        # Digital samples preserve records with unknown gain (e.g. LTDB gain 0).
        record=wfdb.rdrecord(str(raw/name),physical=False)
        if record.fs!=c['fs']:raise ValueError('Unexpected sampling rate')
        values=record.d_signal.astype(np.int16)
        if any(fmt!='212' for fmt in record.fmt) or np.any(values == -2048):
            raise ValueError('Unexpected WFDB format or missing-value sentinel; review decoding before preparation')
        default=record.sig_name.index('MLII')+1 if 'MLII' in record.sig_name else 1
        results.append(write_mat(c,f'record_{name}.mat',values,record.sig_name,
            ['ADC counts']*record.n_sig,[raw/(name+'.hea'),raw/(name+'.dat')],
            f"{c['name']} · record {name}",default_column=default,
            priority=(10 if name=='100' else 35) if c['id']=='MIT_BIH_Arrhythmia' else 40,
            notes='WFDB digital decoding only; calibration/gain are preserved in raw header; channels are not concatenated.',
            suggested_m=[180,360,720,1800] if c['fs']==360 else [128,256,512,1024,2048]))
    return results


def prepare_electricity(c):
    raw=ROOT/'dataset'/c['id']/'raw'/'LD2011_2014.txt'
    frame=pd.read_csv(raw,sep=';',decimal=',',float_precision='round_trip')
    values=frame.iloc[:,1:].to_numpy(dtype=np.float64)
    if values.shape!=(140256,370):raise ValueError('Unexpected electricity dimensions')
    times=frame.iloc[:,0].to_numpy(dtype=str)
    return [write_mat(c,'electricity_load.mat',values,frame.columns[1:].tolist(),['kW']*370,[raw],
        c['name'],extra=dict(timestamp=times),default_column=182,
        notes='Semicolon table with decimal comma parsed as float64; zero prefixes and publisher DST values retained; timestamp strings stored separately.',
        suggested_m=[24,48,96,192,672])]


def prepare_household(c):
    raw=ROOT/'dataset'/c['id']/'raw'/'household_power_consumption.txt'
    frame=pd.read_csv(raw,sep=';',na_values=['?'],float_precision='round_trip')
    values=frame.iloc[:,2:].to_numpy(dtype=np.float64)
    if values.shape!=(2075259,7):raise ValueError('Unexpected household dimensions')
    return [write_mat(c,'household_power.mat',values,frame.columns[2:].tolist(),
        ['kW','kW','V','A','Wh','Wh','Wh'],[raw],c['name'],
        extra=dict(timestamp=(frame['Date']+' '+frame['Time']).to_numpy(dtype=str)),
        notes='Date/time kept separately; ? converted to NaN; every original timestamp and row retained.',
        suggested_m=[60,180,360,1440,2880,10080])]


def prepare_pamap(c):
    raw=ROOT/'dataset'/c['id']/'raw'
    names=['heart_rate'];units=['bpm']
    for location in ['hand','chest','ankle']:
        names += [f'{location}_temperature']
        units += ['degC']
        for sensor,unit in [('acc16g','m/s^2'),('acc6g','m/s^2'),('gyro','rad/s'),('mag','uT')]:
            names += [f'{location}_{sensor}_{axis}' for axis in 'xyz']; units += [unit]*3
        names += [f'{location}_orientation_{i}' for i in range(1,5)];units += ['invalid orientation']*4
    results=[]
    for file in sorted(raw.glob('*/*.dat')):
        matrix=pd.read_csv(file,sep=r'\s+',header=None).to_numpy(dtype=np.float64)
        if matrix.shape[1]!=54:raise ValueError('Unexpected PAMAP2 columns')
        values=matrix[:,2:]
        label=f"PAMAP2 · {file.parent.name} · {file.stem.replace('subject','subject ')}"
        results.append(write_mat(c,f'{file.parent.name.lower()}/{file.stem}.mat',values,names,units,[file],label,
            extra=dict(timestamp_seconds=matrix[:,0],activity_id=matrix[:,1]),default_column=names.index('chest_acc16g_x')+1,
            priority=70 if file.parent.name=='Protocol' else 71,
            notes='52 sensor columns; timestamp/activity label stored separately. NaNs and transition rows retained. IMU 100 Hz; heart rate approx. 9 Hz, orientation invalid per publisher.',
            suggested_m=[100,200,300,500,1000]))
    return results


if __name__=='__main__':
    records=[]
    for c in COLLECTIONS:
        if c['id'].startswith('MIT_BIH'): batch=prepare_ecg(c)
        elif c['id']=='Electricity_Load_Diagrams':batch=prepare_electricity(c)
        elif c['id']=='Household_Power':batch=prepare_household(c)
        else:batch=prepare_pamap(c)
        records.extend(batch)
        (ROOT/'dataset'/c['id']/'prepared.json').write_text(json.dumps(batch,indent=2,ensure_ascii=False),encoding='utf-8')
    print(f'MATLAB_PREPARATION_COMPLETE={len(records)}',flush=True)
