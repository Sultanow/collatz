"""Independent exact period enumeration, no cyclic filter, for k<=4."""
from fractions import Fraction as F
from pathlib import Path
from collections import defaultdict
import csv
from certify_terminal_fibers import certificates

def direct(kmax=4):
    p={(0,0):F(1)}
    for k in range(kmax+1):
        q=3**(k+1);r=3**k
        for kind in ('energy','g2'):
            w=defaultdict(F)
            shifts=[(1,F(1))] if kind=='g2' else [(j,F(2*4**(q-j),4**q-1)) for j in range(1,q+1)]
            for j,weight in shifts:
                z=pow(4,j,3*q);u=z%q;t=((z-1)//3)%q
                for (a,x),pa in p.items():
                    for (b,y),pb in p.items():
                        h=(u*x+t-y)%q
                        if h%r==0:w[1+(a+b)%2,((-1)**b*h//r)%3]+=weight*r*pa*pb
            yield k,kind,w
        if k==kmax:break
        Q=3*q;L=2*q
        nxt=defaultdict(F)
        for a in range(1,L+1):
            inv=pow(2,-a,Q);weight=F(2**(L-a),2**L-1)
            for (s,x),v in p.items():nxt[(s+a)%2,inv*(1+3*x)%Q]+=weight*v
        p=nxt

def main():
    # k<=3 keeps the exact independent double sums small.
    checked={(k,kind):(w,e,lo,hi,dl,du) for k,kind,w,e,lo,hi,dl,du in certificates(csv.DictReader(Path('terminal_fibers_raw.csv').open())) if k<=3}
    count=0
    for k,kind,exact in direct(3):
        w,e,*_=checked[k,kind]
        for key,v in w.items():assert v<=exact[key]<=v+e,(k,kind,key);count+=1
    print(f'{count} exact terminal state intervals verified by independent period sums.')
if __name__=='__main__':main()
