function out=conceptHelp(topic,visible)
%CONCEPTHELP Plain-language explanations for presenting the screen.
%   window = motifdemo.conceptHelp(topic,visible) opens a reusable window.
%   info   = motifdemo.conceptHelp(topic,"text") returns title/lines only.
%   Static teaching text; measured values live on cards, table and popups.
arguments
    topic (1,1) string {mustBeMember(topic,["problem","m","data","overview","compare","table","streaming"])}
    visible (1,1) string = "on"
end
info=content(topic);
if visible=="text",out=info;return;end
window=uifigure('Name',char("Giải thích · "+info.title),'Position',[180 110 780 600], ...
    'Color','white','Visible',visible,'Tag',char("concept-help-"+topic), ...
    'UserData',struct('id',"concept-"+topic,'topic',topic));
grid=uigridlayout(window,[3 1],'RowHeight',{34,'1x',22}, ...
    'Padding',[18 14 18 12],'RowSpacing',10,'BackgroundColor','white');
uilabel(grid,'Text',char(info.title),'FontName','Segoe UI','FontSize',17, ...
    'FontWeight','bold','FontColor',[.13 .15 .18]);
values=strings(0,1);
for k=1:numel(info.lines),values=[values;"• "+info.lines(k);""];end %#ok<AGROW>
uitextarea(grid,'Editable','off','FontName','Segoe UI','FontSize',13, ...
    'Value',cellstr(values),'Tag','concept-help-text');
uilabel(grid,'Text','Nội dung giải thích tĩnh. Số liệu thực của từng lượt tính nằm trên thẻ, bảng và cửa sổ Chi tiết.', ...
    'FontSize',11,'FontColor',[.39 .42 .46]);
out=window;
end

