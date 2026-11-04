function [best,pair,detail]=momp_v5_ui(T,m,valid)
%MOMP_V5_UI Adaptation of Shahcheraghi et al.'s momp_v5.m (GitHub 699300b).
% Uses v5's /16 or /128 schedule and translates retained regions as cat_T.
[best,pair,detail]=momp_historical_ui(T,m,5,valid);
end
