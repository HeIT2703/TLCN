function [best,pair,detail]=momp_v4_ui(T,m,valid)
%MOMP_V4_UI Adaptation of Shahcheraghi et al.'s momp_v4.m (GitHub 699300b).
% Uses v4's /16 or /32 schedule, random initial BSF and convergence history.
[best,pair,detail]=momp_historical_ui(T,m,4,valid);
end
