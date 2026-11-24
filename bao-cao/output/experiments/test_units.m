%TEST_UNITS Kiểm thử đơn vị các hàm chức năng (mục 4.5.1 của báo cáo).
%   Mỗi dòng kết quả: mã, hàm, đầu vào, kỳ vọng, thực tế, sai số, đạt/không.
%   Giá trị kỳ vọng của các ví dụ nhỏ được nhóm tính tay (xem chú thích).
root = momp_paths();
outRes = getenv('MOMP_RESDIR');   % lần chạy results_v3 đặt biến này; mặc định results/
if isempty(outRes), outRes = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
tmp = fullfile(tempdir, 'momp_unit_extract'); if isfolder(tmp), rmdir(tmp,'s'); end
tol = 1e-4;              % sai số cho số tính tay (làm tròn 4 chữ số)
rows = {};
add = @(id,fn,inp,expv,act,err,ok) {string(id),string(fn),string(inp),string(expv),string(act),double(err),logical(ok)};

% ---------- U1: chuẩn hóa Z (tính tay) ----------
% x = [1 2 3 4]: trung bình 2.5; độ lệch chuẩn quần thể sqrt(1.25) = 1.1180
z = motifdemo.normalize([1 2 3 4]);
e = [-1.3416 -0.4472 0.4472 1.3416];
rows(end+1,:) = add("U1","motifdemo.normalize","x=[1 2 3 4]",mat2str(e,5),mat2str(z',5),max(abs(z'-e)),max(abs(z'-e))<tol);

% ---------- U2: khoảng cách Euclid chuẩn hóa Z (tính tay) ----------
d = @(a,b) norm(motifdemo.normalize(a)-motifdemo.normalize(b));
cases = {[1 2 3 4],[2 4 6 8],0; [1 2 3 4],[4 3 2 1],4; [1 2 3 4],[1 3 2 4],sqrt(1.6)};
for c = 1:3
    v = d(cases{c,1},cases{c,2});
    rows(end+1,:) = add("U2."+c,"zED",mat2str(cases{c,1})+" vs "+mat2str(cases{c,2}), ...
        sprintf('%.4f',cases{c,3}),sprintf('%.6f',v),abs(v-cases{c,3}),abs(v-cases{c,3})<tol); %#ok<SAGROW>
end
% Đoạn phẳng (std = 0) phải bị từ chối, không được trả về khoảng cách
try, motifdemo.normalize([5 5 5 5]); ok=false; catch, ok=true; end
rows(end+1,:) = add("U2.4","motifdemo.normalize","x=[5 5 5 5] (đoạn phẳng)","báo lỗi","báo lỗi="+string(ok),0,ok);

% ---------- U3: PAA ----------
addpath(fullfile(root,'ui','integrations','MOMP'));
p = paa((1:8)',4);
rows(end+1,:) = add("U3.1","paa","T=1:8, k=4","[1.5 3.5 5.5 7.5]",mat2str(p',4),max(abs(p'-[1.5 3.5 5.5 7.5])),isequal(p',[1.5 3.5 5.5 7.5]));
% n không chia hết cho dsr: MOMP lặp lại điểm cuối cho đủ khối (momp_v9_ui, dòng 36)
work = (1:10)'; ddp = 4; padded=[work;repmat(work(end),mod(-numel(work),ddp),1)];
p = paa(padded,numel(padded)/ddp);
rows(end+1,:) = add("U3.2","paa + đệm điểm cuối","T=1:10, dsr=4","[2.5 6.5 9.75]",mat2str(p',4),max(abs(p'-[2.5 6.5 9.75])),isequal(p',[2.5 6.5 9.75]));

% ---------- U4: tăng mẫu (upsample) ----------
u = repelem([0.5 0.7],4); u = u(1:6);
rows(end+1,:) = add("U4","repelem (upsample)","[0.5 0.7], dsr=4, cắt còn 6","[0.5 0.5 0.5 0.5 0.7 0.7]",mat2str(u),0,isequal(u,[0.5 0.5 0.5 0.5 0.7 0.7]));

% ---------- U5: ví dụ nhỏ tính tay cho motif Top-1 ----------
% T = [1 3 2 5 1 3 2 6], m = 4, vùng loại trừ |i-j| > 2
% Các cặp hợp lệ: (1,4), (1,5), (2,5).
% Tính tay: d(1,4) = 3.7033, d(1,5) = 0.2217, d(2,5) = 3.7125
% => motif Top-1 là cặp (1,5) với khoảng cách 0.2217.
Th = [1 3 2 5 1 3 2 6]'; mh = 4;
[bb,pp] = brute_force_motif(Th,mh);
rows(end+1,:) = add("U5.0","brute_force_motif","T=[1 3 2 5 1 3 2 6], m=4","(1,5); 0.2217",sprintf('(%d,%d); %.6f',pp,bb),abs(bb-0.2217),isequal(pp,[1 5]) && abs(bb-0.2217)<tol);
for id = ["stamp","stomp","momp_v9"]
    r = motifdemo.runAlgorithm(Th,mh,id);
    rows(end+1,:) = add("U5."+id,id,"T=[1 3 2 5 1 3 2 6], m=4","(1,5); 0.2217",sprintf('(%d,%d); %.6f',r.pair,r.distance),abs(r.distance-0.2217),isequal(r.pair,[1 5]) && abs(r.distance-0.2217)<tol); %#ok<SAGROW>
end

% ---------- U6: distance profile của MASS (tính tay) ----------
% Truy vấn S1 = [1 3 2 5] trên T: tính tay D = [0 3.7033 2.1381 3.7033 0.2217]
eh = [0 3.7033 2.1381 3.7033 0.2217];
extract_local_functions(fullfile(root,'ui','integrations','STAMP','Time_series_Self_Join_Fast.m'), ["fastfindNNPre","fastfindNN"], tmp);
addpath(tmp); addpath(fullfile(root,'ui','integrations','MASS'));
[X,nn,sumx2,sumx,meanx,sigmax2,sigmax] = fastfindNNPre(Th,mh);
D = real(fastfindNN(X,Th(1:4),nn,mh,sumx2,sumx,meanx,sigmax2,sigmax));
rows(end+1,:) = add("U6.1","fastfindNN (MASS trong STAMP)","Q=T(1:4)",mat2str(eh,5),mat2str(D',5),max(abs(D'-eh)),max(abs(D'-eh))<tol);
D2 = real(MASS_V2(Th,Th(1:4)));
rows(end+1,:) = add("U6.2","MASS_V2","Q=T(1:4)",mat2str(eh,5),mat2str(D2(:)',5),max(abs(D2(:)'-eh)),max(abs(D2(:)'-eh))<tol);

% ---------- U7: KTIP so với định nghĩa ----------
rng(7,'twister'); Tk = cumsum(randn(600,1)); mk = 32;
K = ktip_v1(Tk,mk,8);
L = numel(Tk)-mk+1; Kb = zeros(L,3);
Z = zeros(mk,L); for i=1:L, Z(:,i)=motifdemo.normalize(Tk(i:i+mk-1)); end
for c = 1:3
    w = 2^c;                                % cột c ứng với dsr = 2^c, độ trễ 0..dsr-1
    for i = 1:L
        js = max(1,i-w+1):min(L,i+w-1);
        Kb(i,c) = max(sqrt(sum((Z(:,js)-Z(:,i)).^2,1)));
    end
end
err = max(abs(K(:)-Kb(:)));
rows(end+1,:) = add("U7","ktip_v1","RW n=600, m=32, dsr=2,4,8","max_{|l|<dsr} ED(i,i+l)","sai lệch lớn nhất",err,err<1e-6);

% ---------- U8: công thức lbMP trong mã (compLB) ----------
% lower(i) = max_{j~=i}(sqrt(dsr)*amp(i) - k(i) - k(j)) = sqrt(dsr)*amp(i) - k(i) - min_{j~=i} k(j)
amp = [1.0 2.0 0.5 3.0]'; k = [0.2 0.4 0.1 0.3]'; ddt = 4;
lowerCoarse = sqrt(ddt)*amp - k; lower = -inf(size(k));
for i=1:numel(k), cand = lowerCoarse - k(i); cand(i)=NaN; lower = max(lower,cand); end
closed = zeros(4,1); for j=1:4, o = setdiff(1:4,j); closed(j) = sqrt(ddt)*amp(j)-k(j)-min(k(o)); end
rows(end+1,:) = add("U8","lbMP (compLB)","amp=[1 2 .5 3], ktip=[.2 .4 .1 .3], dsr=4",mat2str(closed',4),mat2str(lower',4),max(abs(lower-closed)),max(abs(lower-closed))<1e-12);

% ---------- U9-U11: Matrix Profile đầy đủ so với brute force ----------
rng(9,'twister'); Tm = cumsum(randn(2048,1)); mm = 64;
[~,~,MPb] = brute_force_motif(Tm,mm);
[Tn,valid,~,cl] = momp_prepare(Tm,mm,"MOMP"); %#ok<ASGLU>
P = mpx_v2(Tn,floor(mm/2)+1,mm,(1:numel(Tn))');
e1 = max(abs(P(:)-MPb(:)));
rows(end+1,:) = add("U9","mpx_v2 (MPX)","RW n=2048, m=64","MP brute force","sai lệch lớn nhất",e1,e1<1e-6);
clear cl
[Tn,valid,~,cl] = momp_prepare(Tm,mm,"STOMP");
[P2,~,~] = stomp_mstamp_ui(Tn,mm,valid);
e2 = max(abs(P2(:)-MPb(:)));
rows(end+1,:) = add("U10","stomp_mstamp_ui","RW n=2048, m=64","MP brute force","sai lệch lớn nhất",e2,e2<1e-6);
clear cl
[Tn,~,~,cl] = momp_prepare(Tm,mm,"STAMP");
[P3,~] = Time_series_Self_Join_Fast(Tn,mm);
e3 = max(abs(P3(:)-MPb(:)));
rows(end+1,:) = add("U11","Time_series_Self_Join_Fast (STAMP)","RW n=2048, m=64","MP brute force","sai lệch lớn nhất",e3,e3<1e-6);
clear cl

% ---------- U12: vùng loại trừ ----------
viol = 0;
for id = ["stamp","stomp","momp_v9"]
    r = motifdemo.runAlgorithm(Tm,mm,id); viol = viol + (r.pair(2)-r.pair(1) <= floor(mm/2));
end
rows(end+1,:) = add("U12","vùng loại trừ","RW n=2048, m=64","|i-j| > 32 cho cả 3 thuật toán",sprintf('%d vi phạm',viol),viol,viol==0);

% ---------- U13: tinh chỉnh bsf cục bộ (refineOriginal) ----------
extract_local_functions(fullfile(root,'ui','integrations','MOMP','momp_v9_ui.m'), ["refineOriginal","pruneOriginal"], tmp);
[Tn,valid,~,cl] = momp_prepare(Tm,mm,"MOMP");
anchors = [400 1500]; ddr = 8;
[bR,pR] = refineOriginal(Tn,mm,anchors,ddr,valid,inf,[nan nan]);
Lm = numel(Tn)-mm+1; S = unique([max(1,anchors(1)-ddr+1):min(Lm,anchors(1)+ddr-1), max(1,anchors(2)-ddr+1):min(Lm,anchors(2)+ddr-1)]);
bB = inf; pB = [nan nan];
for a = S
    for b = S
        if b > a+floor(mm/2)
            v = norm(motifdemo.normalize(Tn(a:a+mm-1))-motifdemo.normalize(Tn(b:b+mm-1)));
            if v < bB, bB=v; pB=[a b]; end
        end
    end
end
rows(end+1,:) = add("U13","refineOriginal","anchors=(400,1500), dsr=8",sprintf('(%d,%d); %.6f',pB,bB),sprintf('(%d,%d); %.6f',pR,bR),abs(bR-bB),isequal(pR,pB) && abs(bR-bB)<1e-12);
clear cl

% ---------- U14: cắt tỉa và ghép nối (pruneOriginal, tính tay) ----------
% T = 1:40, m = 8 => lề = floor(m/4) = 2; targets = [5 6 7 20]
% Hai vùng giữ lại: [5-2, 7+7+2] = [3,16] và [20-2, 20+7+2] = [18,29]
% Đoạn thứ hai được tịnh tiến để nối liền: giá trị 18 -> 16 (dịch -2)
[w,mpp] = pruneOriginal((1:40)',8,(1:40)',[5 6 7 20]');
expMap = [3:16, 18:29]; expW = [3:16, 16:27];
rows(end+1,:) = add("U14.1","pruneOriginal (chỉ số gốc)","T=1:40, m=8, targets=[5 6 7 20]",mat2str(expMap),mat2str(mpp'),0,isequal(mpp',expMap));
rows(end+1,:) = add("U14.2","pruneOriginal (giá trị sau ghép)","như trên",mat2str(expW),mat2str(w'),0,isequal(w',expW));

tbl = cell2table(rows,'VariableNames',{'test_id','function','input','expected','actual','error','pass'});
writetable(tbl, fullfile(outRes,'test_units.csv'));
disp(tbl(:,{'test_id','function','actual','error','pass'}));
fprintf('Đạt %d/%d\n', sum(tbl.pass), height(tbl));
