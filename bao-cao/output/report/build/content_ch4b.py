# -*- coding: utf-8 -*-
"""Nội dung Chương 4 (tiếp): 4.4.5 – 4.8."""
import docx_lib as D
import data as X
from build_report import find_line, code_ranges

UI = 'ui/integrations'
MOMP = f'{UI}/MOMP/momp_v9_ui.m'
MPX = f'{UI}/MOMP/mpx_v2.m'


def build(c):
    b = []
    b += sec445(c)
    b += sec446(c)
    b += sec447(c)
    import content_ch4_new
    b += content_ch4_new.gpu(c)
    b += sec45(c)
    b += sec46(c)
    b += sec47(c)
    b += sec48(c)
    return b


# =====================================================================
def sec445(c):
    b = [D.heading3('4.4.5. Cắt tỉa và ghép nối các đoạn sống sót.')]
    b.append(D.body('Bảng 6 chỉ ghi ngắn gọn: tìm các vị trí t có lbMP ≤ bsf rồi nối các đoạn T(t : t+m−1) lại với nhau. '
                    'Như mục 3.4.4 đã nêu, bài báo lược bỏ phần xử lý chồng lấn và căn chỉnh khi nối. Đây lại là chỗ dễ '
                    'làm MOMP mất tính chính xác nhất, vì sau khi nối, hai điểm đứng cạnh nhau trong chuỗi mới có thể '
                    'cách rất xa nhau trong chuỗi gốc. Nhóm giải quyết bằng hàm pruneOriginal và một điều kiện bổ sung '
                    'trong MPX, gồm năm bước sau.'))
    b.append(D.numbered('(1)', '**Chọn vị trí giữ lại.** Vị trí i được giữ nếu lbMP(i) ≤ bsf (cộng sai số tương đối 10⁻¹⁰ '
                               'để không loại nhầm vì làm tròn) hoặc lbMP(i) không xác định. Nếu lbMP là cận dưới của MP '
                               '(điều kiện được kiểm chứng thực nghiệm ở mục 4.5.2), các vị trí còn lại không thể là điểm '
                               'bắt đầu của một cặp tốt hơn bsf, nên loại bỏ chúng không làm mất motif.'))
    b.append(D.body('Viết dưới dạng công thức, tập vị trí được giữ ở mức dsr là:'))
    b.append(D.equation(r'K_{dsr} = \{\, i : lbMP_{dsr}(i) \le bsf + 10^{-10} \max(1, bsf) \text{ hoặc } lbMP_{dsr}(i) \text{ không xác định} \,\}'))
    b.append(D.numbered('(2)', '**Mở lề cho từng nhóm vị trí liên tiếp.** Các vị trí giữ lại liên tiếp được gom thành một '
                               'nhóm [t_{đầu}, t_{cuối}]. Vùng dữ liệu giữ lại là [t_{đầu} − ⌊m/4⌋, t_{cuối} + m − 1 + ⌊m/4⌋]: '
                               'phần m − 1 điểm bên phải bảo đảm đoạn con bắt đầu ở t_{cuối} còn đủ m điểm; lề ⌊m/4⌋ ở hai bên '
                               '(giữ như mã gốc) bù cho việc lưới anchor của vòng sau bị dịch so với vòng trước.'))
    b.append(D.numbered('(3)', '**Hợp nhất các vùng chồng lấn.** Các vùng được đánh dấu trên một mặt nạ logic chung, nên '
                               'hai vùng chồng nhau tự động thành một và mỗi điểm dữ liệu chỉ xuất hiện một lần, nên phần '
                               'dữ liệu chung không bị tính lặp ở các vòng sau. (Nếu một điểm bị nối hai lần, bản sao của nó '
                               'có cùng chỉ số gốc nên cặp đó vẫn bị vùng loại trừ theo chỉ số gốc loại bỏ, không thành '
                               'motif.)'))
    b.append(D.numbered('(4)', '**Giữ chỉ số gốc và căn mức khi nối.** Mảng map lưu chỉ số gốc của từng điểm trong chuỗi '
                               'sau cắt tỉa. Dữ liệu được lấy lại từ chuỗi gốc theo map, rồi mỗi vùng được tịnh tiến để giá '
                               'trị đầu của nó bằng giá trị cuối của vùng trước (như hàm cat_T của mã gốc), tránh bước nhảy '
                               'đột ngột làm méo các khối PAA nằm vắt qua chỗ nối ở vòng sau.'))
    b.append(D.numbered('(5)', '**Xử lý cửa sổ vắt qua chỗ nối.** Đoạn con vắt qua chỗ nối không tồn tại trong chuỗi gốc. '
                               'Ở bước MP chính xác, MPX đánh dấu không hợp lệ mọi cửa sổ có chỉ số gốc không liên tục và '
                               'kiểm tra vùng loại trừ theo chỉ số gốc. Ở các mức thô, các cửa sổ này vẫn được dùng vì chúng '
                               'chỉ có thể làm AMP nhỏ đi (lấy min trên tập lớn hơn), tức cận dưới lỏng hơn chứ không sai; '
                               'vùng loại trừ ở mức thô được nới thêm dsr − 1 mẫu để không bỏ sót cặp hợp lệ nào do lệch lưới.'))
    b.append(D.body(f'{c.H("prune")} minh họa năm bước trên bằng chính hàm pruneOriginal (tách nguyên văn khỏi momp_v9_ui.m) '
                    'với một chuỗi 700 điểm, m = 64 và ba nhóm vị trí giữ lại. Đây là hình minh họa: ba nhóm vị trí do nhóm '
                    'chọn sẵn để thấy rõ các trường hợp chồng lấn, không phải kết quả của một lần chạy MOMP; quá trình cắt '
                    'tỉa trên dữ liệu thật được trình bày ở mục 4.6.'))
    b += c.figure('prune', 'ch4_prune_schematic.png',
                  'Minh họa cắt tỉa và ghép nối (các nhóm vị trí giữ lại được chọn sẵn để minh họa): (a) vùng giữ lại có lề, '
                  'hai vùng chồng nhau được hợp nhất; (b) chuỗi sau ghép đã tịnh tiến mức, cửa sổ vắt qua chỗ nối bị loại '
                  'ở bước MP chính xác.')
    b.append(D.body('Hình cho thấy hai nhóm vị trí đầu (100–120 và 140–150) sau khi mở lề thì chồng lên nhau nên chỉ tạo '
                    'một vùng liền; nhóm thứ ba tạo vùng riêng. Ở chuỗi sau ghép, giá trị tại chỗ nối liền mạch nhờ tịnh '
                    'tiến mức, còn mảng map vẫn ghi đúng bước nhảy chỉ số gốc. Vì mọi phép so sánh vùng loại trừ và mọi '
                    'kết quả đều tính theo map, việc nối không làm thay đổi tập cặp hợp lệ của chuỗi gốc – điều kiện '
                    f'cần để MOMP vẫn là thuật toán chính xác. {c.M("prune")} là hàm pruneOriginal; {c.M("mpxvalid")} '
                    'là đoạn trong mpx_v2 đánh dấu cửa sổ hợp lệ.'))
    lo = find_line(MOMP, 'function [work,map]=pruneOriginal(')
    b += c.code('prune', 'Cắt tỉa và ghép nối các vùng sống sót, giữ chỉ số gốc.', MOMP, lo, lo + 17)
    lo = find_line(MPX, '% MOMP Lab: concatenation boundaries are not real subsequences.')
    b += c.code('mpxvalid', 'Loại cửa sổ vắt qua chỗ nối trong MPX (chỉ áp dụng ở bước chính xác).', MPX, lo, lo + 6)
    b.append(D.body('Trong pruneOriginal, biến edges tách targets thành các nhóm liên tiếp, ranges là vùng giữ lại của '
                    'từng nhóm (bước 2), mặt nạ keep thực hiện hợp nhất (bước 3), còn vòng lặp cuối tịnh tiến từng vùng '
                    '(bước 4). Trong mpx_v2, một cửa sổ bắt đầu tại vị trí k của chuỗi sau ghép là hợp lệ khi m điểm của '
                    'nó liên tiếp trong chuỗi gốc (bước 5):'))
    b.append(D.equation(r'map(k + m - 1) - map(k) = m - 1'))
    b.append(D.body('Kiểm thử U14 ở mục 4.5.1 kiểm tra kết quả của pruneOriginal với một ví dụ tính tay.'))
    from content_ch4_mass import analysis
    b += analysis(c, 'an_prune', 'Phân tích mã cắt tỉa và ghép nối (pruneOriginal và điều kiện cửa sổ trong mpx_v2).',
                  'Gom các vị trí giữ lại thành nhóm liên tiếp, mở mỗi nhóm thành vùng dữ liệu có lề, hợp nhất các vùng '
                  'trên một mặt nạ chung, lấy lại dữ liệu theo map và tịnh tiến mức từng vùng.',
                  'Kích thước bài toán ở vòng sau chỉ còn phần sống sót; không có điểm dữ liệu nào bị nhân đôi nên không '
                  'tính lặp; mọi so sánh vẫn theo chỉ số gốc.',
                  'diff của targets tách nhóm (biến edges); mặt nạ logic keep thay cho hợp nhất khoảng bằng sắp xếp; map '
                  'mang chỉ số gốc qua mọi vòng, nên chỉ cần một điều kiện map(k+m−1) − map(k) = m − 1 để loại cửa sổ giả.',
                  'Vùng chạm đầu hoặc cuối chuỗi bị cắt về [1, n]; khi không còn vị trí nào được giữ, bsf hiện tại đã là '
                  'motif và thuật toán kết thúc sớm; lề ⌊m/4⌋ giữ như mã gốc nên với m nhỏ lề rất hẹp.')
    return b


