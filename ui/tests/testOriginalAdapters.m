function tests=testOriginalAdapters
%TESTORIGINALADAPTERS The shared adapter runs the authors' files (with the recorded fixes only).
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fullfile(root,'ui'));
addpath(fullfile(root,'ui','integrations','ORIGINAL'));
testCase.TestData.root=root;
testCase.TestData.own=fullfile(root,'ui','integrations','ORIGINAL');
end
function testFilesMatchManifest(testCase)
% src/ stays byte-identical (up to line endings); fixed copies and adapter files are the
% reviewed versions recorded together with README.md and patches/.
m=jsondecode(fileread(fullfile(testCase.TestData.own,'manifest.json')));
for k=1:numel(m.files)
    f=m.files(k);
    verifyEqual(testCase,sha256lf(fullfile(testCase.TestData.root,f.path)),string(f.sha256_lf),f.path);
end
end
function testOneLineFixesOnly(testCase)
% STOMP differs from the authors' file in exactly one line: the exclusion zone.
pairs={"src/STOMP/mstamp.m","ui/integrations/ORIGINAL/STOMP/mstamp.m"};
for k=1:size(pairs,1)
    a=readLines(fullfile(testCase.TestData.root,pairs{k,1}));
    b=readLines(fullfile(testCase.TestData.root,pairs{k,2}));
    verifyEqual(testCase,numel(a),numel(b),pairs{k,2});
    changed=find(a~=b);
    verifyNumElements(testCase,changed,1,pairs{k,2});
    verifyTrue(testCase,contains(b(changed),"[FIX 1]") && contains(b(changed),"floor("),pairs{k,2});
end
end
function testOptimizedStampEqualsOriginal(testCase)
% [OPT 1, OPT 2] The optimized STAMP files return exactly (element by element) what the authors' code returns:
% STAMP = src/STAMP/Time_series_Self_Join_Fast.m with the FIX 1 line; STAMP-MASS = the same loop calling the
% authors' src/MASS/MASS_V2/V3/V4 for every query (the first version of stamp_mass.m).
own=testCase.TestData.own;root=testCase.TestData.root;
w=warning('off','MATLAB:dispatcher:nameConflict');cw=onCleanup(@()warning(w));
pathBefore=path;cp=onCleanup(@()path(pathBefore));
tmp=tempname;mkdir(tmp);ct=onCleanup(@()rmdir(tmp,'s'));
src=fileread(fullfile(root,'src','STAMP','Time_series_Self_Join_Fast.m'));
fixed=strrep(src,'exclusionZone = round(SubsequenceLength/4);','exclusionZone = floor(SubsequenceLength/2);');
verifyNotEqual(testCase,fixed,src);
fid=fopen(fullfile(tmp,'stamp_ref_v1.m'),'w');fwrite(fid,strrep(fixed,'function [MatrixProfile, MPindex] = Time_series_Self_Join_Fast(', ...
    'function [MatrixProfile, MPindex] = stamp_ref_v1('));fclose(fid);
addpath(fullfile(own,'stubs_print'),fullfile(own,'stubs'),fullfile(own,'helpers'),fullfile(root,'src','MASS'), ...
    fullfile(own,'STAMP'),tmp,'-begin');
