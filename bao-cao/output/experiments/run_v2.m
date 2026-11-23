%RUN_V2 Các thực nghiệm bổ sung của đợt nâng cấp Chương 4-5 (theo góp ý của giảng viên).
%   Cách dùng (MATLAB R2025a, tại thư mục experiments):
%       matlab -batch "run_v2"
%   Gồm: đối chiếu MASS với vét cạn (exp0), đáp án vét cạn cho Chương 5
%   (bf_reference), ví dụ xuyên suốt EOG50 (ex_canonical, exp_eog50), các phiên
%   bản MOMP (exp8), STAMP và MASS vét cạn (exp9). Mỗi phần ghi CSV riêng trong
%   results/ và bỏ qua phần đã xong khi chạy lại (trừ exp0, ex_canonical).
here = fileparts(mfilename('fullpath'));
cd(here); momp_paths();
resDir = fullfile(fileparts(here), 'results');
maxNumCompThreads(4);
t0 = tic;
fprintf('==== Khởi động: một lần cho mỗi thuật toán ====\n');
warmup_algorithms();
Tw = make_dataset("RW", 2^13, 99);
for a = ["momp_v2","momp_v3","momp_v4","momp_v5","momp_v6","momp_score","mass_v2","mass_v3","mass_v4"]
    tw = tic; motifdemo.runAlgorithm(Tw, 256, a); fprintf('  khởi động %-10s %.2f s\n', a, toc(tw));
end
fprintf('==== Vét cạn làm chuẩn đối chiếu ====\n');
bf_reference(resDir);
fprintf('==== MASS so với vét cạn ====\n');
exp0_mass_versions(resDir);
fprintf('==== Ví dụ xuyên suốt EOG50 (số liệu công thức) ====\n');
ex_canonical(resDir);
fprintf('==== STAMP và MASS vét cạn ====\n');
exp9_stamp_variants(resDir);
fprintf('==== Các phiên bản MOMP ====\n');
exp8_momp_versions(resDir);
fprintf('==== EOG50 theo n và theo m ====\n');
exp_eog50(resDir);
fprintf('Hoàn tất run_v2 sau %.1f phút.\n', toc(t0)/60);
