function [T,meta]=loadDataset(root,entry,variable,column,first,count)
%LOADDATASET Explicit variable/column/segment selection; no hidden resampling.
arguments
    root
    entry
    variable = ""
    column (1,1) double = 1
    first (1,1) double = 1
    count (1,1) double = 4096
end
if any([column first count]~=fix([column first count])) || column<1 || first<1 || count<0
    error('motifdemo:Selection','Cột, điểm bắt đầu và n phải là số nguyên hợp lệ.');
end
if entry.path=="synthetic"
    stream=RandStream('mt19937ar','Seed',21);
    T=randn(stream,4096,1)*.12+sin((1:4096)'/79)*.18;
    q=sin((1:128)'/12)+.3*cos((1:128)'/4);
    T(701:828)=q;T(2801:2928)=q+.01*randn(stream,128,1);
    variable="T"; column=1;
else
    file=fullfile(root,entry.path);[~,~,ext]=fileparts(file);
    if isfield(entry,'prepared') && entry.prepared
        % Prepared v7.3 files can contain many channels and millions of rows.
        % Read only the selected segment instead of materializing the full MAT.
        if variable~=entry.defaultVariable,error('motifdemo:Variable','Chọn biến tín hiệu %s.',entry.defaultVariable);end
        stored=matfile(file);shape=size(stored,char(variable));
        if numel(shape)~=2 || column>shape(2),error('motifdemo:Column','Cột vượt quá số kênh dữ liệu.');end
        originalN=shape(1);
        if first>originalN,error('motifdemo:Selection','Điểm bắt đầu vượt chiều dài chuỗi.');end
        if count==0,last=originalN;else,last=min(originalN,first+count-1);end
        T=double(stored.(char(variable))(first:last,column));
        meta=makeMetadata(entry,variable,column,first,last,originalN);
        return;
    end
    if strcmpi(ext,'.mat')
        if strlength(variable)==0,error('motifdemo:Variable','Chọn tên biến MATLAB để nạp.');end
        loaded=load(file,char(variable));
        if ~isfield(loaded,char(variable)),error('motifdemo:Variable','Biến không tồn tại trong MAT.');end
        T=loaded.(variable);
    else
        T=readmatrix(file);variable="";
    end
    if ~isnumeric(T) || ~isreal(T) || ~ismatrix(T)
        error('motifdemo:Dataset','Dữ liệu đã chọn phải là mảng số thực một hoặc hai chiều.');
    end
    if isvector(T)
        if column~=1,error('motifdemo:Column','Vector chỉ có một kênh; đặt Cột = 1.');end
        T=T(:);
    else
        if column>size(T,2),error('motifdemo:Column','Cột vượt quá số kênh dữ liệu.');end
        T=T(:,column);
    end
end
originalN=numel(T);
if first>originalN,error('motifdemo:Selection','Điểm bắt đầu vượt chiều dài chuỗi.');end
if count==0,last=originalN;else,last=min(originalN,first+count-1);end
T=double(T(first:last));
meta=makeMetadata(entry,variable,column,first,last,originalN);
end

function meta=makeMetadata(entry,variable,column,first,last,originalN)
meta=struct('label',entry.label,'path',entry.path,'variable',string(variable), ...
    'column',column,'first',first,'last',last,'n',last-first+1,'originalN',originalN, ...
    'source',entry.source,'fileSHA256',entry.sha256,'syntheticSeed',21);
if isfield(entry,'authors'),meta.authors=entry.authors;meta.doi=entry.doi;meta.samplingHz=entry.samplingHz;end
if isfield(entry,'channels') && numel(entry.channels)>=column
    meta.channelName=entry.channels(column);meta.channelUnit=entry.units(column);
end
end
