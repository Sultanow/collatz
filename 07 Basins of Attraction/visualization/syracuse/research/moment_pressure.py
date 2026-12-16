"""Exact admissible first-return counts; finite pressure is a divergence test."""
from exact_return_cycles import words, gamma, trace
from collections import Counter
from math import comb, log
import csv
from pathlib import Path

def count_returns(kmax=8, extra=14):
    out=Counter({(1,1):1})
    for k in range(2,kmax+1):
        for D in range(k,k+extra+1):
            vals={gamma(a):a for a in words(k,D)}
            assert len(vals)==comb(D-1,k-1)
            for g,A in vals.items():
                B=vals.get(2*g+2**D-3**k)
                if B is None:continue
                tr=trace(A,B)
                if tr[0] not in tr[1:-1]:out[k,D]+=1
    return out

def pressure(p,counts):return sum(c*3**((2*p-1)*k)*2**(-2*p*D) for (k,D),c in counts.items())

def root(counts):
    # The self-loop increases, other paths may decrease; bracket near p*;
    # this root is a numerical diagnostic, not used as a certified bound.
    lo,hi=1.,log(3)/log(2.25)
    assert pressure(lo,counts)<1<pressure(hi,counts)
    for _ in range(60):
        mid=(lo+hi)/2
        if pressure(mid,counts)>1:hi=mid
        else:lo=mid
    return (lo+hi)/2

if __name__=='__main__':
    c=count_returns()
    with open('return_pressure_counts.csv','w',newline='') as f:
        w=csv.writer(f);w.writerow(['k','D','count']);w.writerows((k,D,v) for (k,D),v in sorted(c.items()))
    for k in range(5,9):
        d={key:v for key,v in c.items() if key[0]<=k};print(k,sum(d.values()),root(d),pressure(log(3)/log(2.25),d))
