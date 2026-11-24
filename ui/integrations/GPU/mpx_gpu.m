function [matrixProfile, matrixProfileIdx, motifsIdx, discordsIdx, info] = mpx_gpu(timeSeries, minlag, subseqlen, originalIndices, coarse)
%MPX_GPU Matrix Profile kiểu MPX tính trên GPU (float64). Nhóm thực hiện.
%   Cùng giao diện và ngữ nghĩa với ui/integrations/MOMP/mpx_v2.m (bản tích hợp của
%   mã MPX gốc - công thức cập nhật của Kaveh Kamgar): vùng loại trừ theo chỉ số gốc
%   |originalIndices(i) - originalIndices(j)| < minlag, đoạn vắt qua chỗ ghép không hợp
%   lệ (trừ khi coarse = true), đoạn hằng không hợp lệ, profile khởi đầu -inf.
%
%   Phần chuẩn bị (trung bình trượt bù sai số Ogita, nghịch đảo chuẩn từng đoạn, các mảng
%   hiệu dr/dc) chạy trên CPU bằng đúng mã của mpx_v2; vòng lặp O(L^2) theo đường chéo
%   chạy trên GPU (motif_gpu.mp_corr). Mỗi cặp (i, j) được cập nhật vào cột j ở lượt chuỗi
%   xuôi và vào hàng i ở lượt chuỗi đảo ngược.
%
%   Khác mpx_v2: matrixProfileIdx chỉ có giá trị ở vị trí của cặp tốt nhất (MOMP chỉ dùng
%   profile và cặp tốt nhất); đối tác của đoạn tốt nhất được chọn bằng tương quan tính
%   trực tiếp. discordsIdx rỗng như mpx_v2 tích hợp.
%
%   Chuỗi ngắn (ít hơn 4096 đoạn) hoặc khi không có GPU: gọi thẳng mpx_v2 trên CPU, vì
%   chi phí gọi sang GPU lớn hơn phần tính. info cho biết thiết bị đã dùng và thời gian.
if nargin < 4, originalIndices = (1:length(timeSeries))'; end
if nargin < 5, coarse = false; end
GPU_MIN_WINDOWS = 4096;
timeSeries = timeSeries(:); originalIndices = originalIndices(:);
subcount = length(timeSeries) - subseqlen + 1;
info = struct('device', "cpu", 'reason', "", 'h2d', 0, 'compute', 0, 'd2h', 0, 'prep', 0, 'vram', 0);
strict = strcmp(getenv('MOMP_GPU_STRICT'), '1');
useGpu = subcount >= GPU_MIN_WINDOWS;
if useGpu && ~gpu_backend("available")
    if strict, error('momp:gpuFailed', 'GPU: %s', gpu_backend("reason")); end
    useGpu = false; info.reason = gpu_backend("reason");
elseif ~useGpu
    info.reason = "chuỗi ngắn";
end
if ~useGpu
    [matrixProfile, matrixProfileIdx, motifsIdx, discordsIdx] = mpx_v2(timeSeries, minlag, subseqlen, originalIndices, coarse);
    return;
end
motifdemo.checkpoint(0, 1, "MOMP · MPX (GPU)", [], []);
prepTic = tic;
fwd = mpx_prepare(timeSeries, subseqlen, originalIndices, coarse, true);
rev = mpx_prepare(flipud(fwd.t), subseqlen, flipud(originalIndices), true, false);
rev.inv = flipud(fwd.inv);                 % chuẩn của đoạn đảo ngược bằng chuẩn của đoạn gốc
rev.orig = flipud(originalIndices);
contiguous = all(diff(originalIndices) == 1);
dmin = 1; if contiguous, dmin = max(1, minlag); end
info.prep = toc(prepTic);
try
    gm = gpu_backend("module");
    r = gm.mp_corr(py.dict(rmfield(fwd, 'nanmap')), py.dict(rmfield(rev, 'nanmap')), ...
        int32(subseqlen), double(minlag), int32(dmin), -inf);
catch e
    % Tràn VRAM hoặc lỗi GPU: quay về CPU, ghi lại lý do (chế độ thực nghiệm: báo lỗi).
    if strict, error('momp:gpuFailed', 'GPU: %s', e.message); end
    info.reason = string(e.message);
    [matrixProfile, matrixProfileIdx, motifsIdx, discordsIdx] = mpx_v2(timeSeries, minlag, subseqlen, originalIndices, coarse);
    return;
end
corr = gpu_backend("py2mat", r{'corr'});
tm = r{'timing'};
info.device = "gpu"; info.h2d = double(tm{'h2d'}); info.compute = double(tm{'compute'}); info.d2h = double(tm{'d2h'});
info.vram = double(tm{'vram_peak_mb'});
corr(fwd.nanmap) = NaN;
matrixProfileIdx = NaN(subcount, 1);
[bestCorr, first] = max(corr);
motifsIdx = nan(2, 1); discordsIdx = [];
if isfinite(bestCorr)
    % Đối tác của đoạn tốt nhất: tương quan trực tiếp với mọi đoạn (O(L m)).
    t = fwd.t; w = t(first:first+subseqlen-1) - fwd.mu(first);
    c = conv(t, flipud(w), 'valid') - fwd.mu * sum(w);
    c = c .* fwd.inv * fwd.inv(first);
    c(abs(originalIndices(1:subcount) - originalIndices(first)) < minlag) = NaN;
    [~, partner] = max(c);
    matrixProfileIdx(first) = partner;
    motifsIdx(:, 1) = sort([first; partner]);
end
matrixProfile = sqrt(max(0, 2 * subseqlen * (1 - corr), 'includenan'));
motifdemo.checkpoint(1, 1, "MOMP · MPX (GPU)", [], []);
end
