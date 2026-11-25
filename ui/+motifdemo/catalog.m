function catalog = catalog()
%CATALOG Actual upstream names; integration changes are never upstream releases.
base=struct('id',"",'family',"",'version',"",'author',"",'source',"", ...
    'file',"",'enabled',true,'note',"",'default',false);
rows={
    "brute_force","BRUTEFORCE","Theo định nghĩa","Nhóm thực hiện (định nghĩa khoảng cách Euclid chuẩn hóa Z giữa hai đoạn con)","https://www.cs.ucr.edu/~eamonn/MatrixProfile.html","ui/integrations/BRUTEFORCE/brute_force_ui.m",true
    "momp_v2","MOMP","v2 · tích hợp","Maryam Shahcheraghi và cộng sự","https://github.com/maryam-shchgh/momp","src/MOMP/github_699300b/momp_v2.m",false
    "momp_v3","MOMP","v3 · tích hợp","Maryam Shahcheraghi và cộng sự","https://github.com/maryam-shchgh/momp","src/MOMP/github_699300b/momp_v3.m",false
    "momp_v4","MOMP","v4 · tích hợp","Maryam Shahcheraghi và cộng sự","https://github.com/maryam-shchgh/momp","src/MOMP/github_699300b/momp_v4.m",false
    "momp_v5","MOMP","v5 · tích hợp","Maryam Shahcheraghi và cộng sự","https://github.com/maryam-shchgh/momp","src/MOMP/github_699300b/momp_v5.m",false
    "momp_v6","MOMP","v6 · tích hợp","Maryam Shahcheraghi và cộng sự","https://github.com/maryam-shchgh/momp","src/MOMP/github_699300b/momp_v6.m",false
    "momp_v9","MOMP","v9 · tích hợp","Maryam Shahcheraghi và cộng sự","https://github.com/maryam-shchgh/momp","src/MOMP/momp_v9.m",true
    "momp_v9_gpu","MOMP","v9 · GPU","Maryam Shahcheraghi và cộng sự","https://github.com/maryam-shchgh/momp","src/MOMP/momp_v9.m",false
    "momp_score","MOMP","v9_score · tích hợp","Maryam Shahcheraghi và cộng sự","https://sites.google.com/view/momp2024","src/MOMP/momp_v9_score.m",false
    "stamp","STAMP","MASS V1 (fastfindNN) · tích hợp","Chin-Chia Michael Yeh và cộng sự","https://sites.google.com/site/icdmstamp","src/STAMP/Time_series_Self_Join_Fast.m",true
    "mass_v2","STAMP","MASS V2","Abdullah Mueen, Yan Zhu, Michael Yeh, Kaveh Kamgar, Krishnamurthy Viswanathan, Chetan Kumar Gupta, Eamonn Keogh","https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html","src/MASS/MASS_V2.m",false
    "mass_v3","STAMP","MASS V3","Abdullah Mueen, Yan Zhu, Michael Yeh, Kaveh Kamgar, Krishnamurthy Viswanathan, Chetan Kumar Gupta, Eamonn Keogh","https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html","src/MASS/MASS_V3.m",false
    "mass_v4","STAMP","MASS V4","Sheng Zhong và Abdullah Mueen","https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html","src/MASS/MASS_V4.m",false
    "stomp","STOMP","mSTAMP 1D · tích hợp","Chin-Chia Michael Yeh · code mSTAMP; Yan Zhu và cộng sự · STOMP","https://github.com/mcyeh/mstamp","src/STOMP/mstamp.m",true
    "stamp_parallel","STAMP","Self-join Parfor · nguồn gốc","Chin-Chia Michael Yeh và cộng sự","https://sites.google.com/site/icdmstamp","src/STAMP/Time_series_Self_Join_Fast_Parfor.m",false
    "stream_incr","STREAM","Gia tăng · exact","Nhóm thực hiện (ý tưởng STAMPI của Chin-Chia Michael Yeh và cộng sự; công thức cập nhật theo đường chéo của MPX, Kaveh Kamgar)","https://sites.google.com/site/icdmstamp","ui/+motifdemo/IncrementalMotif.m",false
    };