def sec446(c):
    b = [D.heading3('4.4.6. Vòng lặp chính và bước tính Matrix Profile chính xác.')]
    lo = find_line(MOMP, 'while true')
    b.append(D.body(f'Vòng lặp chính lặp lại các bước 4.4.3–4.4.5 cho tới khi dsr = 1. Khi đó lbMP trùng với MP nên bước '
                    f'cuối là tính MP chính xác trên phần sống sót, như {c.M("final")}.'))
    b += c.code('final', 'Vòng lặp chính và bước MP chính xác cuối cùng của MOMP.', MOMP, lo, lo + 12)
    b.append(D.body('Thuật toán dùng ở bước cuối là MPX (mpx_v2) – cũng là thuật toán mã gốc momp_v9.m dùng ở mọi mức. '
                    'Nhóm giữ MPX vì ba lý do. Thứ nhất, đó là lựa chọn của tác giả; MOMP độc lập với thuật toán MP nền '
                    'tảng (mục 3.4.5) nên thay đổi không cần thiết. Thứ hai, MPX duyệt theo đường chéo và cho phép kiểm '
                    'tra vùng loại trừ theo chỉ số gốc cho từng cặp – điều kiện bắt buộc khi chuỗi đã bị ghép nối, như '
                    f'{c.M("mpxloop")}. Thứ ba, MPX chỉ cần bộ nhớ O(n) và cùng họ công thức với SCAMP [19] mà bài báo '
                    'dùng, nên kết quả so sánh với bài báo có cùng bản chất thuật toán.'))
    lo = find_line(MPX, 'for row = 1 : subcount - diag + 1')
    b += c.code('mpxloop', 'Vòng lặp theo đường chéo của MPX, kiểm tra vùng loại trừ theo chỉ số gốc.', MPX, lo, lo + 31,
                drop_blank=True)
    b.append(D.body('Biến cov_ là hiệp phương sai (đã trừ trung bình) của hai đoạn bắt đầu tại row và col. Dọc một đường '
                    'chéo, nó được cập nhật O(1) theo công thức của mpx_v2, với μ_{k} là trung bình của m điểm và ν_{k} là '
                    'trung bình của m − 1 điểm bắt đầu tại k:'))
    b.append(D.equation(r'cov_{r,c} = cov_{r-1,c-1} - (t_{r-1} - \mu_{r-1})(t_{c-1} - ν_{c}) + (t_{r+m-1} - \mu_{r})(t_{c+m-1} - ν_{c})'))
    b.append(D.body('Sau đó cov_ được nhân với nghịch đảo chuẩn của hai đoạn để được hệ số tương quan. Đây là cùng ý tưởng '
                    'với truy hồi của STOMP nhưng trên hiệp phương sai đã trừ trung bình, nên ít bị triệt tiêu số học hơn '
                    'tích vô hướng thô. MPX lưu tương quan lớn nhất thay vì khoảng cách nhỏ nhất và chỉ đổi sang khoảng '
                    'cách một lần ở cuối. Điểm khác với STOMP là MPX chỉ duyệt nửa trên của ma trận khoảng cách và cập nhật '
                    'cả hàng lẫn cột.'))
    from content_ch4_mass import analysis
    b += analysis(c, 'an_mpx', 'Phân tích mã MPX (mpx_v2).',
                  'Duyệt từng đường chéo của nửa trên ma trận tương quan, cập nhật hiệp phương sai O(1) mỗi phần tử, bỏ '
                  'các cặp trong vùng loại trừ theo chỉ số gốc, giữ tương quan lớn nhất cho cả hàng và cột.',
                  'Chỉ một nửa số phần tử so với STOMP, bộ nhớ O(n); kiểm tra vùng loại trừ theo từng cặp nên chạy đúng '
                  'cả trên chuỗi đã ghép nối của MOMP.',
                  'Trung bình trượt có bù sai số làm tròn (moving_mean); nghịch đảo chuẩn của từng đoạn tính trực tiếp '
                  'bằng norm thay vì movstd để tránh lỗi ở vùng gần hằng; tương quan được đổi sang khoảng cách bằng '
                  'd = √(2m(1 − r)) ở cuối.',
                  'Đoạn chứa NaN/Inf được đánh dấu NaN; cửa sổ vắt qua chỗ nối bị loại bằng điều kiện map ở mục 4.4.5; vòng '
                  'lặp vô hướng của MATLAB chỉ chạy trên một luồng, không hưởng lợi từ maxNumCompThreads như phép toán '
                  'vector của STOMP.')
    b.append(D.body('Về log anytime, mỗi vòng của MOMP ghi một dòng vào detail.history gồm [dsr, số mẫu còn lại, bsf, thời '
                    'điểm]. Vì bsf chỉ giảm khi refineOriginal hoặc MPX cuối tìm được cặp tốt hơn, dãy bsf theo thời gian '
                    'là đường hội tụ anytime của MOMP; nó được dùng để vẽ ở mục 5.7 và để lập bảng tỷ lệ cắt tỉa theo vòng '
                    'ở mục 4.6. Tỷ lệ cắt tỉa tại mức 2-to-1 – đại lượng quyết định mô hình chi phí ở mục 3.4.6 – được tính '
                    'bằng 1 − (số mẫu vào bước chính xác)/n.'))
    return b


