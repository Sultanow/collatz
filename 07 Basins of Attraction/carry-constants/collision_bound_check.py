"""
Independent check of two divergence certificates for the weighted branch-pair graph of
Farrior-Sultanow [FS26, Proposition 13.9] (powered pair weights w_p(a,b) = 3^(2p-1) 2^(-p(a+b))).

States are affine maps h(y) = 2^q y + t on Z_3, taken up to inversion (C_p(h^-1) = C_p(h) because
h is a Haar-preserving bijection of Z_3) and normalized to q >= 0, t > 0 when q = 0.  A label (a,b)
replaces h by h_{a,b} = psi_b o h o F_a, F_a(y) = (1+3y)/2^a, when this maps Z_3 into Z_3.
The root is h_0(y) = 2y + 1, i.e. (q,t) = (1,1).

Check 1: the five first returns of Joshua Farrior's compact certificate lift to branch-pair paths
         from h_0 to h_0 or h_0^-1, and their pressure at p = 677/500 exceeds 1 (interval arithmetic).
Check 2: the strongly connected component of the root in the graph truncated to q <= 20, |t| <= 8192
         has 81,392 states and 752,010 labeled edges, and an exact integer row-expansion certificate
         shows spectral radius > 1 at p = 1.3467746 (weights rounded down).
Requires numpy, scipy, mpmath.
"""
from fractions import Fraction as Fr
import numpy as np, scipy.sparse as sp, mpmath
from scipy.sparse.csgraph import connected_components
from scipy.sparse.linalg import eigs

def step(s, a, b):
    q, t = s; r = q + b - a; m = abs(r)
    N = 2**m - 1 + (2**b * t if r >= 0 else -2**(b + m) * t)
    if N % 3: return None
    return (m, abs(N // 3) if m == 0 else N // 3)

def F(a): return (Fr(3, 2**a), Fr(1, 2**a))
def compose(f, g): return (f[0]*g[0], f[0]*g[1] + f[1])
def inv(h): return (1/h[0], -h[1]/h[0])
def branch(h, a, b):
    g = compose(inv(F(b)), compose(h, F(a)))
    return g if g[1].denominator % 3 else None
def log2(u): return u.numerator.bit_length() - u.denominator.bit_length()
def normalize(h):
    q = log2(h[0]); return (h, False) if (q > 0 or (q == 0 and h[1] > 0)) else (inv(h), True)

# ---- check 1 ----
h0 = (Fr(2), Fr(1))
words = [[(1,1)], [(5,1),(1,2),(4,1)], [(5,1),(2,1),(1,2),(3,1)],
         [(3,1),(2,4),(1,2),(4,1)], [(5,1),(2,3),(2,2),(4,1)]]
kL = []
for w in words:
    actual, states = h0, [(1, 1)]
    for a, b in w:
        rep, flipped = normalize(actual)
        nxt = branch(rep, a, b); assert nxt is not None
        actual = inv(nxt) if flipped else nxt
        r, _ = normalize(actual); states.append((log2(r[0]), int(r[1])))
        assert states[-1] == step(states[-2], a, b)
    assert actual in (h0, inv(h0)) and all(s != (1, 1) for s in states[1:-1])
    kL.append((len(w), sum(a + b for a, b in w)))
iv = mpmath.iv; iv.dps = 50
p = iv.mpf(677) / 500
B = sum((iv.mpf(3)**((2*p - 1)*k) * iv.mpf(2)**(-p*L) for k, L in kL), iv.mpf(0))
print("check 1: pressure of the five returns at p = 677/500 lies in", B, "->", B.a > 1)

# ---- check 2 ----
Q, T = 20, 8192
bb, rr = np.meshgrid(np.arange(1, 22, dtype=np.int64), np.arange(-14, Q + 1, dtype=np.int64), indexing="ij")
bb, rr = bb.ravel(), rr.ravel(); mm = np.abs(rr)
index, order, src, dst, cost = {(1, 1): 0}, [(1, 1)], [], [], []
i = 0
while i < len(order):
    q, t = order[i]
    a = q + bb - rr
    N = np.where(rr >= 0, (1 << mm) - 1 + (1 << bb) * t, (1 << mm) - 1 - (1 << (bb + mm)) * t)
    tp = N // 3; tp = np.where(mm == 0, np.abs(tp), tp)
    ok = (a >= 1) & (N % 3 == 0) & (tp != 0) & (np.abs(tp) <= T)
    for aa, bv, mv, tv in zip(a[ok].tolist(), bb[ok].tolist(), mm[ok].tolist(), tp[ok].tolist()):
        j = index.setdefault((mv, tv), len(order))
        if j == len(order): order.append((mv, tv))
        src.append(i); dst.append(j); cost.append(aa + bv)
    i += 1
src, dst, cost = np.array(src), np.array(dst), np.array(cost)
n = len(order)
_, lab = connected_components(sp.csr_matrix((np.ones(len(src)), (src, dst)), shape=(n, n)),
                              directed=True, connection="strong")
inside = lab == lab[0]
keep = inside[src] & inside[dst]
remap = -np.ones(n, int); remap[inside] = np.arange(inside.sum())
es, ed, ec = remap[src[keep]], remap[dst[keep]], cost[keep]
nR = int(inside.sum())
print(f"check 2: root component {nR:,} states, {len(es):,} labeled edges")
p0 = 1.3467746
M = sp.csr_matrix((3.0**(2*p0 - 1) * 2.0**(-p0*ec), (es, ed)), shape=(nR, nR))
_, vec = eigs(M, k=1, which="LR", tol=1e-14, maxiter=50000)
v = np.abs(vec[:, 0].real)
for _ in range(300):
    v = M @ v; v /= v.max()
mpmath.mp.dps = 80                        # exact conversion of the interval endpoints
P = iv.mpf(13467746) / 10**7; SW, E = 120, 1100
W = {c: int(mpmath.floor(mpmath.mpf((iv.mpf(3)**(2*P - 1) * iv.mpf(2)**(-P*c)).a) * mpmath.mpf(2)**SW)) - 1
     for c in np.unique(ec).tolist()}         # integer lower bounds of w_c * 2^SW
V = [int(Fr(float(x)) * 2**E) for x in v]; assert min(V) > 0
S = [0] * nR
for i, j, c in zip(es.tolist(), ed.tolist(), ec.tolist()):
    S[i] += W[c] * V[j]
worst = min(Fr(S[i], V[i] * 2**SW) for i in range(nR))
print("check 2: smallest exact row ratio (M_lower v)_i / v_i = 1 +", float(worst - 1), "->", worst > 1)
