function exp9_stamp_variants(resDir)
%EXP9_STAMP_VARIANTS STAMP gốc so với tìm motif vét cạn bằng MASS V2/V3/V4 (mục 4.3).
%   stamp   : STAMP self-join tuần tự (Time_series_Self_Join_Fast, Yeh 2016),
%             MASS dạng đệm 2n (fastfindNN), thứ tự truy vấn ngẫu nhiên.
%   mass_v2, mass_v3, mass_v4 : motifdemo.massSearch - duyệt mọi truy vấn theo
%             thứ tự, mỗi truy vấn gọi MASS_V2/V3/V4 trên toàn chuỗi.
%   Dữ liệu: EOG50, m = 512, n = 2^14 và 2^15. Quy tắc 3/5 lần, riêng mass_v4
%   (chậm nhất) đo 1 lần và chỉ ở n = 2^14. Độ đúng đối chiếu bf_reference.csv.
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
csv = fullfile(resDir,'exp9_stamp_variants.csv'); logDir = fullfile(resDir,'logs','exp9');
m = 512; spec = struct('dataset',"EOG50",'seed',NaN,'param',NaN,'first',1);
for e = 14:15
    T = load_star_dataset("EOG50", 2^e, 1);
    fprintf('[exp9] EOG50 n = 2^%d, m = %d\n', e, m);
    bench_config(csv, spec, T, m, ["stamp","mass_v2","mass_v3"], struct('logDir',logDir));
    % Bổ sung (results_v3): Baseline vét cạn MASS v1 (CPU và GPU), cùng quy tắc 3/5 lần.
    bench_config(csv, spec, T, m, ["baseline_mass_v1","baseline_mass_v1_gpu"], struct('logDir',logDir));
    if e == 14
        bench_config(csv, spec, T, m, "mass_v4", struct('logDir',logDir,'runs',containers.Map({'mass_v4'},{1})));
    end
end
end
