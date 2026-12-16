#!/usr/bin/env python3
"""Exact integer partner tests on simulated tilted first-passage words.
Sampling error is not an interval certificate for the infinite-depth theorem."""
import argparse, csv, math, random, json
from collections import Counter
from concurrent.futures import ProcessPoolExecutor

MU=math.log(3)-4/3*math.log(2)

def iroot5(x):
    lo,hi=0,1<<((x.bit_length()+4)//5)
    while lo+1<hi:
        m=(lo+hi)//2
        if m**5<=x: lo=m
        else: hi=m
    return lo

class Scale:
    def __init__(self,s,omega,maxdepth):
        self.s=s; self.b=1<<s
        self.lo=math.ceil((1-omega)*s*math.log(2)/MU)
        self.hi=math.floor((1+omega)*s*math.log(2)/MU)
        self.P=[3**k for k in range(maxdepth+1)]
        self.D=[p.bit_length()-1-s for p in self.P]
        self.K=[k for k in range(max(2,self.lo),self.hi+1) if self.D[k]-self.D[k-1]==2 and self.D[k]>=k]
        self.upper={k:iroot5(self.P[k]**5*self.b) for k in self.K}
        self.inv={k:pow(2,-self.D[k],self.P[k]) for k in self.K}
    def good(self,k,g):return k in self.upper and g<=self.upper[k]
    def sample(self,rng):
        d=0;g=0
        for k in range(1,len(self.P)):
            x=rng.getrandbits(64);a=1
            while x==0:a+=32;x=rng.getrandbits(64)
            a+=((x&-x).bit_length()-1)//2
            d+=a;g=(g<<a)+self.P[k-1]
            if d<=self.D[k]:
                assert d==self.D[k] and a==1
                return k,g
        return None
    def decode(self,k,g,stats=None):
        # Inverse numerator recursion, ends at Gamma_1=1; a1 determined by D.
        d=self.D[k]; origk=k
        if stats is not None:stats[0]+=1
        while k>1:
            z=g-self.P[k-1]
            if z<=0:return False
            a=(z&-z).bit_length()-1
            if a<1 or (k==origk and a!=1):return False
            d-=a; k-=1
            if d<k or d<=self.D[k]:return False
            g=z>>a
            if stats is not None:stats[origk-k]+=1
        return g==1 and d>=1
    def candidates(self,k,target,stats=None,found=None):
        q=self.P[k]; r=target%q
        if not r&1:r+=q
        # All positive odd lifts, exact offset cutoff.
        count=0
        for g in range(r,self.upper[k]+1,2*q):
            if self.decode(k,g,stats):
                count+=1
                if found is not None:found.append(g)
        return count

def bits(x,n):
    out=[]
    for i in range(n):
        a=x&1;out.append(a)
        x=3*(x-1)//2 if a else x//2
    return out

def alignment(short,long,k,l,W,V,j):
    # Relation B_v=g_{2j}(B_w) mod 3^k. Here j is opposite to search orientation.
    dw,dv=short.D[k],long.D[l]; e=dv-dw+2*j
    from fractions import Fraction
    C=(Fraction(4)**j-1)/3; L=max(dv,dw-2*j)
    Z=(Fraction(V,1<<dv)-Fraction(4)**j*Fraction(W,1<<dw)-C)*(1<<L)/short.P[k]
    assert Z.denominator==1
    if e>=0:
        d=e;dx,dy=dw,dv; X,Y=W,V; nx,ny=k,l
    else:
        d=-e;dx,dy=dv,dw; X,Y=V,W; nx,ny=l,k
    m=max(0,min(dx,dy-d))
    x=X*pow(3,-(nx-1),1<<dx)%(1<<dx)
    y=Y*pow(3,-(ny-1),1<<dy)%(1<<dy)
    bx=bits(x,dx);by=bits(y,dy)
    assert sum(bx)==nx and sum(by)==ny
    R=sum(a!=b for a,b in zip(bx[:m],by[d:d+m]))
    return dict(k=k,l=l,j=j,d=d,m=m,discord=R,carry=int(Z))

def run_job(arg):
    s,c,draws,omega,mode,seed=arg
    mx=max(1000,int(10*c*math.log(2)/MU));short=Scale(s,omega,mx);long=Scale(c,omega,mx)
    rng=random.Random(seed); ctrl=random.Random(seed+987654321); counts=Counter(); survival=Counter(); details=Counter(); hits=[]
    for _ in range(draws):
        sample=long.sample(rng)
        if sample is None:counts['censored']+=1;continue
        l,G=sample
        if not long.good(l,G):continue
        counts['good']+=1
        q=long.P[l]; x=(G*long.inv[l])%q
        # sign is the direction from the longer cylinder to the shorter one.
        targets={}
        for j in (1,2,3):
            u=4**j; t=(u-1)//3
            targets[j]=(u*x+t)%q
            targets[-j]=(pow(u,-1,q)*(x-t))%q
        ks=[l] if mode=='equal' and l in short.upper else [k for k in short.K if k<=l] if mode=='all' else []
        for j,y in targets.items():
            hit=0
            for k in ks:
                tar=(y<<short.D[k])%short.P[k]
                found=[]
                n=short.candidates(k,tar,survival if j==-1 else None,found)
                for W in found:hits.append(alignment(short,long,k,l,W,G,-j))
                hit+=n; details[j,k,'tests']+=1;details[j,k,'hits']+=int(n>0)
                if j==-1:
                    r=ctrl.randrange(short.P[k]);counts['uniform_tests']+=1
                    counts['uniform_hits']+=int(short.candidates(k,r)>0)
            counts[f'partners_{j}']+=hit
            counts[f'any_{j}']+=int(hit>0)
    return dict(s=s,c=c,draws=draws,omega=omega,mode=mode,seed=seed,lo=short.lo,hi=short.hi,counts=dict(counts),survival=dict(survival),details=[(*k,v) for k,v in sorted(details.items())],hit_details=hits)

def selftest():
    import itertools
    # exhaustive small words; verify all decodes against direct enumeration.
    checked=0
    for s in (1,2,3):
        sc=Scale(s,.85,1000)
        for k in sc.K:
            if k>10:continue
            D=sc.D[k]; expected=set()
            for cuts in itertools.combinations(range(1,D),k-1):
                ds=(0,)+cuts+(D,);g=0;valid=True
                for i in range(1,k+1):
                    g=(g<<(ds[i]-ds[i-1]))+sc.P[i-1]
                    if i<k and ds[i]<=sc.D[i]:valid=False;break
                if valid and g<=sc.upper[k]:expected.add(g)
            # exact test all odd integers for small levels only
            if k<=8:
                actual={g for g in range(1,sc.upper[k]+1,2) if sc.decode(k,g)}
                assert actual==expected,(s,k,len(actual),len(expected))
                checked+=sc.upper[k]//2+1
    return checked

if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('--draws',type=int,default=100000);ap.add_argument('--all-draws',type=int,default=10000);ap.add_argument('--omega',type=float,default=.5);ap.add_argument('--workers',type=int,default=5);ap.add_argument('--output',default='partner_results.json');args=ap.parse_args()
    print('Exhaustive integer self-test:',selftest(),flush=True)
    jobs=[(s,s,args.draws,args.omega,'equal',20261216+s) for s in (6,8,10,12)]
    jobs += [(s,s,args.all_draws,args.omega,'all',20262216+s) for s in (6,8,10,12)]
    jobs += [(s,s+1,args.all_draws,args.omega,'all',20263216+s) for s in (8,10,12)]
    jobs += [(s+1,s,args.all_draws,args.omega,'all',20264216+s) for s in (8,10,12)]
    with ProcessPoolExecutor(max_workers=args.workers) as pool:
        results=[]
        for r in pool.map(run_job,jobs):
            results.append(r);print(r['s'],r['c'],r['mode'],r['counts'],flush=True)
            with open(args.output,'w') as f:json.dump(results,f,indent=2)
