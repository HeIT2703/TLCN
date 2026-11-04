function info=algorithmInfo(id)
%ALGORITHMINFO Version-specific teaching content, independent of run results.
catalog=motifdemo.catalog();entry=catalog([catalog.id]==string(id));
if isempty(entry),error('motifdemo:Unavailable','Không có thông tin bản mã %s.',string(id));end
info=struct('id',entry.id,'title',entry.family+" · "+entry.version, ...
    'author',entry.author,'source',entry.source,'sourceFile',entry.file, ...
    'paperUrl',"",'summary',"",'steps',strings(0,1),'differences',strings(0,1), ...
    'parameters',strings(0,1),'limitations',strings(0,1),'integration',strings(0,1), ...
    'preparation',"",'schedule',"",'refinement',"",'joins',"");
contract=["Bài toán: self-join một chuỗi, độ dài motif m cho trước; tìm cặp có khoảng cách z-normalized Euclidean nhỏ nhất."; ...
    "m là số nguyên từ 4 đến floor(n/2). Hai vị trí bắt đầu phải cách nhau hơn floor(m/2)."; ...
    "Dữ liệu phải hữu hạn; cửa sổ hằng bị loại. Chuẩn hóa từng cửa sổ bằng độ lệch chuẩn population std(x,1)."];
info.parameters=contract;
info.integration=["Đây là bản tích hợp của dự án, có ghi rõ nguồn tác giả; runtime đo bản tích hợp này."; ...
    "Chỉ số trả về trỏ về input gốc. Khoảng cách cuối được tính lại trực tiếp trên hai đoạn đã tìm được."; ...
    "Kiểm tra lại khoảng cách của một cặp xác nhận khoảng cách đó; kiểm thử với vét cạn đánh giá thêm việc tìm đúng cặp tối ưu trên các trường hợp thử."];
