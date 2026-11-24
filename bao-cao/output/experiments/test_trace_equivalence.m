%TEST_TRACE_EQUIVALENCE Bản ghi vết momp_v9_trace phải cho kết quả y hệt momp_v9_ui.
%   So sánh cặp motif, khoảng cách và lịch sử [dsr, số mẫu còn lại, bsf]
%   (bỏ cột thời gian) trên nhiều chuỗi. Đạt thì mới dùng bản ghi vết để vẽ hình.
momp_paths();
outRes = getenv('MOMP_RESDIR');   % lần chạy results_v3 đặt biến này; mặc định results/
if isempty(outRes), outRes = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
cfg = {"RW",2^14,1,256; "RW",2^14,2,1024; "RW",2^15,3,512; "PLANT",8192,1,256; "SINE",8192,1,256; "NOISE",8192,1,256};
rows = {};
for c = 1:size(cfg,1)
    [name,n,seed,m] = cfg{c,:};
    switch name
        case "PLANT", T = make_dataset(name,n,seed,m);
        case "SINE",  T = make_dataset(name,n,seed,300);
        otherwise,    T = make_dataset(name,n,seed);
    end
    a = motifdemo.runAlgorithm(T,m,"momp_v9");
    b = run_momp_trace(T,m);
    ha = a.detail.history(:,1:3); hb = b.detail.history(:,1:3);
    same = isequal(a.pair,b.pair) && a.distance==b.distance && isequal(ha,hb);
    rows(end+1,:) = {name,seed,n,m,a.pair(1),a.pair(2),b.pair(1),b.pair(2),a.distance,b.distance,isequal(ha,hb),same}; %#ok<SAGROW>
    fprintf('%-5s n=%6d m=%4d gốc (%d,%d) ghi vết (%d,%d) lịch sử trùng=%d => %d\n',name,n,m,a.pair,b.pair,isequal(ha,hb),same);
end
tbl = cell2table(rows,'VariableNames',{'dataset','seed','n','m','ui_i','ui_j','trace_i','trace_j','ui_dist','trace_dist','history_equal','equivalent'});
writetable(tbl, fullfile(outRes,'test_trace_equivalence.csv'));
fprintf('Tương đương %d/%d\n', sum(tbl.equivalent), height(tbl));
