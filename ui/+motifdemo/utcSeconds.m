function value=utcSeconds
%UTCSECONDS A shared wall-clock epoch for the receiver and child MATLAB.
value=posixtime(datetime('now','TimeZone','UTC'));
end
