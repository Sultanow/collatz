"""Exact-rational finite certificates for primitive Syracuse energy.

Uses the positive affine-pair recursion, truncated geometric exponents,
weight-based beam pruning and an exact dense terminal calculation. Every
omitted contribution is bounded using H_2(m) <= (5/3)^m (or a sharper exact
terminal anchor). No candidate theorem, decorrelation assumption or floats
enter the certificate. Large levels can have very wide intervals.
"""
from collections import defaultdict
from fractions import Fraction as F
from functools import lru_cache
import argparse
import json
from decimal import Decimal, localcontext, ROUND_FLOOR, ROUND_CEILING


@lru_cache(maxsize=None)
def exact_density(m):
    """Integer numerators and common denominator of p_m, no truncation."""
    if m == 0:
        return (1,), 1
    p, den = exact_density(m - 1)
    q, L = 3**m, 2 * 3**(m - 1)
    units, x = [], 1
    for _ in range(L):
        units.append(x)
        x = 2*x % q
    b = [p[(x-1)//3] if x % 3 == 1 else 0 for x in units]
    period = (1 << L) - 1
    r = 0
    for a in range(1, L+1):
        r = 2*r + b[a % L]
    pnew = [0]*q
    r0 = r
    for k, x in enumerate(units):
        pnew[x] = r
        r = 2*r - period*b[(k+1) % L]
    assert r == r0 and min(pnew) >= 0 and sum(pnew) == den*period
    return tuple(pnew), den*period


@lru_cache(maxsize=None)
def collision(m):
    p, den = exact_density(m)
    return F(3**m * sum(x*x for x in p), den*den)


def row_numerator(u, t):
    """Total admissible transition weight is R/3, using parity classes."""
    return sum(wa*wb for a, wa in [(1, 2), (2, 1)]
               for b, wb in [(1, 2), (2, 1)]
               if ((1-2*((b-a)%2))*u + (1-2*(b%2))*t - 1) % 3 == 0)


def interval(n, D=24, A=12, beam=512, terminal=4):
    """Return exact lower/upper fractions and separated error components."""
    if not (n >= 1 and D >= 2 and D % 2 == 0 and A >= 1 and beam >= 1 and 0 <= terminal <= 7):
        raise ValueError('Require n>=1, even D>=2, A>=1, beam>=1, 0<=terminal<=7')
    t0 = min(terminal, n-1)
    anchor = collision(t0)
    def H(m):
        return collision(m) if m <= t0 else anchor*F(5, 3)**(m-t0)
    m = n-1
    q = 3**m
    states = defaultdict(int)
    den = 1 << D
    for d in range(2, D+1, 2):
        # Reducing 2^d modulo 3q before division preserves the translation.
        z = pow(2, d, 3*q)
        states[(z % q, ((z-1)//3) % q)] += 1 << (D+1-d)
    outer = F(2, 3*den)*H(m)
    pair_tail = F(0)
    pruned = F(0)
    max_states = len(states)
    for depth in range(m, t0, -1):
        q = 3**depth
        qnext = q//3
        next_states = defaultdict(int)
        scale = 1 << (2*A)
        powers = {j: pow(2, j, q) for j in range(1-A, A)}
        pb = {b: pow(2, b, q) for b in range(1, A+1)}
        pairs = [(powers[b-a], pb[b], 3 << (2*A-a-b))
                 for a in range(1, A+1) for b in range(1, A+1)]
        missing = 0
        for (u, t), w in states.items():
            kept = 0
            for mult, bpow, weight in pairs:
                z = (mult*u + bpow*t - 1) % q
                if z % 3 == 0:
                    next_states[(mult*u % qnext, z//3)] += w*weight
                    kept += weight
            # Exact omitted mass, including all a>A or b>A.
            # R/3 - kept/scale, times the current path mass.
            R = row_numerator(u % 3, t % 3)
            missing += w*(R*scale - 3*kept)
        assert missing >= 0
        den *= scale
        pair_tail += F(missing, 3*den)*H(depth-1)
        max_states = max(max_states, len(next_states))
        if len(next_states) > beam:
            ranked = sorted(next_states.items(), key=lambda item: (-item[1], item[0]))
            kept = ranked[:beam]
            dropped = sum(w for _, w in ranked[beam:])
            pruned += F(dropped, den)*H(depth-1)
            states = dict(kept)
        else:
            states = next_states
    p, pden = exact_density(t0)
    q = 3**t0
    num = sum(w * q * sum(px*p[(u*x+t) % q] for x, px in enumerate(p))
              for (u,t), w in states.items())
    lo = F(num, den*pden*pden)
    hi = min(lo+outer+pair_tail+pruned, F(2,3)*H(n-1))
    assert 0 <= lo <= hi
    return {'lower':lo,'upper':hi,'outer_tail':outer,'pair_tail':pair_tail,
            'pruning_tail':pruned,'peak_states':max_states,'terminal':t0}


def decimal_bound(x, upward=False, digits=18):
    with localcontext() as ctx:
        ctx.prec = digits
        ctx.rounding = ROUND_CEILING if upward else ROUND_FLOOR
        return str(Decimal(x.numerator)/Decimal(x.denominator))


def self_test():
    # Independent exact dense energy versus the interval from positive recursion.
    for n in range(1, 7):
        exact = collision(n)-collision(n-1)
        result = interval(n, D=16, A=8, beam=128, terminal=2)
        assert result['lower'] <= exact <= result['upper'], (n, result, exact)
    assert collision(1)-1 == F(2,3)
    # Force pruning and ensure it is charged; compare to the unpruned run.
    narrow = interval(5, D=12, A=6, beam=2, terminal=1)
    wide = interval(5, D=12, A=6, beam=500, terminal=1)
    assert narrow['pruning_tail'] > 0 and wide['lower'] >= narrow['lower']
    assert narrow['lower'] <= collision(5)-collision(4) <= narrow['upper']


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--levels',type=int,nargs='+',default=[8,10,13])
    ap.add_argument('--D',type=int,default=24)
    ap.add_argument('--A',type=int,default=12)
    ap.add_argument('--beam',type=int,default=512)
    ap.add_argument('--terminal',type=int,default=4)
    ap.add_argument('--self-test',action='store_true')
    args=ap.parse_args()
    if args.self_test:
        self_test()
        print('exact rational self-tests passed')
        return
    for n in args.levels:
        r=interval(n,args.D,args.A,args.beam,args.terminal)
        print(json.dumps({'n':n,'D':args.D,'A':args.A,'beam':args.beam,
                          **{k:decimal_bound(v,k!='lower') if isinstance(v,F) else v for k,v in r.items()}}))


if __name__=='__main__':
    main()
