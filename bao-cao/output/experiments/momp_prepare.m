function [T, valid, Traw, cleanup] = momp_prepare(T, m, family, seed)
%MOMP_PREPARE Chuẩn bị dữ liệu và môi trường y hệt motifdemo.runAlgorithm.
%   Dùng cho các hàm ghi vết/kiểm thử của nhóm cần gọi trực tiếp mã tích
%   hợp (ktip_v1, mpx_v2, momp_v9_trace...) thay vì qua runAlgorithm:
%     - kiểm tra đầu vào, mặt nạ cửa sổ hằng (validateInput);
%     - trừ T(1) và chia biên độ chung (bảo toàn mọi đoạn sau chuẩn hóa Z);
%     - nạp thư mục ui/integrations/<family> lên đầu path;
%     - cố định seed và khởi tạo ngữ cảnh checkpoint.
%   cleanup là các đối tượng onCleanup; giữ biến này tới khi chạy xong.
if nargin < 3, family = "MOMP"; end
if nargin < 4, seed = 21; end
root = momp_paths();
[T,valid] = motifdemo.validateInput(T,m);
Traw = T; T = T - T(1); amplitude = max(abs(T));
if amplitude > 0, T = T/amplitude; end
previousPath = path;
addpath(fullfile(root,'ui','integrations',char(family)),'-begin');
previousRng = rng; rng(seed,'twister');
c = struct('cancelFile',"",'sink',[],'clock',tic,'last',-inf, ...
    'phase',"",'trace',{{}},'traceCompactions',0);
motifdemo.context("set",c);
cleanup = {onCleanup(@()path(previousPath)), onCleanup(@()rng(previousRng))};
end
