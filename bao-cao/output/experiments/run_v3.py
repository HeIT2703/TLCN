"""Bộ điều phối đợt thực nghiệm results_v3 (chạy nền, tối đa 15 giờ).

Cách dùng (tại thư mục experiments, Python 3 của hệ thống, chỉ dùng thư viện chuẩn):
    python run_v3.py                       # chạy (hoặc tiếp tục) toàn bộ đợt đo
    python run_v3.py --steps exp0_mass_grid --resdir results_v3_dry --min-timeout 5
                                           # chạy thử: ép TIMEOUT để kiểm tra cơ chế

Cơ chế:
  * Mỗi bước (test, exp*) chạy trong một phiên MATLAB riêng: matlab -batch "run_step_v3('<bước>')".
    Bước đã xong (mã thoát 0) được ghi vào steps_done.csv và bỏ qua khi chạy lại (resume).
    Trong một bước, bench_config bỏ qua các lần đo đã có trong CSV (checkpoint theo từng lần đo).
  * Timeout từng lần đo: bench_config ghi heartbeat.json (khóa dataset|seed|param|n|m|thuật toán,
    lần đo, thời điểm). Quá hạn thì dừng cây tiến trình MATLAB, ghi TIMEOUT vào run_status.csv rồi
    chạy lại bước đó; bench_config đọc run_status.csv và bỏ qua mức n đó cùng mọi n lớn hơn của
    (dữ liệu, m, thuật toán). MATLAB thoát lỗi giữa một lần đo được ghi là CRASH, xử lý giống vậy.
  * RAM đỉnh: lấy mẫu WorkingSet/Private của tiến trình MATLAB và tiến trình con (Python CuPy)
    mỗi 0,5 s trong từng lần đo -> run_memory.csv. VRAM toàn thiết bị (nvidia-smi) lấy mẫu mỗi
    2 s khi thuật toán GPU đang chạy; VRAM đỉnh của chính lần gọi do CuPy báo nằm trong run_details.csv.
  * Ngân sách tổng (mặc định 15 giờ): hết giờ thì dừng bước đang chạy và không mở bước mới.
"""
import argparse
import csv
import ctypes
import json
import os
import subprocess
import sys
import time
from ctypes import wintypes
from datetime import datetime

sys.stdout.reconfigure(encoding='utf-8', errors='replace')
HERE = os.path.dirname(os.path.abspath(__file__))
OUTPUT = os.path.dirname(HERE)
MATLAB = r"C:\Program Files\MATLAB\R2025a\bin\matlab.exe"

STEPS = [
    # (bước, giới hạn thời gian của cả bước tính bằng phút). exp2_n để cuối: nếu hết ngân sách 15 giờ thì
    # chỉ mất các mức n lớn nhất (vốn đã có timeout và ngoại suy), không mất thực nghiệm khác.
    ("env", 15),
    ("tests", 150),
    ("bf_reference", 120),
    ("exp0_mass_versions", 90),
    ("ex_canonical", 30),
    ("exp8_momp_versions", 150),
    ("exp_eog50", 240),
    ("illus_momp_trace", 30),
    ("exp6_anytime", 90),
    ("exp3_m", 120),
    ("exp4_noise", 120),
    ("exp7_real", 240),
    ("exp13_window", 360),
    ("exp10_streaming", 150),
    ("exp7_mp_stats", 90),
    ("capture_ui", 30),
    ("exp2_n", 540),
    # Đợt bổ sung 24/11/2026: lưới chung Chương 4–5 và Brute Force làm chuẩn đối chiếu duy nhất.
    # Thứ tự: MASS (nhanh) -> đáp án Brute Force (cần cho mọi phép đối chiếu) -> lưới chung (dài nhất).
    ("exp0_mass_grid", 60),
    ("bf_ref_v4", 240),
    ("exp14_grid", 780),
    ("capture_ui_v4", 30),
]