catalog=repmat(base,1,size(rows,1));
for k=1:size(rows,1)
    catalog(k).id=rows{k,1}; catalog(k).family=rows{k,2};
    catalog(k).version=rows{k,3};catalog(k).author=rows{k,4};
    catalog(k).source=rows{k,5};catalog(k).file=rows{k,6};catalog(k).default=rows{k,7};
end
for k=find([catalog.family]=="MOMP")
    catalog(k).author="Maryam Shahcheraghi, Chin-Chia Michael Yeh, Yan Zheng, Junpeng Wang, Zhongfang Zhuang, Liang Wang, Mahashweta Das, Eamonn Keogh";
end
notes={
    "momp_v2","v2: lịch m/16; BSF vô cùng; refinement tiến về phía trước; cận dưới từ KTIP."
    "momp_v3","v3: lịch dyadic/64; BSF vô cùng; refinement mở rộng hai phía."
    "momp_v4","v4: lịch dyadic/16 hoặc /32; BSF từ cặp ngẫu nhiên; lưu hội tụ; nối vùng không dịch mức."
    "momp_v5","v5: lịch dyadic/16 hoặc /128; BSF ngẫu nhiên; dịch mức khi ghép các vùng còn lại."
    "momp_v6","v6: lịch như v5; dùng ktip_v2; UI dùng mặc định memory_efficient=0 của nguồn."
    "momp_v9","v9: mặc định theo README tác giả; hệ số giảm tối đa 64, BSF vô cùng; xem ? để đọc chi tiết."
    "momp_score","v9_score: BSF ban đầu hữu hạn, hệ số giảm tối đa 512; hỗ trợ nghiên cứu hội tụ."
    "mass_v2","STAMP với MASS V2: vòng lặp STAMP (thứ tự ngẫu nhiên, cập nhật hai chiều) của nhóm, distance profile tính bằng MASS_V2 thay cho fastfindNN (MASS V1)."
    "mass_v3","STAMP với MASS V3: vòng lặp STAMP (thứ tự ngẫu nhiên, cập nhật hai chiều) của nhóm, distance profile tính bằng MASS_V3 thay cho fastfindNN (MASS V1)."
    "mass_v4","STAMP với MASS V4: vòng lặp STAMP (thứ tự ngẫu nhiên, cập nhật hai chiều) của nhóm, distance profile tính bằng MASS_V4 thay cho fastfindNN (MASS V1)."
    "momp_v9_gpu","v9 · GPU: giữ nguyên thuật toán v9, bước MPX chạy trên GPU (float64, CuPy); chuỗi ngắn và máy không có GPU dùng CPU."
    "brute_force","Brute Force: chuẩn hóa Z từng đoạn rồi tính khoảng cách của mọi cặp theo định nghĩa (không FFT, không truy hồi, không cắt tỉa); chuẩn đối chiếu độ chính xác và mốc tính speedup. Luôn chạy đầu tiên trong Batch."
    };
for k=1:size(notes,1),catalog([catalog.id]==notes{k,1}).note=notes{k,2};end
index=find([catalog.id]=="stomp");
catalog(index).note="STOMP-based mSTAMP của Chin-Chia Michael Yeh, tích hợp một chiều; không phải release STOMP MATLAB riêng của Matrix Profile II.";
catalog(index).author="Chin-Chia Michael Yeh (mã mSTAMP); STOMP: Yan Zhu, Zachary Zimmerman, Nader Shakibay Senobari, Chin-Chia Michael Yeh, Gareth Funning, Abdullah Mueen, Philip Brisk, Eamonn Keogh";
index=find([catalog.id]=="stream_incr");
catalog(index).note="Bộ máy streaming của nhóm: mỗi mẫu mới chỉ tính khoảng cách của đoạn mới tới các đoạn cũ (O(n) mỗi mẫu); motif luôn exact trên phần đã nhận. Không chọn được trong nhóm MOMP/STAMP/STOMP.";
index=find([catalog.id]=="stamp_parallel");
catalog(index).enabled=false;
catalog(index).note="Chưa tích hợp thực thi Parfor; nguồn được giữ để tham khảo. Không chạy lồng parfor trong worker.";
end
