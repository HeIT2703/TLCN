function [best,pair,detail]=momp_v2_ui(T,m,valid)
%MOMP_V2_UI Adaptation of Shahcheraghi et al.'s momp_v2.m (GitHub 699300b).
% Uses v2's m/16 schedule, infinite BSF and forward refinement neighborhoods.
[best,pair,detail]=momp_historical_ui(T,m,2,valid);
end
