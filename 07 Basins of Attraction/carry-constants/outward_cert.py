import numpy as np, json, time, sys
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
            if bit=='1': v=dn(v*y)
        return v
    for _ in range(64):
        bad=lowerpower(r)<x
        if not np.any(bad):return r
        r=np.where(bad,up(r),r)
    raise RuntimeError('root verification failed')
def total(x):
    z=up(W*rootbound(x))
    # positive normal numbers; bound rounding even for sequential summation
    return float(up(np.sum(z)*(1+len(z)*2.**-51)))
cl=dn(2./3); ch=1.
S=float(max(2*np.max(Q/P)+1,50.))
y=dn(dn(P*S)-Q); assert np.all(y>0)
def ratio(num,den):return up(num/den)
tail=total(np.maximum.reduce([ratio(up(1+up(c*S)),dn(1+dn(c*y))) for c in (cl,ch)]+[up(1/P)]))
# q=0, x=t/(1+t) in [1/2,1); G0 convex, endpoints t=1 and infinity
q0=max(total(ratio(2.,dn(1+P))),total(up(1/P)))
st=[(-S,S,cl,ch)];cells=0;worst=0.;start=time.time()
while st:
 s0,s1,c0,c1=st.pop();cells+=1
 d=np.maximum(0,np.maximum(dn(dn(P*s0)-Q),dn(Q-up(P*s1))))
 ub=total(ratio(up(1+up(c1*max(abs(s0),abs(s1)))),dn(1+dn(c0*d))))
 if ub<=dn(target):
  worst=max(worst,ub);continue
 if cells>200000:raise RuntimeError('cell budget')
 if s1-s0>(c1-c0)*30:
  mid=(s0+s1)/2;st.extend([(s0,mid,c0,c1),(mid,s1,c0,c1)])
 else:
  mid=(c0+c1)/2;st.extend([(s0,s1,c0,mid),(s0,s1,mid,c1)])
print(json.dumps(dict(K=K,target=target,cells=cells,interior_upper=worst,tail_upper=tail,q0_upper=q0,success=bool(max(worst,tail,q0)<=dn(target)),seconds=time.time()-start)),flush=True)
