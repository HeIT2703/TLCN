function [best, pair, MP, MPI] = bf_pure_2loop(T, m, valid)
%BF_PURE_2LOOP Brute Force thuần túy 2 vòng lặp lồng nhau theo đúng lý thuyết O(L^2 * m).
%   Bộ nhớ phụ O(L): không lưu ma trận Z (m x L), không dùng BLAS-3 GEMM,
%   không FFT, không truy hồi, không movmean/cumsum.
%   Chuẩn hóa Z quần thể (chia m) trực tiếp trong vòng lặp, vùng loại trừ floor(m/2).
T = double(T(:));
n = numel(T);
L = n - m + 1;
ex = floor(m / 2);
if nargin < 3
    changes = [0; cumsum(diff(T) ~= 0)];
    valid = changes(m:end) - changes(1:end - m + 1) > 0;
end
valid = valid(:);
MP = inf(L, 1);
MPI = zeros(L, 1);

for i = 1:(L - ex - 1)
    if ~valid(i), continue; end
    xi = T(i:(i + m - 1));
    xi = xi - mean(xi);
    si = sqrt(sum(xi .* xi) / m);
    if si == 0 || ~isfinite(si), continue; end
    zi = xi / si;
    for j = (i + ex + 1):L
        if ~valid(j), continue; end
        xj = T(j:(j + m - 1));
        xj = xj - mean(xj);
        sj = sqrt(sum(xj .* xj) / m);
        if sj == 0 || ~isfinite(sj), continue; end
        zj = xj / sj;
        d = norm(zi - zj);
        if d < MP(i)
            MP(i) = d;
            MPI(i) = j;
        end
        if d < MP(j)
            MP(j) = d;
            MPI(j) = i;
        end
    end
end

[best, idx] = min(MP);
if isfinite(best)
    pair = sort([idx, MPI(idx)]);
else
    pair = [NaN, NaN];
end
end
