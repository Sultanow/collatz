"""Finite exact return counts and rigorous tilted-tail bounds at h0=2y+1.

Return paths have equal division totals D. For given k,D,Gamma of A,
Gamma_B = 2 Gamma_A + 2**D - 3**k. The word numerator is injective at
fixed k,D. Check first returns by the exact rational affine recursion.
This certifies each finite-length coefficient, NOT the infinite return tail.
"""
from fractions import Fraction as F
from math import comb
import argparse,csv
from pathlib import Path


def words(k,D):
    if k==1:
        yield (D,)
    else:
        for a in range(1,D-k+2):
            for tail in words(k-1,D-a):
                yield (a,)+tail


def gamma(A):
    g=0;p=1
    for a in A:
        g=(g<<a)+p;p*=3
    return g


def trace(A,B):
    u,t=F(2),F(1);out=[(u,t)]
    for a,b in zip(A,B):
        u=F(2)**(b-a)*u;t=(u+2**b*t-1)/3
        assert u.denominator%3 and t.denominator%3
        out.append((u,t))
    assert out[-1]==out[0]
    return out


def tilted_tail(k,L):
    # P_*(D_k > L), via the negative-binomial distribution.
    return 1-sum((F(3**k*comb(s-1,k-1),4**s) for s in range(k,L+1)),F(0))


def evaluate(k,Dmax):
    if k==1:return F(3,4),F(3,4),1,1,((1,),(1,),1)
    lo=F(0);count=0;returns=0;first_example=None
    for D in range(k,Dmax+1):
        vals={gamma(A):A for A in words(k,D)}
        assert len(vals)==comb(D-1,k-1)
        for g,A in vals.items():
            B=vals.get(2*g+2**D-3**k)
            if B is None:continue
            returns+=1
            tr=trace(A,B)
            assert B[-1]==1
            if tr[0] in tr[1:-1]:continue
            assert A[-1]>=2
            count+=1
            lo+=F(3**k,4**D)
            if first_example is None:first_example=(A,B,D)
    # First returns of length >=2 require a_k >=2. Conditional on this
    # event D_k has the tilted negative-binomial law shifted by 1.
    hi=min(F(1,4),lo+F(1,4)*tilted_tail(k,Dmax-1))
    return lo,hi,count,returns,first_example


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--k-max',type=int,default=8)
    ap.add_argument('--extra',type=int,default=14)
    ap.add_argument('--output',type=Path,default=Path('exact_return_cycles.csv'))
    a=ap.parse_args()
    if not 1<=a.k_max<=10 or not 0<=a.extra<=16:raise ValueError('Conservative enumeration limits')
    from decimal import Decimal,localcontext,ROUND_FLOOR,ROUND_CEILING
    def dec(x,rounding):
        with localcontext() as c:
            c.prec=18;c.rounding=rounding
            return str(Decimal(x.numerator)/Decimal(x.denominator))
    rows=[]
    for k in range(1,a.k_max+1):
        Dmax=k+a.extra
        lo,hi,count,returns,ex=evaluate(k,Dmax)
        row=dict(k=k,Dmax=Dmax,first_return_pairs=count,all_return_pairs=returns,
                 lower_exact=str(lo),upper_exact=str(hi),lower=dec(lo,ROUND_FLOOR),upper=dec(hi,ROUND_CEILING),example=repr(ex) if ex else '')
        rows.append(row);print(row,flush=True)
    with a.output.open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
if __name__=='__main__':main()
