"""Angular moment diagnostics from the existing floating-point CSV exports."""
import argparse
import csv
import math
from pathlib import Path


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--data',type=Path,default=Path('data'))
    ap.add_argument('--output',type=Path,required=True)
    args=ap.parse_args()
    with (args.data/'primitive_energy.csv').open() as f:
        E={int(r['n']):float(r['E_n']) for r in csv.DictReader(f)}
    with (args.data/'affine_correlations.csv').open() as f:
        C={(int(r['m']),int(r['d'])//2):float(r['correlation']) for r in csv.DictReader(f)}
    J=max(j for m,j in C)
    if J<9:
        raise ValueError('Require at least nine consecutive correlation shifts')
    for j in range(1,J+1):
        C[0,j]=1.
    nmax=min(max(n for n,j in C),max(E)-1)
    with args.output.open('w',newline='') as f:
        w=csv.writer(f)
        w.writerow(['n','moment1','moment3','moment9','delta_from_correlations','delta_from_energy','residual','analytic_tail_scale_float'])
        for n in range(1,nmax+1):
            moment=lambda j:C[n,j]-C[n-1,j]
            d=2*math.fsum(4**-j*moment(j) for j in range(1,J+1))
            dref=E[n+1]-E[n]
            w.writerow([n,moment(1),moment(3),moment(9),d,dref,d-dref,(2/3)*4**-J*E[n]])

if __name__=='__main__':
    main()