def sec447(c):
    b = [D.heading3('4.4.7. Những điểm khác biệt so với bài báo gốc.'),
         D.body(f'{c.B("diff")} tổng hợp các điểm mà chương trình của nhóm khác với mô tả trong bài báo hoặc với mã gốc. '
                'Các điểm được phân thành ba loại: hành vi của mã gốc được giữ nguyên dù khác bài báo (1–3), chỗ nhóm '
                'điều chỉnh để bảo đảm tính đúng khi ghép nối (4–8), và quy ước, xử lý dữ liệu biên (9–10).')]
    rows = [
        ['1. dsr khởi đầu', 'm/32; số vòng log₂(m/32)', 'Mã gốc v9 ghi đè dsr = 64; bản tích hợp: min(64, m/2), luôn 6 mức thô + 1 bước chính xác khi m ≥ 128', 'Giữ hành vi mã của tác giả; ảnh hưởng được đo ở mục 5.4'],
        ['2. MP ở bước cuối', 'SCAMP (bản MATLAB, CPU)', 'MPX (mpx_v2), MATLAB, CPU', 'Mã gốc dùng MPX; cùng họ cập nhật theo đường chéo'],
        ['3. Hệ số của AMP', 'Nhân hệ số bù giảm mẫu (Định nghĩa 6)', 'Nhân √dsr (như mã gốc)', 'Đúng tỷ lệ của khoảng cách Euclid trên PAA'],
        ['4. Đệm khi n không chia hết dsr', 'Không nêu', 'Lặp lại điểm cuối (mã gốc đệm randn)', 'Kết quả xác định, không sinh dữ liệu giả'],
        ['5. Tinh chỉnh bsf', 'MP trên hai đoạn ghép', 'Khoảng cách trực tiếp trên chuỗi gốc, chỉ cặp hợp lệ', 'Tránh đoạn nhân tạo qua chỗ ghép làm bsf sai'],
        ['6. Cắt tỉa, ghép nối', 'Lược bỏ (Bảng 6)', 'Lề, hợp nhất vùng, map chỉ số gốc, tịnh tiến mức, loại cửa sổ qua chỗ nối', 'Giữ nguyên tập cặp hợp lệ của chuỗi gốc'],
        ['7. Vùng loại trừ ở mức thô', 'Không nêu', 'Theo chỉ số gốc, nới dsr − 1 mẫu', 'Không bỏ sót cặp do lệch lưới anchor'],
        ['8. Vùng loại trừ chung', 'm/2 (mục 1.2.2)', '|i − j| > ⌊m/2⌋ cho mọi thuật toán', 'So sánh công bằng'],
        ['9. Chỉ số mảng', 'Bắt đầu từ 0; anchor 0, dsr, 2dsr…', 'Bắt đầu từ 1; anchor 1, 1+dsr, 1+2dsr…', 'Quy ước MATLAB'],
        ['10. Biên và dữ liệu đặc biệt', 'Không nêu', 'Loại đoạn hằng; từ chối NaN/Inf', 'Tránh chia cho σ = 0'],
    ]
    b += c.table('diff', 'Những điểm khác biệt giữa bài báo, mã gốc và cài đặt của nhóm.',
                 ['Điểm khác biệt', 'Bài báo', 'Cài đặt của nhóm', 'Lý do'], rows, [1850, 1900, 2950, 2050], sz=19,
                 align=['left', 'left', 'left', 'left'])
    b.append(D.body('Điểm 1 quan trọng nhất về mặt định lượng: với m = 1024, bài báo bắt đầu ở dsr = 32 (5 vòng), còn mã '
                    'bắt đầu ở 64 (6 vòng). Vòng thêm ở dsr = 64 rất rẻ (MP trên chuỗi ngắn hơn 64 lần) nhưng với m nhỏ '
                    'thì đoạn con ở mức thô chỉ còn m/64 điểm – với m = 128 chỉ còn 2 điểm, không mang thông tin hình '
                    'dạng. Các điểm 4–7 không làm thay đổi kết quả motif khi thuật toán chạy đúng, nhưng bịt các khả năng '
                    'làm sai kết quả hoặc làm kết quả phụ thuộc vào số ngẫu nhiên. Về nguyên tắc chúng có thể làm cắt tỉa '
                    'kém hơn mã gốc một chút (điểm 5 và 7 thận trọng hơn); nhóm chưa đo so sánh trực tiếp với momp_v9.m '
                    'gốc, nên thời gian ở Chương 5 là thời gian của bản tích hợp, không đồng nhất với thời gian của mã gốc.'))
    return b


