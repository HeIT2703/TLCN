"""Import verified MATLAB sources with byte-level deduplication and attribution.

Usage: python tools/import_public_code.py <staging-directory>
The stage contains code_stage.json produced during source verification.
No upstream function is renamed or edited; only collection paths/labels change.
"""
import sys, json, hashlib, shutil, re
from pathlib import Path
from datetime import datetime, timezone

ROOT=Path(__file__).resolve().parents[1]
EXCLUDED_PATHS=frozenset(json.loads((ROOT/'tools/excluded_variants.json').read_text(encoding='utf-8'))['paths'])
EXCLUDED_NAMES=frozenset(Path(p).name for p in EXCLUDED_PATHS)
COMMIT='699300b25b6a13ce543c0fd88106f9c02a2ddc3a'
MOMP_AUTHORS=['Maryam Shahcheraghi','Chin-Chia Michael Yeh','Yan Zheng','Junpeng Wang',
              'Zhongfang Zhuang','Liang Wang','Mahashweta Das','Eamonn Keogh']
STAMP_AUTHORS=['Chin-Chia Michael Yeh','Yan Zhu','Liudmila Ulanova','Nurjahan Begum','Yifei Ding',
               'Hoang Anh Dau','Diego Furtado Silva','Abdullah Mueen','Eamonn Keogh']
MASS4=['Abdullah Mueen','Krishnamurthy Viswanathan','Chetan Kumar Gupta','Eamonn Keogh']
MASS7=['Abdullah Mueen','Yan Zhu','Michael Yeh','Kaveh Kamgar','Krishnamurthy Viswanathan','Chetan Kumar Gupta','Eamonn Keogh']


def main(stage):
    path=ROOT/'SOURCES.json';manifest=json.loads(path.read_text(encoding='utf-8'))
    backup=stage/'SOURCES.before.json'
    if not backup.exists():shutil.copy2(path,backup)
    staged=json.loads((stage/'code_stage.json').read_text())
    files=manifest['files'];by_hash={f['sha256']:f for f in files};by_path={f['path']:f for f in files}
    added=[];duplicates=[];at=datetime.now(timezone.utc).isoformat()
    for item in staged:
        if item['status']!='staged':raise RuntimeError(item)
        if item['name']=='findNN.html' or item['name'] in EXCLUDED_NAMES:continue
        digest=item['sha256'];original_url=item['url']
        if digest in by_hash:
            f=by_hash[digest];aliases=f.setdefault('alternate_sources',[])
            if not any(a['url']==original_url for a in aliases):aliases.append(dict(url=original_url,verified_at=at))
            duplicates.append(dict(name=item['name'],source=original_url,existing=f['path'],reason='identical SHA-256'))
            continue
        group=item['group'];name=item['name']
        if group=='MOMP':
            relative=Path('src/MOMP/github_699300b')/name
            authors=MOMP_AUTHORS;code_authors=[]
            page='https://github.com/maryam-shchgh/momp';license='No repository-wide license declared; preserve upstream notices.'
        elif group=='STAMP':
            relative=Path('src/STAMP')/('anytime_gui' if name.startswith('interactive') else 'ab_join')/name
            authors=STAMP_AUTHORS;code_authors=['Chin-Chia Michael Yeh'];page='https://sites.google.com/site/icdmstamp'
            license='Public author distribution; preserve source notices.'
        else:
            relative=Path('src/MASS/extensions')/name;authors=MASS4 if name=='MASS_weighted.m' else MASS7
            code_authors=authors;page='https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html'
            license='Free to use for research purposes, per source header.'
        destination=ROOT/relative;destination.parent.mkdir(parents=True,exist_ok=True)
        data=(stage/'code'/group/name).read_bytes()
        if hashlib.sha256(data).hexdigest()!=digest:raise ValueError('Staged source changed')
        if destination.exists() and destination.read_bytes()!=data:raise ValueError(f'Existing source differs: {destination}')
        destination.write_bytes(data)
        f=dict(path=relative.as_posix(),original_name=name,sha256=digest,bytes=len(data),status='downloaded',
               role='original_matlab' if name.endswith('.m') else 'upstream_documentation',collection=group,
               source_url=page,download_url=original_url,resolved_download_url=item['final_url'],
               authors=authors,code_authors=code_authors,license=license,downloaded_at_utc=at)
        if group=='MOMP':
            f['commit']=COMMIT;f['repository_maintainer']='Maryam Shahcheraghi'
            f['code_author_note']='Individual code authors are not named in this file; distributed by the MOMP authors.'
        if group=='MASS':f['retrieval_note']='Historical Internet Archive snapshot of the original UNM URL; live host timed out.'
        files.append(f);by_hash[digest]=f;by_path[f['path']]=f;added.append(f['path'])
    # MATLAB publish embeds a plain source block. Compare normalized text only
    # for this known HTML export, recording the exact normalization used.
    html=(stage/'code/MASS/findNN.html').read_text()
    block=html.split('##### SOURCE BEGIN #####')[1].split('##### SOURCE END #####')[0].replace('REPLACE_WITH_DASH_DASH','--')
    old='src/UCR_HundredQuestions/Have we ever seen a pattern that looks just like this/findNN.m'
    normalize=lambda s: '\n'.join(line.strip() for line in s.splitlines() if line.strip())
    if normalize(block)!=normalize((ROOT/old).read_text()):raise ValueError('findNN source has substantive differences; review it')
    duplicates.append(dict(name='findNN.m',source='https://www.cs.unm.edu/~mueen/findNN.html',existing=old,
                           reason='Same MATLAB source after HTML publish dash substitution and whitespace normalization.'))
    files.sort(key=lambda f:f['path'].casefold())
    manifest['updated_at_utc']=at
    path.write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf-8')
    report_path=ROOT/'docs'/'SOURCE_IMPORT.json'
    if report_path.exists():
        previous=json.loads(report_path.read_text(encoding='utf-8'))
        if previous['commit']!=COMMIT:raise ValueError('Keep a separate report for a different upstream commit')
        added=sorted(set(previous['added']+added))
        # A rerun sees our own imported files as existing. Keep the original
        # cross-distribution deduplication decisions, not self-copy records.
        decisions={(d['source'],d['existing']):d for d in previous['duplicates']}
        for d in duplicates:
            if d['existing'] not in added:decisions[(d['source'],d['existing'])]=d
        duplicates=list(decisions.values())
    report=dict(commit=COMMIT,added=added,duplicates=duplicates,
                source_reports='User-supplied AI reports used as discovery leads; sources and attribution checked independently.')
    report_path.write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps(dict(new_files=len(added),new_matlab=sum(p.endswith('.m') for p in added),duplicates=len(duplicates))))


if __name__=='__main__':main(Path(sys.argv[1]))
