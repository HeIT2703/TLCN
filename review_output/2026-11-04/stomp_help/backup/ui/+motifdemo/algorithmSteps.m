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
            titles=["1 · Chuẩn bị","2 · Duyệt query","3 · Distance profile", ...
                "4 · Ứng viên & số học","5 · Best-so-far","6 · Hoàn tất exhaustive"];
        else
            titles=["1 · Chuẩn bị","2 · Thứ tự query","3 · MASS / FFT", ...
                "4 · Exclusion","5 · Cập nhật Matrix Profile","6 · Chọn motif"];
        end
        descriptions=info.steps;descriptions(1)=common+" "+descriptions(1);
    case "STOMP"
        titles=["1 · Thống kê cửa sổ","2 · Khởi tạo bằng FFT","3 · Truy hồi tích vô hướng","4 · Distance profile","5 · Exclusion & nearest neighbor","6 · Chọn motif"];
        descriptions=[common+" Tính mean và population standard deviation cho mỗi cửa sổ."; ...
            "Dùng FFT để tính tích vô hướng của query đầu tiên với mọi cửa sổ. Trong self-join, các giá trị này cũng cung cấp biên đầu cho những hàng sau."; ...
            "Đi qua query theo thứ tự. QT(i,j)=QT(i-1,j-1)-T(i-1)T(j-1)+T(i+m-1)T(j+m-1). Tận dụng hàng trước để tránh FFT mới cho mỗi query."; ...
            "Từ QT, mean và sigma, tính D²=2[m-(QT-m·mu_i·mu_j)/(sigma_i·sigma_j)]. Chặn sai số âm nhỏ trước căn bậc hai."; ...
            "Loại trivial match và cửa sổ hằng. Lưu khoảng cách nhỏ nhất của hàng cùng vị trí láng giềng; cập nhật cặp tốt nhất toàn cục."; ...
            "Sau khi duyệt đủ hàng, lấy min profile. Bản tích hợp một chiều dựa trên mstamp.m của Chin-Chia Michael Yeh; kiểm tra lại cặp trên input gốc."];
        if isfield(r.detail,'recurrenceRows')
            descriptions(3)=descriptions(3)+sprintf(' Run này: %d hàng FFT, %d hàng truy hồi.',r.detail.fftRows,r.detail.recurrenceRows);
        end
end
end
