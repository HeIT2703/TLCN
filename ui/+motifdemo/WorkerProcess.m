classdef WorkerProcess < handle
    %WORKERPROCESS Windows child lifetime, including MATLAB's launcher tree.
    % .NET supplies the real child PID; taskkill /T targets only this child.
    properties (SetAccess=private)
        Native
        Id
    end
    methods
        function obj=WorkerProcess(command,logPath)
            if ~ispc,error('motifdemo:Platform','Runner hiện được tích hợp cho Windows.');end
            info=System.Diagnostics.ProcessStartInfo();
            info.FileName=fullfile(matlabroot,'bin','matlab.exe');
            info.Arguments=char("-batch "+""""+string(command)+""""+ ...
                " -logfile "+""""+string(logPath)+"""");
            info.UseShellExecute=false;info.CreateNoWindow=true;
            obj.Native=System.Diagnostics.Process();obj.Native.StartInfo=info;
            if ~obj.Native.Start(),error('motifdemo:Worker','Không khởi động được MATLAB worker.');end
            obj.Id=double(obj.Native.Id);
        end
        function alive=isAlive(obj)
            alive=~obj.Native.HasExited;
        end
        function code=exitValue(obj)
            code=double(obj.Native.ExitCode);
        end
        function destroyTree(obj)
            if ~obj.isAlive(),return;end
            info=System.Diagnostics.ProcessStartInfo();
            info.FileName=fullfile(getenv('WINDIR'),'System32','taskkill.exe');
            info.Arguments=sprintf('/PID %d /T /F',obj.Id);
            info.UseShellExecute=false;info.CreateNoWindow=true;
            info.RedirectStandardOutput=true;info.RedirectStandardError=true;
            killer=System.Diagnostics.Process();killer.StartInfo=info;
            killer.Start();
            output=char(killer.StandardOutput.ReadToEnd());
            errors=char(killer.StandardError.ReadToEnd());
            killer.WaitForExit();
            if killer.ExitCode~=0 && obj.isAlive()
                error('motifdemo:Stop','Không dừng được worker: %s %s',output,errors);
            end
        end
    end
end
