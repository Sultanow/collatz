#!/usr/bin/env python3
"""Exact rational tests of binary coding and normalized Hellinger identity."""
from fractions import Fraction as F
from itertools import combinations
from collections import defaultdict
from partner_rarity import bits, Scale, alignment

def mod(x,q):
    x=F(x);return x.numerator*pow(x.denominator,-1,q)%q

def v2(x):
    x=abs(x);return (x&-x).bit_length()-1

# Compare the finite parity coding with every residue and exact inverse word data.
code_checks=0
for D in range(1,13):
    seen=set()
    for k in range(1,D+1):
        for cuts in combinations(range(1,D),k-1):
            ds=(0,)+cuts+(D,);a=[ds[i+1]-ds[i] for i in range(k)]
            g=0
            for i,z in enumerate(a):g=(g<<z)+3**i
            x=g*pow(3,-(k-1),1<<D)%(1<<D)
            c=bits(x,D); expected=[]
            for z in reversed(a):expected += [1]+[0]*(z-1)
            assert c==expected and x not in seen
            seen.add(x);code_checks+=1
    assert len(seen)==2**(D-1)

# Exact rational normalization of Hellinger weight / (sqrt(3)/2)^discord.
transfer_checks=0
for e in range(-3,4):
    u=F(3)**e
    for t in (F(-4,3),F(-1),F(0),F(1,3),F(2),F(7,9),F(16)):
        for n in range(1,9):
            total=F(0);zero=0
            for x0 in range(1<<n):
                y0=mod(u*x0+t,1<<n);x,y=x0,y0
                U,V=u,t;mass=F(1);mismatches=0
                for _ in range(n):
                    a,b=x&1,y&1
                    assert b==(a+mod(V,2))%2
                    if a!=b:mass*=F(1,2);mismatches+=1
                    else:mass*=F(3,4) if a else F(1,4)
                    U1=F(3)**(b-a)*U;V1=(3*a*U1+3**b*V-3*b)/2
                    assert V1.denominator%2
                    x=3*(x-1)//2 if a else x//2;y=3*(y-1)//2 if b else y//2
                    U,V=U1,V1
                total+=mass;zero+=int(mismatches==0)
            assert total==1
            if u!=1:assert zero<=2**min(n,v2((u-1).numerator))
            else:assert zero==((1<<n) if mod(t,1<<n)==0 else 0)
            transfer_checks+=1

# Independent small-word congruence enumerations; test both orientations and scales.
wordsets={}
for s in (1,2,3):
    sc=Scale(s,.85,1000);rows=[]
    for k in sc.K:
        if k>10:continue
        D=sc.D[k]
        for cuts in combinations(range(1,D),k-1):
            ds=(0,)+cuts+(D,)
            if any(ds[i]<=sc.D[i] for i in range(1,k)):continue
            g=0
            for i in range(1,k+1):g=(g<<(ds[i]-ds[i-1]))+sc.P[i-1]
            if sc.good(k,g):rows.append((k,g))
    wordsets[s]=(sc,rows)
pair_checks=0;compatible=0;zero_checks=0
for s,(short,ws) in wordsets.items():
    byk=defaultdict(list)
    for k,g in ws:byk[k].append(g)
    for c,(long,vs) in wordsets.items():
        for l,V in vs:
            x=F(V,1<<long.D[l])
            for k,gs in byk.items():
                if k>l:continue
                for j in (1,-1,2,-2,3,-3):
                    target=(x-(F(4)**j-1)/3)/(F(4)**j)
                    tar=mod(target*(1<<short.D[k]),3**k)
                    expected=[g for g in gs if (g-tar)%3**k==0]
                    found=[];short.candidates(k,tar,found=found)
                    assert sorted(found)==sorted(expected)
                    pair_checks+=1
                    for W in found:
                        h=alignment(short,long,k,l,W,V,j);compatible+=1
                        if h['m'] and h['discord']==0:
                            e=long.D[l]-short.D[k]+2*j;L=max(long.D[l],short.D[k]-2*j)
                            C=(F(4)**j-1)/3;T=(1<<L)*C+h['carry']*3**k
                            t=T/3**(l-1) if e>=0 else -T/3**(k-1)
                            d=abs(e);n0=sum(bits(mod(t,1<<d),d)) if d else 0
                            exponent=(k-l if e>=0 else l-k)+n0
                            if j%3**k!=0:assert exponent!=0
                            zero_checks+=1
print('Exact word/coding checks:',code_checks)
print('Exact Hellinger normalization tests:',transfer_checks)
print('Independent direct partner comparisons:',pair_checks)
print('Compatible pairs checked:',compatible,'zero-discordance:',zero_checks)