# =====================================================================
def sec45(c):
    U = X.rows('test_units.csv')
    b = [D.heading2('4.5. Kiểm thử tính đúng đắn.'),
         D.body('Kiểm thử được chia làm ba mức: từng hàm chức năng (4.5.1), tính chất cận dưới của lbMP (4.5.2) và kết quả '
                'motif cuối cùng (4.5.3). Mọi bài kiểm thử nằm trong thư mục experiments (test_*.m), được run_v3.py gọi '
                'đầu tiên và ghi kết quả vào results_v3/test_*.csv.'),
         D.heading3('4.5.1. Kiểm thử đơn vị các hàm chức năng.'),
         D.body('Lời mở đầu (mục 4c) cam kết đối chiếu các hàm với ví dụ tính tay. Nhóm chọn chuỗi T = [1 3 2 5 1 3 2 6] '
                'với m = 4. Chuỗi có 5 đoạn con S1 = [1 3 2 5], S2 = [3 2 5 1], S3 = [2 5 1 3], S4 = [5 1 3 2], '
                'S5 = [1 3 2 6]; vùng loại trừ ⌊4/2⌋ = 2 nên chỉ có ba cặp hợp lệ (1, 4), (1, 5) và (2, 5). Với cặp (1, 5):'),
         D.equation(r'\mu_{1} = 2{,}75, \quad \sigma_{1} = \sqrt{8{,}75/4} \approx 1{,}479, \quad \mu_{5} = 3, \quad \sigma_{5} = \sqrt{14/4} \approx 1{,}871'),
         D.equation(r'r_{1,5} = \frac{(-1{,}75)(-2) + 0{,}25 \cdot 0 + (-0{,}75)(-1) + 2{,}25 \cdot 3}{\sqrt{8{,}75}\cdot\sqrt{14}} = \frac{11}{11{,}068} \approx 0{,}99386'),
         D.equation(r'd_{1,5} = \sqrt{2 \cdot 4 \cdot (1 - 0{,}99386)} \approx 0{,}2217'),
         D.body('Tính tương tự được d(1, 4) = √(8·(1 + 0,71429)) ≈ 3,7033 và d(2, 5) ≈ 3,7125. Motif Top-1 vì vậy là '
                'cặp (1, 5) với khoảng cách 0,2217, và distance profile của truy vấn S1 là [0; 3,7033; 2,1381; 3,7033; '
                f'0,2217]. Các giá trị này là cột "kỳ vọng" của các kiểm thử U5, U6 ở {c.B("units")}.')]
    rows = []
    for r in U:
        exp = r['expected'] if not isinstance(r['expected'], float) else X.num(r['expected'], 4)
        act = r['actual'] if not isinstance(r['actual'], float) else X.num(r['actual'], 4)
        if 'sai lệch' in str(act):
            act = f'sai lệch {X.sci(r["error"])}'
        elif str(act) == str(exp):
            act = 'trùng kỳ vọng'
        rows.append([r['test_id'], r['function'], vn_cell(r['input']), vn_cell(exp), vn_cell(act),
                     'Đạt' if r['pass'] else 'Không đạt'])
    npass = sum(1 for r in U if r['pass'])
    b += c.table('units', f'Kết quả kiểm thử đơn vị ({npass}/{len(U)} đạt).',
                 ['Mã', 'Hàm', 'Đầu vào', 'Kết quả mong đợi', 'Kết quả thực tế', 'Đạt?'], rows,
                 [1100, 1700, 1850, 2200, 1350, 600], sz=17, align=['center', 'left', 'left', 'left', 'left', 'center'])
    b.append(D.body(f'Cả {npass}/{len(U)} kiểm thử đều đạt. Các kiểm thử bao phủ từng thành phần của MOMP và hai thuật toán '
                    'so sánh: chuẩn hóa Z và từ chối đoạn phẳng (U1–U2), PAA kể cả trường hợp n không chia hết dsr (U3), '
                    'tăng mẫu (U4), ví dụ tính tay cho cả ba thuật toán và brute force (U5), distance profile của MASS '
                    '(U6), KTIP so với định nghĩa (U7), công thức lbMP (U8), MP đầy đủ của MPX, STOMP, STAMP so với brute '
                    'force (U9–U11, sai lệch cỡ 10⁻¹¹ đến 10⁻¹³), vùng loại trừ (U12), tinh chỉnh bsf (U13) và cắt tỉa – '
                    'ghép nối (U14). Hai kiểm thử U13, U14 chạy đúng mã của hàm cục bộ trong momp_v9_ui.m nhờ một hàm tách '
                    'nguyên văn hàm cục bộ ra file riêng (extract_local_functions.m).'))

    # ---- 4.5.2 ----
    V = X.rows('test_lbmp.csv')
    S = X.rows('test_lbmp_star.csv')
    b.append(D.heading3('4.5.2. Kiểm chứng tính chất cận dưới của lbMP.'))
    b.append(D.body('Tính đúng của MOMP dựa trên một điều kiện: lbMP(i) ≤ MP(i) tại mọi vị trí i, nếu không thì bước cắt '
                    'tỉa có thể loại nhầm motif thật. Nhóm kiểm chứng điều kiện này bằng script test_lbmp.m: với mỗi chuỗi, '
                    'lbMP được tính trên toàn chuỗi (chưa cắt tỉa) ở mọi mức dsr từ 64 tới 2 bằng đúng các dòng mã của '
                    'momp_v9_ui (hàm lbmp_full_level), rồi so với MP chính xác. Phép kiểm này ứng với vòng đầu của MOMP; '
                    'từ vòng thứ hai lbMP được tính trên chuỗi đã cắt tỉa và ghép nối, phần này chỉ được kiểm gián tiếp qua '
                    'kết quả cuối (mọi lần chạy MOMP trùng cặp với Brute Force, mục 4.5.3 và 5.2.1). Song song, nhóm đo cả '
                    'AMP (chưa trừ KTIP) '
                    f'để đối chiếu với Hình 37. {c.H("lbmp")} là kết quả trên random walk seed 1, n = 2^{{14}}, m = 1024.'))
    b += c.figure('lbmp', 'ch4_lbmp_check.png',
                  'So sánh với MP chính xác: (a) AMP 16-to-1 vượt MP ở một phần vị trí; (b) lbMP ở các mức dsr luôn nằm dưới MP.')
    a16 = X.one(V, seed=1, m=1024, dsr=16)['amp_violation_rate']
    b.append(D.body(f'Hình 37 ở Chương 3 cho thấy AMP vượt MP ở 44,7% vị trí; trên chuỗi của nhóm, hình (a) '
                    f'cho thấy AMP 16-to-1 vượt MP ở {X.pct(a16)} vị trí (các điểm đỏ). Tỷ lệ thấp hơn nhưng khác 0, nên AMP '
                    'vẫn không phải cận dưới. Sau khi trừ phần bù KTIP, lbMP ở hình (b) '
                    'nằm dưới MP ở mọi vị trí; càng giảm dsr, lbMP càng sát MP. Chú ý ở dsr lớn lbMP âm gần như khắp nơi '
                    '(được chốt về 0 khi vẽ): cận dưới đúng nhưng vô dụng cho cắt tỉa. '
                    f'{c.B("lbmp")} tổng hợp trên ba seed random walk với hai giá trị m.'))
    rows = []
    for m in (256, 1024):
        for dd in (64, 32, 16, 8, 4, 2):
            s = [r for r in V if r['m'] == m and r['dsr'] == dd]
            amp = sum(r['amp_violation_rate'] for r in s) / len(s)
            lbv = max(r['lbmp_violation_rate'] for r in s)
            mx = max(r['lbmp_max_violation'] for r in s)
            tlb = sum(r['tlb'] for r in s) / len(s)
            rows.append([X.integer(m), f'{dd}-to-1', X.pct(amp, 2), X.pct(lbv, 2), X.num(mx, 2), X.num(tlb, 3)])
    b += c.table('lbmp', 'Tỷ lệ vị trí vi phạm và độ chặt TLB của lbMP theo dsr (random walk, n = 2^{14}, 3 seed; AMP > MP và TLB '
                 'lấy trung bình, hai cột của lbMP lấy giá trị lớn nhất).',
                 ['m', 'Mức dsr', 'AMP > MP', 'lbMP > MP', 'max(lbMP − MP)', 'TLB'], rows,
                 [900, 1300, 1500, 1500, 1800, 1300])
    b.append(D.body('Tỷ lệ vị trí vi phạm của lbMP bằng 0 ở mọi mức, và chênh lệch lớn nhất lbMP − MP luôn âm. TLB tăng '
                    'đều khi dsr giảm, đúng quan hệ đánh đổi giữa chi phí và độ chặt ở mục 2.3.6. Với m = 256, lbMP ở các '
                    'mức dsr ≥ 8 có TLB gần như bằng 0 (không quá 0,001): đoạn con trên chuỗi giảm mẫu chỉ còn 256/dsr ≤ 32 điểm, KTIP lớn, và cận '
                    'dưới âm ở mọi nơi. Đây là nguyên nhân trực tiếp của hạn chế "m nhỏ" ở mục 3.4.6 (phần b), sẽ được đo ở mục '
                    f'5.4. Vì lbMP dùng KTIP nhỏ nhất (mục 4.4.3) nên nhóm kiểm tra thêm trên 11 bộ dữ liệu thực tế ★ '
                    f'(đoạn đầu 2^{{15}} mẫu, m = 512), kết quả ở {c.B("lbmpstar")}.'))
    rows = []
    for key in ['EOG', 'PENGUIN', 'CINC', 'EOG50', 'WIND', 'STATOR', 'INSECT', 'RESP', 'ELEC', 'MITDB100', 'LTDB14046']:
        s = [r for r in S if r['dataset'] == key]
        r2 = [r for r in s if r['dsr'] == 2][0]
        rows.append([key, X.pct(max(r['amp_violation_rate'] for r in s), 1), X.pct(max(r['lbmp_violation_rate'] for r in s), 2),
                     X.num(max(r['lbmp_max_violation'] for r in s), 3), X.num(r2['tlb'], 3)])
    b += c.table('lbmpstar', 'Kiểm chứng lbMP trên dữ liệu thực tế ★ (n = 2^{15}, m = 512, mọi mức dsr 64…2).',
                 ['Bộ dữ liệu', 'AMP > MP (lớn nhất)', 'lbMP > MP', 'max(lbMP − MP)', 'TLB ở 2-to-1'], rows,
                 [1700, 1900, 1500, 1800, 1700])
    worst = max(S, key=lambda r: r['lbmp_max_violation'])
    ampw = max(S, key=lambda r: r['amp_violation_rate'])
    b.append(D.body(f'Trên dữ liệu thực tế, AMP vượt MP ở tới {X.pct(ampw["amp_violation_rate"])} vị trí (bộ {ampw["dataset"]}, '
                    f'{ampw["dsr"]}-to-1), cao hơn cả Hình 37, nhưng lbMP vẫn không vi phạm ở vị trí nào. Khoảng cách gần nhất '
                    f'giữa hai đường là {X.num(-worst["lbmp_max_violation"], 3)} (bộ {worst["dataset"]}, {worst["dsr"]}-to-1), '
                    'tức lbMP nằm sát nhưng vẫn dưới MP. Kết quả này là bằng chứng thực nghiệm trên dữ liệu đã thử, không '
                    'phải chứng minh tổng quát; nó cùng với kiểm thử ở mục 4.5.3 là cơ sở để nhóm dùng MOMP như một thuật '
                    'toán chính xác trong Chương 5. TLB ở mức 2-to-1 thay đổi mạnh theo dữ liệu (từ gần 0 trên ELEC tới '
                    'trên 0,9 trên RESP) và đã gợi ý trước mức độ cắt tỉa của MOMP trên từng bộ.'))

    # ---- 4.5.3 ----
    C = X.rows('test_correctness.csv')
    alg = [r for r in C if r['algorithm'] != 'brute_force']
    b.append(D.heading3('4.5.3. Kiểm chứng tính chính xác của kết quả motif.'))
    nrw = len({(r['seed'], r['n'], r['m']) for r in C if r['dataset'] == 'RW'})
    b.append(D.body(f'Script test_correctness.m chạy brute force (đáp án theo định nghĩa, hàm brute_force_motif chuẩn hóa '
                    f'từng đoạn và dùng ma trận Gram, không dùng FFT hay công thức cập nhật nào), STAMP, STOMP, MOMP và '
                    f'MPX trên: {nrw} chuỗi random walk (10 seed × n ∈ {{4.096; 8.192}} × m ∈ {{128; 256}}), 5 chuỗi cấy '
                    'sẵn motif (PLANT: hai bản sao của cùng một hình dạng, bản thứ hai lệch mức và gấp 3 lần biên độ, '
                    'cộng nhiễu 0,01), một sóng sin và một chuỗi nhiễu thuần. Tiêu chí đạt của bộ thử ngắn này là '
                    '|d_{thuật toán} − d_{brute force}| < 10⁻⁶; nhóm đếm thêm số lần trả về đúng cặp (i, j) – tiêu chí chính '
                    f'của Chương 4–5. Kết quả ở {c.B("correct")}.'))
    groups = [('RW', 'Random walk'), ('PLANT', 'Cấy motif (PLANT)'), ('SINE', 'Sóng sin (SINE)'), ('NOISE', 'Nhiễu (NOISE)')]
    rows = []
    for g, lab in groups:
        row = [lab, X.integer(len({(r['seed'], r['n'], r['m']) for r in C if r['dataset'] == g}))]
        for a in ['stamp', 'stomp', 'momp_v9', 'mpx_full']:
            s = [r for r in alg if r['dataset'] == g and r['algorithm'] == a]
            row.append(f'{sum(1 for r in s if r["pass"])}/{len(s)}')
        rows.append(row)
    row = ['Sai số số học lớn nhất*', '']
    for a in ['stamp', 'stomp', 'momp_v9', 'mpx_full']:
        e = max(r['internal_vs_recomputed'] for r in alg if r['algorithm'] == a)
        row.append(X.sci(e))
    rows.append(row)
    b += c.table('correct', 'Đối chiếu kết quả motif với brute force (số chuỗi đạt / số chuỗi).',
                 ['Dữ liệu', 'Số chuỗi', 'STAMP', 'STOMP', 'MOMP', 'MPX'], rows, [2400, 1100, 1300, 1300, 1300, 1300])
    pl = [r for r in C if r['dataset'] == 'PLANT' and r['algorithm'] == 'brute_force']
    hit = sum(1 for r in pl if r['motif_i'] == r['plant_i'] and r['motif_j'] == r['plant_j'])
    same = sum(1 for r in alg if r['same_pair'])
    b.append(D.body(f'(*) Chênh lệch giữa khoảng cách do thuật toán tự tính và khoảng cách tính lại trên hai đoạn gốc. '
                    f'Mọi thuật toán đạt ở mọi chuỗi; hơn nữa cả {same}/{len(alg)} lần chạy trả về đúng cặp (i, j) của '
                    f'brute force. Trên dữ liệu PLANT, đáp án trùng vị trí cấy ở {hit}/{len(pl)} chuỗi, nghĩa là các thuật '
                    'toán tìm đúng cặp mà nhóm biết trước, kể cả khi bản thứ hai lệch mức và khác biên độ – minh chứng '
                    'cho tác dụng của chuẩn hóa Z.', indent=True))
    b.append(D.body('Về sai số số học (mục 3.1.8), dòng cuối của bảng cho thấy STOMP có sai số lớn nhất (cỡ 10⁻⁹) vì '
                    'tính độ lệch chuẩn bằng hiệu hai tổng tích lũy và tích lũy sai số qua phép truy hồi dài; STAMP cỡ '
                    '10⁻¹⁰; MPX và MOMP cỡ 10⁻¹¹ – 10⁻¹² nhờ trung bình trượt có bù sai số. Mọi sai số đều nhỏ hơn ngưỡng '
                    '10⁻⁶ hàng trăm lần. '
                    'Trường hợp có nhiều cặp cùng khoảng cách (đồng hạng) về nguyên tắc có thể khiến các thuật toán trả về '
                    'các cặp khác nhau với cùng khoảng cách; vì vậy bộ thử ngắn dùng ngưỡng khoảng cách, còn ở thực nghiệm '
                    'các cặp đồng hạng được Brute Force liệt kê và tính là TIE (mục 5.1.4). Sóng sin là dữ liệu dễ xảy ra '
                    'đồng hạng nhất, nhưng ở đây cả năm cách tính vẫn trả về cùng một cặp.'))
    b += grid_check(c)
    return b


