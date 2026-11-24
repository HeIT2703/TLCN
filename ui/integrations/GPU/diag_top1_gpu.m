function [best, pair, detail] = diag_top1_gpu(T, m, valid)
%DIAG_TOP1_GPU Vét cạn trên GPU theo đường chéo (float64): cặp motif Top-1. Nhóm thực hiện.
%   Duyệt MỌI cặp (i, j) với j - i > floor(m/2): mỗi luồng GPU giữ một đường chéo
%   j - i = d, cập nhật hiệp phương sai theo công thức của MPX (O(1) mỗi cặp) và nhớ
%   tương quan lớn nhất của đường chéo đó. Cặp tốt nhất là đường chéo có tương quan lớn
%   nhất (bằng nhau: đường chéo ngắn hơn, rồi hàng nhỏ hơn). Khoảng cách của cặp được
%   tính lại trực tiếp theo định nghĩa. Không dùng FFT, nên là phép kiểm tra chéo độc lập
%   với Baseline MASS v1 ở các n mà Baseline quá chậm.
%   Cần GPU (gpu_backend); không có GPU thì báo lỗi.
arguments
    T (:,1) double
    m (1,1) double
    valid (:,1) logical = true(numel(T)-m+1, 1)
end
n = numel(T); ex = floor(m/2);
prepTic = tic;
s = mpx_prepare(T, m, (1:n)', false, true);
s.inv(~valid) = NaN;
prep = toc(prepTic);
gm = gpu_backend("module");
r = gm.diag_top1(py.dict(rmfield(s, 'nanmap')), int32(m), int32(ex));
bc = gpu_backend("py2mat", r{'best'}); br = gpu_backend("py2mat", r{'row'});
tm = r{'timing'};
[~, d] = max(bc);                         % d là chỉ số 1-based của độ lệch đường chéo (d - 1)
i = br(d) + 1; j = i + d - 1;
pair = [i j];
za = motifdemo.normalize(T(i:i+m-1)); zb = motifdemo.normalize(T(j:j+m-1));
best = norm(za - zb);
detail = struct('device', "gpu", 'prep', prep, 'h2d', double(tm{'h2d'}), 'compute', double(tm{'compute'}), ...
    'd2h', double(tm{'d2h'}), 'vram', double(tm{'vram_peak_mb'}), 'bestCorr', bc(d));
end
