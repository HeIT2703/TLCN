function [MatrixProfile, MPindex] = stamp_mass_ui(T, m, id, valid)
%STAMP_MASS_UI Vòng lặp STAMP với chương trình con MASS thay được (MASS_V2, MASS_V3, MASS_V4).
%   Nhóm thực hiện, dựa trên Time_series_Self_Join_Fast của Chin-Chia Michael Yeh và cộng sự
%   (STAMP, ICDM 2016). Giữ nguyên cấu trúc vòng lặp của bản gốc:
%     - thứ tự truy vấn ngẫu nhiên randperm (tính anytime);
%     - vùng loại trừ floor(m/2) chung của dự án;
%     - cập nhật hai chiều: MP của các cột có khoảng cách nhỏ hơn và MP của chính truy vấn.
%   Các thống kê trượt và biến đổi miền tần số/DCT của chuỗi T được tiền xử lý đúng 1 lần
%   trước vòng lặp (tương tự fastfindNNPre của STAMP gốc), sau đó áp dụng đúng công thức
%   distance profile của MASS_V2 / MASS_V3 / MASS_V4 (Abdullah Mueen và cộng sự; V4: Sheng
%   Zhong và Abdullah Mueen) cho từng truy vấn.
%   id: "mass_v2" | "mass_v3" | "mass_v4".
arguments
    T (:,1) double
    m (1,1) double
    id (1,1) string
    valid (:,1) logical = true(numel(T)-m+1, 1)
end
n = numel(T);
L = n - m + 1;
ex = floor(m/2);
k = min(n, 2^nextpow2(max(4*m, 256)));      % kích thước khối của MASS_V3/V4
k4 = max(k, ceil((3*m+1)/2));
label = "STAMP · " + upper(strrep(id, "mass_", "MASS "));
MatrixProfile = inf(L, 1);
MPindex = zeros(L, 1);
pickedIdx = randperm(L);