def grid_check(c):
    """Đối chiếu Top-1 với Brute Force trên lưới chung (summary_exp14_grid.csv) – vai trò kiểm chứng của Chương 4."""
    from content_ch4_mass import grid, grid_axes
    G = grid()
    ns, ms = grid_axes(G)
    order = [('momp_v9', 'MOMP v9'), ('mpx_full', 'MPX'), ('stamp', 'STAMP · MASS V1'), ('mass_v2', 'STAMP · MASS V2'),
             ('mass_v3', 'STAMP · MASS V3'), ('mass_v4', 'STAMP · MASS V4'), ('stomp', 'STOMP')]
    rows, tot, okt = [], 0, 0
    for a, lab in order:
        rs = [r for k, r in G.items() if k[3] == a]
        runs = sum(r['runs'] for r in rs)
        ok = sum(r['match'] + r['tie'] for r in rs)
        tot += runs
        okt += ok
        rows.append([lab, X.integer(len(rs)), X.integer(runs), X.integer(ok), X.integer(runs - ok)])
    b = [D.body('Bộ thử trên dùng chuỗi ngắn (n ≤ 8.192). Ở quy mô của thực nghiệm, nhóm đối chiếu mọi lần chạy trên lưới chung '
                f'(mục 4.3: RW và EOG50, n ∈ {{{"; ".join(X.pow2(n) for n in ns)}}}, m ∈ {{{"; ".join(X.integer(m) for m in ms)}}}) '
                f'với Brute Force (mục 4.3.4); kết quả ở {c.B("gridcheck")}. Cột "Khớp" đếm số lần chạy trả về đúng cặp {{i, j}} '
                'của Brute Force (hoặc một cặp đồng hạng).')]
    b += c.table('gridcheck', 'Đối chiếu cặp motif Top-1 với Brute Force trên lưới chung, theo thuật toán.',
                 ['Thuật toán', 'Số cấu hình', 'Số lần chạy', 'Khớp', 'Không khớp'],
                 rows, [2900, 1500, 1500, 1500, 1600], sz=19)
    b.append(D.body(X.claim(okt == tot, f'Cả {okt}/{tot} lần chạy của bảy thuật toán trả về đúng cặp Top-1 của Brute Force. ') +
                    'Như vậy MOMP và các thuật toán so sánh là chính xác ở cả hai quy mô: chuỗi ngắn có đáp án biết trước và '
                    'chuỗi dài của thực nghiệm. Thời gian của các thuật toán trên cùng lưới này được so sánh ở mục 4.3.2, '
                    '4.3.3 (các thuật toán nền tảng so với Brute Force) và mục 5.2 (so sánh tổng hợp, có MOMP).'))
    return b


