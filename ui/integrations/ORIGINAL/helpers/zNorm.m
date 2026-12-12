function z = zNorm(x)
% Helper missing from MASS_V4 source: population z-normalisation.
z = (x - mean(x)) ./ std(x, 1);
end
