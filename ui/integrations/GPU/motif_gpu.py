# -*- coding: utf-8 -*-
"""Nhân GPU (CuPy, số thực float64) cho tiểu luận MOMP - nhóm thực hiện.

MATLAB gọi các hàm dưới đây qua pyenv (xem src/GPU/gpu_backend.m). Mọi đại
lượng phụ thuộc thứ tự cộng dồn (tổng tích lũy, trung bình trượt, chuẩn của
từng đoạn) được tính sẵn ở MATLAB bằng đúng mã CPU gốc rồi mới chép lên GPU;
GPU chỉ làm phần nặng: FFT theo lô (MASS v1) và vòng lặp theo đường chéo
(công thức cập nhật của mpx_v2). Không dùng float32, để kết quả vẫn là cặp
motif chính xác. Phép nhân-cộng hợp nhất (FMA) bị tắt khi biên dịch kernel để
số học gần với CPU nhất có thể.

Mỗi hàm trả về một dict có khóa 'timing' tách riêng:
  h2d     - chép dữ liệu từ bộ nhớ máy lên GPU
  compute - tính trên GPU (đã đồng bộ)
  d2h     - chép kết quả về bộ nhớ máy
"""
import importlib.util
import os
import time
import warnings


def _set_cuda_path():
    """CUDA cài bằng pip (các gói nvidia-*-cu12) không đặt CUDA_PATH và không nằm trong PATH.
    Khi MATLAB khởi động Python, bước dò thư viện trong site-packages của CuPy có thể không chạy,
    nên ở đây: (1) trỏ CUDA_PATH tới thư mục có header CUDA (để NVRTC biên dịch kernel),
    (2) thêm mọi thư mục nvidia/*/bin vào PATH và danh sách thư mục DLL của Windows."""
    spec = importlib.util.find_spec('nvidia')
    if not spec or not spec.submodule_search_locations:
        return
    root = list(spec.submodule_search_locations)[0]
    runtime = os.path.join(root, 'cuda_runtime')
    if not os.environ.get('CUDA_PATH') and os.path.isdir(os.path.join(runtime, 'include')):
        os.environ['CUDA_PATH'] = runtime
    bins = [os.path.join(root, d, 'bin') for d in sorted(os.listdir(root))
            if os.path.isdir(os.path.join(root, d, 'bin'))]
    os.environ['PATH'] = os.pathsep.join(bins + [os.environ.get('PATH', '')])
    if hasattr(os, 'add_dll_directory'):
        for b in bins:
            os.add_dll_directory(b)


_set_cuda_path()
with warnings.catch_warnings():
    warnings.simplefilter('ignore')
    import numpy as np
    import cupy as cp

