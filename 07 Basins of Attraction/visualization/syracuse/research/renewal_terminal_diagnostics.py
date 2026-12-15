"""Certified primitive norms of the fixed-point exits and the j>=2 mixture."""
from fractions import Fraction as F
import csv
from pathlib import Path
from certify_terminal_fibers import certificates, sqrt_up, sqrt_down, dec

def norm_interval(w, width):
    z=[3*sum(w[u,t]**2 for t in range(3))-sum(w[u,t] for t in range(3))**2 for u in (1,2)]
    rad=2*sqrt_up(F(2))*width
    return max(F(0),sum(map(sqrt_down,z))-rad),sum(map(sqrt_up,z))+rad

def main():
    d={(k,kind):(w,e) for k,kind,w,e,*_ in certificates(csv.DictReader(Path('terminal_fibers_raw.csv').open()))}
    with open('terminal_renewal_certified.csv','w',newline='') as f:
        out=csv.writer(f);out.writerow(['n','kind','norm_lower','norm_upper'])
        for k in sorted({k for k,_ in d}):
            g,ge=d[k,'g2'];E,Ee=d[k,'energy']
            w={x:E[x]-g[x]/2 for x in E};width=Ee+ge/2
            lo,hi=norm_interval(w,width);out.writerow([k+1,'energy_without_g2',dec(lo,False),dec(hi,True)])
            if k>=2:
                prev,pe=d[k-1,'g2'];w={x:g[x]-F(3,4)*prev[x] for x in g};width=ge+F(3,4)*pe
                assert all(x+ge>=0 for x in w.values())
                lo,hi=norm_interval(w,width);out.writerow([k+1,'g2_exit',dec(lo,False),dec(hi,True)])
if __name__=='__main__':main()
