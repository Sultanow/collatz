"""Convert exact integer dot products to outward-rounded rational intervals."""
import argparse,csv
from fractions import Fraction as F
from decimal import Decimal,localcontext,ROUND_FLOOR,ROUND_CEILING
from pathlib import Path

def dec(x,upper=False):
    with localcontext() as c:
        c.prec=24;c.rounding=ROUND_CEILING if upper else ROUND_FLOOR
        return str(Decimal(x.numerator)/Decimal(x.denominator))

def abs_bounds(lo,hi):
    return (F(0) if lo<=0<=hi else min(abs(lo),abs(hi)),max(abs(lo),abs(hi)))

def run(raw,out):
    data={}
    for r in csv.DictReader(raw.open()):
        n,q,j,B,mass,dot=(int(r[x]) for x in ('n','q','j','scale_bits','probability_sum','correlation_numerator'))
        S=1<<B
        assert q==3**n and 0<=mass<=S and 0<=dot<=mass*mass
        lo=F(q*dot,S*S);err=F(q*n*(S+mass),S*S)
        data[n,j]=(lo,lo+err)
    N=max(n for n,j in data);J=max(j for n,j in data)
    for j in range(J+1):data[0,j]=(F(1),F(1))
    moments={}
    with (out/'integer_moments.csv').open('w',newline='') as f:
        w=csv.writer(f);w.writerow(['n','j','correlation_lower','correlation_upper','moment_lower','moment_upper'])
        for n in range(1,N+1):
            for j in range(J+1):
                lo,hi=data[n,j];oldlo,oldhi=data[n-1,j]
                ml,mh=lo-oldhi,hi-oldlo;moments[n,j]=ml,mh
                w.writerow([n,j,dec(lo),dec(hi,True),dec(ml),dec(mh,True)])
    with (out/'integer_variation.csv').open('w',newline='') as f:
        w=csv.writer(f);w.writerow(['n','E_lower','E_upper','Delta_lower','Delta_upper','variation_lower','variation_upper','moment1_lower','moment1_upper'])
        for n in range(1,N+1):
            E0,E1=moments[n,0];assert E0>0
            dl=dh=vl=vh=F(0)
            for j in range(1,J+1):
                a,b=moments[n,j];wgt=F(2,4**j);al,ah=abs_bounds(a,b)
                dl+=wgt*a;dh+=wgt*b;vl+=wgt*al;vh+=wgt*ah
            tail=F(2,3*4**J)*E1
            dl-=tail;dh+=tail;vh+=tail
            if n<N:
                x,y=moments[n+1,0];assert max(dl,x-E1)<=min(dh,y-E0)
            a,b=moments[n,1];w.writerow([n,dec(E0),dec(E1,True),dec(dl),dec(dh,True),dec(vl),dec(vh,True),dec(a),dec(b,True)])
            print(f'n={n:2d} E={float((E0+E1)/2):.12f} width={float(E1-E0):.2e} Delta={float((dl+dh)/2):+.9g} variation={float((vl+vh)/2):.9g}')
    with (out/'next_energy_certificates.csv').open('w',newline='') as f:
        w=csv.writer(f);w.writerow(['n','E_lower','E_upper'])
        for n in range(1,N+1):
            lo=sum(F(2,4**j)*data[n,j][0] for j in range(1,J+1))
            hi=sum(F(2,4**j)*data[n,j][1] for j in range(1,J+1))+F(2,3*4**J)*data[n,0][1]
            if n<N:
                a,b=moments[n+1,0];assert max(a,lo)<=min(b,hi)
                lo,hi=max(a,lo),min(b,hi)
            w.writerow([n+1,dec(lo),dec(hi,True)])
    return data,moments

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--raw',type=Path,default=Path('integer_shells_raw.csv'));p.add_argument('--output',type=Path,default=Path('.'));a=p.parse_args();a.output.mkdir(exist_ok=True,parents=True);run(a.raw,a.output)
