# Independent improvement: per-path ratio is fractional linear in s between 0 and Q/P,
# and fractional linear in c for fixed s, so only endpoints and included cusps are needed.
import numpy as np, time, sys, json
from c2_gamma import paths
up=lambda a:np.nextafter(a,np.inf)
dn=lambda a:np.nextafter(a,-np.inf)
K=int(sys.argv[1]); target=float(sys.argv[2]); P,Q,W=paths(K)
def rootbound(x):
    r=up(x**(1./K))
    def lowerpower(y):
        v=np.ones_like(y)
        for bit in bin(K)[2:]:
            v=dn(v*v)
            if bit=='1':v=dn(v*y)
        return v
    for _ in range(64):
        bad=lowerpower(r)<x
        if not np.any(bad):return r
        r=np.where(bad,up(r),r)
    raise RuntimeError('root verification failed')
def total(x):
    z=up(W*rootbound(x))
    return float(up(np.sum(z)*(1+len(z)*2.**-51)))
def ratio(n,d):return up(n/d)
def at(s,c):
    # Q and P are exact dyadics. Enclose P*s-Q before absolute value.
    lo=dn(dn(P*s)-Q); hi=up(up(P*s)-Q)
    distance=np.maximum(0,np.maximum(lo,-hi))
    return ratio(up(1+up(c*abs(s))),dn(1+dn(c*distance)))
cl=dn(2./3); ch=1.
cusp_lo=dn(Q/P); cusp_hi=up(Q/P)
S=float(max(2*np.max(cusp_hi)+1,50.))
tail=total(np.maximum.reduce([at(s,c) for s in (-S,S) for c in (cl,ch)]+[up(1/P)]))
q0=max(total(ratio(2.,dn(1+P))),total(up(1/P)))
# q=0 transform u=t/(1+t); each ratio to the 1/K is convex in u.
# for t<0 use |t|. For q !=0, bound all c in relaxed [2/3,1].
st=[(-S,S,cl,ch)];cells=0;worst=0.;start=time.time()
while st:
    s0,s1,c0,c1=st.pop();cells+=1
    ub=np.maximum.reduce([at(s,c) for s in (s0,s1) for c in (c0,c1)])
    if s0<=0<=s1:
        ub=np.maximum(ub,at(0,c0))
    included=(cusp_hi>=s0)&(cusp_lo<=s1)
    ub=np.maximum(ub,np.where(included,up(1+up(c1*cusp_hi)),0.))
    bound=total(ub)
    if bound<=dn(target):
        worst=max(worst,bound);continue
    if cells%1000==0:print('progress',cells,len(st),time.time()-start,flush=True)
    if cells>200000:raise RuntimeError('cell budget')
    if s1-s0>(c1-c0)*30:
        mid=(s0+s1)/2;assert s0<mid<s1;st.extend([(s0,mid,c0,c1),(mid,s1,c0,c1)])
    else:
        mid=(c0+c1)/2;assert c0<mid<c1;st.extend([(s0,s1,c0,mid),(s0,s1,mid,c1)])
print(json.dumps(dict(K=K,target=target,cells=cells,interior_upper=worst,tail_upper=tail,q0_upper=q0,success=bool(max(worst,tail,q0)<=dn(target)),seconds=time.time()-start)),flush=True)
