#!/usr/bin/env python3
"""Finite exact tests of the stripped-carry invariant and the endpoint bound.
The real-block drift theorem is analytic, not inferred from these tests.
"""
from fractions import Fraction as F
from itertools import product
import random, math, json, argparse

def p3(q): return F(3)**q

def step(x):
    a=parity(x);return (3**a)*(x-a)/2

def parity(x):
    assert x.denominator%2==1
    return x.numerator%2

def valuation2(x):
    assert x
    n=abs(x.numerator);d=x.denominator
    return (n&-n).bit_length()-(d&-d).bit_length()

def gamma(w):
    g=0;D=0
    for i,a in enumerate(w): g=(g<<a)+3**i; D+=a
    return g,D

def check_pair(k,l,dw,dv,W,V,j):
    cj=(F(4)**j-1)/3; L=max(dv,dw-2*j); e=dv-dw+2*j
    Z=(F(V,2**dv)-F(4)**j*F(W,2**dw)-cj)*2**L/3**k
    if Z.denominator!=1:return None
    if e>=0:
        d=e;dx,dy=dw,dv;nx,ny=k,l;x,y=F(W,3**(k-1)),F(V,3**(l-1));q=k-l
        t=Z*p3(1+k-l);C=F(2**L,3**(l-1))*cj
    else:
        d=-e;dx,dy=dv,dw;nx,ny=l,k;x,y=F(V,3**(l-1)),F(W,3**(k-1));q=l-k
        t=-3*Z;C=-F(2**L,3**(k-1))*cj
    m=min(dx,dy-d)
    if m<=0:return None
    assert valuation2(C)==d+m
    assert y==2**d*p3(q)*x+t+C
    hy=ny;hx=nx
    for i in range(d):
        a=parity(y);assert a==parity(t)
        y=step(y);t=step(t);C*=F(3**a,2);q+=a;hy-=a
        assert (t/p3(min(q,0))).denominator==1
        assert y==2**(d-i-1)*p3(q)*x+t+C
    assert q==hx-hy
    r=0;maxq=abs(q)
    for i in range(m):
        assert y==p3(q)*x+t+C
        assert valuation2(C)==m-i
        assert (t/p3(min(q,0))).denominator==1
        assert q!=0 or t!=0
        a,b=parity(x),parity(y);assert b==(a+parity(t))%2
        r+=a!=b
        qnew=q+b-a; tnew=(3*a*p3(qnew)+3**b*t-3*b)/2
        x,y=step(x),step(y);C*=F(3**b,2);hx-=a;hy-=b;q,t=qnew,tnew
        assert q==hx-hy
        maxq=max(maxq,abs(q))
    assert y==p3(q)*x+t+C
    assert (t/p3(min(q,0))).denominator==1
    assert q!=0 or t!=0
    assert valuation2(C)==0
    assert min(dx-m,dy-d-m)==0 and abs(dx-(dy-d))==2*abs(j)
    assert min(x,y)==0
    assert max(x,y)<=2**(2*abs(j))
    assert 1+abs(t)/max(F(1),p3(q))<=2**(4*abs(j)+3)
    return {'m':m,'discord':r,'max_abs_slope_exponent':maxq,'j':j}

def exhaustive():
    # Arbitrary compositions of lengths 1..4 and entries 1..3,
    # including pairs not selected by any first-passage restriction.
    data=[]
    for k in range(1,5):
        for w in product(range(1,4),repeat=k):
            W,D=gamma(w);data.append((k,W,D))
    count=0;zeros=0;maxq=0;maxm=0
    for k,W,dw in data:
        for l,V,dv in data:
            if k>l:continue
            for j in (-3,-2,-1,1,2,3):
                out=check_pair(k,l,dw,dv,W,V,j)
                if out is not None:
                    count+=1;zeros+=out['discord']==0;maxq=max(maxq,out['max_abs_slope_exponent']);maxm=max(maxm,out['m'])
    return {'checked_compatible_pairs':count,'zero_discordance_pairs':zeros,'maximum_m':maxm,'maximum_abs_slope_exponent':maxq}

def verify_states():
    count=0
    for q in range(-9,10):
        for z in range(-200,201):
            t=z*p3(min(q,0));u=p3(q)
            for a in (0,1):
                b=(a+parity(t))%2;qn=q+b-a;un=p3(qn)
                tn=(3*a*un+3**b*t-3*b)/2
                assert (tn/p3(min(qn,0))).denominator==1
                P=1+abs(t)/max(F(1),u);Pn=1+abs(tn)/max(F(1),un)
                assert F(1,4)<=Pn/P<=F(5,2)
                if a==b and q:
                    assert tn/(1-un)==F(3**a,2)*(t/(1-u)-a)
                count+=1
    return count

if __name__=='__main__':
    out=exhaustive();out['exact_lattice_and_potential_transitions']=verify_states();print(json.dumps(out,indent=2))
