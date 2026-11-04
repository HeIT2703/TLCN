"""Merge import metadata and produce readable, stable dataset/source catalogs."""
import json,re
from collections import Counter
from pathlib import Path
from datetime import datetime,timezone
from import_public_datasets import ROOT,COLLECTIONS,sha256
from import_public_code import MOMP_AUTHORS,STAMP_AUTHORS,MASS4,MASS7,COMMIT,EXCLUDED_PATHS


# Match provenance paths: other historical copies remain source-only.
INTEGRATED_MOMP_HELPERS = frozenset({
    'src/MOMP/ktip_v1.m',
    'src/MOMP/github_699300b/ktip_v2.m',
    'src/MOMP/mpx_v2.m',
    'src/MOMP/paa.m',
})


def main():
    path=ROOT/'SOURCES.json';manifest=json.loads(path.read_text(encoding='utf-8'))
    files={f['path']:f for f in manifest['files'] if f['path'] not in EXCLUDED_PATHS}
    for c in COLLECTIONS:
        base=ROOT/'dataset'/c['id']
        imported=json.loads((base/'import.json').read_text(encoding='utf-8'))
        prepared=json.loads((base/'prepared.json').read_text(encoding='utf-8'))
        for f in imported['files']+prepared:
            if f['path'] in files and files[f['path']]['sha256']!=f['sha256']:raise ValueError('Manifest path conflict')
            files[f['path']]=f
        if not any(a['url']==imported['archive']['url'] for a in manifest['archives']):
            manifest['archives'].append(dict(**imported['archive'],crc_check=imported['crc_check'],
                extracted_file_count=len({f['path'] for f in imported['files']}),
                publisher_hashes_checked=imported['publisher_hashes_checked'],collection=c['name']))
    labels={
        'dataset/EOG/eog_sample.mat':('EOG · eye movement',20),
        'dataset/Penguin/MP_first_test_penguin_sample.mat':('Penguin · diving',21),
        'dataset/NYC_Taxi/taxi_3_months.txt':('NYC Taxi · 3 months',22),
        'dataset/InsectEPG/insectVolts.mat':('Insect EPG · voltage',23),
    }
    for f in files.values():
        p=f['path']
        if p.startswith('src/') and 'authors' not in f:
            if p.startswith('src/MOMP/'):f.update(authors=MOMP_AUTHORS,code_authors=['Maryam Shahcheraghi'])
            elif p.startswith('src/STAMP/'):f.update(authors=STAMP_AUTHORS,code_authors=['Chin-Chia Michael Yeh'])
            elif p.startswith('src/MASS/'):
                f['authors']=['Sheng Zhong','Abdullah Mueen'] if p.endswith('MASS_V4.m') else MASS7
            elif p.startswith('src/SCRIMP_plus_plus/'):
                f['authors']=['Yan Zhu','Chin-Chia Michael Yeh','Zachary Zimmerman','Kaveh Kamgar','Eamonn Keogh']
        if p.startswith('src/MOMP/'):
            f['repository_maintainer']='Maryam Shahcheraghi'
            f['code_authors']=['Kaveh Kamgar'] if Path(p).name=='mpx_v2.m' else []
            f['code_author_note']='MPX implementation credit is stated in the mpx_v2.m header.' if f['code_authors'] else 'Individual code authors are not named in this file; distributed by the MOMP authors. See paper authors and repository maintainer separately.'
        elif p.startswith('src/MASS/'):
            f['code_authors']=f['authors'];f['code_author_note']='Credit in the source header.'
        elif p.startswith('src/STAMP/'):
            f['code_authors']=['Chin-Chia Michael Yeh'];f['code_author_note']='Credit in the source header, 2016-01-26.'
        elif p.startswith('src/SCRIMP_plus_plus/'):
            f['code_authors']=['Chin-Chia Michael Yeh','Eamonn Keogh','Yan Zhu']
            f['code_author_note']='Original tool: Yeh/Keogh; SCRIMP++ modification: Yan Zhu, 2018-02, per source header.'
        if not p.startswith('dataset/') or 'ui_enabled' in f:continue
        if p in labels:f['ui_label'],f['ui_priority']=labels[p]
        elif p.startswith('dataset/MOMP/'):
            parts=Path(p).parts;name=parts[2]
            if name=='human':
                if Path(p).stem=='HumanY':f['ui_enabled']=False;f['role']='labels';continue
                name=f'Human · subject {int(Path(p).stem):02d}'
            else:
                name=name.replace('Spainish','Spanish').replace('_',' ')
                name=re.sub(r'(?<=[a-z])(?=[A-Z])',' ',name)
            f['ui_label']='MOMP benchmark · '+name;f['ui_priority']=30
        else:
            stem=Path(p).stem;question=Path(p).parts[2]
            if len(question)>58:question=question[:55]+'…'
            f['ui_label']=f'UCR · {stem} · {question}';f['ui_priority']=90
        f['creator_status']='Original creators not individually verified; do not attribute the signal to the algorithm authors.'
        f['curators']=MOMP_AUTHORS if '/MOMP/' in p else ['UCR Matrix Profile project']
    manifest['files']=sorted(files.values(),key=lambda f:f['path'].casefold())
    manifest['updated_at_utc']=datetime.now(timezone.utc).isoformat()
    manifest['scope']='Original public MATLAB sources/raw datasets plus explicitly marked lossless MATLAB-format derivatives. Original contents preserved.'
    manifest['dataset_collections']=COLLECTIONS
    path.write_text(json.dumps(manifest,indent=2,ensure_ascii=False),encoding='utf-8')
    # All sources are navigable here; this catalog does not imply UI executability.
    rows=[]
    for f in files.values():
        p=f['path'];name=Path(p).name
        if not p.startswith(('src/MOMP/','src/STAMP/','src/MASS/','src/STOMP/','src/SCRIMP_plus_plus/')) or not p.endswith('.m'):continue
        group=Path(p).parts[1];family='SCRIMP++' if group=='SCRIMP_plus_plus' else 'STAMP' if group=='MASS' else group
        variant=Path(p).stem;category='helper';priority=80;status='Source only · chưa tích hợp/kiểm thử trong UI'
        if p in INTEGRATED_MOMP_HELPERS:
            status='Có bản tích hợp dùng trong MOMP · hàm hỗ trợ, không chạy độc lập'
        elif group=='MOMP' and name.startswith('momp'):
            category='AB-join' if '_AB' in name else 'self-join';priority=40
            if name=='momp_v9.m':priority=0;status='Có bản tích hợp UI';variant='MOMP v9 · mặc định'
            elif name=='momp_v9_score.m':priority=1;status='Có bản tích hợp UI';variant='MOMP v9_score'
            elif name in {f'momp_v{v}.m' for v in range(2,7)}:
                priority=10+int(re.search(r'_v(\d+)',name).group(1))
                status='Có bản tích hợp UI · kiểm thử self-join theo hợp đồng chung'
                variant=f'MOMP {Path(p).stem.removeprefix("momp_")} · tích hợp'
            else:priority=10+int(re.search(r'_v(\d+)',name).group(1)) if re.search(r'_v(\d+)',name) else 10
        elif group=='STAMP':
            category='AB-join' if 'Self' not in name and 'interactive' not in name else 'self-join'
            priority=10 if 'Self' in name else 40
            if name=='Time_series_Self_Join_Fast.m':priority=0;status='Có bản tích hợp UI';variant='STAMP Self-join · mặc định'
        elif group=='MASS':
            category='distance profile';priority=20 if name.startswith('MASS_V') else 60
            if name.startswith('MASS_V'):status='Có bản exhaustive tích hợp UI trong STAMP'
        elif group=='STOMP':
            category='STOMP-based multidimensional self-join';priority=10
            if name=='mstamp.m':
                priority=0;status='Có bản tích hợp UI một chiều';variant='mSTAMP 1D · STOMP mặc định'
            else:status='Nguồn tác giả · parallel chưa tích hợp UI'
        elif group=='SCRIMP_plus_plus':category='self-join';priority=0;status='Lưu trữ · đã bỏ khỏi nhóm thực thi UI';variant='UCR v3.0 · modes 2 / 3'
        rows.append(dict(family=family,component=group,version=variant,path=p,category=category,priority=priority,
                         authors=f.get('authors',[]),code_authors=f.get('code_authors',[]),
                         code_author_note=f.get('code_author_note',''),maintainer=f.get('repository_maintainer',''),
                         source=f['source_url'],download_url=f.get('resolved_download_url',f.get('download_url',f['source_url'])),
                         commit=f.get('commit',''),retrieval_note=f.get('retrieval_note',''),status=status))
    findnn='src/UCR_HundredQuestions/Have we ever seen a pattern that looks just like this/findNN.m'
    rows.append(dict(family='STAMP',component='MASS',version='findNN · early MASS',path=findnn,category='distance profile',
                     priority=25,authors=MASS4,code_authors=MASS4,code_author_note='Credit in the published source.',maintainer='',
                     source='https://www.cs.unm.edu/~mueen/findNN.html',download_url='https://web.archive.org/web/20240228200438id_/https://www.cs.unm.edu/~mueen/findNN.html',
                     commit='',retrieval_note='Already included in UCR HundredQuestions; compared against the published HTML source block.',
                     status='Đã có trong UCR HundredQuestions · không nhân bản'))
    order={'MOMP':0,'STAMP':1,'STOMP':2,'SCRIMP':3,'SCRIMP++':4}
    labels=Counter((r['family'],r['version']) for r in rows)
    for row in rows:
        if labels[(row['family'],row['version'])]>1:
            origin='GitHub 699300b' if '/github_699300b/' in row['path'] else 'Drive'
            row['version']+=' · '+origin
    rows.sort(key=lambda r:(order[r['family']],r['priority'],r['version'].casefold(),r['path']))
    catalog=dict(ordering='Project focus, author-recommended entry, supported variants, historical variants, helpers; then name.',
                 families=['MOMP','STAMP','STOMP'],archived_families=['SCRIMP','SCRIMP++'],sources=rows)
    (ROOT/'SOURCE_CATALOG.json').write_text(json.dumps(catalog,indent=2,ensure_ascii=False),encoding='utf-8')
    print(f'MANIFEST_FILES={len(files)} SOURCE_CATALOG_ENTRIES={len(rows)}')


if __name__=='__main__':main()
