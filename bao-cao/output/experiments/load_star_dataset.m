function [T, info] = load_star_dataset(key, n, first)
%LOAD_STAR_DATASET Nạp một đoạn của bộ dữ liệu được đánh dấu ★ trong MOMP Lab.
%   Danh sách ★ lấy đúng từ ui/+motifdemo/featuredDatasets.m (9 file và hai
%   bộ MIT-BIH). Với hai bộ MIT-BIH, nhóm dùng một bản ghi đại diện.
%   key   : mã ngắn (xem STAR_LIST bên dưới) hoặc "list" để lấy danh sách.
%   n     : số mẫu cần lấy (đoạn liên tục, không nội suy, không lấy mẫu lại).
%   first : chỉ số mẫu đầu tiên (mặc định 1).
%   Tần số lấy mẫu chỉ ghi khi SOURCES.json có trường sampling_hz.
if nargin < 3, first = 1; end
root = momp_paths();
L = STAR_LIST();
if key == "list", T = []; info = L; return; end
k = find([L.key] == string(key));
if isempty(k), error('Không có bộ dữ liệu ★ mã %s.', key); end
e = L(k);
file = fullfile(root, e.path);
if e.prepared
    s = matfile(file); shape = size(s, char(e.variable));
    last = min(shape(1), first + n - 1);
    T = double(s.(char(e.variable))(first:last, e.column));
    total = shape(1);
else
    S = load(file, char(e.variable)); x = S.(char(e.variable)); x = x(:);
    last = min(numel(x), first + n - 1);
    T = double(x(first:last)); total = numel(x);
end
info = e; info.first = first; info.last = last; info.n = numel(T); info.totalN = total;
info.nanCount = sum(~isfinite(T));
end

function L = STAR_LIST()
b = struct('key',"",'label',"",'path',"",'variable',"",'column',1,'prepared',false,'fs',NaN,'source',"");
r = {
 "EOG",      "EOG (eye movement)",          "dataset/EOG/eog_sample.mat",                         "eog_sample",       1, false, NaN,  "UCR 100 Time Series Data Mining Questions"
 "PENGUIN",  "Penguin (diving)",            "dataset/Penguin/MP_first_test_penguin_sample.mat",   "penguin_sample",   1, false, NaN,  "UCR Matrix Profile (Penguin sample)"
 "CINC",     "EEG CinC Challenge",          "dataset/MOMP/CinC_Challenge/CinC_Challenge.mat",     "CinC_Challenge",   1, false, NaN,  "MOMP benchmark datasets"
 "EOG50",    "EOG one hour 50 Hz",          "dataset/MOMP/EOG_one_hour_50_Hz/EOG_one_hour_50_Hz.mat","EOG_one_hour_50_Hz",1,false, NaN, "MOMP benchmark datasets"
 "WIND",     "Wind Turbine",                "dataset/MOMP/WindTurbine/WindTurbine.mat",           "WindTurbine",      1, false, NaN,  "MOMP benchmark datasets"
 "STATOR",   "Stator Winding",              "dataset/MOMP/stator_winding/stator_winding.mat",     "stator_winding",   1, false, NaN,  "MOMP benchmark datasets"
 "INSECT",   "Insect EPG (voltage)",        "dataset/InsectEPG/insectVolts.mat",                  "insectvolts",      1, false, NaN,  "UCR 100 Time Series Data Mining Questions"
 "RESP",     "Respiration (Challenge 2009)","dataset/MOMP/Challenge2009Respiration500HZ/Challenge2009Respiration500HZ.mat","Challenge2009Respiration500HZ",1,false,NaN,"MOMP benchmark datasets"
 "ELEC",     "Electricity Load (MT_182)",   "dataset/Electricity_Load_Diagrams/matlab/electricity_load.mat","T",      182, true, 1/900, "UCI ElectricityLoadDiagrams20112014"
 "MITDB100", "MIT-BIH Arrhythmia, record 100 (MLII)","dataset/MIT_BIH_Arrhythmia/matlab/record_100.mat","T",       1, true, 360, "PhysioNet MIT-BIH Arrhythmia"
 "LTDB14046","MIT-BIH Long-Term ECG, record 14046 (ECG1)","dataset/MIT_BIH_Long_Term_ECG/matlab/record_14046.mat","T",1,true,128,"PhysioNet MIT-BIH Long-Term ECG"
 };
L = repmat(b, 1, size(r,1));
for i = 1:size(r,1)
    L(i).key = r{i,1}; L(i).label = r{i,2}; L(i).path = r{i,3}; L(i).variable = r{i,4};
    L(i).column = r{i,5}; L(i).prepared = r{i,6}; L(i).fs = r{i,7}; L(i).source = r{i,8};
end
end
