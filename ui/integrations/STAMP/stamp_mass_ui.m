function [MatrixProfile, MPindex] = stamp_mass_ui(T, m, id, valid)
%STAMP_MASS_UI Vòng lặp STAMP với chương trình con MASS thay được (MASS_V2, MASS_V3, MASS_V4).
%   Nhóm thực hiện, dựa trên Time_series_Self_Join_Fast của Chin-Chia Michael Yeh và cộng sự
%   (STAMP, ICDM 2016). Giữ nguyên cấu trúc vòng lặp của bản gốc:
%     - thứ tự truy vấn ngẫu nhiên randperm (tính anytime);
%     - vùng loại trừ floor(m/2) chung của dự án;
%     - cập nhật hai chiều: MP của các cột có khoảng cách nhỏ hơn và MP của chính truy vấn.
%   Khác duy nhất: distance profile của mỗi truy vấn tính bằng MASS_V2 / MASS_V3 / MASS_V4
%   (Abdullah Mueen và cộng sự; V4: Sheng Zhong và Abdullah Mueen) trên toàn chuỗi, thay cho
%   fastfindNN (MASS V1) mà bản gốc dùng.
%   id: "mass_v2" | "mass_v3" | "mass_v4".
arguments
    T (:,1) double
    m (1,1) double
    id (1,1) string
    valid (:,1) logical = true(numel(T)-m+1, 1)
end
L = numel(T) - m + 1; ex = floor(m/2);
k = min(numel(T), 2^nextpow2(max(4*m, 256)));      % kích thước khối của MASS_V3/V4 (như bản tích hợp trước)
label = "STAMP · " + upper(strrep(id, "mass_", "MASS ")) ;
MatrixProfile = inf(L, 1); MPindex = zeros(L, 1);
pickedIdx = randperm(L);
for t = 1:L
    idx = pickedIdx(t);
    motifdemo.checkpoint(t-1, L, label, MatrixProfile, MPindex, struct('nextQueryIndex', idx));
    if ~valid(idx), continue; end
    Q = T(idx:idx+m-1);
    switch id
        case "mass_v2", D = MASS_V2(T, Q);
        case "mass_v3", D = MASS_V3(T, Q, k);
        case "mass_v4", D = MASS_V4(T, Q, max(k, ceil((3*m+1)/2)));
        otherwise, error('motifdemo:Unavailable', 'Không có phiên bản MASS "%s".', id);
    end
    if numel(D) ~= L, error('motifdemo:ProfileLength', 'MASS trả distance profile sai chiều dài.'); end
    zone = max(1, idx-ex):min(L, idx+ex);
    squared = real(D(:).^2);                     % bình phương âm rất nhỏ có thể thành số ảo khi làm tròn
    bad = (~isfinite(squared) | squared < -1e-6*m) & valid;   % kiểm tra số học chỉ trên đích hợp lệ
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
