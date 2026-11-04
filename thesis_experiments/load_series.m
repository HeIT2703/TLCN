function T = load_series(name, first, n)
%LOAD_SERIES Nạp một đoạn liên tục [first, first+n-1] của bộ dữ liệu; n=0 lấy hết.
root = 'D:/Learning/KLCN/Code/dataset/';
switch name
    case "randomwalk", rng(1); T = cumsum(randn(first+n-1,1));
    case "ECG",        s = load([root 'MIT_BIH_Arrhythmia/matlab/record_100.mat'],'T'); T = double(s.T(:,1));
    case "EOG50",      s = load([root 'MOMP/EOG_one_hour_50_Hz/EOG_one_hour_50_Hz.mat']); T = s.EOG_one_hour_50_Hz(:);
    case "EOG",        s = load([root 'EOG/eog_sample.mat']); T = s.eog_sample(:);
    case "Penguin",    s = load([root 'Penguin/MP_first_test_penguin_sample.mat']); T = s.penguin_sample(:);
    case "Insect",     s = load([root 'InsectEPG/insectVolts.mat']); T = s.insectvolts(:);
    case "SWaT",       s = load([root 'MOMP/swtAttack7/swtAttack7.mat']); T = s.swtAttack7(:);
    case "Wind",       s = load([root 'MOMP/WindTurbine/WindTurbine.mat']); T = s.WindTurbine(:);
    case "Water",      s = load([root 'MOMP/water/water.mat']); T = s.water(:);
    case "CinC",       s = load([root 'MOMP/CinC_Challenge/CinC_Challenge.mat']); T = s.CinC_Challenge(:);
    case "ABP",        s = load([root 'MOMP/Challenge2009TestSetA_101a/Challenge2009TestSetA_101a.mat']); T = s.Challenge2009TestSetA_101a(:);
    case "Stator",     s = load([root 'MOMP/stator_winding/stator_winding.mat']); T = s.stator_winding(:);
    case "Resp",       s = load([root 'MOMP/Challenge2009Respiration500HZ/Challenge2009Respiration500HZ.mat']); T = s.Challenge2009Respiration500HZ(:);
    case "Bird",       s = load([root 'MOMP/Bird12-Week3_2018_1_10/Bird12-Week3_2018_1_10.mat']); T = s.bird1(:);
    otherwise, error('Unknown dataset %s', name);
end
if n == 0, last = numel(T); else, last = min(numel(T), first+n-1); end
T = double(T(first:last));
if any(~isfinite(T)), error('load_series:NaN','%s có NaN/Inf trong đoạn chọn', name); end
end