# Thời gian một lần đo ước lượng ở n = 2^16 (giây), từ đợt đo results/ và lần kiểm tra GPU đầu.
BASE_2_16 = {
    "momp_v9": 12, "momp_v2": 40, "momp_v3": 40, "momp_v4": 40, "momp_v5": 40, "momp_v6": 40,
    "momp_score": 40, "momp_v9_gpu": 5, "mpx_full": 14, "mpx_gpu_full": 3, "stomp": 50,
    "stamp": 320, "mass_v2": 300, "mass_v3": 350, "mass_v4": 6500, "baseline_mass_v1": 190, "brute_force": 90,
    "baseline_mass_v1_gpu": 27, "diag_gpu": 1,
}
MAX_TIMEOUT = 5400          # 1,5 giờ cho một lần đo
SAFETY = 6                  # timeout = 6 x thời gian dự kiến (n^2), kẹp trong [min, max]
MAX_RESTARTS = 8

# ---------------------------------------------------------------- Windows: bộ nhớ, giữ máy thức
k32 = ctypes.WinDLL("kernel32", use_last_error=True)
PROCESS_QUERY_LIMITED_INFORMATION = 0x1000
TH32CS_SNAPPROCESS = 0x2


class PMC(ctypes.Structure):
    _fields_ = [("cb", wintypes.DWORD), ("PageFaultCount", wintypes.DWORD),
                ("PeakWorkingSetSize", ctypes.c_size_t), ("WorkingSetSize", ctypes.c_size_t),
                ("QuotaPeakPagedPoolUsage", ctypes.c_size_t), ("QuotaPagedPoolUsage", ctypes.c_size_t),
                ("QuotaPeakNonPagedPoolUsage", ctypes.c_size_t), ("QuotaNonPagedPoolUsage", ctypes.c_size_t),
                ("PagefileUsage", ctypes.c_size_t), ("PeakPagefileUsage", ctypes.c_size_t),
                ("PrivateUsage", ctypes.c_size_t)]


class PE32(ctypes.Structure):
    _fields_ = [("dwSize", wintypes.DWORD), ("cntUsage", wintypes.DWORD), ("th32ProcessID", wintypes.DWORD),
                ("th32DefaultHeapID", ctypes.c_void_p), ("th32ModuleID", wintypes.DWORD),
                ("cntThreads", wintypes.DWORD), ("th32ParentProcessID", wintypes.DWORD),
                ("pcPriClassBase", ctypes.c_long), ("dwFlags", wintypes.DWORD), ("szExeFile", ctypes.c_char * 260)]


k32.CreateToolhelp32Snapshot.restype = wintypes.HANDLE
k32.OpenProcess.restype = wintypes.HANDLE


def process_tree(root):
    snap = k32.CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0)
    children = {}
    e = PE32(); e.dwSize = ctypes.sizeof(PE32)
    ok = k32.Process32First(snap, ctypes.byref(e))
    while ok:
        children.setdefault(e.th32ParentProcessID, []).append(e.th32ProcessID)
        ok = k32.Process32Next(snap, ctypes.byref(e))
    k32.CloseHandle(snap)
    out, todo = [], [root]
    while todo:
        p = todo.pop()
        if p in out:
            continue
        out.append(p)
        todo.extend(children.get(p, []))
    return out


def memory_mb(pids):
    ws = priv = 0
    for p in pids:
        h = k32.OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, False, p)
        if not h:
            continue
        c = PMC(); c.cb = ctypes.sizeof(PMC)
        if k32.K32GetProcessMemoryInfo(h, ctypes.byref(c), c.cb):
            ws += c.WorkingSetSize; priv += c.PrivateUsage
        k32.CloseHandle(h)
    return ws / 2**20, priv / 2**20


def keep_awake(on=True):
    ES_CONTINUOUS, ES_SYSTEM_REQUIRED = 0x80000000, 0x00000001
    k32.SetThreadExecutionState(ES_CONTINUOUS | (ES_SYSTEM_REQUIRED if on else 0))


