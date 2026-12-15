"""Finite exact sum-conditioned primitive Fourier energy (small n).

Counts compositions of s into n positive parts in integer arithmetic;
uses the difference of the two collision energies of the SAME conditional
law projected to resolutions n and n-1 (not conditioning D_{n-1}=s).
"""
from fractions import Fraction
from math import comb
import argparse
import csv
import sys

import numpy as np


def conditioned(nmax=8, smax=24):
    if nmax < 1 or nmax > 12 or smax < nmax:
        raise ValueError('Require 1 <= nmax <= 12 and smax >= nmax')
    if max(comb(smax-1,n-1) for n in range(1,nmax+1)) >= 2**63:
        raise OverflowError('Composition counts may overflow int64')
    prev={0: np.ones(1,dtype=np.int64)}
    for n in range(1,nmax+1):
        q=3**n
        if q*q >= 2**63:
            raise OverflowError('Modular product may overflow int64')
        base=1+3*np.arange(q//3,dtype=np.int64)
        idx={a:(base*pow(2,-a,q))%q for a in range(1,smax-n+2)}
        cur={}
        for s in range(n,smax+1):
            c=np.zeros(q,dtype=np.int64)
            for a in range(1,s-n+2):
                if s-a in prev:
                    c[idx[a]] += prev[s-a]
            N=comb(s-1,n-1)
            assert int(c.sum()) == N
            coarse=c.reshape(3,-1).sum(axis=0)
            hi=sum(int(x)**2 for x in c)
            low=sum(int(x)**2 for x in coarse)
            E=Fraction(q*hi-(q//3)*low,N*N)
            assert E>=0
            p=Fraction(N,2**s)
            yield n,s,N,E,p*p*E
            cur[s]=c
        prev=cur


def self_test():
    from itertools import combinations
    from collections import Counter
    for n,s,N,E,_ in conditioned(4,8):
        q=3**n
        residues=Counter()
        for cuts in combinations(range(1,s),n-1):
            partials=(*cuts,s)
            residue=sum(3**j*pow(2,-D,q) for j,D in enumerate(partials))%q
            residues[residue]+=1
        coarse=Counter()
        for x,c in residues.items():
            coarse[x%(q//3)]+=c
        assert sum(residues.values())==N
        assert E==Fraction(q*sum(c*c for c in residues.values())-(q//3)*sum(c*c for c in coarse.values()),N*N)


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--n-max',type=int,default=8)
    ap.add_argument('--s-max',type=int,default=24)
    ap.add_argument('--self-test',action='store_true')
    args=ap.parse_args()
    if args.self_test:
        self_test()
        print('exact composition enumeration tests passed')
        return
    writer=csv.writer(sys.stdout)
    writer.writerow(['n','s','compositions','E_conditioned_exact','p_squared_E_exact','E_conditioned','p_squared_E'])
    for n,s,N,E,e in conditioned(args.n_max,args.s_max):
        writer.writerow([n,s,N,str(E),str(e),float(E),float(e)])

if __name__=='__main__':
    main()
