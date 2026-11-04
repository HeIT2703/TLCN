function [text,seconds]=sampleTime(value,fs,kind)
%SAMPLETIME Human-readable time for a file index or a sample count.
%   kind "index" (default): time of 1-based file index i from the start of
%   the file, t = (i-1)/fs. kind "count": duration of value samples, n/fs.
%   fs comes only from the dataset manifest (samplingHz). Unknown fs gives
%   an empty text and NaN seconds; nothing is inferred from file names.
arguments
    value (1,1) double
    fs = NaN
    kind (1,1) string {mustBeMember(kind,["index","count"])} = "index"
end
text="";seconds=NaN;
if isempty(fs) || ~isscalar(fs) || ~isnumeric(fs) || ~isfinite(fs) || fs<=0,return;end
if kind=="index",seconds=(value-1)/fs;else,seconds=value/fs;end
text=formatSeconds(seconds);
end

function text=formatSeconds(s)
if s<60
    text=string(sprintf('%.3f s',s));
elseif s<3600
    if abs(mod(s,60))<1e-9,text=string(sprintf('%d phút',round(s/60)));
    else,text=string(sprintf('%d phút %04.1f s',floor(s/60),mod(s,60)));end
elseif s<86400
    text=string(sprintf('%d giờ %02d phút %02.0f s',floor(s/3600),floor(mod(s,3600)/60),floor(mod(s,60))));
else
    days=floor(s/86400);rest=mod(s,86400);
    text=string(sprintf('%d ngày %02d:%02d',days,floor(rest/3600),floor(mod(rest,3600)/60)));
end
end
