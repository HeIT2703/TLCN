function exp8_momp_versions(resDir)
%EXP8_MOMP_VERSIONS So sánh các phiên bản MOMP có trong mã nguồn tác giả (mục 4.4.1, 5.x).
%   Phiên bản: v2, v3, v4, v5, v6 (GitHub commit 699300b), v9 và v9_score
%   (Google Drive của tác giả), chạy qua các adapter ui/integrations/MOMP như
%   MOMP Lab (cùng hợp đồng dữ liệu, cùng vùng loại trừ floor(m/2)).
%   Dữ liệu: EOG50, RW (seed 1), CINC, MITDB100; đoạn đầu n = 2^16; m = 512.
%   Quy tắc đo 3/5 lần (lần đầu < 10 s thì 5 lần). Kết quả: exp8_momp_versions.csv
%   (cùng định dạng các bảng đo thô). Độ đúng được đối chiếu với bf_reference.csv.
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
csv = fullfile(resDir,'exp8_momp_versions.csv'); logDir = fullfile(resDir,'logs','exp8');
n = 2^16; m = 512;
versions = ["momp_v2","momp_v3","momp_v4","momp_v5","momp_v6","momp_v9","momp_score"];
for ds = ["EOG50","RW","CINC","MITDB100"]
    if ds == "RW"
        T = make_dataset("RW", n, 1); spec = struct('dataset',"RW",'seed',1,'param',NaN,'first',1);
    else
        T = load_star_dataset(ds, n, 1); spec = struct('dataset',ds,'seed',NaN,'param',NaN,'first',1);
    end
    fprintf('[exp8] %s n = 2^16, m = %d\n', ds, m);
    bench_config(csv, spec, T, m, versions, struct('logDir',logDir));
    % Bổ sung (results_v3): MOMP v9 chạy trên GPU và đáp án Baseline MASS v1 (GPU, 1 lần).
    bench_config(csv, spec, T, m, "momp_v9_gpu", struct('logDir',logDir));
    bench_config(csv, spec, T, m, "baseline_mass_v1_gpu", struct('logDir',logDir, ...
        'runs',containers.Map({'baseline_mass_v1_gpu'},{1})));
end
end