rng(5);
for T={cumsum(randn(1500,1)),sin((1:1300)'/7)+0.3*randn(1300,1)}
    T=T{1};
    for m=[16 33 100]
        rng(21,'twister');[P0,I0]=stamp_ref_v1(T,m);
        rng(21,'twister');[P1,I1]=Time_series_Self_Join_Fast(T,m);
        verifyTrue(testCase,isequaln(P0,P1)&&isequaln(I0,I1),sprintf('STAMP m=%d',m));
        for v=2:4
            n=numel(T);k=NaN;if v==3,k=min(4096,n);elseif v==4,k=2^nextpow2(n);end
            if v==3,k=min(k,256);end   % small block so that several blocks and the last partial block are used
            rng(21,'twister');[P0,I0]=stampMassRef(T,m,v,k);
            rng(21,'twister');[P1,I1]=stamp_mass(T,m,v,k);
            verifyTrue(testCase,isequaln(P0,P1)&&isequaln(I0,I1),sprintf('STAMP-MASS V%d m=%d',v,m));
        end
    end
end
end
function [MatrixProfile,MPindex]=stampMassRef(A,m,v,k)
% The loop of the first version of stamp_mass.m: STAMP with the authors' MASS routine for every query.
exclusionZone=floor(m/2);L=numel(A)-m+1;MatrixProfile=zeros(L,1);MPindex=zeros(L,1);
pickedIdx=randperm(L);
for i=1:L
    idx=pickedIdx(i);q=A(idx:idx+m-1);
    switch v
        case 2,d=MASS_V2(A,q);
        case 3,d=MASS_V3(A,q,k);
        case 4,d=MASS_V4(A,q,k);
    end
    d=abs(d);d(max(1,idx-exclusionZone):min(L,idx+exclusionZone))=inf;
    if i==1
        MatrixProfile=d;MPindex(:)=idx;[MatrixProfile(idx),MPindex(idx)]=min(d);
    else
        u=d<MatrixProfile;MPindex(u)=idx;MatrixProfile(u)=d(u);[MatrixProfile(idx),MPindex(idx)]=min(d);
    end
end
end
function testAdapterEqualsDirectCall(testCase)
% Same path, same stubs, same seed: the adapter returns exactly what the original function returns.
own=testCase.TestData.own;root=testCase.TestData.root;
rng(9);T=cumsum(randn(1100,1));
w=warning('off','MATLAB:dispatcher:nameConflict');cw=onCleanup(@()warning(w));
pathBefore=path;cp=onCleanup(@()path(pathBefore));
cases={"bf",32,"bf_pure_2loop",{32},{fullfile(own,'BRUTEFORCE')};
    "stamp",32,"Time_series_Self_Join_Fast",{32},{fullfile(own,'STAMP')};
    "stamp_mass_v2",32,"stamp_mass",{32,2,NaN},{fullfile(own,'STAMP')};
    "stamp_mass_v3",32,"stamp_mass",{32,3,min(4096,1100)},{fullfile(own,'STAMP')};
    "stamp_mass_v4",32,"stamp_mass",{32,4,2^nextpow2(1100)},{fullfile(own,'STAMP'),fullfile(own,'helpers')};
    "stomp",32,"mstamp",{32,[],[]},{fullfile(own,'STOMP')};
    "mpx",32,"mpx_v2",{17,32},{fullfile(root,'src','MOMP')};
    "momp",128,"momp_v9",{128,0,0,0},{fullfile(own,'MOMP'),fullfile(root,'src','MOMP')}};
for k=1:size(cases,1)
    [id,m,fn,args,folders]=cases{k,:};
    r=run_original(T,m,id,Seed=21);
    verifyEqual(testCase,r.status,"ok",id);
    p0=path;
    dirs=[{fullfile(own,'stubs_print'),fullfile(own,'stubs')},folders];
    for f=numel(dirs):-1:1,addpath(dirs{f},'-begin');end
    out=cell(1,2);f=str2func(fn);rng(21,'twister');[out{:}]=f(T,args{:});
    path(p0);
    if any(id==["bf","momp"])
        d=out{1};p=out{2};
    else
        P=out{1};I=out{2};[d,i]=min(P(:,1));p=[i,I(i,1)];
    end
    verifyEqual(testCase,r.pair,sort(double(p(:)')),id);
    verifyEqual(testCase,r.reportedDistance,d,id);
end
end
function testPathRestoredAndBuiltinsBack(testCase)
before=path;
r=run_original(cumsum(randn(600,1)),32,"stomp");
verifyEqual(testCase,r.status,"ok");
verifyEqual(testCase,path,before);
verifySubstring(testCase,which('fprintf'),'built-in');
verifySubstring(testCase,which('plot'),'built-in');
end
function testMompLogOption(testCase)
rng(4);T=cumsum(randn(2048,1));
r=run_original(T,128,"momp",Log=true);
verifyEqual(testCase,r.status,"ok");
rounds=regexp(r.log,'Tpaa1in(\d+) \| BSF','tokens');
verifyNotEmpty(testCase,rounds);
verifyEqual(testCase,string(rounds{1}{1}),"64"); % the original starts at dd = 64
verifyError(testCase,@()run_original(T,128,"mpx",Log=true),'original:Log');
end
function testMompHalfLengthLastSubsequence(testCase)
% [FIX 5] n = 2m: the original never leaves its random-init loop. [FIX 6] the motif is the
% last subsequence (loc = n-m+1): the original final plot reads past the end of T.
rng(5);x=cumsum(randn(2048,1));T=[x;x+0.01*randn(2048,1)];
r=run_original(T,2048,"momp");
verifyEqual(testCase,r.status,"ok",r.message);
verifyEqual(testCase,r.pair,[1 2049]);
verifyEqual(testCase,r.pair,run_original(T,2048,"mpx").pair);
end
function testUnknownIdRejected(testCase)
verifyError(testCase,@()run_original(cumsum(randn(600,1)),32,"unknown"),'original:Id');
end
function h=sha256lf(file)
fid=fopen(file,'r');bytes=fread(fid,inf,'*uint8');fclose(fid);
bytes(bytes==13)=[];
md=java.security.MessageDigest.getInstance('SHA-256');
digest=typecast(md.digest(bytes),'uint8');
h=string(lower(reshape(dec2hex(digest,2)',1,[])));
end
function lines=readLines(file)
lines=splitlines(string(strrep(fileread(file),char(13),'')));
end
