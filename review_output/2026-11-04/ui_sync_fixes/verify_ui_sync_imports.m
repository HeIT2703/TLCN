function evidence=verify_ui_sync_imports
out=fileparts(mfilename('fullpath'));root=fileparts(fileparts(fileparts(out)));
addpath(root,fullfile(root,'ui','tests'));
imageOut=fullfile(out,'smoke_images');
transcript=evalc('smoke_imports(imageOut);');
fid=fopen(fullfile(out,'smoke_imports.log'),'w','n','UTF-8');assert(fid>=0);
fprintf(fid,'%s',transcript);fclose(fid);
tokens=regexp(transcript,'IMPORT_UI_SMOKE_PASS=1 RESULTS=([^\r\n]+)','tokens','once');
assert(~isempty(tokens),'Missing actual smoke worker result folder.');
folder=string(strtrim(tokens{1}));ids=["momp_v9","stamp","stomp"];
records=struct('id',{},'pair',{},'distance',{},'status',{},'sourceSHA256',{});
for k=1:3
    saved=load(fullfile(folder,sprintf('job_%03d.mat',k)),'result');r=saved.result;
    assert(string(r.id)==ids(k) && r.exact && string(r.status)=="completed");
    assert(isequal(r.globalPair,[660 3280]));
    assert(abs(r.distance-0.9483537208092343)<1e-10);
    assert(string(r.adapterVersion)=="2.2.0" && strlength(string(r.sourceSHA256))==64);
    records(k)=struct('id',string(r.id),'pair',r.globalPair,'distance',r.distance, ...
        'status',string(r.status),'sourceSHA256',string(r.sourceSHA256));
end
evidence=struct('completed',true,'workerFolder',folder,'records',records, ...
    'smokeImportsPassed',true,'imageOutput',string(imageOut));
fid=fopen(fullfile(out,'batch.json'),'w','n','UTF-8');assert(fid>=0);
fileCleanup=onCleanup(@()fclose(fid));fprintf(fid,'%s',jsonencode(evidence)); %#ok<NASGU>
fprintf('UI_SYNC_IMPORTS_PASS=1 RESULTS=%s\n',folder);
end
