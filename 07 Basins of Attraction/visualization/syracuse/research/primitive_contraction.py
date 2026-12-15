"""Finite diagnostics for the primitive-translation L2 contraction.

The theorem is analytic; numerical operator norms here are NOT certified
singular-value bounds. Uses the periodic geometric law (no exponent cutoff),
plus exact small-level rational checks and an exact nontrivial return cycle.
"""
from fractions import Fraction as F
from itertools import product
import argparse
import csv
from pathlib import Path
import numpy as np


def states(m):
    q = 3**m
    return [(u,t) for u in range(q) if u%3 for t in range(q)]


def projection(a, m, axis=-1):
    """Orthogonal projection off the coarse translation averages."""
    q=3**m
    x=np.moveaxis(np.asarray(a),axis,-1)
    y=x.reshape(*x.shape[:-1], 2*q//3,3,q//3)
    z=y-y.mean(axis=-2,keepdims=True)
    return np.moveaxis(z.reshape(x.shape),-1,axis)


def period_weights(m):
    L=2*3**(m-1)
    return [F(1 << (L-a),(1<<L)-1) for a in range(1,L+1)]


def matrices(m):
    """Four parity-conditioned density transfer matrices, float64."""
    q=3**m; r=q//3; L=2*r
    src=np.array(states(m),dtype=np.int64)
    U,T=src.T
    units=np.array([u for u in range(r) if u%3]); index=np.full(r,-1,dtype=np.int64)
    index[units]=np.arange(len(units))
    p=np.array(list(map(float,period_weights(m))))
    weights=np.array([[1,2],[2,4]],dtype=float)/9
    power=[pow(2,a,q) for a in range(L)]
    mat=np.zeros((4,len(states(m-1)),len(src)))
    ix=np.arange(len(src))
    for a,b in product(range(1,L+1),repeat=2):
        u=power[(b-a)%L]*U%q
        v=(u+power[b%L]*T-1)%q
        adm=(v%3==0)
        dest=index[u[adm]%r]*r+v[adm]//3
        h=2*(a%2)+b%2
        mat[h,dest,ix[adm]]+=p[a-1]*p[b-1]/(3*weights[a%2,b%2])
    return mat,weights.ravel()


def opnorm(a):
    return np.sqrt(max(0.,np.linalg.eigvalsh(a@a.T)[-1]))


def diagnostic(m):
    mat,w=matrices(m)
    total=np.einsum('i,ijk->jk',w,mat)
    prim_in=projection(total,m)
    prim_out=projection(total,m-1,axis=0)
    commute=np.max(np.abs(prim_in-prim_out))
    assert commute < 1e-12
    norm=3*opnorm(prim_out)
    # The factor 3 converts Euclidean to normalized Haar L2 operator norm.
    assert norm<=5/np.sqrt(27)+1e-10
    mass_residual=float(np.max(np.abs(total.sum(axis=1)-1)))
    assert mass_residual < 1e-12
    # Unweighted parity-conditioned sum of squared norms (the proof's lemma).
    block=np.concatenate([3*projection(d,m) for d in mat],axis=0)
    # For modest dimensions calculate via the smaller Gram matrix.
    gram=block.T@block if block.shape[0]>block.shape[1] else block@block.T
    parity_norm_squared=float(np.linalg.eigvalsh(gram)[-1])
    assert parity_norm_squared<=3+1e-10
    return dict(m=m,source_states=total.shape[1],target_states=total.shape[0],
                observed_norm=norm,analytic_bound=5/np.sqrt(27),
                parity_stack_norm_squared=parity_norm_squared,projection_residual=commute,
                constant_residual=mass_residual)


def exact_checks():
    """Verify projection intertwining and parity inequality on exact vectors."""
    for m in (2,3):
        src=states(m); dst=states(m-1); q=3**m; r=q//3
        pos={x:i for i,x in enumerate(dst)}; L=2*r
        weights=period_weights(m)
        def proj(v,st,depth):
            rr=3**(depth-1); lookup=dict(zip(st,v))
            return [x-sum(lookup[u,t%rr+j*rr] for j in range(3))/3
                    for (u,t),x in zip(st,v)]
        def transfer(v):
            out=[[F(0) for _ in dst] for _ in range(4)]
            for a,b in product(range(1,L+1),repeat=2):
                w=weights[a-1]*weights[b-1]/3
                for (u,t),x in zip(src,v):
                    uu=pow(2,b-a,q)*u%q; z=(uu+pow(2,b,q)*t-1)%q
                    if z%3==0: out[2*(a%2)+b%2][pos[uu%r,z//3]]+=w*x
            parity=[F(1,9),F(2,9),F(2,9),F(4,9)]
            return [[x/p for x in arr] for arr,p in zip(out,parity)],parity
        v=[F((13*u*u+17*t*t+u*t)%41-20,7) for u,t in src]
        v0=proj(v,src,m); arr,parity=transfer(v); a0,_=transfer(v0)
        for a,b in zip(arr,a0): assert proj(a,dst,m-1)==b
        ns=lambda a:sum(x*x for x in a)/len(a)
        assert sum(ns(a) for a in a0)<=3*ns(v0)
        result=[sum(p*a[j] for p,a in zip(parity,a0)) for j in range(len(dst))]
        assert ns(result)<=F(25,27)*ns(v0)
    # Exact witness against a universal 3/4 contraction at m=3.
    # The vector on G_2 has zero mean within each translation fiber.
    rows={2:[1,-1,1,-2,-1,1,1,2,-2],
          5:[1,2,1,-2,-1,-2,1,-1,1],
          8:[1,-1,1,1,-1,-2,-2,2,1]}
    q,r,L=27,9,18
    den=((1<<L)-1)**2
    v={(u,t):rows.get(u,[0]*9)[t] for u,t in states(2)}
    assert all(sum(v[u,t+3*j] for j in range(3))==0
               for u,t in states(2) if t<3)
    nums=[]
    for u,t in states(3):
        n=0
        for a,b in product(range(1,L+1),repeat=2):
            uu=pow(2,b-a,q)*u%q
            z=(uu+pow(2,b,q)*t-1)%q
            if z%3==0:n+=3*(1 << (2*L-a-b))*v[uu%r,z//3]
        nums.append(n)
    ratio=F(sum(x*x for x in nums),9*den*den*sum(x*x for x in v.values()))
    assert ratio==F(3463625,5771307)>F(9,16)
    print('Exact squared adjoint norm ratio:',ratio)
    # Exact return to h0 after a non-self-loop excursion.
    A=(5,2,1,1,1,4); B=(1,1,4,5,2,1)
    u,t=F(2),F(1); trace=[(u,t)]
    for a,b in zip(A,B):
        u=F(2)**(b-a)*u
        t=(u+2**b*t-1)/3
        assert u.denominator%3 and t.denominator%3
        trace.append((u,t))
    assert trace[-1]==trace[0] and all(x!=trace[0] for x in trace[1:-1])
    assert sum(A)==sum(B)==14
    return trace,F(3**6,4**14)


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--levels',type=int,nargs='+',default=[2,3,4])
    ap.add_argument('--output',type=Path,default=Path('primitive_contraction.csv'))
    ap.add_argument('--exact-only',action='store_true'); a=ap.parse_args()
    trace,w=exact_checks(); print('Exact rational checks passed. Return trace:',trace,'weight:',w)
    if a.exact_only:return
    if any(m<2 or m>4 for m in a.levels):raise ValueError('Dense diagnostic limited to m=2..4')
    rows=[diagnostic(m) for m in a.levels]
    with a.output.open('w',newline='') as f:
        out=csv.DictWriter(f,fieldnames=list(rows[0]));out.writeheader();out.writerows(rows)
    print(*rows,sep='\n')
if __name__=='__main__':main()
