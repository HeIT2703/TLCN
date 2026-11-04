classdef PollExitFixture < handle
    %POLLEXITFIXTURE Publish the last records exactly when exit is observed.
    % This models a worker finishing after a UI log snapshot, without sleeps.
    properties (Access=private)
        Folder
        Published = false
    end
    methods
        function obj=PollExitFixture(folder)
            obj.Folder=folder;
        end
        function alive=isAlive(obj)
            if ~obj.Published
                motifdemo.writeEvent(obj.Folder,struct('kind',"result",'job',1,'status',"completed"));
                motifdemo.writeEvent(obj.Folder,struct('kind',"finished",'cancelled',false));
                obj.Published=true;
            end
            alive=false;
        end
        function code=exitValue(~)
            code=0;
        end
    end
end
