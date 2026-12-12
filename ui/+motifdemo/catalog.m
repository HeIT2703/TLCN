function catalog = catalog()
%CATALOG Algorithms offered by MOMP Lab. Every entry runs the authors' original MATLAB code
% through ui/integrations/ORIGINAL/run_original.m (minimal recorded fixes, common exclusion
% |i-j| > floor(m/2)); the same adapter is used by the thesis experiments. stream_incr is the
% project's streaming engine (unchanged). Upstream file paths are kept for provenance.
base=struct('id',"",'family',"",'version',"",'author',"",'source',"", ...
    'file',"",'enabled',true,'note',"",'default',false,'original',"");
rows={
    "brute_force","BRUTEFORCE","Hai vòng lặp · theo định nghĩa","Nhóm thực hiện (định nghĩa khoảng cách Euclid chuẩn hóa Z giữa hai đoạn con)","https://www.cs.ucr.edu/~eamonn/MatrixProfile.html","ui/integrations/ORIGINAL/BRUTEFORCE/bf_pure_2loop.m",true,"bf"
    "momp_v9","MOMP","v9 · mã gốc","Maryam Shahcheraghi và cộng sự","https://github.com/maryam-shchgh/momp","src/MOMP/momp_v9.m",true,"momp"
    "stamp","STAMP","MASS V1 (fastfindNN) · mã gốc","Chin-Chia Michael Yeh và cộng sự","https://sites.google.com/site/icdmstamp","src/STAMP/Time_series_Self_Join_Fast.m",true,"stamp"
    "mass_v2","STAMP","MASS V2 · mã gốc","Abdullah Mueen, Yan Zhu, Michael Yeh, Kaveh Kamgar, Krishnamurthy Viswanathan, Chetan Kumar Gupta, Eamonn Keogh","https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html","src/MASS/MASS_V2.m",false,"stamp_mass_v2"
    "mass_v3","STAMP","MASS V3 · mã gốc","Abdullah Mueen, Yan Zhu, Michael Yeh, Kaveh Kamgar, Krishnamurthy Viswanathan, Chetan Kumar Gupta, Eamonn Keogh","https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html","src/MASS/MASS_V3.m",false,"stamp_mass_v3"
    "mass_v4","STAMP","MASS V4 · mã gốc","Sheng Zhong và Abdullah Mueen","https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html","src/MASS/MASS_V4.m",false,"stamp_mass_v4"
    "stomp","STOMP","mSTAMP 1D · mã gốc","Chin-Chia Michael Yeh · code mSTAMP; Yan Zhu và cộng sự · STOMP","https://github.com/mcyeh/mstamp","src/STOMP/mstamp.m",true,"stomp"
    "mpx","MPX","mpx_v2 · mã gốc","Kaveh Kamgar (mã MPX đi kèm kho MOMP)","https://github.com/maryam-shchgh/momp","src/MOMP/mpx_v2.m",true,"mpx"
    "stream_incr","STREAM","Gia tăng · exact","Nhóm thực hiện (ý tưởng STAMPI của Chin-Chia Michael Yeh và cộng sự; công thức cập nhật theo đường chéo của MPX, Kaveh Kamgar)","https://sites.google.com/site/icdmstamp","ui/+motifdemo/IncrementalMotif.m",false,""
    };
catalog=repmat(base,1,size(rows,1));
for k=1:size(rows,1)
    catalog(k).id=rows{k,1}; catalog(k).family=rows{k,2};
    catalog(k).version=rows{k,3};catalog(k).author=rows{k,4};
    catalog(k).source=rows{k,5};catalog(k).file=rows{k,6};catalog(k).default=rows{k,7};
    catalog(k).original=rows{k,8};
end
for k=find([catalog.family]=="MOMP")
    catalog(k).author="Maryam Shahcheraghi, Chin-Chia Michael Yeh, Yan Zheng, Junpeng Wang, Zhongfang Zhuang, Liang Wang, Mahashweta Das, Eamonn Keogh";
end
notes={
    "brute_force","Brute Force hai vòng lặp lồng nhau: chuẩn hóa Z từng đoạn rồi tính khoảng cách của mọi cặp theo định nghĩa. Là đáp án chuẩn; rất chậm khi n lớn (thời gian tăng theo n^2·m)."
    "momp_v9","MOMP v9, mã gốc momp_v9.m của tác giả (sửa tối thiểu, xem ? ). Cần m >= 128 và m chia hết cho 64."
    "stamp","STAMP, mã gốc Time_series_Self_Join_Fast.m (MASS V1 = fastfindNN); vùng loại trừ thống nhất floor(m/2)."
    "mass_v2","STAMP gốc, chỉ thay chương trình con tính distance profile bằng MASS_V2 gốc của tác giả."
    "mass_v3","STAMP gốc, chỉ thay chương trình con tính distance profile bằng MASS_V3 gốc (k = min(4096, n))."
    "mass_v4","STAMP gốc, chỉ thay chương trình con tính distance profile bằng MASS_V4 gốc (k = 2^nextpow2(n))."
    "stomp","STOMP-based mSTAMP của Chin-Chia Michael Yeh, mã gốc mstamp.m chạy một chiều; vùng loại trừ thống nhất floor(m/2)."
    "mpx","MPX, mã gốc mpx_v2.m (Kaveh Kamgar) gọi với minlag = floor(m/2)+1; không sửa mã."
    };
for k=1:size(notes,1),catalog([catalog.id]==notes{k,1}).note=notes{k,2};end
index=find([catalog.id]=="stomp");
catalog(index).author="Chin-Chia Michael Yeh (mã mSTAMP); STOMP: Yan Zhu, Zachary Zimmerman, Nader Shakibay Senobari, Chin-Chia Michael Yeh, Gareth Funning, Abdullah Mueen, Philip Brisk, Eamonn Keogh";
index=find([catalog.id]=="stream_incr");
catalog(index).note="Bộ máy streaming của nhóm: mỗi mẫu mới chỉ tính khoảng cách của đoạn mới tới các đoạn cũ (O(n) mỗi mẫu); motif luôn exact trên phần đã nhận. Không chọn được trong nhóm MOMP/STAMP/STOMP.";
end
