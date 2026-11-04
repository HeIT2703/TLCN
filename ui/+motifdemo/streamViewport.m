function [range,head]=streamViewport(received,window,elapsed,interval)
%STREAMVIEWPORT Constant-speed strip-chart view of a received prefix.
% Display trails ingestion by one sample, allowing the already known segment
% to be revealed smoothly without reading the future. The left blank region
% is intentional: the window keeps the same width from the first sample.
head=max(1,min(received,elapsed/interval-1));
range=[head-window+1 head];
end
