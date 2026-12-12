function [T, valid] = validateInput(T,m)
% Reject ambiguous/missing data; exclude exact constant subsequences consistently.
if ~isnumeric(T) || ~isreal(T) || ~isvector(T) || isempty(T)
    error('motifdemo:Input','Dataset phải là một vector số thực.');
end
T=double(T(:));
if any(~isfinite(T))
    error('motifdemo:Nonfinite','Dataset chứa NaN/Inf. Chọn đoạn hữu hạn; ứng dụng không tự thay dữ liệu.');
end
if ~isscalar(m) || ~isfinite(m) || m~=fix(m) || m<4 || m>floor(numel(T)/2)
    error('motifdemo:Length','m phải là số nguyên từ 4 đến floor(n/2).');
end
% An exact run of m equal samples is constant; no amplitude threshold.
changes=[0;cumsum(diff(T)~=0)];
valid=changes(m:end)-changes(1:end-m+1)>0;
positions=find(valid);
if numel(positions)<2 || positions(end)-positions(1)<=floor(m/2)
    error('motifdemo:NoPair','Không có hai đoạn không hằng thỏa exclusion zone.');
end
end