switch string(entry.family)
    case "MOMP"
        info.paperUrl="https://doi.org/10.1109/ICKG63256.2024.00049";
        info.preparation="Tính KTIP trên chuỗi gốc để hiệu chỉnh cận dưới qua các mức giảm.";
        info.refinement="Tìm trong lân cận hai ứng viên trên chuỗi gốc, mở rộng về cả hai phía; chỉ xét cặp hợp lệ để tạo khoảng cách tốt nhất hiện có (BSF).";
        info.joins="Các vùng giữ lại được nối và dịch mức như cat_T; cửa sổ đi qua ranh giới nối bị loại ở bước cuối.";
        switch string(id)
            case "momp_v2"
                info.summary="MOMP v2: cận dưới từ KTIP, BSF ban đầu vô cùng và refinement tiến về phía trước.";
                info.schedule="Nguồn yêu cầu dd=m/16. Bản tích hợp chọn ước lũy thừa hai của m không vượt mức này; dd tối thiểu bằng 1.";
                info.refinement="Giữ cách lấy vùng refinement của v2: từ mỗi start ứng viên tiến về phía trước tối đa dd-1 vị trí. Khoảng cách được tính trên chuỗi gốc.";
                info.joins="Nối các vùng giữ lại bằng giá trị gốc, không dịch mức; giữ ánh xạ chỉ số và loại cửa sổ qua ranh giới ở bước cuối.";
                info.differences=["Khởi tạo BSF bằng vô cùng; không lấy cặp ngẫu nhiên ban đầu."; ...
                    "Tính trước KTIP v1. compLB dùng vector hiệu chỉnh KTIP của cohort khác để xây lower bound."; ...
                    "Refinement tiến về phía trước; lịch giảm khác v3 và v9. Không trả điểm hội tụ kiểu v4-v6."];
            case "momp_v3"
                info.summary="MOMP v3: lịch giảm dyadic/64 và refinement mở rộng hai phía, BSF ban đầu vô cùng.";
                info.schedule="Nguồn yêu cầu dd=2^floor(log2(m))/64. Bản tích hợp chọn ước lũy thừa hai hợp lệ không vượt mức yêu cầu, tối thiểu bằng 1.";
                info.joins="Nối các vùng giữ lại bằng giá trị gốc, không dịch mức; loại các cửa sổ qua ranh giới ở bước cuối.";
                info.differences=["Giữ khởi tạo BSF vô cùng và KTIP v1 như v2."; ...
                    "Vùng refinement mở về bên trái và bên phải start ứng viên, khác vùng tiến về phía trước của v2."; ...
                    "Lịch downsampling /64 và các phép floor trong nguồn khác v2; cận dưới vẫn theo hướng compLB."];
            case "momp_v4"
                info.summary="MOMP v4: BSF từ cặp ngẫu nhiên, ghi hội tụ; các vùng giữ lại chưa dịch mức.";
                info.schedule="Nguồn yêu cầu dd=2^floor(log2(m))/16 khi m<512, ngược lại chia 32. Bản tích hợp chọn ước lũy thừa hai hợp lệ, tối thiểu 1.";
                info.preparation=info.preparation+" Lấy một cặp ngẫu nhiên hợp lệ theo Seed để khởi tạo BSF hữu hạn.";
                info.joins="Nối các vùng giữ lại bằng giá trị gốc, không dịch mức như v5; loại cửa sổ qua ranh giới ở bước cuối.";
                info.differences=["BSF ban đầu là khoảng cách của một cặp ngẫu nhiên hợp lệ, thay cho vô cùng ở v2/v3."; ...
                    "Dùng phép trừ KTIP vô hướng khi xây cận dưới; có lịch sử để tính điểm hội tụ."; ...
                    "Nguồn khai báo thêm scores và lbmp. Kết quả UI lưu scores cùng lịch sử ở detail; lower bound dùng nội bộ để cắt tỉa."];
            case "momp_v5"
                info.summary="MOMP v5: giữ BSF ngẫu nhiên và hội tụ, thêm dịch mức khi ghép vùng sau cắt tỉa.";
                info.schedule="Nguồn yêu cầu dd=2^floor(log2(m))/16 khi m<512, ngược lại chia 128. Bản tích hợp chọn ước lũy thừa hai hợp lệ, tối thiểu 1.";
                info.preparation=info.preparation+" Lấy một cặp ngẫu nhiên hợp lệ theo Seed để khởi tạo BSF hữu hạn.";
                info.differences=["cat_T dịch toàn bộ vùng sau để giá trị đầu nối với giá trị cuối của vùng trước."; ...
                    "Dịch một vùng bằng hằng số giữ khoảng cách z-normalized của các cửa sổ nằm trọn trong vùng đó."; ...
                    "Lịch giảm khi m>=512 đổi từ /32 của v4 sang /128. Vẫn dùng KTIP v1 và lưu điểm hội tụ."];
            case "momp_v6"
                info.summary="MOMP v6: dùng KTIP v2 và cơ chế cân đối bộ nhớ với thời gian; UI giữ mặc định tính trước.";
                info.schedule="Nguồn dùng lịch /16 khi m<512, /128 khi m>=512 như v5; bản tích hợp chọn ước lũy thừa hai hợp lệ, tối thiểu 1.";
                info.preparation="Dùng ktip_v2 thay ktip_v1. UI giữ mặc định memory_efficient=0: tính trước các cột KTIP. Lấy cặp ngẫu nhiên hợp lệ theo Seed để khởi tạo BSF.";
                info.differences=["Nguồn có memory_efficient=1 để tính KTIP theo mức đang cần; chế độ này chưa là lựa chọn riêng trên UI."; ...
                    "Mặc định nguồn và lựa chọn v6 hiện tại là memory_efficient=0, tính trước các mức KTIP."; ...
                    "Giữ lịch giảm và cách dịch mức khi nối vùng của v5; không suy ra v6 luôn nhanh hơn hoặc dùng ít bộ nhớ hơn khi chưa đo."];
                info.parameters(end+1)="v6 trên UI: memory_efficient=0; Seed điều khiển cặp khởi tạo.";
            case "momp_v9"
                info.summary="MOMP v9: bản chính theo README tác giả, BSF ban đầu vô cùng và mức giảm tối đa 64.";
                info.schedule="Nguồn đặt dd=64. Bản tích hợp dùng ước lũy thừa hai của m, không vượt 64 hoặc m/2; tối thiểu bằng 1.";
                info.differences=["README của tác giả hướng dẫn sử dụng momp_v9; UI chọn bản này mặc định."; ...
                    "Khởi tạo BSF vô cùng; điều kiện giữ vùng được viết dưới dạng lower_bound<=BSF."; ...
                    "Nguồn xử lý mức đầy đủ trong vòng lặp; bản tích hợp thực hiện bước MPX cuối trên các cửa sổ gốc còn hợp lệ."];
            case "momp_score"
                info.summary="MOMP v9_score: bản bổ sung cho nghiên cứu anytime, có BSF ban đầu hữu hạn và mức giảm tối đa 512.";
                info.schedule="Nguồn đặt dd=512. Bản tích hợp dùng ước lũy thừa hai của m, không vượt 512 hoặc m/2; tối thiểu bằng 1.";
                info.preparation=info.preparation+" Bản tích hợp lấy hai cửa sổ hợp lệ ở hai đầu để tạo BSF hữu hạn.";
                info.differences=["Header nguồn gắn bản này với Section VI.E: MOMP as an Anytime Algorithm."; ...
                    "Nguồn khởi tạo cặp ngẫu nhiên và trả scores. Adapter hiện tại khởi tạo bằng cặp hợp lệ ở hai đầu và trả lịch sử BSF/thời gian."; ...
                    "Khác v9 ở cả khởi tạo và mức downsampling; thời gian khác nhau không chỉ do ghi lịch sử."];
            otherwise
                error('motifdemo:Unavailable','Bản MOMP này chưa có giải thích thực thi.');
        end
        info.steps=["1. Chuẩn bị: "+info.preparation; ...
            "2. Giảm độ phân giải: "+info.schedule+" Sau mỗi vòng, dd giảm một nửa."; ...
            "3. Tính profile trên chuỗi PAA bằng MPX để lấy cặp ứng viên; khoảng cách thô chưa là kết quả cuối."; ...
            "4. Refinement: "+info.refinement; ...
            "5. Tính lower bound từ profile thô và KTIP. Cắt vùng có cận dưới lớn hơn BSF. "+info.joins; ...
            "6. Khi dd=1, tính MPX trên các cửa sổ còn hợp lệ. Có thể kết thúc sớm nếu cận dưới đã loại toàn bộ vùng còn xét."];
        info.integration=[info.integration; ...
            "Lịch giảm được điều chỉnh về ước lũy thừa hai của m. m lẻ dùng dd=1 và đi thẳng vào bước đầy đủ."; ...
            "Refinement chỉ xét cửa sổ gốc hợp lệ; thống nhất exclusion, xử lý cửa sổ hằng, đệm biên và ánh xạ chỉ số."; ...
            "Các bản v2-v6 dùng chung phần bảo vệ dữ liệu, nhưng giữ các nhánh xử lý riêng theo nguồn; chi tiết tại ui/INTEGRATIONS.md."];
        info.limitations=["Hiệu năng phụ thuộc dữ liệu, m, mức cắt tỉa và Seed ở những bản khởi tạo ngẫu nhiên. Không có xếp hạng nhanh nhất cho mọi dữ liệu."; ...
            "Điểm hội tụ dùng để phân tích thí nghiệm; không phải xác suất đúng. Lịch sử đo được lấy mẫu, không ghi mọi phép tính nội bộ."; ...
            "Streaming của ứng dụng tính lại trên từng prefix đã nhận; kết quả của một prefix không đại diện cho phần dữ liệu chưa nhận."];
        if string(id)=="momp_score"
            info.source="https://drive.google.com/file/d/1UBem7QR4tNqOOa8I4HFpXmW-mZq0Kq5V/view";
        else
            [~,name,ext]=fileparts(char(entry.file));
            info.source="https://github.com/maryam-shchgh/momp/blob/699300b25b6a13ce543c0fd88106f9c02a2ddc3a/"+name+ext;
        end
    case "STAMP"
        if startsWith(string(id),"mass_")
            kinds=["FFT","FFT theo khối","DCT theo khối"];index=str2double(extractAfter(string(id),"mass_v"))-1;
            info.summary=entry.version+": tính distance profile bằng "+kinds(index)+"; lớp exhaustive tìm cặp motif toàn cục.";
            info.steps=["1. Duyệt từng query hợp lệ.";"2. Tính distance profile bằng "+kinds(index)+"."; ...
                "3. Chỉ xét j>i+floor(m/2), bỏ cửa sổ hằng.";"4. Cập nhật cặp tốt nhất và kiểm tra lại khoảng cách trên dữ liệu gốc."];
            info.differences=["MASS là primitive query-vs-series; ứng dụng thêm vòng exhaustive self-join.";"MASS được tổ chức trong nhóm STAMP."];
            info.paperUrl="https://doi.org/10.1007/s10618-024-01005-2";
        else
            info.summary="STAMP self-join: duyệt query theo thứ tự ngẫu nhiên, dùng MASS/FFT để cập nhật Matrix Profile.";
            info.steps=["1. Tính trước FFT và thống kê cửa sổ.";"2. Chọn thứ tự query bằng Seed."; ...
                "3. Tính distance profile, áp dụng exclusion và cập nhật profile.";"4. Duyệt đủ query rồi chọn cặp có khoảng cách nhỏ nhất."];
            info.differences=["Lưu nearest neighbor cho từng cửa sổ; lấy motif từ min(profile).";"Bản Parfor hiện chỉ lưu nguồn, chưa bật chạy."];
            info.paperUrl="https://doi.org/10.1109/ICDM.2016.0179";
        end
        info.limitations="So sánh trên cùng dữ liệu, m, exclusion và điều kiện đo; không suy ra thứ hạng hiệu năng từ tên phiên bản.";
    case "STOMP"
        info.summary="STOMP dựa trên mSTAMP một chiều: khởi tạo tích vô hướng bằng FFT rồi cập nhật bằng truy hồi.";
        info.steps=["1. Tính mean và std population của cửa sổ.";"2. Khởi tạo hàng tích vô hướng bằng FFT."; ...
            "3. Tận dụng hàng trước để cập nhật tích vô hướng cho query tiếp theo.";"4. Tính khoảng cách, áp dụng exclusion và lưu nearest neighbor."; ...
            "5. Lấy cặp tốt nhất từ profile, kiểm tra lại khoảng cách."];
        info.differences=["Adapter rút mSTAMP đa chiều của tác giả về một chiều.";"Được ghi rõ là bản tích hợp dựa trên mSTAMP; nguồn parallel chưa bật."];
        info.paperUrl="https://doi.org/10.1109/ICDM.2016.0085";
        info.limitations="Đầu vào UI là một kênh tín hiệu; không thể hiện đầy đủ chức năng tìm motif đa chiều của mSTAMP nguồn.";
end
end
