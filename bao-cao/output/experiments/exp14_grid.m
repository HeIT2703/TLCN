function exp14_grid(resDir)
%EXP14_GRID Lưới đo chung của Chương 4 và Chương 5: Brute Force, MOMP v9, STAMP (MASS V1–V4),
%   STOMP trên cùng dữ liệu, cùng n, cùng m và cùng quy trình đo.
%   Dữ liệu: random walk (RW, seed 1) và EOG50 (n mẫu đầu); n = 2^15, 2^16; m = 128, 512, 1024.
%   Thuật toán (CPU, 4 luồng):
%     brute_force : Brute Force theo định nghĩa (ui/integrations/BRUTEFORCE/brute_force_ui.m);
%     momp_v9     : MOMP bản v9;
%     stamp       : STAMP gốc, MASS V1 (fastfindNN);
%     mass_v2/v3/v4 : cùng vòng lặp STAMP, MASS V2/V3/V4 (ui/integrations/STAMP/stamp_mass_ui.m);
%     stomp       : STOMP (mSTAMP một chiều);
%     mpx_full    : MPX đầy đủ - thuật toán MP mà MOMP gọi ở bước tính chính xác, đo kèm để tách
%                   phần tăng tốc do cắt tỉa của MOMP.
%   Số lần đo theo bench_config: lần đầu dưới 10 s thì 5 lần, ngược lại 3 lần. Riêng STAMP với
%   MASS V4 (chậm nhất, khoảng 25 lần STAMP gốc) đo 1 lần: đủ ba m ở n = 2^15, chỉ m = 512 ở n = 2^16.
%   Thứ tự: n nhỏ trước; trong mỗi cấu hình, thuật toán nhanh trước, MASS V4 sau cùng.
%   Đầu ra: exp14_grid.csv (mỗi dòng một lần đo, nối dần; chạy lại sẽ bỏ qua lần đo đã có).
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results_v3'); end
csv = fullfile(resDir,'exp14_grid.csv'); logDir = fullfile(resDir,'logs','exp14');
mList = [128 512 1024];
algs = ["brute_force","momp_v9","mpx_full","stomp","stamp","mass_v2","mass_v3"];
for e = 15:16
    for ds = ["RW","EOG50"]
        if ds == "RW"
            T = make_dataset("RW", 2^e, 1); spec = struct('dataset',"RW",'seed',1,'param',NaN,'first',1);
        else
            T = load_star_dataset("EOG50", 2^e, 1); spec = struct('dataset',"EOG50",'seed',NaN,'param',NaN,'first',1);
        end
        for m = mList
            fprintf('[exp14] %s n = 2^%d, m = %d\n', ds, e, m);
            bench_config(csv, spec, T, m, algs, struct('logDir',logDir));
            if e == 15 || m == 512
                bench_config(csv, spec, T, m, "mass_v4", struct('logDir',logDir, ...
                    'runs',containers.Map({'mass_v4'},{1})));
            end
        end
    end
end
end
