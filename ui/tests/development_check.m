root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fullfile(root,'ui'));addpath(root);
rng(3);T=randn(220,1);m=24;
T(1:m)=sin((1:m)'/3);T(end-m+1:end)=T(1:m)+1e-4*randn(m,1);T(70:110)=2;
catalog=motifdemo.catalog();
for id=[catalog([catalog.enabled]).id]
    fprintf('CONSTANT_CASE=%s\n',id);
    try
        r=motifdemo.runAlgorithm(T,m,id);
        fprintf('PAIR=%s DISTANCE=%.12g\n',mat2str(r.pair),r.distance);
    catch exception
        fprintf('ERROR=%s\n',getReport(exception,'extended','hyperlinks','off'));
    end
end
files=dir(fullfile(root,'ui','**','*.m'));
issues=0;
for k=1:numel(files)
    file=fullfile(files(k).folder,files(k).name);
    notes=checkcode(file,'-id');
    for j=1:numel(notes)
        if ismember(notes(j).id,{'PARSE','UNBAL','ENDCT','SYNER','NOEND'})
            fprintf('PARSE_ISSUE=%s:%d %s\n',file,notes(j).line,notes(j).message);issues=issues+1;
        end
    end
end
assert(issues==0);
run(fullfile(root,'ui','tests','smoke_ui.m'));
