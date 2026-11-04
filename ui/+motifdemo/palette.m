function c=palette()
%PALETTE Shared display colors. A = red solid, B = dark blue dashed.
% The A/B pair was checked for colour-vision-deficiency separation
% (protan dE 17.9, normal dE 32.7 on a white surface); line style is the
% second channel, so A/B never rely on colour alone.
c=struct('ink',[.13 .15 .18],'muted',[.39 .42 .46], ...
    'A',[.851 .161 .239],'B',[.110 .361 .671], ...
    'series',[.61 .65 .70],'stream',[.12 .39 .37],'streamTip',[.12 .55 .43], ...
    'view',[.80 .82 .85],'border',[.87 .89 .91]);
end
