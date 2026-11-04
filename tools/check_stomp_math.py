"""Independent equation check; does NOT execute the MATLAB adapter or UI.

NumPy implements the published one-dimensional recurrence. Its full profile
is checked against direct normalized window distances, including exact ties,
odd exclusion lengths, constants and large offsets. MATLAB tests remain the
runtime verification authority once a valid MATLAB license is available.
"""
import json
from pathlib import Path
import numpy as np

ROOT=Path(__file__).resolve().parents[1]


def reference_recurrence(raw,m):
    t=raw-raw[0]
    t=t/np.max(np.abs(t))
    n=len(t);L=n-m+1
    windows=np.lib.stride_tricks.sliding_window_view(t,m)
    valid=np.ptp(windows,axis=1)>0
    s1=np.r_[0,np.cumsum(t)];s2=np.r_[0,np.cumsum(t*t)]
    mu=(s1[m:]-s1[:-m])/m
    sig=np.sqrt(np.maximum(0,(s2[m:]-s2[:-m])/m-mu*mu))
    lost=valid & (sig==0);sig[lost]=np.std(windows[lost],axis=1)
    first=np.fft.ifft(np.fft.fft(np.r_[t,np.zeros(m)])*
                      np.fft.fft(np.r_[t[:m][::-1],np.zeros(n)])).real[m-1:n]
    last=first.copy();profile=np.full(L,np.inf);indices=np.zeros(L,dtype=int)
    for i in range(L):
        if i:
            last[1:]=last[:-1]-t[:L-1]*t[i-1]+t[m:]*t[i+m-1]
            last[0]=first[i]
        if valid[i]:
            with np.errstate(divide='ignore',invalid='ignore'):
                d2=2*(m-(last-m*mu*mu[i])/(sig*sig[i]))
            assert np.all(np.isfinite(d2[valid]))
            distances=np.sqrt(np.maximum(0,d2));distances[~valid]=np.inf
            distances[max(0,i-m//2):min(L,i+m//2+1)]=np.inf
            indices[i]=np.argmin(distances);profile[i]=distances[indices[i]]
    return profile,indices


def direct_oracle(t,m):
    windows=np.lib.stride_tricks.sliding_window_view(t,m)
    means=windows.mean(axis=1);sigma=windows.std(axis=1)
    valid=sigma>0
    z=np.zeros_like(windows);z[valid]=(windows[valid]-means[valid,None])/sigma[valid,None]
    profiles=np.full(len(z),np.inf)
    for i in np.flatnonzero(valid):
        eligible=valid & (np.abs(np.arange(len(z))-i)>m//2)
        profiles[i]=np.min(np.linalg.norm(z[eligible]-z[i],axis=1))
    return profiles


def main():
    rng=np.random.default_rng(41);cases=[]
    for m in [4,8,9,15,32,40]:
        for seed in [1,7,21]:
            t=np.random.default_rng(seed).standard_normal(100)
            cases.append((f'random_seed{seed}',t,m))
    t=rng.standard_normal(140);t[40:82]=2;cases.append(('constant_windows',t,24))
    q=np.sin(np.arange(24)/3);t=rng.standard_normal(140);t[:24]=q;t[-24:]=q
    cases.append(('edge_motif_tie',t,24))
    cases.append(('large_offset',1e10+np.arange(150)+np.sin(np.arange(150)/4),16))
    cases.append(('periodic_ties',np.tile([1,-1],70).astype(float),16))
    records=[]
    for name,t,m in cases:
        profile,index=reference_recurrence(t,m);oracle=direct_oracle(t,m)
        finite=np.isfinite(oracle);error=np.max(np.abs(profile[finite]-oracle[finite]))
        tolerance=3e-5 if name=='large_offset' else 2e-6
        assert np.all(np.isinf(profile[~finite]))
        assert error<tolerance,(name,m,error)
        i=int(np.argmin(profile));j=int(index[i]);assert abs(i-j)>m//2
        records.append(dict(case=name,n=len(t),m=m,max_profile_error=float(error),passed=True))
    report=dict(scope='NumPy equation check against a direct oracle; MATLAB runtime/UI NOT verified',cases=records)
    (ROOT/'results/stomp_equation_checks.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    print(f'STOMP_EQUATION_CHECKS={len(records)} MAX_ERROR={max(r["max_profile_error"] for r in records):.3g}')


if __name__=='__main__':main()