def vn_cell(text):
    """Ô bảng kiểm thử: rút gọn dãy số nguyên liên tiếp (3 4 5 … 16 thành 3…16) và đổi dấu chấm thập phân sang dấu phẩy."""
    import re
    t = str(text)

    def runs(m):
        toks = m.group(1).split()
        if not all(re.fullmatch(r'-?\d+', x) for x in toks) or len(toks) < 6:
            return m.group(0)
        v = [int(x) for x in toks]
        out, a = [], 0
        while a < len(v):
            b = a
            while b + 1 < len(v) and v[b + 1] == v[b] + 1:
                b += 1
            out.append(f'{v[a]}…{v[b]}' if b - a >= 3 else ' '.join(map(str, v[a:b + 1])))
            a = b + 1
        return '[' + ' '.join(out) + ']'
    t = re.sub(r'\[([^\]]*)\]', runs, t)
    t = re.sub(r'\((\d+),(\d+)\)', r'(\1, \2)', t)
    t = re.sub(r'(?<![\d])\.(\d)', r'0,\1', t)
    t = re.sub(r'(\d)\.(\d)', r'\1,\2', t)
    return t


# =====================================================================
def sec46(c):
    R = X.rows('illus_rounds.csv')
    r = [x for x in R if x['dataset'] == 'EOG50']
    n = r[0]['samples_in']
    E = X.rows('test_trace_equivalence.csv')
    neq = sum(1 for x in E if x['equivalent'])
    b = [D.heading2('4.6. Minh họa quá trình thực thi MOMP.'),
         D.body('Mục 3.4.3 đã minh họa nguyên lý của MOMP với dsr khởi đầu m/32 như bài báo. Mục này vẽ lại quá trình thực '
                'thi từ chính chương trình của nhóm (mã v9, dsr khởi đầu 64) trên một chuỗi thực tế, dùng bản ghi vết '
                'momp_v9_trace.m. Bản này là bản sao của momp_v9_ui.m '
                'chỉ thêm các dòng lưu lbMP, bsf và vùng sống sót ở mỗi vòng; kiểm tra tương đương '
                f'(test_trace_equivalence.m) cho cùng cặp, cùng khoảng cách và cùng lịch sử từng vòng ở {neq}/{len(E)} '
                'chuỗi thử.'),
         D.body(f'Nhóm chọn đoạn đầu n = {X.integer(n)} mẫu của bộ ★ EOG one hour 50 Hz (dữ liệu thực nghiệm đi kèm bài báo MOMP '
                f'[25]), m = 512. {c.H("illus_series")} là chuỗi và cặp motif MOMP tìm được.')]
    b += c.figure('illus_series', 'ch4_illus_series.png',
                  'Chuỗi EOG50 (n = 65.536) và cặp motif Top-1 do MOMP tìm được: (a) vị trí trên chuỗi; (b) hai đoạn sau chuẩn hóa Z.')
    P = X.one(X.rows('illus_pairs.csv'), dataset='EOG50')
    same = 'trùng' if P['abs_diff_vs_mpx'] < 1e-6 else 'khác'
    b.append(D.body(f'Cặp motif bắt đầu tại vị trí {X.integer(P["motif_i"])} và {X.integer(P["motif_j"])}, cách nhau '
                    f'{X.integer(P["gap"])} mẫu, khoảng cách {X.num(P["motif_dist"], 4)}. Hai đoạn ở hai thời điểm khác nhau '
                    'nhưng sau chuẩn hóa Z gần như chồng khít, đúng ý nghĩa motif là một hình dạng được bảo tồn. Khoảng '
                    f'cách này {same} với giá trị nhỏ nhất của MP do MPX tính trên toàn chuỗi (chênh lệch '
                    f'{X.sci(P["abs_diff_vs_mpx"])}). '
                    f'{c.H("illus_rounds")} cho thấy từng vòng của MOMP theo cách trình bày của Hình 41.'))
    b += c.figure('illus_rounds', 'ch4_illus_rounds.png',
                  'Từng vòng của MOMP trên chuỗi EOG50: lbMP (xanh), MP chính xác (xám), bsf (đỏ), vùng bị cắt tỉa ở vòng đó (hồng) và ở các vòng trước (xám nhạt).',
                  width_cm=13.0)   # hình cao: 13 cm để hình và chú thích nằm cùng một trang
    rows = []
    for x in r:
        rows.append([f'{x["dsr"]}-to-1' if x['dsr'] > 1 else '1-to-1 (chính xác)', X.integer(x['samples_in']),
                     X.pct(x['fraction_pruned_before'], 1), X.num(x['bsf_after_refine'], 4),
                     X.integer(x['targets']) if x['dsr'] > 1 else '–', X.num(x['seconds'], 2)])
    b.append(D.body(f'{c.B("rounds")} ghi lại số liệu của từng vòng.'))
    b += c.table('rounds', 'Số mẫu đầu vào, tỷ lệ đã cắt tỉa và bsf ở từng vòng của MOMP (EOG50, n = 65.536, m = 512).',
                 ['Mức', 'Số mẫu vào vòng', 'Đã cắt trước vòng', 'bsf sau tinh chỉnh', 'Vị trí giữ lại', 'Thời điểm (s)'],
                 rows, [1700, 1400, 1450, 1500, 1350, 1300])
    first_prune = next(x for x in r if x['targets'] < (x['samples_in'] - 512 + 1) * 0.95)
    fin = r[-1]
    b.append(D.body(f'Ba quan sát rút ra từ hình và bảng. Thứ nhất, ở các mức thô (64, 32, 16) lbMP gần như bằng 0 khắp nơi '
                    f'nên không cắt được vị trí nào. Tuy vậy các mức thô vẫn có ích: tinh chỉnh bsf quanh cặp ứng viên ở '
                    f'các mức {r[0]["dsr"]} → {r[3]["dsr"]} kéo bsf từ {X.num(r[0]["bsf_after_refine"], 2)} xuống '
                    f'{X.num(r[3]["bsf_after_refine"], 2)} (giá trị cuối đạt ở mức {r[3]["dsr"]}-to-1) chỉ trong khoảng '
                    f'{X.num(r[3]["seconds"], 1)} giây, và giá trị này đã là khoảng cách của motif cuối cùng. '
                    f'Thứ hai, cắt tỉa bắt đầu có hiệu quả từ mức {first_prune["dsr"]}-to-1, khi lbMP đủ chặt để vượt bsf; ở '
                    f'mức này chỉ còn {X.integer(first_prune["targets"])} vị trí được giữ. Thứ ba, khi vào bước chính xác chỉ còn '
                    f'{X.integer(fin["samples_in"])}/{X.integer(n)} mẫu, tức tỷ lệ cắt tỉa tại mức 2-to-1 là '
                    f'{X.pct(fin["fraction_pruned_before"])}. Theo mô hình chi phí ở mục 3.4.6, bước MP chính xác chỉ còn '
                    f'khoảng {X.pct((1 - fin["fraction_pruned_before"]) ** 2)} chi phí so với tính MP trên toàn chuỗi. '
                    f'Tuy vậy các mức thô chiếm {X.pct(r[-2]["seconds"] / fin["seconds"], 0)} thời gian chạy '
                    f'({X.num(r[-2]["seconds"], 2)}/{X.num(fin["seconds"], 2)} giây), nên tổng thời gian không giảm theo tỷ '
                    'lệ đó (mục 5.6). '
                    'Thời điểm bsf đạt giá trị cuối sớm hơn nhiều so với lúc thuật toán kết thúc chính là tính anytime của '
                    'MOMP, được đo kỹ ở mục 5.7.'))
    return b