_SRC = r'''
extern "C" {

__device__ __forceinline__ unsigned long long okey(double x) {
    unsigned long long u = (unsigned long long)__double_as_longlong(x);
    return (u >> 63) ? ~u : (u | 0x8000000000000000ULL);
}

// cov ban đầu của đường chéo d: cov(0, d) = sum_l (t[d+l] - mu[d]) * (t[l] - mu[0])
__global__ void cov_init(const double* t, const double* mu, int L, int m, int dmin, double* cov) {
    int d = blockIdx.x * blockDim.x + threadIdx.x + dmin;
    if (d >= L) return;
    double s = 0.0, a = mu[d], b = mu[0];
    for (int l = 0; l < m; ++l) s += (t[d + l] - a) * (t[l] - b);
    cov[d] = s;
}

// Mỗi luồng một đường chéo d (cột = hàng + d), xử lý các hàng [r0, r1).
// Công thức cập nhật của mpx_v2: cov = cov - drb[r]*dcb[c] + drf[r]*dcf[c].
// Ghi tương quan lớn nhất theo cột bằng atomicMax trên khóa có thứ tự (so sánh double chính xác).
__global__ void mp_cols(const double* drb, const double* dcb, const double* drf, const double* dcf,
                        const double* inv, const double* orig, double minlag, double* cov,
                        int L, int dmin, int r0, int r1, unsigned long long* colkey) {
    int d = blockIdx.x * blockDim.x + threadIdx.x + dmin;
    if (d >= L) return;
    int rend = min(r1, L - d);
    if (r0 >= rend) return;
    double c = cov[d];
    for (int r = r0; r < rend; ++r) {
        int col = r + d;
        if (r > 0) c = c - drb[r] * dcb[col] + drf[r] * dcf[col];
        double q = c * inv[r] * inv[col];
        // Vùng loại trừ tính theo chỉ số gốc (chuỗi có thể là các đoạn ghép sau khi cắt tỉa).
        if (q == q && fabs(orig[r] - orig[col]) >= minlag) atomicMax(colkey + col, okey(q));
    }
    cov[d] = c;
}

// Vét cạn theo đường chéo: giữ tương quan lớn nhất của từng đường chéo (hàng đầu tiên khi bằng nhau).
__global__ void diag_best(const double* drb, const double* dcb, const double* drf, const double* dcf,
                          const double* inv, double* cov, int L, int dmin, int r0, int r1,
                          double* best, int* bestr) {
    int d = blockIdx.x * blockDim.x + threadIdx.x + dmin;
    if (d >= L) return;
    int rend = min(r1, L - d);
    if (r0 >= rend) return;
    double c = cov[d], b = best[d];
    int br = bestr[d];
    for (int r = r0; r < rend; ++r) {
        int col = r + d;
        if (r > 0) c = c - drb[r] * dcb[col] + drf[r] * dcf[col];
        double q = c * inv[r] * inv[col];
        if (q > b) { b = q; br = r; }
    }
    cov[d] = c; best[d] = b; bestr[d] = br;
}

}
'''

_MOD = None
_THREADS = 128
_PAIRS_PER_LAUNCH = 6.0e8   # mỗi lần gọi kernel < ~0,3 s, tránh cơ chế TDR của Windows (2 s)


def _mod():
    global _MOD
    if _MOD is None:
        _MOD = cp.RawModule(code=_SRC, options=('--fmad=false', '-std=c++11'))
    return _MOD


def _f64(x):
    return np.ascontiguousarray(np.asarray(x, dtype=np.float64).ravel())


def _sync():
    cp.cuda.Device().synchronize()


def info():
    p = cp.cuda.runtime.getDeviceProperties(0)
    free, total = cp.cuda.runtime.memGetInfo()
    return {
        'name': p['name'].decode(),
        'cc': '%d.%d' % (p['major'], p['minor']),
        'vram_gb': total / 2**30,
        'free_gb': free / 2**30,
        'sm': int(p['multiProcessorCount']),
        'cuda_runtime': int(cp.cuda.runtime.runtimeGetVersion()),
        'cuda_driver': int(cp.cuda.runtime.driverGetVersion()),
        'cupy': cp.__version__,
    }


