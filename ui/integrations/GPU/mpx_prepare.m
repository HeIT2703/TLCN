function s = mpx_prepare(timeSeries, subseqlen, originalIndices, coarse, withNorms)
%MPX_PREPARE Phần chuẩn bị của mpx_v2 (CPU) dùng chung cho mpx_gpu và diag_top1_gpu. Nhóm thực hiện.
% Đúng phần chuẩn bị của mpx_v2 (ui/integrations/MOMP/mpx_v2.m). withNorms = false bỏ qua
% vòng tính chuẩn từng đoạn (lượt đảo ngược dùng lại chuẩn của lượt xuôi).
subcount = length(timeSeries) - subseqlen + 1;
nanmap = find(~isfinite(movsum(timeSeries, [0 subseqlen-1], 'Endpoints', 'discard')));
validStarts = originalIndices(subseqlen:end) - originalIndices(1:end-subseqlen+1) == subseqlen-1;
if coarse, validStarts(:) = true; end
constantStarts = movmax(timeSeries, [0 subseqlen-1], 'Endpoints', 'discard') == ...
    movmin(timeSeries, [0 subseqlen-1], 'Endpoints', 'discard');
nanmap = union(nanmap, find(~validStarts | constantStarts));
timeSeries(isnan(timeSeries)) = 0;
mu = moving_mean(timeSeries, subseqlen);
mus = moving_mean(timeSeries, subseqlen - 1);
invnorm = zeros(subcount, 1);
if withNorms
    for i = 1 : subcount
        invnorm(i) = 1 ./ norm(timeSeries(i : i + subseqlen - 1) - mu(i));
    end
end
invnorm(nanmap) = NaN;
invnorm(~isfinite(invnorm)) = NaN;
s = struct('t', timeSeries, 'mu', mu, ...
    'drb', [0; timeSeries(1 : subcount - 1) - mu(1 : subcount - 1)], ...
    'dcb', [0; timeSeries(1 : subcount - 1) - mus(2 : subcount)], ...
    'drf', timeSeries(subseqlen : end) - mu(1 : subcount), ...
    'dcf', timeSeries(subseqlen : end) - mus(1 : subcount), ...
    'inv', invnorm, 'orig', double(originalIndices), 'nanmap', nanmap);
end

function [ res ] = moving_mean(a,w)
% Chép nguyên văn từ mpx_v2 (Kaveh Kamgar): trung bình trượt bù sai số theo
% Ogita et al., "Accurate Sum and Dot Product".
res = zeros(length(a) - w + 1, 1);
p = a(1);
s = 0;
for i = 2 : w
    x = p + a(i);
    z = x - p;
    s = s + ((p - (x - z)) + (a(i) - z));
    p = x;
end
res(1) = p + s;
for i = w + 1 : length(a)
    x = p - a(i - w);
    z = x - p;
    s = s + ((p - (x - z)) - (a(i - w) + z));
    p = x;
    x = p + a(i);
    z = x - p;
    s = s + ((p - (x - z)) + (a(i) - z));
    p = x;
    res(i - w + 1) = p + s;
end
res = res ./ w;
end
