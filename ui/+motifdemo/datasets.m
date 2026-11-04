function items=datasets(root)
%DATASETS Numeric sources with manifest provenance; publisher != original creator.
base=struct('label',"",'path',"",'source',"",'sha256',"",'priority',100, ...
    'defaultVariable',"",'allowedVariables',strings(0),'defaultColumn',1, ...
    'suggestedFirst',1,'suggestedM',[],'channels',strings(0),'units',strings(0), ...
    'samplingHz',NaN,'prepared',false,'authors',"",'doi',"");
items=base;items.label="Synthetic · motif demo";items.path="synthetic";items.priority=0;
items.source="Bộ sinh của MOMP Lab, seed cố định; không phải benchmark public.";
items.authors="MOMP Lab";
manifest=jsondecode(fileread(fullfile(root,'SOURCES.json')));
for k=1:numel(manifest.files)
    if iscell(manifest.files),f=manifest.files{k};else,f=manifest.files(k);end
    [~,~,ext]=fileparts(f.path);
    if ~startsWith(string(f.path),"dataset/") || ~ismember(lower(ext),{'.mat','.txt','.csv'})
        continue;
    end
    if isfield(f,'ui_enabled') && ~f.ui_enabled,continue;end
    relative=erase(string(f.path),"dataset/");
    label=replace(relative,"/"," · ");
    source="Nguồn phân phối: "+string(f.source_url);
    item=base;item.path=string(f.path);item.sha256=string(f.sha256);
    if isfield(f,'ui_label'),label=string(f.ui_label);end
    if isfield(f,'ui_priority'),item.priority=f.ui_priority;end
    if isfield(f,'authors')
        item.authors=strjoin(string(f.authors),", ");source="Tác giả: "+item.authors+newline+source;
    elseif isfield(f,'creator_status')
        source="Tác giả dữ liệu gốc: chưa xác minh riêng cho file này."+newline+source;
        if isfield(f,'curators'),source=source+newline+"Nhóm tuyển chọn: "+strjoin(string(f.curators),", ");end
    end
    if isfield(f,'doi'),item.doi=string(f.doi);source=source+newline+"DOI: "+item.doi;end
    if isfield(f,'default_variable'),item.defaultVariable=string(f.default_variable);end
    if isfield(f,'allowed_variables'),item.allowedVariables=string(f.allowed_variables);end
    if isfield(f,'default_column'),item.defaultColumn=f.default_column;end
    if isfield(f,'suggested_first'),item.suggestedFirst=f.suggested_first;end
    if isfield(f,'suggested_m'),item.suggestedM=f.suggested_m;end
    if isfield(f,'channel_names'),item.channels=string(f.channel_names);end
    if isfield(f,'channel_units'),item.units=string(f.channel_units);end
    if isfield(f,'sampling_hz'),item.samplingHz=f.sampling_hz;end
    if isfield(f,'role') && string(f.role)=="matlab_dataset"
        item.prepared=true;
        source=source+newline+"Bản MAT chuyển định dạng; giữ đủ mẫu và NaN. Dữ liệu gốc trong raw/.";
    end
    item.label=label;item.source=source;items(end+1)=item; %#ok<AGROW>
end
% Priority expresses demo/research suitability, not an invented popularity score.
keys=table([items.priority]',lower([items.label]'),'VariableNames',{'priority','label'});
[~,order]=sortrows(keys,{'priority','label'});items=items(order);
end