def warmup():
    """Khởi tạo ngữ cảnh CUDA và biên dịch MỌI kernel (kể cả các phép toán phần tử mà CuPy sinh
    lúc chạy) trên dữ liệu nhỏ, để thời gian đo của thuật toán không gồm bước biên dịch.
    Trả về thời gian khởi động (giây)."""
    t0 = time.perf_counter()
    rng = np.random.default_rng(0)
    n, m = 2048, 64
    L = n - m + 1
    t = np.cumsum(rng.standard_normal(n))
    c1 = np.cumsum(t); c2 = np.cumsum(t * t)
    sumx = c1[m - 1:] - np.r_[0.0, c1[:n - m]]
    sumx2 = c2[m - 1:] - np.r_[0.0, c2[:n - m]]
    meanx = sumx / m; sigmax2 = sumx2 / m - meanx ** 2; sigmax = np.sqrt(sigmax2)
    mass_v1_nn(t, m, m // 2, np.ones(L), sumx2, sumx, meanx, sigmax2, sigmax, batch=16)
    mu = np.convolve(t, np.ones(m) / m, 'valid')
    mus = np.convolve(t, np.ones(m - 1) / (m - 1), 'valid')
    d = {'t': t, 'mu': mu,
         'drb': np.r_[0.0, t[:L - 1] - mu[:L - 1]], 'dcb': np.r_[0.0, t[:L - 1] - mus[1:L]],
         'drf': t[m - 1:] - mu, 'dcf': t[m - 1:] - mus[:L],
         'inv': 1.0 / np.array([np.linalg.norm(t[i:i + m] - mu[i]) for i in range(L)]),
         'orig': np.arange(1, n + 1, dtype=np.float64)}
    mp_corr(d, d, m, m // 2 + 1, 1, -np.inf)
    diag_top1(d, m, m // 2)
    _sync()
    return time.perf_counter() - t0


def _timing_start():
    """Trả bộ nhớ đệm VRAM về 0 rồi tạo bảng thời gian; VRAM đỉnh đọc ở cuối lời gọi."""
    cp.get_default_memory_pool().free_all_blocks()
    return {'h2d': 0.0, 'compute': 0.0, 'd2h': 0.0}


def _pool_peak_mb():
    """Dung lượng bộ nhớ CuPy đã giữ (MB): bộ nhớ đệm không co lại trong lời gọi, nên
    đây là lượng VRAM lớn nhất cần cùng lúc (gồm cả vùng làm việc của cuFFT)."""
    return cp.get_default_memory_pool().total_bytes() / 2**20


def free_memory():
    cp.get_default_memory_pool().free_all_blocks()
    cp.fft.config.get_plan_cache().clear()


# --------------------------------------------------------------------------
# Baseline: vét cạn dùng MASS v1 (fastfindNN của STAMP), xử lý B truy vấn mỗi lô
# --------------------------------------------------------------------------
def mass_v1_nn(t, m, excl, valid, sumx2, sumx, meanx, sigmax2, sigmax, batch=0, budget_gb=1.2):
    """Láng giềng gần nhất của mọi đoạn theo đúng công thức fastfindNN (MASS v1).

    t       : chuỗi (đã qua cùng tiền xử lý với bản CPU)
    excl    : cặp hợp lệ khi |i - j| > excl
    valid   : mặt nạ đoạn hợp lệ (đoạn hằng = False)
    sumx2.. : thống kê của các đoạn đích, tính bằng fastfindNNPre trên CPU
    Trả về nn_d (khoảng cách tới láng giềng gần nhất) và nn_j (chỉ số 1-based).
    """
    m = int(m); excl = int(excl)
    t = _f64(t); n = t.size; L = n - m + 1; N2 = 2 * n
    timing = _timing_start()
    s = time.perf_counter()
    tg = cp.asarray(t)
    vg = cp.asarray(np.asarray(valid, dtype=bool).ravel())
    sx2 = cp.asarray(_f64(sumx2)); sx = cp.asarray(_f64(sumx)); mx = cp.asarray(_f64(meanx))
    s2 = cp.asarray(_f64(sigmax2)); sg = cp.asarray(_f64(sigmax))
    _sync(); timing['h2d'] = time.perf_counter() - s

    s = time.perf_counter()
    x = cp.zeros(N2, dtype=cp.float64); x[:n] = tg
    X = cp.fft.rfft(x)
    A = (sx2 - 2.0 * sx * mx + m * mx * mx) / s2          # phần chỉ phụ thuộc đoạn đích
    if batch <= 0:
        batch = int(max(1, min(256, (budget_gb * 2**30) // (88 * n))))
    nn_d = cp.empty(L, dtype=cp.float64)
    nn_j = cp.empty(L, dtype=cp.int64)
    offs = cp.arange(m, dtype=cp.int64)
    cols = cp.arange(L, dtype=cp.int64)
    q0 = 0
    while q0 < L:
        q1 = min(L, q0 + batch)
        try:
            idx = cp.arange(q0, q1, dtype=cp.int64)
            Q = tg[idx[:, None] + offs[None, :]]                       # B x m
            mu = Q.mean(axis=1, keepdims=True)
            sd = cp.sqrt(((Q - mu) ** 2).mean(axis=1, keepdims=True))  # std(y,1)
            Y = (Q - mu) / sd
            sumy = Y.sum(axis=1, keepdims=True); sumy2 = (Y * Y).sum(axis=1, keepdims=True)
            Yp = cp.zeros((q1 - q0, N2), dtype=cp.float64)
            Yp[:, :m] = Y[:, ::-1]                                     # đảo truy vấn, đệm 0 tới 2n
            z = cp.fft.irfft(cp.fft.rfft(Yp, axis=1) * X[None, :], n=N2, axis=1)[:, m - 1:n]
            d2 = A[None, :] - 2.0 * (z - sumy * mx[None, :]) / sg[None, :] + sumy2
            D = cp.sqrt(cp.abs(d2))                                    # STAMP lấy abs của căn phức
            D[cp.abs(cols[None, :] - idx[:, None]) <= excl] = cp.inf  # vùng loại trừ
            D[:, ~vg] = cp.inf
            D = cp.where(cp.isnan(D), cp.inf, D)
            j = cp.argmin(D, axis=1)
            nn_j[q0:q1] = j + 1
            nn_d[q0:q1] = D[cp.arange(q1 - q0), j]
            del Q, Y, Yp, z, d2, D
        except cp.cuda.memory.OutOfMemoryError:
            free_memory()
            if batch == 1:
                raise
            batch = max(1, batch // 2)
            continue
        q0 = q1
    nn_d[~vg] = cp.inf
    _sync(); timing['compute'] = time.perf_counter() - s

    s = time.perf_counter()
    out = {'nn_d': cp.asnumpy(nn_d), 'nn_j': cp.asnumpy(nn_j).astype(np.float64)}
    timing['d2h'] = time.perf_counter() - s
    timing['vram_peak_mb'] = _pool_peak_mb()
    out['timing'] = timing
    out['batch'] = batch
    return out


# --------------------------------------------------------------------------
# Vòng lặp theo đường chéo (công thức mpx_v2)
# --------------------------------------------------------------------------
_DIAG_KEYS = ('t', 'mu', 'drb', 'dcb', 'drf', 'dcf', 'inv', 'orig')


def _diag_arrays(d):
    """Chép các mảng do MATLAB chuẩn bị (cùng mã với mpx_v2) lên GPU."""
    g = {k: cp.asarray(_f64(d[k])) for k in _DIAG_KEYS if k != 'inv'}
    invh = _f64(d['inv'])
    g['inv'] = cp.asarray(np.where(np.isfinite(invh), invh, np.nan))
    return g


def _init_cov(g, L, m, dmin):
    cov = cp.zeros(L, dtype=cp.float64)
    blocks = (L - dmin + _THREADS - 1) // _THREADS
    if blocks > 0:
        _mod().get_function('cov_init')((blocks,), (_THREADS,),
                                        (g['t'], g['mu'], np.int32(L), np.int32(m), np.int32(dmin), cov))
    return cov


def _row_chunk(L):
    return int(max(64, min(L, _PAIRS_PER_LAUNCH // max(1, L))))


def _okey_host(x):
    u = np.array([x], dtype=np.float64).view(np.uint64)[0]
    return np.uint64(~u) if (u >> np.uint64(63)) else np.uint64(u | np.uint64(0x8000000000000000))


def _mp_cols_pass(g, L, m, minlag, dmin, init):
    key = cp.full(L, _okey_host(init), dtype=cp.uint64)
    cov = _init_cov(g, L, m, dmin)
    blocks = (L - dmin + _THREADS - 1) // _THREADS
    f = _mod().get_function('mp_cols')
    R = _row_chunk(L)
    for r0 in range(0, max(0, L - dmin), R):
        r1 = min(L, r0 + R)
        f((blocks,), (_THREADS,), (g['drb'], g['dcb'], g['drf'], g['dcf'], g['inv'], g['orig'],
                                   np.float64(minlag), cov, np.int32(L), np.int32(dmin),
                                   np.int32(r0), np.int32(r1), key))
    return key


def _unkey(key):
    u = key.copy()
    neg = (u >> np.uint64(63)) == 0
    u[neg] = ~u[neg]
    u[~neg] = u[~neg] & np.uint64(0x7FFFFFFFFFFFFFFF)
    return u.view(cp.float64)


def mp_corr(fwd, rev, m, minlag, dmin, init):
    """Matrix Profile dạng tương quan của một chuỗi, cùng ngữ nghĩa với mpx_v2 trong ui/integrations/MOMP.

    fwd, rev : dict các mảng chuẩn bị bởi MATLAB (t, mu, drb, dcb, drf, dcf, inv, orig) cho
               chuỗi gốc và chuỗi đảo ngược. Mỗi cặp (i, j), i < j, góp vào cột j ở lượt xuôi
               và vào cột L-1-i ở lượt ngược (chính là hàng i của chuỗi gốc), nên không cần
               ghi đồng thời theo hàng (tránh tranh chấp atomic).
    minlag   : cặp bị bỏ khi |orig(i) - orig(j)| < minlag
    dmin     : đường chéo nhỏ nhất cần duyệt (1 khi chuỗi là các đoạn ghép; minlag khi liên tục)
    init     : giá trị khởi đầu của profile tương quan (-inf như bản tích hợp)
    """
    m = int(m); dmin = int(dmin)
    timing = _timing_start()
    s = time.perf_counter()
    gf = _diag_arrays(fwd)
    gr = _diag_arrays(rev)
    _sync(); timing['h2d'] = time.perf_counter() - s
    L = int(gf['inv'].size)
    s = time.perf_counter()
    cf = _unkey(_mp_cols_pass(gf, L, m, float(minlag), dmin, float(init)))
    cr = _unkey(_mp_cols_pass(gr, L, m, float(minlag), dmin, float(init)))[::-1]
    corr = cp.maximum(cf, cr)
    corr[cp.isnan(gf['inv'])] = cp.nan
    _sync(); timing['compute'] = time.perf_counter() - s
    s = time.perf_counter()
    out = {'corr': cp.asnumpy(corr)}
    timing['d2h'] = time.perf_counter() - s
    timing['vram_peak_mb'] = _pool_peak_mb()
    out['timing'] = timing
    return out


def diag_top1(g_arrays, m, excl):
    """Vét cạn theo đường chéo, cặp hợp lệ khi |i - j| > excl. Trả về tương quan tốt nhất mỗi đường chéo."""
    m = int(m); excl = int(excl)
    timing = _timing_start()
    s = time.perf_counter()
    g = _diag_arrays(g_arrays)
    _sync(); timing['h2d'] = time.perf_counter() - s
    L = int(g['inv'].size); dmin = excl + 1
    s = time.perf_counter()
    cov = _init_cov(g, L, m, dmin)
    best = cp.full(L, -cp.inf, dtype=cp.float64)
    bestr = cp.zeros(L, dtype=cp.int32)
    blocks = (L - dmin + _THREADS - 1) // _THREADS
    f = _mod().get_function('diag_best')
    R = _row_chunk(L)
    for r0 in range(0, max(0, L - dmin), R):
        r1 = min(L, r0 + R)
        f((blocks,), (_THREADS,), (g['drb'], g['dcb'], g['drf'], g['dcf'], g['inv'], cov,
                                   np.int32(L), np.int32(dmin), np.int32(r0), np.int32(r1), best, bestr))
    _sync(); timing['compute'] = time.perf_counter() - s
    s = time.perf_counter()
    out = {'best': cp.asnumpy(best), 'row': cp.asnumpy(bestr).astype(np.float64)}
    timing['d2h'] = time.perf_counter() - s
    timing['vram_peak_mb'] = _pool_peak_mb()
    out['timing'] = timing
    return out
