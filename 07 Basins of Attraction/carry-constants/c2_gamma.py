# Items 6-10: path enumeration, sampled maxima and interval branch-and-bound upper bounds for gamma_K
import numpy as np, itertools, json, time, sys
from fractions import Fraction as Fr
def paths(K):
    P=np.array([1.0]);Q=np.array([0.0]);W=np.array([1.0])
    for _ in range(K):
        P=np.concatenate([P/2,3*P/2]);Q=np.concatenate([Q/2,3*(Q+1)/2]);W=np.concatenate([W/4,3*W/4])
    return P,Q,W
def exact_check(K):
    st=[(Fr(1),Fr(0),Fr(1))]
    for _ in range(K): st=[(p/2,q/2,w/4) for p,q,w in st]+[(3*p/2,3*(q+1)/2,3*w/4) for p,q,w in st]
    return sum(w for _,_,w in st)==1, st
def G(s,c,P,Q,W,K): return np.sum(W*((1+c*abs(s))/(1+c*np.abs(P*s-Q)))**(1.0/K))
def G0(t,P,W,K): return np.sum(W*((1+t)/(1+P*t))**(1.0/K))
def sampled(K):
    P,Q,W=paths(K); best=(0,None)
    sgrid=np.concatenate([np.linspace(-4,20,4801),np.exp(np.linspace(np.log(20),np.log(1e6),400)),-np.exp(np.linspace(np.log(4),np.log(1e6),300))])
    cusps=np.unique(np.round(Q/P,12)); cusps=cusps[(cusps>-50)&(cusps<1e4)]
    sgrid=np.concatenate([sgrid,cusps[::max(1,len(cusps)//3000)],[0.0]])
    for c in [2/3,8/9,26/27,80/81,1.0]:
        for s in sgrid:
            v=G(s,c,P,Q,W,K)
            if v>best[0]: best=(v,(float(s),c))
    # q=0 lattice t=1,2,..
    b0=max((G0(t,P,W,K),t) for t in list(range(1,200))+[1e3,1e6,1e12])
    return best,b0
def cert(K,target,S=None,maxcells=400000):
    """Upper-bound sup over s in R, c in [2/3,1] of G; returns (certified?, cells, worst ub)"""
    P,Q,W=paths(K); e=1.0/K
    Y=Q/P
    if S is None: S=max(4*np.max(np.abs(Q)/P),50.0)
    # tail |s|>=S: per path Mobius-monotone in |s| => ratio <= max(value at S, 1/P) for both c ends; c monotone? bound with c-interval
    def path_ub(s0,s1,c0,c1):
        amax=max(abs(s0),abs(s1)); num=1+c1*amax
        dist=np.where(Y<s0,s0-Y,np.where(Y>s1,Y-s1,0.0))
        den=1+c0*P*dist
        return np.sum(W*(num/den)**e)
    tail=0.0
    for sgn in (1,-1):
        for c in np.linspace(2/3,1,65):
            atS=(1+c*S)/(1+c*np.maximum(P*S-np.abs(Q),0))
            r=np.maximum(atS,1/P)
            tail=max(tail,np.sum(W*r**e))
    # tail bound uses c-grid; add c-monotone guard by Lipschitz in c is not rigorous -> also check with c-interval worst case
    num=1+1.0*S; den=1+(2/3)*np.maximum(P*S-np.abs(Q),0)
    tail_crude=np.sum(W*np.maximum(num/den,1/P*1.5)**e)
    stack=[(-S,S,2/3,1.0)]; cells=0; worst=0
    while stack:
        s0,s1,c0,c1=stack.pop(); cells+=1
        if cells>maxcells: return False,cells,worst,tail,tail_crude
        ub=path_ub(s0,s1,c0,c1)
        if ub<=target: worst=max(worst,ub); continue
        mid=G((s0+s1)/2,(c0+c1)/2,P,Q,W,K)
        if mid>target: return False,cells,mid,tail,tail_crude
        if (s1-s0)*0.02>(c1-c0): stack+= [(s0,(s0+s1)/2,c0,c1),((s0+s1)/2,s1,c0,c1)]
        else: stack+=[(s0,s1,c0,(c0+c1)/2),(s0,s1,(c0+c1)/2,c1)]
    return True,cells,worst,tail,tail_crude
def main():
    res={}
    for K in [2,4,6]:
        ok,st=exact_check(K); P,Q,W=paths(K)
        res[f'exact_K{K}']=dict(weights_sum_to_one=ok,paths=len(st),
            float_vs_exact_maxdiff=max(abs(float(p)-a)+abs(float(q)-b) for (p,q,_),a,b in zip(st,P,Q)))
    print(res)
    for K in [12,14,16]:
        t0=time.time(); best,b0=sampled(K); P,Q,W=paths(K)
        res[f'K{K}']=dict(paths=len(P),sampled_max=float(best[0]),argmax=best[1],q0_lattice_max=float(b0[0]),q0_arg=b0[1],q0_limit_inf=float(np.sum(W*P**(-1/K))),seconds=round(time.time()-t0,1))
        print(K,res[f'K{K}'],flush=True)
    json.dump(res,open('c2_gamma_sampled.json','w'),indent=1,default=str)
    
if __name__=='__main__': main()
