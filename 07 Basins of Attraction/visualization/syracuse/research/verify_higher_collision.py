"""Independent exact finite-period reference, energy check, and return pressure certificate."""
from fractions import Fraction as F
from pathlib import Path
import csv,math,zipfile,sys
from collections import defaultdict
root=Path(__file__).parent
rows=list(csv.DictReader((root/'higher_collision.csv').open()))
by_n=defaultdict(list)
for r in rows:by_n[int(r['n'])].append(r)
# Independent recursion: geometric exponents modulo exact period of 2.
p=[F(1)]; maxerr=0
for n in range(1,6):
    q=3**n;L=2*q//3; pp=[F(0)]*q
    a_inv=1
    for a in range(1,L+1):
        a_inv=(a_inv*pow(2,-1,q))%q
        w=F(2**(L-a),2**L-1)
        for x,mass in enumerate(p):pp[a_inv*(1+3*x)%q]+=w*mass
    assert sum(pp)==1;p=pp
    z=[0.]*q;x=1
    for k in range(q):z[k]=float(q*p[(x-1)//3]);x=4*x%(3*q)
    assert x==1
    for row in by_n[n]:
        power=float(row['p']);v=[x**power for x in z]
        # All shifts summed with the exact geometric period q.
        expected=sum((2*4.**(-j)/(1-4.**(-q)))*sum(v[i]*v[(i+j)%q] for i in range(q))/q for j in range(1,q+1))
        err=abs(expected-float(row['Jp']));maxerr=max(maxerr,err)
        assert err<1e-12,(n,power,err)
print(f'40 independent full-period moment checks, max abs error {maxerr:.3g}')
# optional compare with the previous exact energy certificates.
if len(sys.argv)>1:
    with zipfile.ZipFile(sys.argv[1]) as z: refs={int(r['n']):r for r in csv.DictReader(z.read('research/next_energy_certificates.csv').decode().splitlines())}
    errs=[]
    for n,r in by_n.items():
        if n+1 not in refs:continue
        rr=refs[n+1];x=float(r[0]['Jp']);lo=float(rr['E_lower']);hi=float(rr['E_upper']);errs.append(max(0,lo-x,x-hi))
    print(f'{len(errs)} previous energy interval comparisons, max distance {max(errs):.3g}')
    assert max(errs)<1e-12
# Exact rational verification at p=5419/4000 (2p=5419/2000).
# Each lower weight L/2**80 is independently verified by raising to power 2000.
counts=list(csv.DictReader((root/'return_pressure_counts.csv').open())); S=1<<80;num=0
cert=[]
for row in counts:
    k,D,c=map(int,(row['k'],row['D'],row['count']))
    p=5419/4000
    L=math.floor(S*3**((2*p-1)*k)*2**(-2*p*D)*(1-1e-11))
    assert L>=0 and L**2000*2**(5419*D)<=3**(3419*k)*S**2000
    num+=c*L;cert.append(dict(k=k,D=D,count=c,lower_numerator=L,denominator=S))
assert num>S
assert 3**6838<2**10838
with (root/'return_pressure_certificate.csv').open('w',newline='') as f:
    w=csv.DictWriter(f,fieldnames=cert[0]);w.writeheader();w.writerows(cert)
print(f'Exact pressure lower bound at p=5419/4000: {num}/{S} = {num/S:.15f} > 1')