# =====================================================================
def sec47(c):
    import content_ch4_ui
    return content_ch4_ui.build(c)


def sec48(c):
    return [D.heading2('4.8. Tiểu kết chương 4.'),
            D.body('Chương 4 đã trình bày chương trình MATLAB thực hiện MOMP và các thuật toán Matrix Profile nền tảng – '
                   'MASS, STAMP, STOMP – cùng Brute Force làm chuẩn đối chiếu. Nhóm sử dụng mã nguồn công khai của các tác giả '
                   'và xây dựng lớp tích hợp với hợp đồng dữ liệu chung: cùng bước chuẩn bị dữ liệu, cùng chuẩn hóa Z, cùng '
                   'vùng loại trừ |i − j| > ⌊m/2⌋ và cùng cách tính lại khoảng cách kết quả. Khảo sát mã cho thấy STAMP gốc '
                   'dùng MASS V1 dạng đệm 2n (fastfindNN), bước MP chính xác của MOMP dùng MPX, và dsr khởi đầu của mã v9 là '
                   '64 chứ không phải m/32.'),
            D.body('Brute Force tính mọi cặp đoạn con theo đúng định nghĩa bằng phép nhân ma trận theo khối, kiểm chứng lại '
                   'trực tiếp các cặp sát giá trị nhỏ nhất và liệt kê cặp đồng hạng; nó độc lập với mọi thuật toán được '
                   'đánh giá, cho cùng kết quả với một bản cài đặt lại theo cùng phương pháp, và trùng cặp với các thuật '
                   'toán dùng FFT hoặc truy hồi (STAMP, STOMP, MPX). Trên lưới chung của Chương 4–5, bốn '
                   'phiên bản MASS cho cùng láng giềng gần nhất với cách tính theo định nghĩa; STAMP với MASS V1–V4, STOMP, '
                   'MPX và MOMP đều trả về đúng cặp Top-1 của Brute Force. Về thời gian, thay MASS chỉ đổi hằng số của STAMP '
                   '(với kích thước khối k đã chọn, MASS V2 nhanh nhất, MASS V4 chậm nhất); nhờ phép nhân ma trận của thư '
                   'viện BLAS, Brute Force nhanh hơn '
                   'mọi bản STAMP trên lưới đã đo, nhanh hơn STOMP ở m nhỏ và chậm hơn ở m lớn, đổi lại cần bộ nhớ tỷ lệ với '
                   'm·n.'),
            D.body('Phần bài báo lược bỏ – cắt tỉa và ghép nối các đoạn sống sót – được nhóm cài đặt bằng mảng chỉ số gốc, '
                   'mở lề, hợp nhất vùng chồng lấn, tịnh tiến mức và loại cửa sổ vắt qua chỗ nối ở bước chính xác. Tinh '
                   'chỉnh bsf được làm trực tiếp trên chuỗi gốc để bsf luôn là khoảng cách của một cặp thật. Kiểm thử cho '
                   'thấy chương trình đúng ở cả ba mức: các hàm thành phần khớp với ví dụ tính tay và với định nghĩa; lbMP '
                   'không vượt MP ở bất kỳ vị trí nào trên dữ liệu tổng hợp lẫn 11 bộ dữ liệu thực tế, trong khi AMP vượt MP ở '
                   'nhiều vị trí; mọi thuật toán trả về đúng cặp của Brute Force trên mọi chuỗi thử. Minh họa trên ví dụ xuyên '
                   'suốt EOG50 cho thấy rõ cơ chế của MOMP: các mức thô chủ yếu giúp hạ nhanh bsf, các mức mịn thực hiện phần '
                   'lớn việc cắt tỉa.'),
            D.body('Chương trình minh họa MOMP Lab chạy đúng các hàm của thực nghiệm; chế độ Batch luôn chạy Brute Force '
                   'trước và đối chiếu từng thuật toán với nó. Chế độ streaming có bộ máy cập nhật gia tăng chính xác với chi '
                   'phí O(N) mỗi mẫu thay vì tính lại cả tiền tố, và chế độ cửa sổ trượt giữ W mẫu gần nhất với chi phí O(W) '
                   'mỗi mẫu và bộ nhớ cố định. Bước MPX của MOMP có thêm bản chạy trên GPU để tham khảo. Với chương trình đã '
                   'được kiểm chứng này, Chương 5 so sánh tổng hợp các thuật toán và phân tích sâu MOMP.'),
            ]
