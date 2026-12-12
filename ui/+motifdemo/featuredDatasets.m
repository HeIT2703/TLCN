function [mask,files,collections]=featuredDatasets(paths)
%FEATUREDDATASETS Datasets the presenter marks with a star for the report.
%   Display-only emphasis chosen by the user (04/11/2026). It never changes
%   SOURCES.json, catalog order, labels, provenance or which files exist.
%   mask(k) is true when paths(k) is one of the starred files or belongs to
%   one of the starred collections (every record in that folder).
files=[ ...
    "dataset/STAMP/EOG/eog_sample.mat"
    "dataset/STAMP/Penguin/MP_first_test_penguin_sample.mat"
    "dataset/MOMP/CinC_Challenge/CinC_Challenge.mat"
    "dataset/MOMP/EOG_one_hour_50_Hz/EOG_one_hour_50_Hz.mat"
    "dataset/MOMP/WindTurbine/WindTurbine.mat"
    "dataset/MOMP/stator_winding/stator_winding.mat"
    "dataset/STAMP/InsectEPG/insectVolts.mat"
    "dataset/MOMP/Challenge2009Respiration500HZ/Challenge2009Respiration500HZ.mat"
    "dataset/other/Electricity_Load_Diagrams/matlab/electricity_load.mat"];
collections=[ ...
    "dataset/STOM/MIT_BIH_Arrhythmia/matlab/"
    "dataset/STOM/MIT_BIH_Long_Term_ECG/matlab/"];
if nargin<1,mask=false(0,1);return;end
paths=string(paths);
mask=ismember(paths,files);
for k=1:numel(collections),mask=mask | startsWith(paths,collections(k));end
end