% Nếu một bài kiểm thử đặt hàm giả MASS_V2/V3/V4 trên path, gọi trực tiếp hàm đó.
fnName = upper(char(id));
fnLoc = which(fnName);
useExternal = ~isempty(fnLoc) && ~contains(strrep(fnLoc, '\', '/'), 'ui/integrations/MASS/');

% Tiền xử lý chuỗi T đúng 1 lần trước vòng lặp theo từng phiên bản MASS.
if ~useExternal
switch id
    case "mass_v2"
        meanxAll = movmean(T, [m-1 0]);
        sigmaxAll = movstd(T, [m-1 0], 1);
        meanx = meanxAll(m:n);
        sigmax = sigmaxAll(m:n);
        for idx0 = find(valid(:) & (~isfinite(sigmax) | sigmax == 0))'
            sigmax(idx0) = std(T(idx0:idx0+m-1), 1);
        end
        X = fft(T);
        qpad = zeros(n, 1);
    case "mass_v3"
        meanxAll = movmean(T, [m-1 0]);
        sigmaxAll = movstd(T, [m-1 0], 1);
        for idx0 = find(valid(:) & (~isfinite(sigmaxAll(m:n)) | sigmaxAll(m:n) == 0))'
            sigmaxAll(idx0 + m - 1) = std(T(idx0:idx0+m-1), 1);
        end
        starts = 1 : (k - m + 1) : (n - k + 1);
        nBlocks = numel(starts);
        Xblocks = zeros(k, nBlocks);
        for b = 1:nBlocks
            j = starts(b);
            Xblocks(:, b) = fft(T(j:j+k-1));
        end
        if nBlocks > 0
            jTail = starts(end) + k - m;
        else
            jTail = 0;
        end
        kTail = n - jTail;
        hasTail = (kTail >= m);
        if hasTail
            Xtail = fft(T(jTail+1:n));
        end
        qpad = zeros(k, 1);
        squared = zeros(L, 1);
    case "mass_v4"
        k4 = max(k, ceil((3*m+1)/2));
        batch = v4BatchSize(k4, m);
        starts = 1 : (batch - m + 1) : L;
        isFull = (starts + batch - 1) <= n;
        mainStarts = starts(isFull);
        tailStarts = starts(~isFull);
        nMain = numel(mainStarts);
        hasTail = ~isempty(tailStarts);
        sigV = movstd(T, [m-1 0], 1);
        sigV = sigV(m:n);
        for idx0 = find(valid(:) & (~isfinite(sigV) | sigV == 0))'
            sigV(idx0) = std(T(idx0:idx0+m-1), 1);
        end
        if nMain > 0
            nbMain = batch;
            stepMain = nbMain - m + 1;
            p2Main = floor((nbMain - m + 1)/2);
            p1Main = p2Main + floor((m + 1)/2);
            p4Main = nbMain - m + p1Main - p2Main;
            siMain = p1Main - p2Main + 1;
            Nmain = nbMain + p1Main;
            xpadMat = zeros(Nmain, nMain);
            sigMain = zeros(stepMain, nMain);
            for c = 1:nMain
                j = mainStarts(c);
                xpadMat(1 + p1Main : end, c) = T(j : j + nbMain - 1);
                sigMain(:, c) = sigV(j : j + stepMain - 1);
            end
            XcMain = dct(xpadMat, 'Type', 2);
            ypadMain = zeros(m + p2Main + p4Main, 1);
        end
        if hasTail
            jTail = tailStarts(1);
            nbTail = n - jTail + 1;
            p2Tail = floor((nbTail - m + 1)/2);
            p1Tail = p2Tail + floor((m + 1)/2);
            p4Tail = nbTail - m + p1Tail - p2Tail;
            siTail = p1Tail - p2Tail + 1;
            NTail = nbTail + p1Tail;
            xpadTail = zeros(NTail, 1);
            xpadTail(1 + p1Tail : end) = T(jTail:n);
            XcTail = dct(xpadTail, 'Type', 2);
            sigTail = sigV(jTail : jTail + nbTail - m);
            ypadTail = zeros(m + p2Tail + p4Tail, 1);
        end
        squared = zeros(L, 1);
    otherwise
        error('motifdemo:Unavailable', 'Không có phiên bản MASS "%s".', id);
end
end

for t = 1:L
    idx = pickedIdx(t);
    motifdemo.checkpoint(t-1, L, label, MatrixProfile, MPindex, struct('nextQueryIndex', idx));
    if ~valid(idx), continue; end
    Q = T(idx:idx+m-1);
    if useExternal
        switch id
            case "mass_v2", D = MASS_V2(T, Q);
            case "mass_v3", D = MASS_V3(T, Q, k);
            case "mass_v4", D = MASS_V4(T, Q, k4);
        end
        if numel(D) ~= L, error('motifdemo:ProfileLength', 'MASS trả distance profile sai chiều dài.'); end
        squared = real(D(:).^2);
    else
    switch id
        case "mass_v2"
            meany = mean(Q);
            sigmay = std(Q, 1);
            qpad(1:m) = Q(end:-1:1);
            Y = fft(qpad);
            z = real(ifft(X .* Y));
            squared = 2*(m - (z(m:n) - m*meanx*meany)./(sigmax*sigmay));
        case "mass_v3"
            meany = mean(Q);
            sigmay = std(Q, 1);
            qpad(1:m) = Q(end:-1:1);
            qpad(m+1:k) = 0;
            if nBlocks > 0
                Y = fft(qpad);
                Z = ifft(Xblocks .* Y);
                for b = 1:nBlocks
                    j = starts(b);
                    z = real(Z(m:k, b));
                    squared(j:j+k-m) = 2*(m - (z - m*meanxAll(m+j-1:j+k-1)*meany) ...
                        ./ (sigmaxAll(m+j-1:j+k-1)*sigmay));
                end
            end
            if hasTail
                yt = [Q(end:-1:1); zeros(kTail - m, 1)];
                zt = real(ifft(Xtail .* fft(yt)));
                squared(jTail+1:L) = 2*(m - (zt(m:kTail) - m*meanxAll(jTail+m:n)*meany) ...
                    ./ (sigmaxAll(jTail+m:n)*sigmay));
            end
        case "mass_v4"
            Qz = motifdemo.normalize(Q);
            if nMain > 0
                ypadMain(1 + p2Main : p2Main + m) = Qz;
                YcMain = dct(ypadMain, 'Type', 2);
                prodMat = [XcMain .* YcMain; zeros(1, nMain)];
                prodMat(1, :) = prodMat(1, :) * sqrt(2);
                dotMat = dct(prodMat, 'Type', 1);
                dotMat(1, :) = dotMat(1, :) * 2;
                dotMat = sqrt(2 * Nmain) * dotMat(siMain : siMain + stepMain - 1, :);
                sqMat = 2 * (m - (dotMat ./ sigMain));
                squared(1 : nMain * stepMain) = sqMat(:);
            end
            if hasTail
                ypadTail(1 + p2Tail : p2Tail + m) = Qz;
                YcTail = dct(ypadTail, 'Type', 2);
                prodDct = [XcTail .* YcTail; 0];
                prodDct(1) = prodDct(1) * sqrt(2);
                dotp = dct(prodDct, 'Type', 1);
                dotp(1) = dotp(1) * 2;
                dotp = sqrt(2 * NTail) * dotp(siTail : siTail + nbTail - m);
                squared(jTail : L) = 2 * (m - (dotp ./ sigTail));
            end
    end
    end
    zone = max(1, idx-ex):min(L, idx+ex);
    bad = (~isfinite(squared) | squared < -1e-6*m) & valid;
    bad(zone) = false;
    if any(bad)
        if any(~isfinite(squared(bad)))
            error('motifdemo:Numerical', 'MASS có khoảng cách không hữu hạn tại đoạn hợp lệ.');
        end
        error('motifdemo:Numerical', 'MASS có sai số âm vượt ngưỡng.');
    end
    distanceProfile = sqrt(max(0, squared));
    distanceProfile(~valid) = inf;
    distanceProfile(zone) = inf;
    updatePos = distanceProfile < MatrixProfile;
    MPindex(updatePos) = idx;
    MatrixProfile(updatePos) = distanceProfile(updatePos);
    [MatrixProfile(idx), MPindex(idx)] = min(distanceProfile);
end
end

function batch = v4BatchSize(targetBatchSize, m)
batch = floor((2*targetBatchSize - 2)/3) - 1;
if batch < m, batch = m; end
padLen = batch + floor((batch - m + 1)/2) + floor((m + 1)/2);
while padLen < targetBatchSize
    batch = batch + 1;
    padLen = batch + floor((batch - m + 1)/2) + floor((m + 1)/2);
end
if padLen > targetBatchSize
    batch = batch - 1;
end
end
