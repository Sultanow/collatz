"""Outward rational certificates for the six terminal states.
Run from research/ with the previous integer_variation.csv present.
"""
from collections import defaultdict
from fractions import Fraction as F
from decimal import Decimal,localcontext,ROUND_CEILING,ROUND_FLOOR
from math import isqrt
from pathlib import Path
import csv, argparse

def sqrt_up(x,bits=80):
    p=x.numerator << (2*bits); q=x.denominator
    y=isqrt(p//q)
    if y*y*q<p:y+=1
    return F(y,1<<bits)

def sqrt_down(x,bits=80):
    return F(isqrt((x.numerator<<(2*bits))//x.denominator),1<<bits)

def dec(x,up):
    with localcontext() as c:
        c.prec=24;c.rounding=ROUND_CEILING if up else ROUND_FLOOR
        return str(Decimal(x.numerator)/Decimal(x.denominator))

COEFF={(1,0):2,(1,1):-1,(1,2):-1,(2,0):1,(2,1):1,(2,2):-2}

def certificates(rows):
    groups=defaultdict(dict)
    for r in rows:
        k=int(r['k']);q=int(r['q']);P=1<<int(r['scale_bits']);kind=r['kind']
        assert q==3**(k+1)
        groups[k,kind,P][int(r['u']),int(r['t'])]=F(3**k*int(r['numerator']),P*P)
    for (k,kind,P),w in sorted(groups.items()):
        assert set(w)==set(COEFF)
        # per-state bound: sum over two parity pairs, each input parity appears once.
        e=F(3**k,P)*(2*k if kind=='g2' else F(5*k,3)+1)
        # if each of three components has error in [0,e], its centered norm
        # sqrt(3*sum(v_i-mean(v))^2) is at most sqrt(2)*e.
        normsq=[3*sum(w[u,t]**2 for t in range(3))-sum(w[u,t] for t in range(3))**2 for u in (1,2)]
        radius=2*sqrt_up(F(2))*e
        lo=max(F(0),sum(map(sqrt_down,normsq))-radius);hi=sum(map(sqrt_up,normsq))+radius
        b=sum(w[x]*c for x,c in COEFF.items())/3
        # sum of positive terminal coefficients = sum of negative magnitudes = 4/3.
        err=F(4,3)*e
        yield k,kind,w,e,lo,hi,b-err,b+err

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--raw',type=Path,default=Path('terminal_fibers_raw.csv'));p.add_argument('--reference',type=Path,default=Path('integer_variation.csv'));p.add_argument('--output',type=Path,default=Path('terminal_fibers_certified.csv'));a=p.parse_args()
    ref={int(r['n']):r for r in csv.DictReader(a.reference.open())} if a.reference.exists() else {}
    with a.output.open('w',newline='') as f:
        w=csv.writer(f);w.writerow(['n','k','kind','norm_lower','norm_upper','signed_lower','signed_upper','mass_lower','mass_upper','state_error_upper'])
        for k,kind,states,e,lo,hi,dl,du in certificates(csv.DictReader(a.raw.open())):
            if k+1 in ref:
                r=ref[k+1];col='Delta' if kind=='energy' else 'moment1'
                assert max(dl,F(r[col+'_lower']))<=min(du,F(r[col+'_upper'])),(k,kind)
                if kind=='energy':assert max(sum(states.values()),F(r['E_lower']))<=min(sum(states.values())+6*e,F(r['E_upper']))
            w.writerow([k+1,k,kind,dec(lo,False),dec(hi,True),dec(dl,False),dec(du,True),dec(sum(states.values()),False),dec(sum(states.values())+6*e,True),dec(e,True)])
    print('All available independent energy/moment intervals intersect.')
if __name__=='__main__':main()