function info=content(topic)
switch topic
    case "problem"
        title="Bài toán của MOMP Lab";
        lines=[
            "Đầu vào: một chuỗi thời gian T gồm n mẫu (một kênh tín hiệu) và độ dài m do người dùng chọn."
            "Đầu ra: hai vị trí bắt đầu A và B sao cho hai đoạn con dài m tại A và tại B giống nhau nhất. Hai đoạn này gọi là cặp motif (top-1 motif)."
            "“Giống nhau” đo bằng khoảng cách Euclid sau khi z-normalize từng đoạn: trừ trung bình rồi chia độ lệch chuẩn tổng thể std(x,1). Nhờ vậy ta so sánh hình dạng, không phụ thuộc biên độ hay độ lệch nền."
            "Self-join: A và B lấy trong cùng một chuỗi. Để không chọn hai đoạn gần như trùng vị trí, |A − B| phải lớn hơn floor(m/2) mẫu (exclusion zone). Hai đoạn vẫn có thể chồng lấn một phần."
            "d_z là khoảng cách Euclid sau z-normalize; r là hệ số tương quan Pearson của hai đoạn. Liên hệ: d_z² = 2·m·(1 − r). d_z càng nhỏ (r càng gần 1) thì hai đoạn càng giống."
            "Đoạn hằng (m mẫu bằng nhau) bị loại vì không z-normalize được."
            "MOMP là thuật toán trọng tâm của tiểu luận; STAMP/MASS và STOMP giải cùng bài toán để đối chiếu. Các bản exact phải cho cùng khoảng cách tối ưu; khi có đồng hạng có thể trả về cặp chỉ số khác nhau."
            "Exact: lượt tính đã hoàn tất theo hợp đồng thuật toán. Tạm thời: cặp tốt nhất tới một checkpoint, chưa được xác nhận."];
    case "m"
        title="Độ dài motif m";
        lines=[
            "m là số mẫu của mỗi đoạn A và B. Ứng dụng không tự chọn m; mỗi giá trị m là một bài toán riêng."
            "Ràng buộc: 4 ≤ m ≤ floor(n/2), với n là số mẫu đã chọn."
            "Nên chọn m theo chu kỳ của tín hiệu. Ví dụ ECG MIT-BIH lấy mẫu 360 Hz: m = 360 ≈ 1 giây ≈ một nhịp tim."
            "Tooltip của ô m hiện gợi ý theo tần số lấy mẫu trong manifest nếu có; đó không phải nhãn motif có sẵn."
            "Exclusion zone = floor(m/2): A và B phải cách nhau hơn giá trị này."
            "Đổi m sẽ xoá kết quả cũ, vì kết quả cũ thuộc bài toán khác."];
    case "data"
        title="Chọn dữ liệu: Dataset, Biến, Cột, Từ, n";
        lines=[
            "★ đánh dấu các bộ dữ liệu ưu tiên khi trình bày; đây chỉ là đánh dấu hiển thị, không thay đổi dữ liệu hay danh sách."
            "Biến: mảng số trong file MAT. Cột: một kênh tín hiệu, vì bài toán xét một chiều mỗi lượt."
            "Từ: chỉ số bắt đầu (đếm từ 1) trong file. n: số mẫu lấy từ vị trí Từ; n = 0 nghĩa là lấy tới hết file."
            "Thuật toán tìm motif trên đúng đoạn này. Mọi vị trí hiển thị là chỉ số theo file: chỉ số theo file = chỉ số trong đoạn + Từ − 1."
            "Thời gian: nếu manifest có tần số lấy mẫu fs thì t = (chỉ số theo file − 1)/fs, tính từ đầu file. Không có fs thì chỉ hiện chỉ số; ứng dụng không đoán fs từ tên file."
            "Ứng dụng không resample, nội suy, bỏ NaN hay ghép record. Đoạn có NaN/Inf bị từ chối khi chạy."
            "Seed: hạt giống cho phần ngẫu nhiên của thuật toán (không đổi dữ liệu Synthetic). Lặp: số lần chạy mỗi job; runtime hiển thị là trung vị."
            "Nạp: đọc đoạn đã chọn và vẽ xem trước, chưa chạy thuật toán. Sau khi Nạp có thể kéo thanh trượt hoặc bấm bản đồ toàn chuỗi để xem dữ liệu."];
    case "overview"
        title="Đọc biểu đồ chuỗi thời gian";
        lines=[
            "Đường xám là tín hiệu đã chọn. Trục X là chỉ số mẫu theo file; khi streaming là thời gian phát demo."
            "Vùng tô đỏ (A, nét liền) và xanh (B, nét đứt) là vị trí hai đoạn của cặp motif thuộc kết quả đang theo dõi. Nhãn ghi vị trí bắt đầu–kết thúc và thời gian nếu có fs."
            "Mũi tên “← A …” hoặc “B … →” ở mép biểu đồ: motif đó nằm ngoài khung đang xem, theo hướng mũi tên."
            "Bản đồ toàn chuỗi (dải mỏng bên dưới) vẽ toàn bộ đoạn đã chọn; ô xám là phần đang xem; hai vạch màu là A và B. Bấm vào dải để nhảy tới vị trí đó."
            "Cửa sổ là số mẫu nhìn thấy: chỉ đổi cách xem, không đổi dữ liệu dùng để tìm motif."
            "Tới A / Tới B đưa khung xem tới từng motif. Xem A+B chỉnh Cửa sổ vừa đủ để thấy cả hai."
            "Khi có rất nhiều điểm, biểu đồ lấy min/max theo khối để vẽ, giữ được đỉnh hẹp. Đây chỉ là giảm điểm khi vẽ, không giảm dữ liệu đầu vào."];
    case "compare"
        title="So sánh motif A/B";
        lines=[
            "Mỗi thẻ là kết quả của một job (một thuật toán và bản mã), xếp theo thứ tự chạy tuần tự."
            "Chạy đơn: thẻ có ba ô. A gốc và B gốc vẽ hai đoạn với biên độ gốc, cùng thang đo, trục X là chỉ số theo file. Ô Chồng A/B đặt hai đoạn chồng lên nhau theo vị trí 1..m."
            "A là đường đỏ nét liền, B là đường xanh nét đứt. Hai đường càng trùng nhau thì motif càng giống."
            "Z-normalize chỉ đổi cách vẽ để thấy hình dạng; phép tìm motif luôn dùng z-normalize. Bỏ chọn Chồng A/B để vẽ A và B ở hai trục riêng."
            "d_z và r: xem nút ? cạnh tiêu đề Bài toán. Runtime là thời gian gọi thuật toán, không gồm khởi động MATLAB, nạp dữ liệu hay vẽ."
            "Trạng thái: Exact, Tạm thời, Lỗi, Chưa hoàn tất. Chỉ kết quả Exact có số liệu để so sánh và xuất CSV."
            "Bấm vào biểu đồ trên thẻ (hoặc Chi tiết) để mở cửa sổ các bước thuật toán và lịch sử đo thực của lượt tính."
            "Dòng tóm tắt “cùng cặp” cho biết các thuật toán exact có trả về cùng vị trí A/B hay không."];
    case "table"
        title="Bảng vị trí & thời gian";
        lines=[
            "Mỗi hàng là một job, theo thứ tự chạy tuần tự."
            "A, B: vị trí bắt đầu–kết thúc theo file (đã cộng Từ − 1)."
            "Cách: số mẫu giữa hai vị trí bắt đầu, B − A."
            "t_A, t_B: thời gian từ đầu file, (chỉ số − 1)/fs. Dấu — nghĩa là manifest không có fs cho bộ dữ liệu này."
            "d_z, r: khoảng cách sau z-normalize và hệ số tương quan. Runtime: trung vị nếu Lặp > 1."
            "Runtime là số đo của lượt chạy này trên máy này và có thể gồm overhead checkpoint; không phải số liệu benchmark của bài báo."
            "Hàng Tạm thời là cặp tốt nhất tại checkpoint, chưa phải kết quả exact."
            "Chọn một hàng để biểu đồ chuỗi thời gian chuyển tới cặp của job đó."];
    case "streaming"
        title="Streaming · mô phỏng dữ liệu đến dần";
        lines=[
            "Ứng dụng phát lại dataset đã chọn: mỗi Nhịp (giây) đến thêm đúng một mẫu. Không nối cảm biến thật."
            "Cơ chế mặc định “Gia tăng chính xác”: mỗi mẫu mới chỉ tính khoảng cách của đoạn mới tới các đoạn cũ (O(n) mỗi mẫu) ngay trong giao diện; motif luôn exact trên phần đã nhận."
            "Vì sao đúng: thêm một mẫu chỉ sinh một đoạn mới, các cặp cũ không đổi khoảng cách, nên motif mới = min(motif cũ, cặp tốt nhất có đoạn mới). Vẫn phải giữ dữ liệu thô để so đoạn mới với mọi đoạn cũ."
            "Cơ chế “Tính lại bằng worker”: một MATLAB con chạy lại thuật toán đã chọn trên toàn bộ prefix mỗi lượt; nếu tính lâu hơn nhịp, lượt sau lấy prefix mới nhất. Dùng để kiểm chứng với MOMP/STAMP/STOMP."
            "Cần đủ m + floor(m/2) + 1 mẫu mới có cặp hợp lệ đầu tiên (chế độ worker chờ 2·m mẫu)."
            "“Exact trên N mẫu” là kết quả đúng cho N mẫu đầu, chưa phải cho toàn bộ dataset. Trễ: thời gian từ lúc prefix đến tới lúc có kết quả."
            "Trục thời gian là thời gian phát demo, không phải thời gian đo thật của tín hiệu (ECG, PAMAP2…)."
            "Biểu đồ và bản đồ toàn chuỗi chỉ vẽ dữ liệu đã nhận; không lộ mẫu tương lai."
            "Streaming chỉ dùng ở Chạy đơn với một bản mã."];
end
info=struct('topic',topic,'title',title,'lines',lines);
end
