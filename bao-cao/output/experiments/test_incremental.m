function test_incremental(resDir)
%TEST_INCREMENTAL Chạy bộ kiểm thử của bộ máy streaming gia tăng (mục 4.7.4).
%   Gọi runtests trên ui/tests/testIncrementalMotif.m (gồm cả kiểm thử chạy thật
%   giao diện ở chế độ gia tăng) và ghi kết quả từng kiểm thử vào
%   results/test_incremental.csv: tên, đạt, lỗi, thời gian (giây).
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
root = momp_paths();
addpath(root, fullfile(root,'ui'), fullfile(root,'ui','tests'));
r = runtests(fullfile(root,'ui','tests','testIncrementalMotif.m'));
names = string({r.Name})';
names = extractAfter(names, "/");
t = table(names, [r.Passed]', [r.Failed]', [r.Duration]', 'VariableNames', {'name','passed','failed','duration_s'});
writetable(t, fullfile(resDir,'test_incremental.csv'));
fprintf('[test_incremental] %d/%d đạt\n', sum([r.Passed]), numel(r));
end
