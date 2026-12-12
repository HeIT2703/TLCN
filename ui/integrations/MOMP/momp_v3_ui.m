function [best,pair,detail]=momp_v3_ui(T,m,valid)
%MOMP_V3_UI Adaptation of Shahcheraghi et al.'s momp_v3.m (GitHub 699300b).
% Uses v3's dyadic/64 schedule and two-sided refinement neighborhoods.
[best,pair,detail]=momp_historical_ui(T,m,3,valid);
end
