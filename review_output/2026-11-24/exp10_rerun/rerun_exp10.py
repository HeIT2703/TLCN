"""Chạy lại riêng bước exp10_streaming vào results_v3 (ngoài ngân sách 15 giờ, theo yêu cầu của Huy 24/11/2026).

- Giữ máy thức (SetThreadExecutionState) trong lúc chạy.
- Ghi bộ đếm CPU mỗi 5 giây (typeperf): % Processor Performance (so với xung cơ bản) và % Processor Time,
  để biết phiên đo có bị hạ xung hay bận như phiên exp10 lúc 07:34–07:57.
- Chạy đúng lệnh mà run_v3.py dùng: matlab -batch "run_step_v3('exp10_streaming')" với MOMP_V3_DIR=results_v3.
- Sau khi xong, dừng các MATLABWindow.exe mồ côi do phần đo giao diện để lại.
"""
import ctypes
import datetime
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
EXP = r'D:\Learning\KLCN\Code\bao-cao\output\experiments'
RES = r'D:\Learning\KLCN\Code\bao-cao\output\results_v3'
MATLAB = r'C:\Program Files\MATLAB\R2025a\bin\matlab.exe'
STAMP = datetime.datetime.now().strftime('%Y%m%d_%H%M%S')


def main():
    ES_CONTINUOUS, ES_SYSTEM_REQUIRED = 0x80000000, 0x00000001
    ctypes.windll.kernel32.SetThreadExecutionState(ES_CONTINUOUS | ES_SYSTEM_REQUIRED)
    perf_csv = os.path.join(HERE, f'cpu_counters_{STAMP}.csv')
    perf = subprocess.Popen(['typeperf', r'\Processor Information(_Total)\% Processor Performance',
                             r'\Processor Information(_Total)\% Processor Time', '-si', '5', '-o', perf_csv, '-f', 'CSV',
                             '-y'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    log = os.path.join(RES, 'logs', 'step_exp10_streaming.log')
    env = dict(os.environ, MOMP_V3_DIR='results_v3')
    t0 = datetime.datetime.now()
    with open(log, 'w', encoding='utf-8', errors='replace') as fh:
        rc = subprocess.call([MATLAB, '-batch', "run_step_v3('exp10_streaming')"], cwd=EXP, env=env, stdout=fh,
                             stderr=subprocess.STDOUT)
    t1 = datetime.datetime.now()
    perf.terminate()
    # MATLABWindow.exe mồ côi do phần đo giao diện để lại (máy không có wmic: dùng PowerShell).
    subprocess.run(['powershell', '-NoProfile', '-Command',
                    'if (-not (Get-Process MATLAB -ErrorAction SilentlyContinue)) '
                    '{ Get-Process MATLABWindow -ErrorAction SilentlyContinue | Stop-Process -Force }'],
                   capture_output=True)
    ctypes.windll.kernel32.SetThreadExecutionState(ES_CONTINUOUS)
    with open(os.path.join(HERE, f'rerun_{STAMP}.txt'), 'w', encoding='utf-8') as fh:
        fh.write(f'start={t0:%Y-%m-%d %H:%M:%S}\nend={t1:%Y-%m-%d %H:%M:%S}\nminutes={(t1 - t0).total_seconds() / 60:.1f}\n'
                 f'matlab_exit={rc}\ncpu_counters={os.path.basename(perf_csv)}\n')
    print(f'exp10 rerun exit={rc} minutes={(t1 - t0).total_seconds() / 60:.1f}')
    return rc


if __name__ == '__main__':
    sys.exit(main())
