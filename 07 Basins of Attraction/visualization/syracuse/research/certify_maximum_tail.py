#!/usr/bin/env python3
"""Exact scalar-mass reference and small-level direct first-passage checks.
Conservative rounding certificates for the fixed-point recursion and cyclic filter.
"""
from fractions import Fraction as F
from decimal import Decimal, localcontext, ROUND_FLOOR, ROUND_CEILING
from functools import lru_cache
from pathlib import Path
import csv, math
P=2**63
ROOT=Path(__file__).resolve().parent

def first_cross_stats(n,b):
    # Independent forward division-total recursion. States with no feasible
    # future crossing are discarded; the missing probability cannot contribute.
    lim=(3**n).bit_length()-1
    s=b.bit_length()-1
    live={0:F(1)}; result=F(0); coverage=F(0)
    for k in range(1,n+1):
        nxt={}
        for d,p in live.items():
            for a in range(1,lim-s-d-(n-k)+1):
                d1=d+a; p1=p/F(2**a)
                if 3**k> b*2**d1:
                    result+=p1; coverage+=p1*F(3**k,2**d1)
                else: nxt[d1]=nxt.get(d1,F(0))+p1
        live=nxt
    return result,coverage

def first_cross_mass(n,b):return first_cross_stats(n,b)[0]

@lru_cache(None)
def full(n):
    if n==0:return (F(1),)
    q=3**n; period=2*q//3; prev=full(n-1); out=[F(0)]*q
    for a in range(1,period+1):
        inv=pow(pow(2,a,q),-1,q); weight=F(2**(period-a),2**period-1)
        for y,p in enumerate(prev):out[inv*(1+3*y)%q]+=weight*p
    return tuple(out)

@lru_cache(None)
def direct(n,b):
    q=3**n; out=[F(0)]*q; s=b.bit_length()-1; lim=q.bit_length()-1
    def visit(k,d,off):
        if k and 3**k>b*2**d:
            mult=3**k*pow(pow(2,d,q),-1,q)%q
            for y,p in enumerate(full(n-k)):out[(off+mult*y)%q]+=p/F(2**d)
            return
        if k==n:return
        for a in range(1,lim-s-d-(n-k-1)+1):
            D=d+a; B=(off+3**k*pow(pow(2,D,q),-1,q))%q
            visit(k+1,D,B)
    visit(0,0,0)
    assert sum(out)==first_cross_mass(n,b)
    return out

def direct_collision(n,b):
    q=3**n; p=direct(n,b); out=F(0); first=F(0)
    for j in range(1,q+1):
        power=pow(4,j,3*q); u=power%q; t=(power-1)//3
        dot=sum(p[x]*p[(u*x+t)%q] for x in range(q))
        if j==1:first=q*dot/2
        out+=F(2*4**(q-j),4**q-1)*dot*q
    return out,first

def decimal(f,direction):
    with localcontext() as ctx:
        ctx.prec=80; ctx.rounding=direction
        return str((Decimal(f.numerator)/Decimal(f.denominator)).quantize(Decimal('1e-20')))

rows=list(csv.DictReader(open(ROOT/'maximum_tail_raw.csv')));results=[];checks=0
for row in rows:
    n,b,q,m,d,d1=[int(x) for x in row.values()]; assert q==3**n
    mass,coverage=first_cross_stats(n,b); L=2*n*n+n; e=F(L,P); ml=F(m,P)
    assert 0<=mass-ml<=q*e
    lo=F(q*d,P**2); lo1=F(q*d1,2*P**2)
    hi=lo+q*F(4,3)*(e+F(1,P))*mass
    hi1=lo1+q*e*mass
    if mass==0: assert lo==lo1==0
    if n<=5:
        exact,exact1=direct_collision(n,b)
        assert lo<=exact<=hi and lo1<=exact1<=hi1
        checks+=1
    results.append(dict(n=n,b=b,mass_exact=str(mass),mass_decimal=decimal(mass,ROUND_FLOOR),tilted_coverage_exact=str(coverage),tilted_coverage_decimal=decimal(coverage,ROUND_FLOOR),D_lower=decimal(lo,ROUND_FLOOR),D_upper=decimal(hi,ROUND_CEILING),j1_lower=decimal(lo1,ROUND_FLOOR),j1_upper=decimal(hi1,ROUND_CEILING)))
with open(ROOT/'maximum_tail_certified.csv','w') as f:
    w=csv.DictWriter(f,fieldnames=results[0].keys());w.writeheader();w.writerows(results)
print(f'{len(rows)} exact scalar mass checks; {checks} exact direct collision and j=1 checks passed.')
print('Level 17:')
for row in results:
    if row['n']==17: print(row)
