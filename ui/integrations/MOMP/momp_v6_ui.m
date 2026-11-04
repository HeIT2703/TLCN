function [best,pair,detail]=momp_v6_ui(T,m,valid)
%MOMP_V6_UI Adaptation of Shahcheraghi et al.'s momp_v6.m (GitHub 699300b).
% Uses ktip_v2 with upstream default memory_efficient=0 (precomputed KTIP).
[best,pair,detail]=momp_historical_ui(T,m,6,valid);
end