def gpu_used_mb():
    try:
        r = subprocess.run(["nvidia-smi", "--query-gpu=memory.used", "--format=csv,noheader,nounits"],
                           capture_output=True, text=True, timeout=5)
        return float(r.stdout.strip().splitlines()[0])
    except Exception:
        return float("nan")


# ---------------------------------------------------------------- tiện ích ghi tệp
def now():
    return datetime.now().strftime("%Y-%m-%d %H:%M:%S")


def append_csv(path, header, row):
    for attempt in range(20):            # tệp có thể đang bị trình quét/đọc khóa trong chốc lát
        try:
            new = not os.path.isfile(path)
            with open(path, "a", encoding="utf-8", newline="") as f:
                w = csv.writer(f, lineterminator="\n")
                if new:
                    w.writerow(header)
                w.writerow(row)
            return
        except OSError:
            time.sleep(0.5)


def log(res, msg):
    line = f"[{now()}] {msg}"
    try:
        print(line, flush=True)
    except Exception:
        pass
    for _ in range(5):
        try:
            with open(os.path.join(res, "orchestrator.log"), "a", encoding="utf-8") as f:
                f.write(line + "\n")
            return
        except OSError:
            time.sleep(0.2)


def read_heartbeat(res):
    try:
        with open(os.path.join(res, "heartbeat.json"), encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return None


TIMEOUT_SCALE = 1.0        # --timeout-scale (chạy thử dùng số nhỏ để ép TIMEOUT)


def timeout_for(key, min_timeout):
    ds, seed, param, n, m, alg = key.split("|")
    base = BASE_2_16.get(alg)
    if base is None:
        return max(min_timeout, 3600 * TIMEOUT_SCALE)
    t = TIMEOUT_SCALE * SAFETY * base * (int(n) / 65536) ** 2
    return min(MAX_TIMEOUT, max(min_timeout, t))


MEM_HEADER = ["key", "run", "duration_s", "ram_ws_start_mb", "ram_ws_peak_mb", "ram_private_peak_mb",
              "vram_device_peak_mb", "samples", "timestamp"]


def record_memory(res, cur, t_end, base_ws, peak_ws, peak_priv, peak_gpu, nsamp):
    append_csv(os.path.join(res, "run_memory.csv"), MEM_HEADER,
               [cur[0], cur[1], f"{t_end - cur[2]:.1f}", f"{base_ws if base_ws is not None else float('nan'):.1f}",
                f"{peak_ws:.1f}", f"{peak_priv:.1f}", f"{peak_gpu:.0f}", nsamp, now()])


def kill_tree(pids):
    for p in pids:
        subprocess.run(["taskkill", "/PID", str(p), "/T", "/F"], capture_output=True)


def steps_done(res):
    f = os.path.join(res, "steps_done.csv")
    if not os.path.isfile(f):
        return set()
    with open(f, encoding="utf-8") as fh:
        return {r["step"] for r in csv.DictReader(fh) if r["status"] == "OK"}


def write_progress(res, info):
    # Một tiến trình khác có thể đang mở progress.json (Windows khóa tệp): bỏ qua lần ghi đó.
    try:
        tmp = os.path.join(res, "progress.json.tmp")
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(info, f, ensure_ascii=False, indent=1)
        os.replace(tmp, os.path.join(res, "progress.json"))
    except OSError:
        pass


def kill_orphan_windows(res):
    """MATLABWindow.exe (cửa sổ uifigure) còn sót khi phiên MATLAB cha đã thoát vẫn ăn CPU: dừng chúng."""
    try:
        snap = k32.CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0)
        procs = {}
        e = PE32(); e.dwSize = ctypes.sizeof(PE32)
        ok = k32.Process32First(snap, ctypes.byref(e))
        while ok:
            procs[e.th32ProcessID] = (e.th32ParentProcessID, e.szExeFile.decode(errors="replace"))
            ok = k32.Process32Next(snap, ctypes.byref(e))
        k32.CloseHandle(snap)
        for pid, (parent, exe) in procs.items():
            if exe.lower() == "matlabwindow.exe" and parent not in procs:
                subprocess.run(["taskkill", "/PID", str(pid), "/F"], capture_output=True)
                log(res, f"dừng MATLABWindow.exe mồ côi (PID {pid})")
    except Exception as ex:   # chỉ là dọn dẹp, không được làm hỏng đợt đo
        log(res, f"bỏ qua bước dọn cửa sổ: {ex}")


