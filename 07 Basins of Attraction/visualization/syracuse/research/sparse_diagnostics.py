#!/usr/bin/env python3
"""Narrow-window tilted partner diagnostics (Monte Carlo, not a proof).
Each arithmetic candidate and stripped-carry endpoint test is exact.
"""
import argparse, json, random
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from partner_rarity import Scale
from verify_carry_potential import check_pair

def iroot(x,n):
    lo,hi=0,1<<((x.bit_length()+n-1)//n)
    while lo+1<hi:
        m=(lo+hi)//2
        if m**n<=x:lo=m
        else:hi=m
    return lo

def run(arg):
    s,c,N=arg
    short=Scale(s,.2,1000);long=Scale(c,.2,1000)
    # alpha=1/10; the default decoder uses alpha=1/5.
    for scale in (short,long):
        scale.upper={k:iroot(scale.P[k]**10*scale.b,10) for k in scale.K}
    rng=random.Random(202612161300+100*s+c)
    counts=Counter();hits=[];survival=Counter()
    for _ in range(N):
        sample=long.sample(rng)
        if sample is None:counts['censored']+=1;continue
        l,V=sample
        if not long.good(l,V):continue
        counts['good']+=1
        Q=long.P[l];x=(V*long.inv[l])%Q
        for j in (1,2,3):
            u=4**j;t=(u-1)//3
            for sign,target in ((j,(u*x+t)%Q),(-j,(pow(u,-1,Q)*(x-t))%Q)):
                for k in short.K:
                    if k>l:continue
                    found=[]
                    short.candidates(k,(target<<short.D[k])%short.P[k],survival if sign==-1 else None,found)
                    for W in found:
                        out=check_pair(k,l,short.D[k],long.D[l],W,V,-sign)
                        assert out is not None
                        counts['pairs']+=1
                        counts['zero']+=out['discord']==0
                        counts['sparse_10pct']+=0<10*out['discord']<=out['m']
                        counts['j1']+=abs(sign)==1
                        hits.append(dict(k=k,l=l,**out))
    return dict(s=s,c=c,draws=N,counts=dict(counts),hits=hits,survival=dict(survival))

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--draws',type=int,default=100000);p.add_argument('--adjacent',type=int,default=50000);p.add_argument('--workers',type=int,default=5);p.add_argument('--output',default='sparse_diagnostics.json');a=p.parse_args()
    jobs=[(s,s,a.draws) for s in (6,8,10,12)]+[(s,c,a.adjacent) for s,c in ((8,9),(9,8))]
    with ProcessPoolExecutor(max_workers=a.workers) as pool:
        results=list(pool.map(run,jobs))
    with open(a.output,'w') as f:json.dump(results,f,indent=2)
    for r in results:print(r['s'],r['c'],r['draws'],r['counts'])
