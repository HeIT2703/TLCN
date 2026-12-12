function [titles,descriptions]=algorithmSteps(r)
%ALGORITHMSTEPS Explain the implemented execution path, not fabricated events.
common="Mỗi đoạn được z-normalize với std(x,1). Hai vị trí phải cách nhau hơn floor(m/2); mã gốc không nhận chuỗi có đoạn hằng. Input của một lượt tính là snapshot cố định.";
if isfield(r,'streamTick')
    common=common+sprintf(' Realtime: lượt này dùng %d mẫu đã nhận ở nhịp %d; lượt sau tính lại trên prefix mới, không dùng mẫu tương lai.',r.n,r.streamTick);
    if isfield(r,'streamInterval')
        common=common+sprintf(' Dataset được phát từng phần tử, cách nhau %g giây demo.',r.streamInterval);
    end
end
switch string(r.family)
    case "MOMP"
        info=motifdemo.algorithmInfo(r.id);
        titles=["1 · Chuẩn bị & KTIP","2 · Giảm bằng PAA","3 · Motif ứng viên","4 · Tinh chỉnh trên chuỗi gốc","5 · Cận dưới & cắt tỉa","6 · Bước chính xác & kết quả"];
        descriptions=info.steps;descriptions(1)=common+" "+descriptions(1);
    case "STAMP"
        info=motifdemo.algorithmInfo(r.id);
        if startsWith(string(r.id),"mass_")
            titles=["1 · Chuẩn bị","2 · Thứ tự query","3 · Distance profile (MASS)", ...
                "4 · Exclusion & số học","5 · Cập nhật Matrix Profile","6 · Chọn motif"];
        else
            titles=["1 · Chuẩn bị","2 · Thứ tự query","3 · MASS / FFT", ...
                "4 · Exclusion","5 · Cập nhật Matrix Profile","6 · Chọn motif"];
        end
        descriptions=info.steps;descriptions(1)=common+" "+descriptions(1);
    case "STOMP"
        info=motifdemo.algorithmInfo(r.id);
        titles=["1 · Thống kê cửa sổ","2 · Khởi tạo bằng FFT","3 · Truy hồi tích vô hướng","4 · Distance profile","5 · Exclusion & nearest neighbor","6 · Chọn motif"];
        descriptions=info.steps;descriptions(1)=common+" "+descriptions(1);
    case "BRUTEFORCE"
        info=motifdemo.algorithmInfo(r.id);
        titles=["1 · Chuẩn bị","2 · Duyệt mọi cặp","3 · Khoảng cách & cập nhật","4 · Chọn motif"];
        descriptions=info.steps;descriptions(1)=common+" "+descriptions(1);
    case "MPX"
        info=motifdemo.algorithmInfo(r.id);
        titles=["1 · Thống kê cửa sổ","2 · Ô đầu mỗi đường chéo","3 · Cập nhật theo đường chéo","4 · Cập nhật Matrix Profile","5 · Chọn motif"];
        descriptions=info.steps;descriptions(1)=common+" "+descriptions(1);
    case "STREAM"
        info=motifdemo.algorithmInfo(r.id);
        titles=["1 · Lưu mẫu & thống kê","2 · Đoạn mới","3 · Cập nhật hiệp phương sai","4 · Khoảng cách tới đoạn cũ","5 · Best-so-far","6 · Chống trôi số"];
        descriptions=info.steps;descriptions(1)=common+" "+descriptions(1);
        if isfield(r,'detail') && isfield(r.detail,'updates')
            descriptions(6)=descriptions(6)+sprintf(' Lượt này: %d lần cập nhật, %d lần tính lại, độ trôi lớn nhất %.2g (đơn vị tương quan).', ...
                r.detail.updates,r.detail.resyncs,r.detail.maxDrift);
        end
end
end
