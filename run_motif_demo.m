function app=run_motif_demo(varargin)
%RUN_MOTIF_DEMO Launch the MATLAB research demo. Sources in src are immutable.
root=fileparts(mfilename('fullpath'));
addpath(fullfile(root,'ui'));
app=MotifDemoApp(root,varargin{:});
if nargout==0,clear app;end
end
