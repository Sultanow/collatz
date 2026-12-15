"""Independent exact-rational checks of all shifts through level 7."""
import csv
from fractions import Fraction as F
from certified_energy import exact_density

def main():
    count=0
    for n in range(1,8):
        a,D=exact_density(n);q=3**n
        z=[a[(pow(4,k,3*q)-1)//3] for k in range(q)]
        for r in csv.DictReader(open('integer_moments.csv')):
            if int(r['n'])!=n:continue
            j=int(r['j']);c=F(q*sum(x*z[(i+j)%q] for i,x in enumerate(z)),D*D)
            assert F(r['correlation_lower'])<=c<=F(r['correlation_upper'])
            count+=1
    assert count>0
    print(f'{count} exact-rational correlation interval checks passed')
if __name__=='__main__':main()
