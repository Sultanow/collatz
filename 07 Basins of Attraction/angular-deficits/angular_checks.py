"""Reproduces the computer-assisted steps of "Angular deficits of forward and inverse doubling orbits modulo powers of three".

Interval parts use Arb ball arithmetic (python-flint) with exact rational phases, i.e. a different
library and different code from the original mpmath.iv computation. Exhaustive scans are double precision.
Statement and table numbers refer to the manuscript. Run: python angular_checks.py (needs python-flint, mpmath, numpy).
"""
import math, time
import numpy as np
from flint import arb, fmpq, ctx
ctx.prec = 220
PI = arb.pi()

def deficit(ph, Q, N):
    """[lo, up] for sum_n n 2^(-n-1) (1-|K_n|^2), phases ph[u]/Q exact; tail (N+2)/2^(N+1) goes into up."""
    c = arb(0); s = arb(0); t = arb(0)
    for n in range(1, N + 1):
        q = fmpq(2 * ph[n - 1], Q)
        c += arb.cos_pi_fmpq(q); s += arb.sin_pi_fmpq(q)
        t += arb(fmpq(n, 2 ** (n + 1))) * (1 - (c * c + s * s) / (n * n))
    return t.lower(), (t + arb(fmpq(N + 2, 2 ** (N + 1)))).upper()

def orbit(x, mult, Q, N):
    out = []; x %= Q
    for _ in range(N):
        out.append(x); x = x * mult % Q
    return out

