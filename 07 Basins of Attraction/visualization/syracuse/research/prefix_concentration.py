"""Deterministic floating-point diagnostics of the intermediate affine law.
No beam pruning. Full cyclic geometric filters; not rounding certificates.
The high-digit block size is 3**m, the exponent period is 2*3**(m-1).
"""
import argparse, csv, math
import numpy as np
from scipy.signal import lfilter


def cycle_filter(b, alpha, beta):
    """Periodic solution x[i] = alpha*b[i-1]+beta*x[i-1]."""
    v = np.roll(b, 1, axis=-1)
    y = lfilter([alpha], [1., -beta], v, axis=-1)
    length = b.shape[-1]
    y += y[..., -1:] * (beta**np.arange(1,length+1))/(1-beta**length)
    return y


def orbit(q, length, start, mul, add):
    v=np.empty(length,dtype=np.int64)
    x=start
    for i in range(length):
        v[i]=x
        x=(mul*x+add)%q
    assert x==start
    return v


def prefix(k,m):
    L=2*3**(m-1)
    p=np.zeros((L,3**m));p[0,0]=1
    aa=np.arange(L)[:,None]
    for i in range(1,k+1):
        Q=3**(i+m); period=2*Q//3
        units=orbit(Q,period,1,2,0)
        b=np.zeros((L,Q));b[:,1::3]=p
        ii=np.arange(period)[None,:]
        # s = a+i is invariant for p_a(i)= (b_{a-1}(i+1)+p_{a-1}(i+1))/2.
        z=b[(aa-ii)%L,units[None,:]]
        z=cycle_filter(z[:,::-1],.5,.5)[:,::-1]
        p=np.zeros((L,Q));p[:,units]=z[(aa+ii)%L,ii]
    return p


def mixture(p,m,single=False):
    L,Q=p.shape
    chart=orbit(Q,Q,0,4,1)
    aa=np.arange(L)[:,None];ii=np.arange(Q)[None,:]
    # s=c+2i invariant for R_c(i)=.5 p_{c+2}(i-1)+.25 R_{c+2}(i-1).
    z=p[(aa-2*ii)%L,chart[None,:]]
    z=np.roll(z,1,axis=-1) if single else cycle_filter(z,.5,.25)
    out=np.empty_like(p);out[:,chart]=z[(aa+2*ii)%L,ii]
    return out


def affine_law(p,R,m):
    L,Q=p.shape;q=3**m;r=Q//q
    ph=np.fft.ifft(p.reshape(L,q,r),axis=1)*q
    rh=np.fft.ifft(R.reshape(L,q,r),axis=1)*q
    wh=np.zeros((L,q),dtype=complex)
    omega=np.arange(q);a=np.arange(L)
    for b in range(L):
        # positive Fourier convention, t=2^b*(x-y)/r.
        corr=np.einsum('afc,fc->af',rh,ph[b].conj(),optimize=True)
        wh[(b-a)%L,:]+=r*corr[:,(omega*pow(2,b,q))%q]
    W=np.fft.fft(wh,axis=1).real/q
    return W,wh,ph,rh


def diagnostics(k,m,single=False):
    p=prefix(k,m);R=mixture(p,m,single)
    W,wh,ph,rh=affine_law(p,R,m)
    L,q=W.shape;r=3**k;u=np.arange(q)%3!=0
    mass=float(W.sum())
    j2=L*np.sum(abs(wh[:,u])**2)
    full=math.sqrt(L*q*np.sum(W**2))
    mult=math.sqrt(L*np.sum(W.sum(axis=1)**2))
    ap=r*np.sum(abs(ph[:,u,:])**2);ar=r*np.sum(abs(rh[:,u,:])**2)
    upper=math.sqrt(L*ap*ar)
    assert np.min(W)>-1e-10 and abs(p.sum()-1)<1e-11
    assert abs(R.sum()-(1 if single else 2/3))<1e-11
    assert math.sqrt(j2)<=upper+1e-10
    coarse=W.reshape(L,3,q//3).sum(axis=1)
    collision=L*q*(np.sum(W**2)-np.sum(coarse**2)/3)
    assert abs(j2-collision)<1e-9*max(1,j2)
    centered=W-W.reshape(L,3,q//3).mean(axis=1)[:,None,:].repeat(3,axis=1).reshape(L,q)
    mixed=np.sqrt(q*np.sum(centered**2,axis=1)).sum()
    return dict(k=k,m=m,n=k+m,channel='g2' if single else 'energy',mass=mass,mixed_primitive=float(mixed),
                joint_primitive=math.sqrt(j2),joint_full=full,multiplier_norm=mult,
                prefix_block_energy=float(ap),mixture_block_energy=float(ar),block_upper=upper,
                conditional_collision_defect=j2/mult**2 if mult else 0.)


def direct_transfer(k,m,single=False):
    """Independent small-level enumeration, summing finite exponent periods."""
    from collections import defaultdict
    Q=3**(k+m);out=defaultdict(float)
    if single: out[(4%Q,1%Q)]=1.
    else:
        for j in range(1,Q+1):
            v=pow(4,j,3*Q);out[(v%Q,((v-1)//3)%Q)]+=2*4.**(-j)/(1-4.**(-Q))
    for _ in range(k):
        L=2*Q//3;out2=defaultdict(float);q=Q//3
        w=[2.**(-a)/(1-2.**(-L)) for a in range(1,L+1)]
        for (u,t),mass in out.items():
            if not mass:continue
            for a,wa in enumerate(w,1):
                for b,wb in enumerate(w,1):
                    if not wa*wb:continue
                    v=pow(2,b-a,Q)*u%Q;z=(v+pow(2,b,Q)*t-1)%Q
                    if z%3==0:out2[(v%q,z//3)]+=3*wa*wb*mass
        out=out2;Q=q
    L=2*Q//3;W=np.zeros((L,Q));logs={pow(2,e,Q):e for e in range(L)}
    for (u,t),mass in out.items():W[logs[u],t]=mass
    return W


def self_test():
    count=0;worst=0.
    for k,m in [(0,1),(0,2),(1,1),(1,2),(2,1)]:
        p=prefix(k,m)
        for single in [False,True]:
            W,*_=affine_law(p,mixture(p,m,single),m)
            ref=direct_transfer(k,m,single)
            worst=max(worst,float(np.max(abs(W-ref))));count+=W.size
            assert np.max(abs(W-ref))<1e-12,(k,m,single,W,ref)
    print(f'{count} states compared; max absolute residual {worst:.3g}')


def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--output');ap.add_argument('--self-test',action='store_true');args=ap.parse_args()
    if args.self_test:self_test();return
    rows=[]
    for m,kmax in [(1,13),(2,11),(3,9),(4,7),(5,4)]:
        for k in range(kmax+1):
            row=diagnostics(k,m);rows.append(row)
            print(k,m,*(f'{row[x]:.7g}' for x in ['joint_primitive','joint_full','multiplier_norm','block_upper']),flush=True)
    if args.output:
        with open(args.output,'w',newline='') as f:w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)

if __name__=='__main__':main()
