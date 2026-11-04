function catalog = catalog()
%CATALOG Actual upstream names; integration changes are never upstream releases.
base=struct('id',"",'family',"",'version',"",'author',"",'source',"", ...
    'file',"",'enabled',true,'note',"",'default',false);
catalog=repmat(base,1,8);
rows={
    "momp_v9","MOMP","v9 · tích hợp","Maryam Shahcheraghi và cộng sự","https://github.com/maryam-shchgh/momp","src/MOMP/momp_v9.m",true
    "momp_score","MOMP","v9_score · tích hợp","Maryam Shahcheraghi và cộng sự","https://sites.google.com/view/momp2024","src/MOMP/momp_v9_score.m",false
    "stamp","STAMP","Self-join · tích hợp","Chin-Chia Michael Yeh và cộng sự","https://sites.google.com/site/icdmstamp","src/STAMP/Time_series_Self_Join_Fast.m",true
    "mass_v2","STAMP","MASS V2 · exhaustive","Abdullah Mueen, Yan Zhu, Michael Yeh, Kaveh Kamgar, Krishnamurthy Viswanathan, Chetan Kumar Gupta, Eamonn Keogh","https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html","src/MASS/MASS_V2.m",false
    "mass_v3","STAMP","MASS V3 · exhaustive","Abdullah Mueen, Yan Zhu, Michael Yeh, Kaveh Kamgar, Krishnamurthy Viswanathan, Chetan Kumar Gupta, Eamonn Keogh","https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html","src/MASS/MASS_V3.m",false
    "mass_v4","STAMP","MASS V4 · exhaustive","Sheng Zhong và Abdullah Mueen","https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html","src/MASS/MASS_V4.m",false
    "stomp","STOMP","mSTAMP 1D · tích hợp","Chin-Chia Michael Yeh · code mSTAMP; Yan Zhu và cộng sự · STOMP","https://github.com/mcyeh/mstamp","src/STOMP/mstamp.m",true
    "stamp_parallel","STAMP","Self-join Parfor · nguồn gốc","Chin-Chia Michael Yeh và cộng sự","https://sites.google.com/site/icdmstamp","src/STAMP/Time_series_Self_Join_Fast_Parfor.m",false
    };
for k=1:size(rows,1)
    catalog(k).id=rows{k,1}; catalog(k).family=rows{k,2};
    catalog(k).version=rows{k,3};catalog(k).author=rows{k,4};
    catalog(k).source=rows{k,5};catalog(k).file=rows{k,6};catalog(k).default=rows{k,7};
end
catalog(1).note="MOMP v9 integration: index-aware pruning, safe refinement, adaptive divisor; see INTEGRATIONS.md.";
for k=1:2
    catalog(k).author="Maryam Shahcheraghi, Chin-Chia Michael Yeh, Yan Zheng, Junpeng Wang, Zhongfang Zhuang, Liang Wang, Mahashweta Das, Eamonn Keogh";
end
catalog(2).note="MOMP v9_score integration: initial best-so-far and convergence, maximum downsampling 512.";
catalog(7).note="STOMP-based mSTAMP của Chin-Chia Michael Yeh, tích hợp một chiều; không phải release STOMP MATLAB riêng của Matrix Profile II.";
catalog(7).author="Chin-Chia Michael Yeh (mã mSTAMP); STOMP: Yan Zhu, Zachary Zimmerman, Nader Shakibay Senobari, Chin-Chia Michael Yeh, Gareth Funning, Abdullah Mueen, Philip Brisk, Eamonn Keogh";
catalog(8).enabled=false;
catalog(8).note="Chưa tích hợp thực thi Parfor; nguồn được giữ để tham khảo. Không chạy lồng parfor trong worker.";
end
