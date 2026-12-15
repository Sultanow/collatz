"""Compare float diagnostics to the earlier independently certified intervals."""
import argparse
import csv
from pathlib import Path


def read(path):
    with open(path,newline='') as f:
        return list(csv.DictReader(f))


def distance(value, interval):
    return max(interval[0]-value,value-interval[1],0.)


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--diagnostics',type=Path,default=Path('prefix_concentration.csv'))
    ap.add_argument('--energy',type=Path,default=Path('next_energy_certificates.csv'))
    ap.add_argument('--terminal',type=Path,default=Path('terminal_fibers_certified.csv'))
    a=ap.parse_args()
    rows=read(a.diagnostics)
    E={int(x['n']):(float(x['E_lower']),float(x['E_upper'])) for x in read(a.energy)}
    E[1]=(2/3,2/3)
    F={int(x['k']):(float(x['norm_lower']),float(x['norm_upper'])) for x in read(a.terminal) if x['kind']=='energy'}
    errs=[distance(float(x['mass']),E[int(x['k'])+1]) for x in rows if x['channel']=='energy']
    mixed=[distance(float(x['mixed_primitive']),F[int(x['k'])]) for x in rows if x['channel']=='energy' and x['m']=='1']
    assert max(errs)<1e-12 and max(mixed)<1e-12
    print('mass checks:',len(errs),'max distance from interval:',max(errs))
    print('mixed norm checks:',len(mixed),'max distance from interval:',max(mixed))

if __name__=='__main__':main()
