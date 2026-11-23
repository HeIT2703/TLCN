function ex_canonical(resDir)
%EX_CANONICAL Số liệu cho ví dụ xuyên suốt EOG50 ở Chương 4 (mục 4.2-4.4).
%   Dữ liệu: EOG one hour 50 Hz, đoạn đầu n = 2^16 mẫu, m = 512.
%   Cặp motif lấy từ vét cạn (bf_reference.csv; nếu chưa có thì tính lại).
%   Ghi:
%     results/ex_canonical.csv          : các đại lượng của công thức (khóa, giá trị, đơn vị)
%     results/ex_canonical_samples.csv  : 8 mẫu đầu của hai đoạn, trước/sau chuẩn hóa Z
%     results/logs/ex_canonical.mat     : distance profile, PAA, KTIP, lbMP, MP để vẽ hình
%   Đổi chỉ số sang thời gian theo t = (i-1)/fs với fs = 50 Hz (theo tên tệp
%   và mục V của bài báo MOMP; SOURCES.json không có trường sampling_hz).
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
root = momp_paths(); maxNumCompThreads(4);
n = 2^16; m = 512; fs = 50; ex = floor(m/2);
T = load_star_dataset("EOG50", n, 1);
pair = [];
f = fullfile(resDir,'bf_reference.csv');
if isfile(f)
    t = readtable(f,'TextType','string','Delimiter',',');
    r = t(t.dataset=="EOG50" & t.n==n & t.m==m, :);
    if ~isempty(r), pair = [r.bf_i(1) r.bf_j(1)]; end