# ---------------------------------------------------------------- một lần chạy MATLAB cho một bước
def run_step(res, resname, step, step_minutes, deadline, min_timeout, t_all):
    """Chạy bước tới khi xong; trả về trạng thái 'OK' | 'FAILED' | 'STEP_TIMEOUT' | 'BUDGET'."""
    restarts = 0
    step_start = time.time()
    while True:
        hb_path = os.path.join(res, "heartbeat.json")
        try:
            if os.path.isfile(hb_path):
                os.remove(hb_path)
        except OSError:
            pass
        env = dict(os.environ, MOMP_V3_DIR=resname)
        logf = open(os.path.join(res, "logs", f"step_{step}.log"), "a", encoding="utf-8")
        logf.write(f"\n===== {now()} khởi chạy (lần {restarts + 1}) =====\n"); logf.flush()
        proc = subprocess.Popen([MATLAB, "-batch", f"run_step_v3('{step}')"], cwd=HERE, env=env,
                                stdout=logf, stderr=subprocess.STDOUT)
        launched = time.time()
        cur = None                      # (key, run, start_unix) lần đo đang chạy
        peak_ws = peak_priv = 0.0; base_ws = None; nsamp = 0; peak_gpu = float("nan"); last_gpu = 0.0
        killed = None
        last_progress = 0.0
        while proc.poll() is None:
            time.sleep(0.5)
            try:
                hb = read_heartbeat(res)     # tệp được xóa trước mỗi lần khởi chạy nên luôn là của phiên này
                if hb:
                    key = hb["key"]; run = int(hb["run"])
                    same = cur is not None and cur[0] == key and cur[1] == run
                    if cur is not None and not same:
                        # Lần đo trước đã kết thúc giữa hai lần lấy mẫu (heartbeat "end" bị ghi đè): ghi lại.
                        record_memory(res, cur, time.time(), base_ws, peak_ws, peak_priv, peak_gpu, nsamp)
                        cur = None
                    if hb["phase"] == "start" and cur is None:
                        cur = (key, run, time.time(), int(hb.get("pid", proc.pid)))   # đồng hồ của bộ điều phối
                        peak_ws = peak_priv = 0.0; base_ws = None; nsamp = 0; peak_gpu = float("nan")
                    elif hb["phase"] == "end" and same:
                        record_memory(res, cur, time.time(), base_ws, peak_ws, peak_priv, peak_gpu, nsamp)
                        cur = None
                if cur is not None:
                    pids = process_tree(cur[3])
                    ws, priv = memory_mb(pids)
                    if base_ws is None:
                        base_ws = ws
                    peak_ws = max(peak_ws, ws); peak_priv = max(peak_priv, priv); nsamp += 1
                    if "gpu" in cur[0] and time.time() - last_gpu >= 2:
                        g = gpu_used_mb(); last_gpu = time.time()
                        peak_gpu = g if peak_gpu != peak_gpu else max(peak_gpu, g)
                    if time.time() - cur[2] > timeout_for(cur[0], min_timeout):
                        killed = "TIMEOUT"
                    elif priv > 0.85 * 23.6 * 1024:
                        killed = "OOM"
                if killed is None and time.time() > deadline:
                    killed = "BUDGET"
                if killed is None and time.time() - step_start > step_minutes * 60:
                    killed = "STEP_TIMEOUT"
                if time.time() - last_progress >= 5:
                    last_progress = time.time()
                    write_progress(res, {"step": step, "restarts": restarts, "current": cur and cur[0],
                                         "run": cur and cur[1], "run_elapsed_s": cur and round(time.time() - cur[2]),
                                         "step_elapsed_min": round((time.time() - step_start) / 60, 1),
                                         "total_elapsed_h": round((time.time() - t_all) / 3600, 2),
                                         "ram_ws_mb": round(peak_ws), "updated": now()})
            except Exception as ex:      # lỗi tạm thời của bộ giám sát không được bỏ rơi MATLAB
                log(res, f"{step}: lỗi giám sát tạm thời: {ex!r}")
            if killed:
                kill_tree([proc.pid] + ([cur[3]] if cur else []))
                proc.wait()
                break
        logf.close()
        code = proc.returncode
        kill_orphan_windows(res)
        if killed in ("TIMEOUT", "OOM") or (killed is None and code != 0 and cur is not None):
            status = killed or "CRASH"
            ds, seed, param, n, m, alg = cur[0].split("|")
            el = time.time() - cur[2]
            append_csv(os.path.join(res, "run_status.csv"),
                       ["dataset", "seed", "param", "n", "m", "algorithm", "status", "elapsed_s", "message", "timestamp"],
                       [ds, seed, param, n, m, alg, status, f"{el:.1f}",
                        f"run {cur[1]}; limit {timeout_for(cur[0], min_timeout):.0f} s" if status == "TIMEOUT"
                        else f"run {cur[1]}; exit code {code}", now()])
            record_memory(res, cur, time.time(), base_ws, peak_ws, peak_priv, peak_gpu, nsamp)
            log(res, f"{step}: {status} tại {cur[0]} lần {cur[1]} sau {el:.0f} s -> chạy lại bước, bỏ qua n lớn hơn")
            restarts += 1
            if restarts > MAX_RESTARTS:
                return "FAILED"
            continue
        if killed in ("BUDGET", "STEP_TIMEOUT"):
            log(res, f"{step}: {killed}")
            return killed
        return "OK" if code == 0 else "FAILED"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--resdir", default="results_v3")
    ap.add_argument("--steps", default="")
    ap.add_argument("--budget-h", type=float, default=15.0)
    ap.add_argument("--min-timeout", type=float, default=900.0)
    ap.add_argument("--timeout-scale", type=float, default=1.0)
    ap.add_argument("--max-timeout", type=float, default=5400.0)
    a = ap.parse_args()
    global TIMEOUT_SCALE, MAX_TIMEOUT
    TIMEOUT_SCALE = a.timeout_scale
    MAX_TIMEOUT = a.max_timeout
    res = os.path.join(OUTPUT, a.resdir)
    os.makedirs(os.path.join(res, "logs"), exist_ok=True)
    steps = STEPS if not a.steps else [s for s in STEPS if s[0] in a.steps.split(",")]
    t_all = time.time(); deadline = t_all + a.budget_h * 3600
    keep_awake(True)
    kill_orphan_windows(res)
    log(res, f"Bắt đầu: {len(steps)} bước, ngân sách {a.budget_h} giờ, thư mục {res}")
    try:
        for step, minutes in steps:
            if step in steps_done(res):
                log(res, f"{step}: đã xong trước đó, bỏ qua")
                continue
            if time.time() > deadline:
                log(res, f"{step}: hết ngân sách, không chạy")
                append_csv(os.path.join(res, "steps_done.csv"), ["step", "status", "minutes", "timestamp"],
                           [step, "BUDGET", 0, now()])
                continue
            t0 = time.time()
            log(res, f"{step}: bắt đầu")
            st = run_step(res, a.resdir, step, minutes, deadline, a.min_timeout, t_all)
            mins = (time.time() - t0) / 60
            append_csv(os.path.join(res, "steps_done.csv"), ["step", "status", "minutes", "timestamp"],
                       [step, st, f"{mins:.1f}", now()])
            log(res, f"{step}: {st} sau {mins:.1f} phút")
    finally:
        keep_awake(False)
        write_progress(res, {"step": None, "finished": now(),
                             "total_elapsed_h": round((time.time() - t_all) / 3600, 2)})
    log(res, f"Hoàn tất sau {(time.time() - t_all) / 3600:.2f} giờ")


if __name__ == "__main__":
    sys.exit(main())
