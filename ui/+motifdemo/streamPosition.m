function [count,tick]=streamPosition(total,interval,elapsed)
%STREAMPOSITION One dataset element arrives per configurable playback tick.
% UI and worker use this same clock. A delayed callback receives every due
% sample in order; it never drops samples or exposes the unread suffix.
arguments
    total (1,1) double {mustBeInteger,mustBePositive}
    interval (1,1) double {mustBeFinite,mustBePositive}
    elapsed (1,1) double {mustBeFinite}
end
scaled=elapsed/interval;
tick=min(total,max(0,floor(scaled+4*eps(max(1,abs(scaled))))));
count=tick;
end