end
if isempty(pair), [~, pair] = brute_force_motif(T, m); end
iA = pair(1); iB = pair(2);
A = T(iA:iA+m-1); B = T(iB:iB+m-1);
muA = mean(A); muB = mean(B);
sA = norm(A-muA)/sqrt(m); sB = norm(B-muB)/sqrt(m);
QT = A'*B;
r = (QT - m*muA*muB)/(m*sA*sB);
dFormula = sqrt(2*m*(1-r));
zA = (A-muA)/sA; zB = (B-muB)/sB;
dDirect = norm(zA - zB);
% distance profile của đoạn A: vét cạn theo định nghĩa và MASS_V2
L = n - m + 1;
dp = bfProfile(T, A, m);
addpath(fullfile(root,'ui','integrations','MASS'));
dpMass = sqrt(max(0, real(MASS_V2(T, A).^2)));
rmpath(fullfile(root,'ui','integrations','MASS'));
J = abs((1:L)' - iA) > ex;
dpJ = dp; dpJ(~J) = inf; [nnDist, nnIdx] = min(dpJ);
massErr = max(abs(dpMass(J) - dp(J)));
% PAA của đoạn A ở các mức dsr
paaLevels = [4 16 64]; paaA = cell(1,3);
for k = 1:3, paaA{k} = mean(reshape(A, paaLevels(k), []), 1)'; end
% KTIP, MP, AMP, lbMP trên toàn chuỗi (dữ liệu đã chuẩn bị như runAlgorithm)
[Tn, ~, ~, cl] = momp_prepare(T, m, "MOMP"); %#ok<ASGLU>
MP = mpx_v2(Tn, ex+1, m, (1:n)');
ktip = ktip_v1(Tn, m, 64);
levels = [64 32 16 8 4 2];
lb = zeros(L, numel(levels)); amp = lb;
for k = 1:numel(levels)
    [lo, ampUp] = lbmp_full_level(Tn, m, levels(k), ktip);
    lb(:,k) = lo; amp(:,k) = ampUp;
end
clear cl
% đối chứng KTIP trên MITDB100 (cùng n, m)
T2 = load_star_dataset("MITDB100", n, 1);
[Tn2, ~, ~, cl2] = momp_prepare(T2, m, "MOMP"); %#ok<ASGLU>
MP2 = mpx_v2(Tn2, ex+1, m, (1:n)');
ktip2 = ktip_v1(Tn2, m, 64);
clear cl2
rows = {
 "n", n, "mẫu", "Số mẫu của đoạn EOG50"
 "m", m, "mẫu", "Độ dài motif"
 "fs", fs, "Hz", "Tần số lấy mẫu (theo tên tệp và bài báo)"
 "i_A", iA, "chỉ số", "Vị trí bắt đầu đoạn A (cặp vét cạn)"
 "i_B", iB, "chỉ số", "Vị trí bắt đầu đoạn B"
 "t_A", (iA-1)/fs, "s", "Thời điểm bắt đầu A"
 "t_B", (iB-1)/fs, "s", "Thời điểm bắt đầu B"
 "len_s", m/fs, "s", "Độ dài motif theo giây"
 "mu_A", muA, "đơn vị gốc", "Trung bình đoạn A"
 "mu_B", muB, "đơn vị gốc", "Trung bình đoạn B"
 "sigma_A", sA, "đơn vị gốc", "Độ lệch chuẩn quần thể đoạn A"
 "sigma_B", sB, "đơn vị gốc", "Độ lệch chuẩn quần thể đoạn B"
 "QT", QT, "đơn vị gốc^2", "Tích vô hướng thô A·B"
 "r", r, "", "Hệ số tương quan Pearson"
 "d_formula", dFormula, "", "sqrt(2m(1-r))"
 "d_direct", dDirect, "", "||zA - zB|| tính trực tiếp"
 "nn_idx", nnIdx, "chỉ số", "Láng giềng gần nhất của A ngoài vùng loại trừ"
 "nn_dist", nnDist, "", "Khoảng cách tới láng giềng gần nhất"
 "dp_median", median(dp(J),'omitnan'), "", "Trung vị distance profile của A"
 "mass_v2_err", massErr, "", "Sai lệch lớn nhất MASS_V2 so với vét cạn trên profile của A"
 "MP_A", MP(iA), "", "MP tại A (MPX)"
 };
for k = 1:numel(levels)
    rows(end+1,:) = {"ktip_" + levels(k), ktip(min(iA,L), log2(levels(k))), "", "KTIP tại A, dsr = " + levels(k)}; %#ok<AGROW>
    rows(end+1,:) = {"amp_" + levels(k), amp(iA,k), "", "AMP tại A, dsr = " + levels(k)}; %#ok<AGROW>
    rows(end+1,:) = {"lbmp_" + levels(k), lb(iA,k), "", "lbMP tại A, dsr = " + levels(k)}; %#ok<AGROW>
    ok = isfinite(MP);
    rows(end+1,:) = {"tlb_" + levels(k), 1 - norm(MP(ok) - max(0,lb(ok,k)))/norm(MP(ok)), "", "TLB toàn chuỗi, dsr = " + levels(k)}; %#ok<AGROW>
    rows(end+1,:) = {"ktip_med_eog_" + levels(k), median(ktip(:,log2(levels(k))),'omitnan'), "", "Trung vị KTIP EOG50"}; %#ok<AGROW>
    rows(end+1,:) = {"ktip_med_mit_" + levels(k), median(ktip2(:,log2(levels(k))),'omitnan'), "", "Trung vị KTIP MITDB100"}; %#ok<AGROW>
end
rows(end+1,:) = {"mp_med_eog", median(MP(isfinite(MP))), "", "Trung vị MP EOG50"};
rows(end+1,:) = {"mp_med_mit", median(MP2(isfinite(MP2))), "", "Trung vị MP MITDB100"};
writetable(cell2table(rows,'VariableNames',{'key','value','unit','description'}), fullfile(resDir,'ex_canonical.csv'));
S = table((1:8)', A(1:8), B(1:8), zA(1:8), zB(1:8), 'VariableNames', {'k','a_raw','b_raw','a_z','b_z'});
writetable(S, fullfile(resDir,'ex_canonical_samples.csv'));
if ~isfolder(fullfile(resDir,'logs')), mkdir(fullfile(resDir,'logs')); end
save(fullfile(resDir,'logs','ex_canonical.mat'), 'T','m','fs','iA','iB','A','B','zA','zB','dp','dpMass', ...
    'nnIdx','paaLevels','paaA','MP','ktip','levels','lb','amp','MP2','ktip2','-v7.3');
fprintf('[ex] EOG50: A=%d B=%d d=%.6f (công thức %.6f) r=%.6f NN=%d\n', iA, iB, dDirect, dFormula, r, nnIdx);
end

function d = bfProfile(T, Q, m)
T = T(:); n = numel(T); L = n - m + 1;
q = Q(:) - mean(Q); q = q / (norm(q)/sqrt(m));
d = nan(L,1); B = 4096; off = (0:m-1)';
for b0 = 1:B:L
    b1 = min(L, b0+B-1);
    W = T(off + (b0:b1)); W = W - mean(W,1);
    s = sqrt(sum(W.^2,1)/m); dd = sqrt(sum((W./s - q).^2,1)); dd(s == 0) = NaN;
    d(b0:b1) = dd(:);
end
end
