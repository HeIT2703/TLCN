function out = context(action, value)
%CONTEXT Per-MATLAB-process execution state. Never shared across UI jobs.
persistent state
if isempty(state)
    state=struct('cancelFile',"",'sink',[],'clock',tic,'last',-inf, ...
        'phase',"",'trace',{{}},'traceCompactions',0);
end
switch action
    case "set"
        state = value;
    case "get"
    otherwise
        error('motifdemo:Context','Unknown context operation.');
end
out = state;
end