def fwd(r, Q, N): return deficit(orbit(r, 2, Q, N), Q, N)                 # r = 2a, centred
def inv(r, Q, N): return deficit(orbit(r, (Q + 1) // 2, Q, N), Q, N)     # r = z/2, centred

def depth(Q): return Q.bit_length() + 70

def thm4_finite():
    cnt = 0; gap = None; bad = []
    for l in range(2, 21):
        Q = 3 ** l; N = depth(Q)
        res = {r: fwd(r, Q, N) for r in range(1, min(122, (Q - 1) // 2) + 1) if r % 3}
        cnt += len(res)
        for r, (lo, up) in res.items():
            if r > 1:
                if not lo > res[1][1]: bad.append((l, r, 'first'))
                g = float((lo - res[1][1]) * Q)
                if gap is None or g < gap[0]: gap = (g, l, r)
            if r > 2 and not lo > res[2][1]: bad.append((l, r, 'second'))
    print(f'Thm 4, 2<=l<=20: {cnt} residues, violations {bad}, smallest gap Q(D_r-D_1) = {gap[0]:.6f} at l={gap[1]}, r={gap[2]}')

def H_range(cells=2048):
    """min and max enclosure of H on [0,1]"""
    lo = None; hi = None
    for i in range(cells):
        t = arb(fmpq(2 * i + 1, 2 * cells), fmpq(1, 2 * cells))
        two_t = (t * arb(2).log()).exp()
        h = arb(0)
        for k in range(-60, 121):
            x = arb(fmpq(2 ** max(k, 0), 2 ** max(-k, 0))) / two_t
            s = (PI * x).sin() if k < 40 else arb(0, 1)
            h += two_t * arb(fmpq(1, 2)) * arb(2) ** (-k) * 4 * s * s
        h += arb(0, 1) * arb(2) ** (-50)                    # both tails are far below 2^-50
        lo = h.lower() if lo is None or h.lower() < lo else lo
        hi = h.upper() if hi is None or h.upper() > hi else hi
    print(f'H on [0,1]: H > {float(lo):.4f}, H < {float(hi):.4f}   (draft: 12.786 and 15.263)')
    return lo, hi

def thm4_large(lo, hi):
    """draft bound for l>=21, 2<=r<=122, evaluated at l=21 (it increases with l)"""
    Q = 3 ** 21; ok2 = ok4 = True; m = []
    for r in range(2, 123):
        if r % 3 == 0: continue
        N = (Q // r).bit_length() - 1
        B = 2 + 8 / N + N * N * 2 ** (-N / 2)
        v = r * (float(lo) - (2 * math.pi ** 2 * B + 4 * math.pi ** 2 + 16 * math.pi + 24) / N) - 4 * math.pi ** 2 * r * r / Q
        if r == 2: ok2 = v > float(hi); m.append((r, v))
        if r >= 4 and not v > 2 * float(hi): ok4 = False
        if r == 4: m.append((r, v))
    print('Thm 4, l>=21: r=2 beats H_max', ok2, '; all r>=4 beat 2 H_max', ok4, '; values', [(r, round(v, 3)) for r, v in m],
          '; 2 H_max =', round(2 * float(hi), 3), '; r>=123 gives at least 30.75')

def thm7_finite():
    total = 0; best = None; bad = []; per = []
    for l in range(2, 100):
        Q = 3 ** l; N = depth(Q)
        k0 = int(2 * l * math.log2(3) / 3)
        cand = [inv(2 ** k, Q, N)[1] for k in range(max(0, k0 - 4), k0 + 5) if 2 ** (k + 1) <= Q]
        Bbar = min(cand, key=float)
        B = Bbar * (1 + arb(fmpq(1, 10 ** 6)))
        n = 0; k = 0
        while 2 ** k * 5 <= Q // 2:
            if arb(1) / 2 ** k <= 4 * B:                       # Theorem 5: 2^-k <= 4 B
                rmax = 2 * B.sqrt() * Q                        # Theorem 5: r <= 2 sqrt(B) Q
                b = 5
                while 2 ** k * b <= Q // 2 and arb(2 ** k * b) <= rmax:
                    if b % 3:
                        n += 1
                        lo = inv(2 ** k * b, Q, N)[0]
                        if not lo > Bbar: bad.append((l, b, k))
                        g = float((lo - Bbar) * (arb(Q).log() * 2 / 3).exp())
                        if best is None or g < best[0]: best = (g, l, b, k)
                    b += 2
            k += 1
        total += n; per.append(n)
    print(f'Thm 7, 2<=l<=99: {total} competitors, violations {bad}, smallest margin Q^(2/3)(B-Bbar) = {best[0]:.10f} at l,b,k={best[1:]}; '
          f'per depth {min(per)}..{max(per)}')

A = 4 * PI ** 2 * (arb(fmpq(4, 7)) - 2 * arb(fmpq(9, 7)).log())

def prop8(m=24):
    def T_range(sign):
        """branch on residues beta mod 2^j, beta = 5,7 mod 8"""
        nodes = [(r, sum(arb(fmpq(1, 2 ** (j + 1))) * 4 * arb.sin_pi_fmpq(fmpq(r % 2 ** j, 2 ** j)) ** 2 for j in (1, 2, 3))) for r in (5, 7)]
        for j in range(4, m + 1):
            new = []
            for r, s in nodes:
                for q in (r, r + 2 ** (j - 1)):
                    new.append((q, s + arb(fmpq(1, 2 ** (j + 1))) * 4 * arb.sin_pi_fmpq(fmpq(q, 2 ** j)) ** 2))
            tail = 2.0 ** (1 - j)
            if sign < 0:
                b = min(float(s.upper()) for _, s in new) + tail; nodes = [x for x in new if float(x[1].lower()) <= b + 1e-15]
            else:
                b = max(float(s.lower()) for _, s in new); nodes = [x for x in new if float(x[1].upper()) + tail >= b - 1e-15]
        v = [float(s) for _, s in nodes]
        return (min(v), min(v) + 2.0 ** (1 - m)) if sign < 0 else (max(v), max(v) + 2.0 ** (1 - m))
    c = float(arb(3) / 2 * (2 * A).root(3)); R = 7 / 3 ** (5 / 3)
    lo = T_range(-1); hi = T_range(1)
    print(f'A = {A.str(20, radius=False)}, c = {c:.8f}')
    print(f'Prop 8: T_min in [{lo[0]:.12f}, {lo[1]:.12f}], T_max in [{hi[0]:.12f}, {hi[1]:.12f}]')
    print(f'        limit set [{c*lo[0]**(2/3):.9f}, {R*c*hi[1]**(2/3):.9f}]')

def scan(l, p=0.5, kind='inv', N=None):
    """all units r up to sign, double precision; returns r, deficit"""
    Q = 3 ** l; lam = 1 - p
    N = N or int(40 / -math.log2(lam)) + 10
    r = np.arange(1, (Q - 1) // 2 + 1); r = r[r % 3 != 0]
    x = r.copy(); h = (Q + 1) // 2 if kind == 'inv' else 2
    S = np.zeros(len(r), complex); D = np.zeros(len(r))
    for n in range(1, N + 1):
        S += np.exp(2j * np.pi * x / Q); D += n * p * p * lam ** (n - 1) * (1 - np.abs(S / n) ** 2)
        x = x * h % Q
    return Q, r, D

def v2(r): return np.log2(r & -r).astype(int)

def scans():
    ok1 = ok5 = ok10 = True; ratios = []
    for l in range(2, 12):
        Q, r, D = scan(l, kind='fwd'); d = r / Q
        ok1 &= bool(np.all(D >= d / 4 - 1e-12) and np.all(D <= np.minimum(1, 8 * np.pi * d) + 1e-12) and r[np.argmin(D)] == 1)
        Q, r, B = scan(l); k = v2(r)
        ok5 &= bool(np.all(B >= np.maximum(2.0 ** -k, (r / Q) ** 2) / 4 - 1e-12) and B.min() <= (16 * np.pi ** 2 / 7 + 4) * Q ** (-2 / 3))
        C = 16 * np.pi ** 2 / 7
        for dl in np.geomspace(1e-6, .25, 60):
            X = Q * dl ** 1.5; n = int((B <= dl).sum())
            ok10 &= n <= 8 * X + 1e-9
            if X >= 24 * math.sqrt(2 * C):
                ok10 &= n >= X / (24 * math.sqrt(2 * C)); ratios.append(n / X)
    print('exhaustive l<=11: Theorem 1 and minimizer', ok1, '| Theorem 5', ok5, '| Theorem 10', ok10,
          f'| observed N/(Q delta^1.5) between {min(ratios):.3f} and {max(ratios):.3f}')
    for p in (.3, .5, .7, .85):
        s = -math.log2(1 - p); e = 2 * s / (2 + s); ls = range(4, 12); v = []; pw = True; bd = True
        for l in ls:
            Q, r, B = scan(l, p); i = int(np.argmin(B)); pw &= (r[i] & (r[i] - 1)) == 0
            v.append(B[i])
            if Q >= 2 ** ((2 + s) / s):
                bd &= p * (1 - p) * min(1, 2 * p) * Q ** -e <= B[i] <= (16 * math.pi ** 2 * p / (3 + p) + 4) * Q ** -e
        f = -np.polyfit([l * math.log(3) for l in ls], np.log(v), 1)[0]
        print(f'Theorem 9, p={p}: predicted exponent {e:.3f}, fitted {f:.3f}, bounds {bd}, minimizers powers of two {pw}')

def thm6(samples=400, seed=1):
    import random
    rnd = random.Random(seed); bad = 0; n = 0; tight = [9, 9]
    while n < samples:
        l = rnd.randint(8, 120); Q = 3 ** l; k = rnd.randint(1, int(.66 * l * math.log2(3)) + 6); b = rnd.choice([1, 5, 7, 11, 13, 17, 25, 35])
        r = 2 ** k * b
        if 13 * r > Q: continue                               # r/Q <= 1/(4 pi) since 4 pi < 13
        n += 1
        lo, up = inv(r, Q, depth(Q)); q23 = (arb(Q).log() * 2 / 3).exp(); x = arb(2 ** k) / q23
        T = arb(0); y = b
        for j in range(1, 140):
            y = y * ((Q + 1) // 2) % Q
            T += arb(fmpq(1, 2 ** (j + 1))) * 4 * arb.sin_pi_fmpq(fmpq(y, Q)) ** 2
        Ak = A - 16 * PI ** 2 / 3 * arb(2) ** (-k - 2)
        L = (1 - PI ** 2 * arb(fmpq(r * r, 3 * Q * Q))) * Ak * b * b * x * x + (T - arb(fmpq(16, k + 1))) / x
        E = 8 * PI ** 2 / 3 * b * b * x * x * arb(2) ** (-k) + 10 * PI * b / arb(Q).root(3)
        U = A * b * b * x * x + T / x + E
        if not (float(L) <= float(up * q23) * (1 + 1e-14) and float(lo * q23) <= float(U) * (1 + 1e-14)): bad += 1
    print(f'Theorem 6: {n} random (l,b,k), violations {bad}')

def thm3():
    from mpmath import mp, mpf, sin, pi, expjpi, log, floor
    mp.dps = 60
    def TT(t, k): 
        s = mpf(0) * 1j
        for i in range(k, k - 190, -1): s += expjpi(2 * mpf(2) ** (i - 1 - t)) - 1
        return s
    for l in (40, 500):
        Q = 3 ** l; L = log(mpf(Q), 2); m = int(floor(L)); t = L - m
        N = m + 200; x = Q - 1; S = mpf(0) * 1j; D = mpf(0)
        for n in range(1, N + 1):
            S += expjpi(2 * mpf(x) / Q); x = 2 * x % Q; D += mpf(n) / mpf(2) ** (n + 1) * (1 - abs(S / n) ** 2)
        H = sum(mpf(2) ** (t - k - 1) * 4 * sin(pi * mpf(2) ** (k - t)) ** 2 for k in range(-190, 190))
        Tk = {k: abs(TT(t, k)) ** 2 for k in range(-90, 120)}
        app = H - sum(sum((t - k) ** r * mpf(2) ** (t - k - 1) * Tk[k] for k in Tk) / L ** (r + 1) for r in range(3))
        print(f'Theorem 3, l={l}: Q D = {mp.nstr(Q*D, 14)}, error with three terms {mp.nstr(Q*D-app, 3)}')

def table1():
    for l in (5, 12, 50, 100, 200, 500):
        old = ctx.prec; ctx.prec = 220 + 4 * l
        pi_ = arb.pi(); A_ = 4 * pi_ ** 2 * (arb(fmpq(4, 7)) - 2 * arb(fmpq(9, 7)).log())
        Q = 3 ** l; q23 = (arb(Q).log() * 2 / 3).exp(); k0 = int(2 * l * math.log2(3) / 3); best = None
        for k in range(max(0, k0 - 3), k0 + 4):
            if 2 ** (k + 1) > Q: continue
            y = 2 ** k; c = arb(0); s = arb(0); t = arb(0)
            for n in range(1, k + 76):
                ph = 2 * pi_ * arb(y) / Q; c += ph.cos(); s += ph.sin(); y = y * ((Q + 1) // 2) % Q
                t += arb(n) * (1 - (c * c + s * s) / (n * n)) / arb(2 ** (n + 1))
            if best is None or float(t * q23) < float(best[0]): best = (t * q23, k)
        v, k = best; x = arb(2 ** k) / q23
        T = sum((arb(4) * (pi_ * arb((-pow(Q, -1, 2 ** j)) % 2 ** j) / 2 ** j).sin() ** 2 / arb(2 ** (j + 1)) for j in range(1, 90)), arb(0))
        d = float(v - (A_ * x * x + T / x)); ctx.prec = old
        print(f'Table 1, l={l}: minimizer 2^{k}, scaled minimum {float(v):.4f}, difference {d:.4f}, difference*k {d*k:.2f}')

def candidate_pairs():
    rows = []
    for l in range(2, 161):
        Q = 3 ** l; N = depth(Q); k0 = int(2 * l * math.log2(3) / 3); q23 = (arb(Q).log() * 2 / 3).exp()
        U = min(float(inv(2 ** k, Q, N)[1] * q23) for k in range(max(0, k0 - 4), k0 + 5) if 2 ** (k + 1) <= Q)
        n = 0
        for k in range(Q.bit_length()):
            x = math.exp(k * math.log(2) - 2 * l * math.log(3) / 3)
            if 1 / x > 4 * U or x > 2 * math.sqrt(U): continue
            b = 1
            while b * x <= 2 * math.sqrt(U) and 2 ** k * b <= Q // 2:
                n += b % 3 > 0; b += 2
        rows.append((l, U, n))
    big = [r for r in rows if r[0] >= 8]
    print(f'Corollary 5.1 with U = scaled minimum, 2<=l<=160: at most {max(r[2] for r in rows)} pairs (b,k) including b=1; '
          f'for l>=8: {min(r[2] for r in big)}..{max(r[2] for r in big)} pairs and {min(r[1] for r in big):.3f} <= U <= {max(r[1] for r in big):.3f}')

def table2_and_H():
    """Table 2 (classes mod 16) with the connectedness test of Proposition 8, and H(0), H(1/2) of Theorem 3(c)"""
    R3 = fmpq(343, 243); rows = []
    for beta in (15, 7, 13, 5):
        head = sum((arb(fmpq(1, 2 ** (j + 1))) * 4 * arb.sin_pi_fmpq(fmpq(beta % 2 ** j, 2 ** j)) ** 2 for j in (1, 2, 3, 4)), arb(0))
        rows.append((beta, head.lower(), (head + arb(fmpq(1, 8))).upper()))
    for b, lo, up in rows:
        print(f'Table 2, beta = {b:2d} mod 16: T in [{float(lo):.8f}, {float(up):.8f}], within-row ratio^2 < 343/243: {bool(arb(up/lo)**2 < arb(R3))}')
    ok = all(bool(arb(rows[i + 1][2] / rows[i][1]) ** 2 < arb(R3)) for i in range(3))
    print('Table 2, successive rows: (upper of next / lower of previous)^2 < 343/243 for all three pairs:', ok)
    def H(t):
        two_t = (arb(t) * arb(2).log()).exp(); h = arb(0)
        for k in range(-60, 121):
            x = arb(fmpq(2 ** max(k, 0), 2 ** max(-k, 0))) / two_t
            sn = (PI * x).sin() if k < 40 else arb(0, 1)
            h += two_t / 2 * arb(2) ** (-k) * 4 * sn * sn
        return h + arb(0, 1) * arb(2) ** (-50)
    print('Theorem 3(c): H(0) in', H(0).str(9), ' H(1/2) in', H(fmpq(1, 2)).str(9))

if __name__ == '__main__':
    t0 = time.time()
    thm4_finite(); lo, hi = H_range(); thm4_large(lo, hi); thm7_finite(); prop8(); scans(); thm6(); thm3(); table1(); candidate_pairs(); table2_and_H()
    print('seconds', round(time.time() - t0, 1))
