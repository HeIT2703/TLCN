function writeEvent(folder,event)
% One complete JSON line per event. A partial trailing line is ignored by UI.
file=fullfile(folder,'progress.jsonl');
[fid,msg]=fopen(file,'a','n','UTF-8');
if fid<0,error('motifdemo:EventIO','Không ghi được tiến trình: %s',msg);end
cleanup=onCleanup(@()fclose(fid));
fprintf(fid,'%s\n',jsonencode(event));
end
