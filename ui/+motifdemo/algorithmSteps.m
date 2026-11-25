function [titles,descriptions]=algorithmSteps(r)
%ALGORITHMSTEPS Explain the implemented execution path, not fabricated events.
common="Mỗi đoạn được z-normalize với std(x,1). Hai vị trí phải cách nhau hơn floor(m/2); đoạn hằng bị loại. Input của một lượt tính là snapshot cố định.";
if isfield(r,'streamTick')
    common=common+sprintf(' Realtime: lượt này dùng %d mẫu đã nhận ở nhịp %d; lượt sau tính lại trên prefix mới, không dùng mẫu tương lai.',r.n,r.streamTick);
    if isfield(r,'streamInterval')
        common=common+sprintf(' Dataset được phát từng phần tử, cách nhau %g giây demo.',r.streamInterval);
    end
end
switch string(r.family)
    case "MOMP"
        info=motifdemo.algorithmInfo(r.id);
        titles=["1 · Chuẩn bị & KTIP","2 · Giảm bằng PAA","3 · Motif ứng viên","4 · Refine trên chuỗi gốc","5 · Lower bound & pruning","6 · Bước exact & kết quả"];
        descriptions=[common+" "+info.preparation; ...
            info.schedule+" PAA gom dd mẫu thành một giá trị; dd giảm một nửa qua mỗi vòng. Với m lẻ, dd=1 và đi thẳng vào bước đầy đủ."; ...
            "Tính Matrix Profile trên chuỗi giảm bằng MPX để lấy cặp ứng viên. Khoảng cách ở mức giảm dùng cho bound, chưa phải kết quả cuối trên T gốc."; ...
            info.refinement+" Không dùng đoạn giả đi qua ranh giới nối."; ...
            "Tính lower bound từ profile PAA và KTIP. Loại vùng có bound lớn hơn best-so-far. "+info.joins; ...
            "Khi dd=1, MPX xét các cửa sổ gốc còn hợp lệ. Có thể kết thúc sớm nếu cận dưới loại hết vùng còn xét. Lớp tích hợp kiểm tra lại d_z trên cặp trả về; kiểm tra một cặp không tự chứng minh tính tối ưu toàn cục."];
        if isfield(r.detail,'initialDownsampling')
            descriptions(2)=descriptions(2)+sprintf(' Lượt này bắt đầu với dd=%d.',r.detail.initialDownsampling);
        end
        if isfield(r.detail,'history') && ~isempty(r.detail.history)
            h=r.detail.history;
            descriptions(5)=descriptions(5)+sprintf(' Run này: %d mức, từ %d xuống tối thiểu %d mẫu.',size(h,1),h(1,2),min(h(:,2)));
        end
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
        if isfield(r.detail,'recurrenceRows')
            descriptions(3)=descriptions(3)+sprintf(' Run này: %d hàng FFT, %d hàng truy hồi.',r.detail.fftRows,r.detail.recurrenceRows);
        end
    case "BRUTEFORCE"
        info=motifdemo.algorithmInfo(r.id);
        titles=["1 · Chuẩn hóa Z","2 · Mọi cặp (nhân ma trận)","3 · Exclusion & đoạn hằng", ...
            "4 · Kiểm chứng trực tiếp","5 · Chọn motif"];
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
