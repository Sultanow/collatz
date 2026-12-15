"""Finite-prefix primitive translation-fiber diagnostics and signed transfer.

Exact nonnegative dyadic prefix weights; rational upper bounds on omitted mass.
The norm diagnostic uses outward rational square-root bounds. Requires the
previous certified_energy.py module and integer_variation.csv from this update.
"""
import argparse,csv,json,math
from collections import defaultdict
from fractions import Fraction as F
from pathlib import Path
from certified_energy import exact_density,collision,row_numerator
from certify_integer_shells import dec


def sqrt_up(x,bits=60):
    p=x.numerator << (2*bits); q=x.denominator
    y=math.isqrt(p//q)
    if y*y*q<p:y+=1
    return F(y,1<<bits)


def prefix(n,m,J,A,beam,caps):
    assert 1<=m<=n and J>=1 and A>=1 and beam>=1
    q=3**n;k=n-m;den=4**J
    states=defaultdict(int)
    for j in range(1,J+1):
        u=pow(4,j,3*q);states[u%q,((u-1)//3)%q]+=2*4**(J-j)
    initial_tail=F(2,3*4**J)
    lost_at_end=initial_tail*F(5,3)**k
    signed_error=initial_tail*caps[n]
    for r in range(n,m,-1):
        q=3**r;qn=q//3;scale=1<<(2*A)
        powers={d:pow(2,d,q) for d in range(1-A,A)}
        pairs=[(powers[b-a],pow(2,b,q),3<<(2*A-a-b)) for a in range(1,A+1) for b in range(1,A+1)]
        nxt=defaultdict(int);missing=0
        for (u,t),w in states.items():
            kept=0
            for mult,bp,weight in pairs:
                z=(mult*u+bp*t-1)%q
                if z%3==0:
                    nxt[mult*u%qn,z//3]+=w*weight;kept+=weight
            R=row_numerator(u%3,t%3)
            missing+=w*(R*scale-3*kept)
        assert missing>=0
        den*=scale
        lost=F(missing,3*den)
        if len(nxt)>beam:
            ranked=sorted(nxt.items(),key=lambda z:(-z[1],z[0]));lost+=F(sum(w for _,w in ranked[beam:]),den);states=dict(ranked[:beam])
        else:states=nxt
        signed_error+=lost*caps[r-1]
        lost_at_end+=lost*F(5,3)**(r-1-m)
    q=3**m;ql=q//3
    # Fiber sums of squares; sum over three lifts in the coarse translation class.
    raw=defaultdict(int);coarse=defaultdict(int)
    for (u,t),w in states.items():raw[u]+=w*w;coarse[u,t%ql]+=w
    coarse_sq=defaultdict(int)
    for (u,t),w in coarse.items():coarse_sq[u]+=w*w
    fnorm=sum((sqrt_up(F(q*s,den*den)) for s in raw.values()),F(0))
    pnorm=sum((sqrt_up(F(q*(3*s-coarse_sq[u]),3*den*den)) for u,s in raw.items()),F(0))
    omitted_norm=sqrt_up(F(q))*lost_at_end
    # Exact terminal signed density inner products.
    p,P=exact_density(m);proj=[sum(p[t+i*ql] for i in range(3)) for t in range(ql)]
    b=[3*x-proj[i%ql] for i,x in enumerate(p)]
    numerator=sum(w*sum(x*b[(u*i+t)%q] for i,x in enumerate(b)) for (u,t),w in states.items())
    signed=F(q*numerator,9*den*P*P)
    return dict(n=n,k=k,m=m,J=J,A=A,beam=beam,states=len(states),retained_mass=F(sum(states.values()),den),omitted_mass_upper=lost_at_end,
        raw_norm_upper=fnorm+omitted_norm,primitive_norm_upper=pnorm+omitted_norm,retained_raw_norm_upper=fnorm,retained_primitive_norm_upper=pnorm,
        Delta_lower=signed-signed_error,Delta_upper=signed+signed_error,retained_Delta=signed)


def main():
    a=argparse.ArgumentParser(description=__doc__);a.add_argument('--levels',type=int,nargs='+',default=[4,5,6,7,8]);a.add_argument('--terminal',type=int,default=3);a.add_argument('--J',type=int,default=20);a.add_argument('--A',type=int,default=14);a.add_argument('--beam',type=int,default=16000);a.add_argument('--caps',type=Path,default=Path('integer_variation.csv'));x=a.parse_args()
    caprows={int(r['n']):r for r in csv.DictReader(x.caps.open())};caps={n:F(r['E_upper']) for n,r in caprows.items()}
    for n in x.levels:
        m=min(n,x.terminal);r=prefix(n,m,x.J,x.A,x.beam,caps)
        ref=caprows[n];assert max(r['Delta_lower'],F(ref['Delta_lower']))<=min(r['Delta_upper'],F(ref['Delta_upper']))
        if n<=6:
            exact=collision(n+1)-2*collision(n)+collision(n-1)
            assert r['Delta_lower']<=exact<=r['Delta_upper']
        print(json.dumps({k:dec(v,k!='Delta_lower') if isinstance(v,F) else v for k,v in r.items()}),flush=True)
if __name__=='__main__':main()
