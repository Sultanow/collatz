"""Independent finite-level checks of the affine phase formulas (float64)."""
import csv
import numpy as np
from syracuse_law import powers_of_two,next_law,direct_law
from pathlib import Path

def main():
    p=np.ones(1); rows=[]
    for n in range(1,14):
        q=3**n; units=powers_of_two(q); prev=p; p=next_law(p,units)
        if n<=5: assert np.max(np.abs(p-direct_law(prev)))<1e-14
        chi=np.fft.ifft(p)*q
        prod=chi[units]*np.conj(chi[(4*units)%q]); E=float(np.sum(abs(chi[units])**2)); A=float(np.sum(abs(prod))); B=float(np.sum(prod).real); M=float(np.sum(prod*np.exp(-2j*np.pi*units/q)).real)
        F=q*p-np.tile((q//3)*prev,3)
        X=np.arange(q,dtype=np.int64)
        Bdirect=float(np.dot(F,F[(4*X)%q])/q); Mdirect=float(np.dot(F,F[(4*X+1)%q])/q)
        assert abs(B-Bdirect)<1e-12 and abs(M-Mdirect)<1e-12
        # All shifts in the signed recursion for the unshifted multiplication by 4.
        if n>=2:
            r=q//3; Y=np.arange(r,dtype=np.int64); P=(r*prev-np.tile((r//3)*older,3))
            v=0.
            for k in range(-24,25):
                g=pow(4,k+1,3*r); shift=(g-1)//3
                v+=4.**(-abs(k))*np.dot(P,P[(g*Y+shift)%r])/r
            assert abs(B-v)<1e-12
        if n in (8,10,13): rows.append(dict(n=n,E=E,A=A,B=B,M=M,A_over_E=A/E,B_over_E=B/E,M_over_A=M/A,B_direct=Bdirect,M_direct=Mdirect))
        older=prev
    with Path(__file__).with_name('phase-diagnostics.csv').open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
    for row in rows: print(row)
if __name__=='__main__': main()
