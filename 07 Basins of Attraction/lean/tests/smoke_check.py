#!/usr/bin/env python3
"""Independent ARITHMETIC smoke test, not a Lean proof or verification.

Confirms over a finite range that Python's exact-integer simulation agrees with
our algebraic descriptions and finite-horizon hitting recursion.
"""
from fractions import Fraction


def step(c: int, n: int) -> int:
    return n // 2 if n % 2 == 0 else (3 * n + c) // 2


def candidates(c: int, a: int) -> set[int]:
    return {2 * a, (2 * a - c) // 3}


def predecessors(c: int, a: int) -> set[int]:
    return {n for n in candidates(c, a) if step(c, n) == a}


def reaches_within(c: int, n: int, a: int, N: int) -> bool:
    for _ in range(N + 1):
        if n == a:
            return True
        n = step(c, n)
    return False


def offset_spacing_check(max_len: int = 6, extra: int = 6) -> int:
    """Lemma 2.1(1): distinct words of equal length, division total and 3-adic
    cylinder have normalized offsets at distance at least two."""
    from itertools import combinations

    checked = 0
    for k in range(1, max_len + 1):
        modulus = 3 ** k
        for D in range(k, k + extra + 1):
            groups: dict[int, list[Fraction]] = {}
            for cuts in combinations(range(1, D), k - 1):
                parts = [b - a for a, b in zip((0,) + cuts, cuts + (D,))]
                B, partial = Fraction(0), 0
                for i, a in enumerate(parts, start=1):
                    partial += a
                    B += Fraction(3 ** (i - 1), 2 ** partial)
                A = Fraction(3 ** k, 2 ** D)
                cylinder = B.numerator * pow(B.denominator, -1, modulus) % modulus
                groups.setdefault(cylinder, []).append(B / A)
            for values in groups.values():
                values.sort()
                for x, y in zip(values, values[1:]):
                    assert y - x >= 2, (k, D, x, y)
                    checked += 1
    return checked


def tilted_aggregation_check(max_len: int = 5, extra: int = 7) -> float:
    """Lemma 2.1(2): 3^{-k} sum over cylinders of (sum A_w)^2 <= (pi^2/2) E_*[(1 + V^2) 1_W]
    for the family W of all words of length k and division total at most k + extra."""
    import math
    from itertools import combinations

    worst = 0.0
    for k in range(1, max_len + 1):
        modulus = 3 ** k
        for top in range(k, k + extra + 1):
            classes: dict[int, Fraction] = {}
            rhs = Fraction(0)
            for D in range(k, top + 1):
                for cuts in combinations(range(1, D), k - 1):
                    parts = [b - a for a, b in zip((0,) + cuts, cuts + (D,))]
                    B, partial, prob = Fraction(0), 0, Fraction(1)
                    for i, a in enumerate(parts, start=1):
                        partial += a
                        B += Fraction(3 ** (i - 1), 2 ** partial)
                        prob *= Fraction(3, 4 ** a)
                    A = Fraction(3 ** k, 2 ** D)
                    assert prob == A * A / 3 ** k
                    cylinder = B.numerator * pow(B.denominator, -1, modulus) % modulus
                    classes[cylinder] = classes.get(cylinder, Fraction(0)) + A
                    rhs += prob * (1 + (B / A) ** 2)
            lhs = sum(x * x for x in classes.values()) / 3 ** k
            ratio = float(lhs / rhs)
            assert ratio <= math.pi ** 2 / 2, (k, top, ratio)
            worst = max(worst, ratio)
    return worst


def positive_energy_check(levels: int = 5, max_exp: int = 80) -> list[float]:
    """Equation (2.2): H_2(n+1) = H_2(n) + sum_j 2*4^{-j} Cor_n(g_{2j}), with the law of
    S_n modulo 3^n built from S = 2^{-a}(1 + 3S') (exponents truncated at max_exp)."""
    def law(n: int) -> dict[int, float]:
        p = {0: 1.0}
        for m in range(1, n + 1):
            mod = 3 ** m
            inv2 = pow(2, -1, mod)
            q: dict[int, float] = {}
            for y, py in p.items():
                for a in range(1, max_exp):
                    x = pow(inv2, a, mod) * (1 + 3 * y) % mod
                    q[x] = q.get(x, 0.0) + py * 2.0 ** (-a)
            p = q
        return p

    def h2(n: int) -> float:
        return 3 ** n * sum(v * v for v in law(n).values())

    def cor(n: int, d: int) -> float:
        p, mod = law(n), 3 ** n
        c = (2 ** d - 1) // 3
        return 3 ** n * sum(v * p.get((pow(2, d, mod) * x + c) % mod, 0.0) for x, v in p.items())

    energies = []
    for n in range(levels):
        lhs = h2(n + 1) - h2(n)
        rhs = sum(2 * 4.0 ** (-j) * cor(n, 2 * j) for j in range(1, 40))
        assert abs(lhs - rhs) < 1e-9, (n, lhs, rhs)
        energies.append(lhs)
    assert abs(energies[0] - 2 / 3) < 1e-12
    return energies


def syracuse_law(n: int, max_exp: int = 80) -> dict[int, float]:
    """Law of S modulo 3^n from S = 2^{-a}(1 + 3S'), exponents truncated at max_exp."""
    p = {0: 1.0}
    for m in range(1, n + 1):
        mod = 3 ** m
        inv2 = pow(2, -1, mod)
        q: dict[int, float] = {}
        for y, py in p.items():
            for a in range(1, max_exp):
                x = pow(inv2, a, mod) * (1 + 3 * y) % mod
                q[x] = q.get(x, 0.0) + py * 2.0 ** (-a)
        p = q
    return p


def quarter_shift_check(levels: int = 6) -> int:
    """Appendix A.5 at finite level: P(S = x/4) >= P(S = x)/4 modulo 3^n, P(3 | S) = 0,
    and the order of 4 modulo 3^(n+1) is 3^n."""
    checked = 0
    for n in range(levels):
        p, mod = syracuse_law(n), 3 ** n
        inv4 = pow(4, -1, mod) if mod > 1 else 0
        for x in range(mod):
            assert p.get(x, 0.0) / 4 <= p.get(inv4 * x % mod, 0.0) + 1e-15, (n, x)
            if n >= 1 and x % 3 == 0:
                assert p.get(x, 0.0) == 0.0, (n, x)
            checked += 1
    for n in range(8):
        mod, k, y = 3 ** (n + 1), 1, 4 % 3 ** (n + 1)
        while y != 1:
            y, k = y * 4 % mod, k + 1
        assert k == 3 ** n, (n, k)
    return checked


def cap_bound_check(max_len: int = 5, max_exp: int = 10) -> float:
    """Appendix A.6, first paragraph: in every cylinder of depth n the words surviving at
    level b carry sum A_w <= (7n+1) b (1+n/6) + 1, and those of one total at most b (1+n/6)."""
    from itertools import product
    worst = 0.0
    for n in range(1, max_len + 1):
        mod = 3 ** n
        inv2 = pow(2, -1, mod)
        words = []
        for w in product(range(1, max_exp + 1), repeat=n):
            prefix, D, res, ok_max = 1.0, 0, 0, 1.0
            mults = []
            for i, a in enumerate(w, start=1):
                D += a
                res = (res + 3 ** (i - 1) * pow(inv2, D, mod)) % mod
                mults.append(3.0 ** i / 2.0 ** D)
            words.append((res, D, max([1.0] + mults), 3.0 ** n / 2.0 ** D))
        for b in (1.0, 2.0, 4.0, 8.0, 32.0):
            cyl: dict[int, float] = {}
            per_total: dict[tuple[int, int], float] = {}
            for res, D, peak, A in words:
                if peak <= b:
                    cyl[res] = cyl.get(res, 0.0) + A
                    per_total[(res, D)] = per_total.get((res, D), 0.0) + A
            for v in per_total.values():
                assert v <= b * (1 + n / 6) + 1e-12, (n, b, v)
            for v in cyl.values():
                bound = (7 * n + 1) * b * (1 + n / 6) + 1
                assert v <= bound + 1e-12, (n, b, v)
                worst = max(worst, v / bound)
    return worst



def first_passage_check(max_len: int = 8, max_exp: int = 4) -> int:
    """Appendix A.7: a first passage over b = 2^s ends with exponent 1, has b < A_w <= 3b/2,
    is a record, has cap 2b/A_w in [4/3, 2), occurs at one dyadic level only, and satisfies
    the finite shell identity for all short continuations."""
    from itertools import product

    def mults(w):
        out, A = [Fraction(1)], Fraction(1)
        for a in w:
            A = A * 3 / 2 ** a
            out.append(A)
        return out

    found = 0
    suffixes = [v for k in range(4) for v in product(range(1, 5), repeat=k)]
    for n in range(1, max_len + 1):
        for w in product(range(1, max_exp + 1), repeat=n):
            m = mults(w)
            levels = [s for s in range(6)
                      if m[-1] > 2 ** s and all(x <= 2 ** s for x in m[:-1])]
            assert len(levels) <= 1, (w, levels)
            for s in levels:
                b, A = Fraction(2 ** s), m[-1]
                assert w[-1] == 1 and b < A <= Fraction(3, 2) * b, w
                assert all(x <= A for x in m)
                assert Fraction(4, 3) <= 2 * b / A < 2
                for v in suffixes:
                    lhs = all(x <= 2 * b for x in mults(w + v))
                    rhs = all(x <= 2 * b / A for x in mults(v))
                    assert lhs == rhs, (w, v)
                found += 1
    return found


def binary_code_check(max_len: int = 6, max_exp: int = 5, max_total: int = 12) -> int:
    """Lemma 5.1: the code of X_w = Gamma_w / 3^(k-1) under T(x) = 3^b (x - b)/2 is
    1 0^(a_k - 1) ... 1 0^(a_1 - 1) followed by zeros, its bit weight is 3^k 4^(-D), and at
    fixed D the code is a bijection onto 0/1 strings of length D beginning with 1."""
    from itertools import product

    def word_code(w):
        return [bit for a in reversed(w) for bit in [1] + [0] * (a - 1)]

    checked = 0
    for k in range(1, max_len + 1):
        for w in product(range(1, max_exp + 1), repeat=k):
            g = 0
            for i, a in enumerate(w):
                g = 2 ** a * g + 3 ** i
            x, D, bits = Fraction(g, 3 ** (k - 1)), sum(w), []
            for _ in range(D + 3):
                b = x.numerator % 2  # the denominator is a power of 3, hence odd
                bits.append(b)
                x = Fraction(3) ** b * (x - b) / 2
            assert bits == word_code(w) + [0, 0, 0], w
            weight = Fraction(1)
            for b in bits[:D]:
                weight *= Fraction(3, 4) if b else Fraction(1, 4)
            assert weight == Fraction(3 ** k, 4 ** D)
            checked += 1
    def compositions(D):
        if D == 0:
            yield ()
            return
        for a in range(1, D + 1):
            for rest in compositions(D - a):
                yield (a,) + rest

    for D in range(1, max_total + 1):
        codes = [tuple(word_code(w)) for w in compositions(D)]
        strings = {(1,) + s for s in product((0, 1), repeat=D - 1)}
        assert len(set(codes)) == len(codes) and set(codes) == strings, D
        checked += len(codes)
    return checked


def code_tail_check(max_m: int = 3, max_L: int = 10) -> int:
    """Lemma 6.1(3), size of the iterates: if the code of N/3^m ends within L bits, that is
    step^L(N) = 0, then 0 <= N/3^m <= 2^L - 1; with L = 2j this gives |x| <= 4^j."""
    def step(m: int, N: int) -> int:
        return N // 2 if N % 2 == 0 else 3 * (N - 3 ** m) // 2

    hits = 0
    for m in range(max_m + 1):
        bound = 3 ** m * 2 ** (max_L + 1)
        for N in range(-bound, bound + 1):
            x = N
            for L in range(max_L + 1):
                if x == 0:
                    assert 0 <= N <= (2 ** L - 1) * 3 ** m, (m, N, L)
                    hits += 1
                    break
                x = step(m, x)
    return hits


def carry_shift_check(trials: int = 4000, seed: int = 7) -> int:
    """Section 5.3 and Lemma 6.1: for random words w, v and j != 0 the relation
    y = 2^d 3^q* x + t* + C* holds, |D_x - (D_y - d)| = 2|j|, v_2(C*) = d + m, each output bit
    of y multiplies the shift by 3^b/2 (so v_2 drops by one per step), and |C_m| <= 4^|j| - 1."""
    import random

    def v2(q: Fraction) -> int:
        n, d, v = q.numerator, q.denominator, 0
        while n % 2 == 0:
            n, v = n // 2, v + 1
        while d % 2 == 0:
            d, v = d // 2, v - 1
        return v

    def offset(w):
        B, D = Fraction(0), 0
        for i, a in enumerate(w):
            D += a
            B += Fraction(3 ** i, 2 ** D)
        return B, D

    def T(x: Fraction) -> tuple[Fraction, int]:
        b = x.numerator % 2
        return Fraction(3) ** b * (x - b) / 2, b

    rng = random.Random(seed)
    checked = 0
    for _ in range(trials):
        k = rng.randint(1, 5)
        l = rng.randint(k, 7)
        w = [rng.randint(1, 4) for _ in range(k)]
        v = [rng.randint(1, 4) for _ in range(l)]
        j = rng.choice([x for x in range(-4, 5) if x != 0])
        (Bw, Dw), (Bv, Dv) = offset(w), offset(v)
        cj = (Fraction(4) ** j - 1) / 3
        L = max(Dv, Dw - 2 * j)
        e = Dv - Dw + 2 * j
        Z = Fraction(2) ** L * (Bv - Fraction(4) ** j * Bw - cj) / 3 ** k
        Xw, Xv = Fraction(2 ** Dw) * Bw / 3 ** (k - 1), Fraction(2 ** Dv) * Bv / 3 ** (l - 1)
        if e >= 0:
            x, y, d, n_y, Dx, Dy = Xw, Xv, e, l, Dw, Dv
            q, t, C = k - l, Z * Fraction(3) ** (k - l + 1), Fraction(2) ** L * cj / 3 ** (l - 1)
        else:
            x, y, d, n_y, Dx, Dy = Xv, Xw, -e, k, Dv, Dw
            q, t, C = l - k, -3 * Z, -Fraction(2) ** L * cj / 3 ** (k - 1)
        assert y == Fraction(2) ** d * Fraction(3) ** q * x + t + C
        assert abs(Dx - (Dy - d)) == 2 * abs(j)
        m = max(0, min(Dx, Dy - d))
        if m == 0:
            continue
        assert v2(C) == d + m
        # alignment (d steps on y), then joint steps; the shift picks up 3^b/2 per bit of y
        C0, s, r = C, 0, d
        for i in range(d + m):
            yb = y.numerator % 2
            if r > 0:
                r, q, t = r - 1, q + yb, Fraction(3) ** yb * (t - yb) / 2
            else:
                xb = x.numerator % 2
                t = (Fraction(3) ** (q + yb) * xb + Fraction(3) ** yb * t - Fraction(3) ** yb * yb) / 2
                q, x = q + yb - xb, T(x)[0]
            y, b = T(y)
            s += b
            C = C * Fraction(3) ** b / 2
            assert y == Fraction(2) ** r * Fraction(3) ** q * x + t + C
            assert C == C0 * Fraction(3) ** s / Fraction(2) ** (i + 1)
            if i + 1 < d + m:
                assert v2(C) == d + m - (i + 1) >= 1
        assert s <= n_y and abs(C) <= Fraction(4) ** abs(j) - 1
        checked += 1
    return checked


def stripped_lemma_check(max_len: int = 4, max_exp: int = 4, max_j: int = 3) -> tuple[int, int, float]:
    """Lemma 6.1 on all compatible pairs (Z integral, m > 0) of short words in both orientations:
    lattice, absorbing state never reached, parity decisions of the stripped transfer, and
    1 + |t_m|/max(1, 3^q_m) <= 2^(2|j|+1). Returns pairs, pairs with e < 0, largest ratio."""
    from itertools import product

    def offset(w):
        B, D = Fraction(0), 0
        for i, a in enumerate(w):
            D += a
            B += Fraction(3 ** i, 2 ** D)
        return B, D

    def T(x: Fraction) -> tuple[Fraction, int]:
        b = x.numerator % 2
        return Fraction(3) ** b * (x - b) / 2, b

    words = [(w, *offset(w)) for n in range(1, max_len + 1)
             for w in product(range(1, max_exp + 1), repeat=n)]
    shifts = [j for j in range(-max_j, max_j + 1) if j != 0]
    pairs = negative = 0
    worst = 0.0
    for w, Bw, Dw in words:
        k = len(w)
        for j in shifts:
            p4, cj = Fraction(4) ** j, (Fraction(4) ** j - 1) / 3
            target = p4 * Bw + cj
            for v, Bv, Dv in words:
                L = max(Dv, Dw - 2 * j)
                num = Fraction(2) ** L * (Bv - target)
                assert num.denominator == 1
                if num.numerator % 3 ** k:
                    continue
                Z, l, e = num.numerator // 3 ** k, len(v), Dv - Dw + 2 * j
                Xw, Xv = 2 ** Dw * Bw / 3 ** (k - 1), 2 ** Dv * Bv / 3 ** (l - 1)
                if e >= 0:
                    x, y, d, Dx, Dy = Xw, Xv, e, Dw, Dv
                    q, t = k - l, Z * Fraction(3) ** (k - l + 1)
                else:
                    x, y, d, Dx, Dy = Xv, Xw, -e, Dv, Dw
                    q, t = l - k, Fraction(-3 * Z)
                m = min(Dx, Dy - d)
                if m <= 0:
                    continue
                for _ in range(d):
                    y, b = T(y)
                    q, t = q + b, Fraction(3) ** b * (t - b) / 2
                for i in range(m + 1):
                    tau = t / Fraction(3) ** min(q, 0)
                    assert tau.denominator == 1 and (q, t) != (0, 0), (w, v, j, i)
                    if i == m:
                        break
                    (x, a), (y, b) = T(x), T(y)
                    assert (a != b) == (tau.numerator % 2 == 1), (w, v, j, i)
                    t = (Fraction(3) ** (q + b) * a + Fraction(3) ** b * t - Fraction(3) ** b * b) / 2
                    q += b - a
                size = 1 + abs(t) / max(Fraction(1), Fraction(3) ** q)
                assert size <= 2 ** (2 * abs(j) + 1), (w, v, j)
                worst = max(worst, float(size / 2 ** (2 * abs(j) + 1)))
                pairs, negative = pairs + 1, negative + (e < 0)
    return pairs, negative, worst


def hellinger_check(max_n: int = 7, extra_bits: int = 3) -> tuple[int, float]:
    """Proposition 5.2: sum over x mod 2^N of sqrt(pi_N(x) pi_N(ux+t)) lambda^(-r_N) = 1 for odd
    u and all t, and the Hellinger mass on {r_N >= R} is at most lambda^R. Integers u, t suffice,
    because the first N bits depend only on the classes modulo 2^N."""
    lam = 3 ** 0.5 / 2

    def bits(x: int, n: int) -> tuple[int, ...]:
        out = []
        for _ in range(n):  # T is computed modulo a power of 2 that drops by one per step
            b = x % 2
            out.append(b)
            x = 3 ** b * (x - b) // 2
        return tuple(out)

    cases, worst = 0, 0.0
    for n in range(max_n + 1):
        size = 2 ** n
        code = [bits(x, n) for x in range(size)]
        assert len(set(code)) == size  # bijection with bit strings
        assert all(bits(x + size * k, n) == code[x] for x in range(size) for k in range(1, extra_bits))
        mass = [0.25 ** (n - sum(c)) * 0.75 ** sum(c) for c in code]
        for u in range(1, max(size, 2), 2):
            for t in range(size):
                by_r = [0.0] * (n + 1)
                for x in range(size):
                    y = (u * x + t) % size
                    r = sum(a != b for a, b in zip(code[x], code[y]))
                    by_r[r] += (mass[x] * mass[y]) ** 0.5
                total = sum(m * lam ** (-r) for r, m in enumerate(by_r))
                worst = max(worst, abs(total - 1))
                assert abs(total - 1) < 1e-12, (n, u, t, total)
                assert all(sum(by_r[k:]) <= lam ** k + 1e-12 for k in range(n + 1))
                cases += 1
    return cases, worst


def fixed_carry_check(max_len: int = 4, max_exp: int = 4, max_j: int = 3) -> tuple[int, int, int, int, float]:
    """Proposition 5.3 on all compatible pairs of short words, grouped by (k, l, D_w, D_v, j, Z):
    every pair of a group satisfies y = 2^d (3^a/3^b) x + tau with the same tau (the matching
    relation), all pairs of a group have weight sum 3^k 2^(-D_w-D_v) <= 3^(-(l-k)/2) (also when
    d > D_y), and for d <= D_y and every R the pairs with at least R discordances between the m
    bits of x and the bits d..d+m-1 of y have weight sum <= 3^(-(l-k)/2) lambda^R.
    Returns pairs, groups, largest group, groups with d > D_y, largest ratio of weight to bound."""
    from itertools import product

    lam = 3 ** 0.5 / 2

    def offset(w):
        B, D = Fraction(0), 0
        for i, a in enumerate(w):
            D += a
            B += Fraction(3 ** i, 2 ** D)
        return B, D

    def bits(x: Fraction, n: int) -> list[int]:
        out = []
        for _ in range(n):
            b = x.numerator % 2
            out.append(b)
            x = Fraction(3) ** b * (x - b) / 2
        return out

    words = [(w, *offset(w)) for n in range(1, max_len + 1)
             for w in product(range(1, max_exp + 1), repeat=n)]
    shifts = [j for j in range(-max_j, max_j + 1) if j != 0]
    groups: dict[tuple, list] = {}
    for w, Bw, Dw in words:
        k = len(w)
        for j in shifts:
            target = Fraction(4) ** j * Bw + (Fraction(4) ** j - 1) / 3
            for v, Bv, Dv in words:
                num = Fraction(2) ** max(Dv, Dw - 2 * j) * (Bv - target)
                if num.numerator % 3 ** k:
                    continue
                Z = num.numerator // 3 ** k
                groups.setdefault((k, len(v), Dw, Dv, j, Z), []).append((Bw, Bv))
    pairs, tested, largest, beyond, worst = 0, 0, 0, 0, 0.0
    for (k, l, Dw, Dv, j, Z), members in groups.items():
        e = Dv - Dw + 2 * j
        L = max(Dv, Dw - 2 * j)
        cj = (Fraction(4) ** j - 1) / 3
        if e >= 0:
            d, Dx, Dy, a, b = e, Dw, Dv, k, l
            tau = Z * Fraction(3) ** (k - l + 1) + Fraction(2) ** L * cj / 3 ** (l - 1)
        else:
            d, Dx, Dy, a, b = -e, Dv, Dw, l, k
            tau = -3 * Z - Fraction(2) ** L * cj / 3 ** (k - 1)
        tested, largest = tested + 1, max(largest, len(members))
        total = len(members) * 3 ** k / 2 ** (Dw + Dv)
        assert total <= 3 ** (-(l - k) / 2) * (1 + 1e-12), (k, l, Dw, Dv, j, Z)
        worst = max(worst, total / 3 ** (-(l - k) / 2))
        if d > Dy:
            for Bw, Bv in members:
                Xw, Xv = 2 ** Dw * Bw / 3 ** (k - 1), 2 ** Dv * Bv / 3 ** (l - 1)
                x, y = (Xw, Xv) if e >= 0 else (Xv, Xw)
                assert y - 2 ** d * Fraction(3) ** a / 3 ** b * x == tau, (k, l, Dw, Dv, j, Z)
            pairs += len(members)
            beyond += 1
            continue
        m = min(Dx, Dy - d)
        by_r = [0.0] * (m + 1)
        for Bw, Bv in members:
            Xw, Xv = 2 ** Dw * Bw / 3 ** (k - 1), 2 ** Dv * Bv / 3 ** (l - 1)
            x, y = (Xw, Xv) if e >= 0 else (Xv, Xw)
            assert y - 2 ** d * Fraction(3) ** a / 3 ** b * x == tau, (k, l, Dw, Dv, j, Z)
            bx, by = bits(x, m), bits(y, d + m)[d:]
            by_r[sum(p != q for p, q in zip(bx, by))] += 3 ** k / 2 ** (Dw + Dv)
            pairs += 1
        for R in range(m + 1):
            bound = 3 ** (-(l - k) / 2) * lam ** R
            mass = sum(by_r[R:])
            assert mass <= bound * (1 + 1e-12), (k, l, Dw, Dv, j, Z, R)
            worst = max(worst, mass / bound)
    return pairs, tested, largest, beyond, worst


def carry_count_check(max_exp: int = 3, max_depth: int = 9, max_j: int = 3) -> tuple[int, int, float]:
    """Lemma 5.4 on first passages over dyadic scales b <= s_w, s_v <= c <= 4b (b = 2, 4, 8, 16):
    for compatible pairs with k <= l and integral carry Z, |Z| <= 3 3^(l-k) 4^|j| Q P with the
    least admissible Q = max(1, c/b) for b^delta and P = max(1, V_w, V_v) for b^((1+delta)alpha);
    per (k, l, D_w, D_v, j) at most 2M + 1 distinct carries; m >= min(D_w, D_v) - 2|j|.
    Returns pairs, carry classes, largest ratio |Z| / bound."""

    def passages(b: int) -> list[tuple[tuple[int, ...], Fraction, Fraction, int]]:
        out, stack = [], [((), Fraction(1), Fraction(0), 0)]
        while stack:
            w, A, B, D = stack.pop()
            if len(w) >= max_depth:
                continue
            for a in range(1, max_exp + 1):
                # S = B_w + A_w S' and S' = (1 + 3 S'') / 2^a
                w2, A2, B2, D2 = w + (a,), 3 * A / 2 ** a, B + A / 2 ** a, D + a
                if A2 > b:
                    out.append((w2, A2, B2, D2))
                else:
                    stack.append((w2, A2, B2, D2))
        return out

    pairs, worst = 0, 0.0
    classes: dict[tuple, set] = {}
    bounds: dict[tuple, Fraction] = {}
    for s in range(1, 5):
        b = 2 ** s
        for c in (b, 2 * b, 4 * b):
            scales = [x for x in (b, 2 * b, 4 * b) if x <= c]
            words = [(sc, *wd) for sc in scales for wd in passages(sc)]
            for sw, w, Aw, Bw, Dw in words:
                for sv, v, Av, Bv, Dv in words:
                    k, l = len(w), len(v)
                    if k > l:
                        continue
                    assert b < Aw <= Fraction(3, 2) * sw and b < Av <= Fraction(3, 2) * sv
                    Q = max(Fraction(1), Fraction(c, b))
                    P = max(Fraction(1), Bw / Aw, Bv / Av)
                    for j in range(-max_j, max_j + 1):
                        if j == 0:
                            continue
                        cj = (Fraction(4) ** j - 1) / 3
                        num = Fraction(2) ** max(Dv, Dw - 2 * j) * (Bv - Fraction(4) ** j * Bw - cj)
                        assert num.denominator == 1
                        if num.numerator % 3 ** k:
                            continue
                        Z = num.numerator // 3 ** k
                        bound = 3 * 3 ** (l - k) * 4 ** abs(j) * Q * P
                        assert abs(Z) <= bound, (w, v, j, Z, bound)
                        worst = max(worst, float(abs(Z) / bound))
                        e = Dv - Dw + 2 * j
                        m = min(Dw, Dw - 2 * j) if e >= 0 else min(Dv, Dv + 2 * j)
                        assert m >= min(Dw, Dv) - 2 * abs(j)
                        key = (b, c, k, l, Dw, Dv, j)
                        classes.setdefault(key, set()).add(Z)
                        bounds[key] = max(bounds.get(key, Fraction(0)), bound)
                        pairs += 1
    for key, zs in classes.items():
        assert len(zs) <= 2 * bounds[key] + 1, key
    return pairs, len(classes), worst


def raw_contraction_check(max_q: int = 8, max_tau: int = 60, K: int = 8) -> tuple[int, float]:
    """Proposition 6.4 on lattice states (q, tau), t = tau 3^min(q,0): the parity-compatible bit
    pairs (equal bits for even tau, unequal bits for odd tau) lead to lattice states, the
    potential changes by at most log 4, the weights 1/4, 3/4 resp. 1/2, 1/2 sum to one, and,
    as numerical evidence for the block drift of Lemma 6.2 (an assumption of raw_contract), the
    killed equal-bit operator satisfies E^K F <= F/2 for F = exp(-V/K) and K = 8 on all sampled
    states. Returns the number of states and the largest ratio E^K F / F."""
    from math import exp, log
    from functools import lru_cache

    def tr(q: int, tau: int) -> Fraction:
        return Fraction(tau) * Fraction(3) ** min(q, 0)

    def nxt(q: int, tau: int, a: int, b: int) -> tuple[int, int]:
        t2 = (Fraction(3) ** (q + b) * a + Fraction(3) ** b * tr(q, tau) - Fraction(3) ** b * b) / 2
        q2 = q + b - a
        tau2 = t2 / Fraction(3) ** min(q2, 0)
        assert tau2.denominator == 1, (q, tau, a, b)
        return q2, tau2.numerator

    def V(q: int, tau: int) -> float:
        return log(1 + abs(float(tr(q, tau))) / max(1.0, 3.0 ** q))

    @lru_cache(None)
    def EK(q: int, tau: int, k: int) -> float:
        if k == 0:
            return exp(-V(q, tau) / K)
        if (q, tau) == (0, 0) or tau % 2:
            return 0.0
        total = 0.0
        for bit, w in ((0, 0.25), (1, 0.75)):
            y = nxt(q, tau, bit, bit)
            if y != (0, 0):
                total += w * EK(*y, k - 1)
        return total

    states = [(q, tau) for q in range(-max_q, max_q + 1) for tau in range(-max_tau, max_tau + 1)
              if (q, tau) != (0, 0)]
    states += [(q, s * 3 ** e + r) for q in range(-max_q, max_q + 1) for e in range(4, 9)
               for s in (-1, 1) for r in (-1, 0, 1)]
    worst = 0.0
    for q, tau in states:
        pairs = ((0, 0), (1, 1)) if tau % 2 == 0 else ((0, 1), (1, 0))
        for a, b in pairs:
            q2, tau2 = nxt(q, tau, a, b)
            assert abs(V(q2, tau2) - V(q, tau)) <= log(4) + 1e-12, (q, tau, a, b)
        ratio = EK(q, tau, K) / exp(-V(q, tau) / K)
        assert ratio <= 0.5, (q, tau, ratio)
        worst = max(worst, ratio)
    return len(states), worst


def path_bridge_check(max_q: int = 4, max_tau: int = 12, max_m: int = 6) -> tuple[int, int, float]:
    """The path bridge on lattice states s = (q, tau): the integer form of the lattice update
    (2 tau' 3^max(-q,0) = a 3^(...) + tau 3^(...) - b 3^(...)), the step relation
    3^max(-q',0) T y = 3^max(q',0) T x + tau' for 2-adic rationals x, y in the relation of s,
    and, for m <= 6, the bridge with equality over all residues x mod 2^m whose paths avoid
    (0,0): sum of sqrt(pi_m(x) pi_m(y)) G(end) = (E + lambda D)^m G (s) for G = exp(-V/4).
    Returns states, bridge instances, largest deviation."""
    from math import exp, log, sqrt
    from functools import lru_cache

    def tr(q: int, tau: int) -> Fraction:
        return Fraction(tau) * Fraction(3) ** min(q, 0)

    def nxt(q: int, tau: int, a: int, b: int) -> tuple[int, int]:
        t2 = (Fraction(3) ** (q + b) * a + Fraction(3) ** b * tr(q, tau) - Fraction(3) ** b * b) / 2
        q2 = q + b - a
        tau2 = t2 / Fraction(3) ** min(q2, 0)
        assert tau2.denominator == 1
        return q2, tau2.numerator

    def bit(x: Fraction) -> int:
        return x.numerator % 2

    def T(x: Fraction) -> Fraction:
        b = bit(x)
        return Fraction(3) ** b * (x - b) / 2

    def mass(b: int) -> float:
        return 0.75 if b else 0.25

    def V(q: int, tau: int) -> float:
        return log(1 + abs(float(tr(q, tau))) / max(1.0, 3.0 ** q))

    def G(q: int, tau: int) -> float:
        return exp(-V(q, tau) / 4)

    lam = sqrt(3) / 2

    @lru_cache(None)
    def kernel(q: int, tau: int, k: int) -> float:
        if k == 0:
            return G(q, tau)
        if (q, tau) == (0, 0):
            return 0.0
        pairs = (((0, 0), 0.25), ((1, 1), 0.75)) if tau % 2 == 0 else (((0, 1), lam / 2), ((1, 0), lam / 2))
        total = 0.0
        for (a, b), w in pairs:
            y = nxt(q, tau, a, b)
            if y != (0, 0):
                total += w * kernel(*y, k - 1)
        return total

    def partner(q: int, tau: int, x: Fraction) -> Fraction:
        return (Fraction(3) ** max(q, 0) * x + tau) / Fraction(3) ** max(-q, 0)

    states = [(q, tau) for q in range(-max_q, max_q + 1) for tau in range(-max_tau, max_tau + 1)
              if (q, tau) != (0, 0)]
    count, worst = 0, 0.0
    for q, tau in states:
        for a in (0, 1):
            for b in (0, 1):
                if (a + tau - b) % 2:
                    continue
                q2, tau2 = nxt(q, tau, a, b)
                lhs = 2 * tau2 * 3 ** max(-q, 0)
                rhs = (a * 3 ** (max(-q, 0) + max(q2, 0) + a) + tau * 3 ** (max(-q2, 0) + b)
                       - b * 3 ** (max(-q, 0) + max(-q2, 0) + b))
                assert lhs == rhs, (q, tau, a, b)
        for x in [Fraction(n) for n in range(-5, 6)] + [Fraction(n, 3 ** k) for n in (1, 2, 5) for k in (1, 2)]:
            y = partner(q, tau, x)
            assert (x.denominator % 2) and (y.denominator % 2)
            a, b = bit(x), bit(y)
            assert (a + tau - b) % 2 == 0, (q, tau, x)
            q2, tau2 = nxt(q, tau, a, b)
            assert Fraction(3) ** max(-q2, 0) * T(y) == Fraction(3) ** max(q2, 0) * T(x) + tau2
        for m in range(max_m + 1):
            lhs = 0.0
            for n in range(2 ** m):
                x, y, s, w, alive = Fraction(n), partner(q, tau, Fraction(n)), (q, tau), 1.0, True
                for _ in range(m):
                    if s == (0, 0):
                        alive = False
                        break
                    a, b = bit(x), bit(y)
                    w *= sqrt(mass(a) * mass(b))
                    s = nxt(*s, a, b)
                    x, y = T(x), T(y)
                if alive and s != (0, 0):
                    lhs += w * G(*s)
            rhs = kernel(q, tau, m)
            assert lhs <= rhs + 1e-12, (q, tau, m, lhs, rhs)
            worst = max(worst, abs(lhs - rhs))
            count += 1
    assert worst < 1e-12
    return len(states), count, worst


def carry_raw_check(max_len: int = 4, max_exp: int = 4, max_j: int = 3) -> tuple[int, int, int]:
    """Proposition 6.5 on all compatible pairs of short words, grouped by (k, l, D_w, D_v, j, Z),
    in both orientations, along the stripped run of Lemma 6.1 (d alignment steps, then m joint
    steps, m = min(D_x, D_y - d)): the starting state after the alignment is the same for all
    pairs of a group; T^d y = 3^q0 x + t0 modulo 2^m (the start of the path bridge); along the m
    joint steps the states stay in the lattice and away from (0,0), the bits differ exactly when
    t 3^-min(q,0) is odd, and the endpoint satisfies 1 + |t_m| / max(1, 3^q_m) <= 2^(2|j|+1); and
    the matching reduction sum_p sqrt(pi_Dx(x) pi_Dy(y)) <= sum over classes of x mod 2^m of
    sqrt(pi_m(x_r) pi_m(T^d y_r)) holds. Returns pairs, groups, joint steps checked."""
    from itertools import product
    from math import sqrt

    def offset(w):
        B, D = Fraction(0), 0
        for i, a in enumerate(w):
            D += a
            B += Fraction(3 ** i, 2 ** D)
        return B, D

    def bit(x: Fraction) -> int:
        return x.numerator % 2

    def T(x: Fraction) -> Fraction:
        b = bit(x)
        return Fraction(3) ** b * (x - b) / 2

    def v2_at_least(x: Fraction, n: int) -> bool:
        return x == 0 or x.numerator % 2 ** n == 0

    def pi(x: Fraction, n: int) -> float:
        out = 1.0
        for _ in range(n):
            out *= 0.75 if bit(x) else 0.25
            x = T(x)
        return out

    def lattice(q: int, t: Fraction) -> int:
        tau = t / Fraction(3) ** min(q, 0)
        assert tau.denominator == 1, (q, t)
        return tau.numerator

    words = [(w, *offset(w)) for n in range(1, max_len + 1)
             for w in product(range(1, max_exp + 1), repeat=n)]
    groups: dict[tuple, list] = {}
    for w, Bw, Dw in words:
        for v, Bv, Dv in words:
            for j in [j for j in range(-max_j, max_j + 1) if j != 0]:
                cj = (Fraction(4) ** j - 1) / 3
                num = Fraction(2) ** max(Dv, Dw - 2 * j) * (Bv - Fraction(4) ** j * Bw - cj)
                k = len(w)
                if num.numerator % 3 ** k:
                    continue
                Z = num.numerator // 3 ** k
                groups.setdefault((k, len(v), Dw, Dv, j, Z), []).append((Bw, Bv))
    pairs, steps, ngroups = 0, 0, 0
    for (k, l, Dw, Dv, j, Z), members in groups.items():
        e = Dv - Dw + 2 * j
        if e >= 0:
            d, Dx, Dy, q_init, t0 = e, Dw, Dv, k - l, Z * Fraction(3) ** (k - l + 1)
        else:
            d, Dx, Dy, q_init, t0 = -e, Dv, Dw, l - k, Fraction(-3 * Z)
        if d > Dy:
            continue
        m = min(Dx, Dy - d)
        ngroups += 1
        starts, classes, lhs = set(), {}, 0.0
        for Bw, Bv in members:
            Xw, Xv = 2 ** Dw * Bw / 3 ** (k - 1), 2 ** Dv * Bv / 3 ** (l - 1)
            x, yfull = (Xw, Xv) if e >= 0 else (Xv, Xw)
            q, t, y = q_init, t0, yfull
            for _ in range(d):
                b = bit(y)
                q, t, y = q + b, Fraction(3) ** b * (t - b) / 2, T(y)
            starts.add((q, t))
            assert v2_at_least(y - Fraction(3) ** q * x - t, m), (k, l, Dw, Dv, j, Z)
            xr, yr = x, y
            for _ in range(m):
                tau = lattice(q, t)
                assert (q, t) != (0, 0)
                a, b = bit(x), bit(y)
                assert (a != b) == (tau % 2 == 1)
                t = (Fraction(3) ** (q + b) * a + Fraction(3) ** b * t - Fraction(3) ** b * b) / 2
                q, x, y = q + b - a, T(x), T(y)
                steps += 1
            lattice(q, t)
            assert (q, t) != (0, 0)
            assert 1 + abs(t) / max(Fraction(1), Fraction(3) ** q) <= 2 ** (2 * abs(j) + 1)
            lhs += sqrt(pi(xr, Dx) * pi(yfull, Dy))
            key = xr.numerator * pow(xr.denominator, -1, 2 ** m) % 2 ** m if m else 0
            classes.setdefault(key, (xr, yr))
            pairs += 1
        assert len(starts) == 1, (k, l, Dw, Dv, j, Z)
        rhs = sum(sqrt(pi(xr, m) * pi(yr, m)) for xr, yr in classes.values())
        assert lhs <= rhs + 1e-12, (k, l, Dw, Dv, j, Z, lhs, rhs)
    return pairs, ngroups, steps


def overlap_model_check(max_len: int = 4, extra: int = 4, max_j: int = 3) -> tuple[int, int, float, float]:
    """Section 4.3 model of Theorem 6.6: on residues modulo 3^N, the overlap of H_W and H_W' o g_2j
    equals the sum over compatible pairs of A_w A_v 3^(-max(l(w), l(v))); g_2j permutes the residues;
    Cauchy-Schwarz; ||H_W||^2 <= n (pi^2/2) sum P_*(1 + V^2) <= n^2 (pi^2/2)(1 + B^2); and words of
    one length with positive exponents have tilted mass at most one."""
    import math
    from itertools import combinations

    words = []  # (length, A, B, P, V)
    for k in range(1, max_len + 1):
        for D in range(k, k + extra + 1):
            for cuts in combinations(range(1, D), k - 1):
                parts = [b - a for a, b in zip((0,) + cuts, cuts + (D,))]
                B, partial, prob = Fraction(0), 0, Fraction(1)
                for i, a in enumerate(parts, start=1):
                    partial += a
                    B += Fraction(3 ** (i - 1), 2 ** partial)
                    prob *= Fraction(3, 4 ** a)
                A = Fraction(3 ** k, 2 ** D)
                words.append((k, A, B, prob, B / A))
    for k in range(1, max_len + 1):
        mass = sum(w[3] for w in words if w[0] == k)
        assert mass <= 1, (k, mass)
    N = max_len
    M = 3 ** N

    def cyl(w):
        k, B = w[0], w[2]
        return B.numerator * pow(B.denominator, -1, 3 ** k) % 3 ** k

    def H(family, x):
        return sum((w[1] for w in family if x % 3 ** w[0] == cyl(w)), Fraction(0))

    families = [
        [w for w in words if w[0] in (2, 4)],
        [w for w in words if w[0] in (1, 3) and w[1] >= Fraction(1, 2)],
        [w for w in words if w[0] == 4],
    ]
    tables = [[H(F, x) for x in range(M)] for F in families]
    instances, worst_cs, worst_l2 = 0, 0.0, 0.0
    for j in range(max_j + 1):
        cj = (4 ** j - 1) // 3
        image = sorted((4 ** j * x + cj) % M for x in range(M))
        assert image == list(range(M)), j
        for a, Fa in enumerate(families):
            for b, Fb in enumerate(families):
                lhs = sum(tables[a][x] * tables[b][(4 ** j * x + cj) % M] for x in range(M)) / M
                rhs = Fraction(0)
                for w in Fa:
                    for v in Fb:
                        m = min(w[0], v[0])
                        if (4 ** j * cyl(w) + cj - cyl(v)) % 3 ** m == 0:
                            rhs += w[1] * v[1] / 3 ** max(w[0], v[0])
                assert lhs == rhs, (j, a, b)
                na = sum(t * t for t in tables[a]) / M
                nb = sum(t * t for t in tables[b]) / M
                bound = math.sqrt(na) * math.sqrt(nb)
                assert float(lhs) <= bound * (1 + 1e-12)
                if j > 0 or a != b:
                    worst_cs = max(worst_cs, float(lhs) / bound)
                instances += 1
    for a, F in enumerate(families):
        n = len({w[0] for w in F})
        l2 = float(sum(t * t for t in tables[a]) / M)
        mid = n * math.pi ** 2 / 2 * float(sum(w[3] * (1 + w[4] ** 2) for w in F))
        Bmax = float(max(w[4] for w in F))
        assert l2 <= mid <= n * n * math.pi ** 2 / 2 * (1 + Bmax ** 2)
        worst_l2 = max(worst_l2, l2 / mid)
    return len(words), instances, worst_cs, worst_l2


def near_shift_check(max_exp: int = 3, max_len: int = 10, max_j: int = 3) -> tuple[int, int, int, int, float]:
    """Near shifts in the proof of Theorem 6.6. (a) On all words of length <= 4 with exponents
    <= 3: cylinders that meet after g_2j give an integral carry Z = Ypos/3^k with the shorter word
    first, and Z = Yneg/3^l with shift -j when the first word is the longer one. (b) On good first
    passages over b = 4 and over c in {4, 8}, in both assignments of the levels: one division total
    per length, each carry class has
    weight at most 3^(-|l-k|/2), the classes number at most 6 3^|l-k| 4^j b^(delta+(1+delta)alpha)
    + 1, and the overlap at fixed lengths obeys the bound of near_shift_core with theta = 0,
    rho = 1."""
    import math
    from itertools import product

    mu = math.log(3) - 4 / 3 * math.log(2)

    def data(w):
        B, partial = Fraction(0), 0
        for i, a in enumerate(w, start=1):
            partial += a
            B += Fraction(3 ** (i - 1), 2 ** partial)
        D = sum(w)
        return len(w), D, B, Fraction(3 ** len(w), 2 ** D), int(B * 2 ** D)

    cache: dict[tuple[int, int, int], int] = {}

    def cyl(d, m):
        key = (d[4], d[1], m)
        if key not in cache:
            cache[key] = d[4] * pow(2 ** d[1], -1, 3 ** m) % 3 ** m
        return cache[key]

    def carry(dw, dv, j):
        """Z of the compatible pair, or None if the shifted cylinders do not meet."""
        k, Dw, Bw, _, nw = dw
        l, Dv, Bv, _, nv = dv
        m = min(k, l)
        cj = (4 ** j - 1) // 3
        if (4 ** j * cyl(dw, m) + cj - cyl(dv, m)) % 3 ** m:
            return None
        if k <= l:
            e = max(Dv, Dw - 2 * j)
            Y = 2 ** (e - Dv) * nv - 2 ** (e + 2 * j - Dw) * nw - 2 ** e * cj
            assert Y == 2 ** e * (Bv - 4 ** j * Bw - Fraction(4 ** j - 1, 3))
            assert Y % 3 ** k == 0
            return Y // 3 ** k
        e = max(Dw, Dv + 2 * j)
        Y = 2 ** (e - Dw) * nw - 2 ** (e - 2 * j - Dv) * nv + 2 ** (e - 2 * j) * cj
        assert Y == 2 ** e * (Bw - Fraction(1, 4 ** j) * Bv - (Fraction(1, 4 ** j) - 1) / 3)
        assert Y % 3 ** l == 0
        return Y // 3 ** l

    small = [data(w) for n in range(1, 5) for w in product(range(1, 4), repeat=n)]
    bridged = 0
    for j in range(1, max_j + 1):
        for dw in small:
            for dv in small:
                if carry(dw, dv, j) is not None:
                    bridged += 1

    def first_passages(s):
        out, stack = [], [((), Fraction(1))]
        while stack:
            w, A = stack.pop()
            if len(w) == max_len:
                continue
            for a in range(1, max_exp + 1):
                A2 = A * 3 / 2 ** a
                if A2 > s:
                    out.append(w + (a,))
                else:
                    stack.append((w + (a,), A2))
        return out

    omega, alpha, b = 1.0, 1.5, 4
    pairs, classes_total, worst = 0, 0, 0.0
    for c, delta in ((4, 0.0), (8, 0.5)):
        assert c <= b ** (1 + delta) + 1e-12
        fam = {}
        for s in (b, c):
            words = []
            for w in first_passages(s):
                d = data(w)
                if ((1 - omega) * math.log(s) / mu <= d[0] <= (1 + omega) * math.log(s) / mu
                        and float(d[2] / d[3]) <= s ** alpha):
                    words.append(d)
            totals = {}
            for d in words:
                assert totals.setdefault(d[0], d[1]) == d[1], (s, d)
            fam[s] = words
        for (s1, s2), j in product(((b, c), (c, b)), range(1, max_j + 1)):
            for k in sorted({d[0] for d in fam[s1]}):
                for l in sorted({d[0] for d in fam[s2]}):
                    classes: dict[int, Fraction] = {}
                    for dw in (d for d in fam[s1] if d[0] == k):
                        for dv in (d for d in fam[s2] if d[0] == l):
                            Z = carry(dw, dv, j)
                            if Z is not None:
                                classes[Z] = classes.get(Z, Fraction(0)) + dw[3] * dv[3] / 3 ** max(k, l)
                                pairs += 1
                    if not classes:
                        continue
                    gap = abs(l - k)
                    cls_bound = math.sqrt(3.0 ** (-gap))
                    assert all(float(x) <= cls_bound * (1 + 1e-12) for x in classes.values())
                    count_bound = 6 * 3 ** gap * 4 ** j * b ** (delta + (1 + delta) * alpha) + 1
                    assert len(classes) <= count_bound
                    total = float(sum(classes.values()))
                    assert total <= count_bound * cls_bound
                    worst = max(worst, total / (count_bound * cls_bound))
                    classes_total += len(classes)
    return bridged, len(small), pairs, classes_total, worst


def near_sum_check(max_exp: int = 3, max_len: int = 10, max_j: int = 3) -> tuple[int, float, int]:
    """Second step of Theorem 6.6. On good first passages over b = 4 and c in {4, 8}: the overlap at
    each shift is the sum of the overlaps at fixed lengths, and sum_{j <= J} w_j overlap_j is at most
    J n n' 14 b^(delta+(1+delta)alpha) 3^(G/2) (near_sum_core with theta = 0, rho = 1). On a grid:
    w_j times the fixed-length bound is at most 14 b^xi 3^(|l-k|/2) 4^theta 2^(theta(2j+1)/K)
    rho^floor((min-2j)/K), and the three conversions into powers of b of near_power."""
    import math
    from itertools import product

    mu = math.log(3) - 4 / 3 * math.log(2)

    def data(w):
        B, partial = Fraction(0), 0
        for i, a in enumerate(w, start=1):
            partial += a
            B += Fraction(3 ** (i - 1), 2 ** partial)
        D = sum(w)
        return len(w), D, B, Fraction(3 ** len(w), 2 ** D), int(B * 2 ** D)

    def cyl(d, m):
        return d[4] * pow(2 ** d[1], -1, 3 ** m) % 3 ** m

    def first_passages(s):
        out, stack = [], [((), Fraction(1))]
        while stack:
            w, A = stack.pop()
            if len(w) == max_len:
                continue
            for a in range(1, max_exp + 1):
                A2 = A * 3 / 2 ** a
                if A2 > s:
                    out.append(w + (a,))
                else:
                    stack.append((w + (a,), A2))
        return out

    omega, alpha, b = 1.0, 1.5, 4
    families, worst = 0, 0.0
    for c, delta in ((4, 0.0), (8, 0.5)):
        fam = {}
        for s in (b, c):
            fam[s] = [d for d in map(data, first_passages(s))
                      if (1 - omega) * math.log(s) / mu <= d[0] <= (1 + omega) * math.log(s) / mu
                      and float(d[2] / d[3]) <= s ** alpha]
        W, Wp = fam[b], fam[c]
        Lw, Lv = sorted({d[0] for d in W}), sorted({d[0] for d in Wp})
        G = max(abs(dw[0] - dv[0]) for dw in W for dv in Wp)
        for J in range(1, max_j + 1):
            total = Fraction(0)
            for j in range(1, J + 1):
                cj = (4 ** j - 1) // 3
                by_len = Fraction(0)
                direct = Fraction(0)
                for dw in W:
                    for dv in Wp:
                        m = min(dw[0], dv[0])
                        if (4 ** j * cyl(dw, m) + cj - cyl(dv, m)) % 3 ** m == 0:
                            direct += dw[3] * dv[3] / 3 ** max(dw[0], dv[0])
                for k in Lw:
                    for l in Lv:
                        for dw in (d for d in W if d[0] == k):
                            for dv in (d for d in Wp if d[0] == l):
                                m = min(k, l)
                                if (4 ** j * cyl(dw, m) + cj - cyl(dv, m)) % 3 ** m == 0:
                                    by_len += dw[3] * dv[3] / 3 ** max(k, l)
                assert by_len == direct
                total += 2 * Fraction(1, 4 ** j) * direct
            bound = J * len(Lw) * len(Lv) * 14 * b ** (delta + (1 + delta) * alpha) * math.sqrt(3 ** G)
            assert float(total) <= bound
            worst = max(worst, float(total) / bound)
            families += 1
    grid = 0
    for K, theta, rho, j, k, l, bb, xi in product((1, 4, 16), (0.0, 0.3, 0.9), (0.0, 0.5, 0.99),
                                                  (1, 2, 5), (3, 8), (2, 9), (1.0, 7.5), (0.0, 0.7)):
        n, mn = max(k, l) - min(k, l), min(k, l)
        F = 4 ** theta * 2 ** (theta * (2 * j + 1) / K) * rho ** (max(mn - 2 * j, 0) // K)
        nb = (6 * 3 ** n * 4 ** j * bb ** xi + 1) * (math.sqrt(3 ** mn / 3 ** max(k, l)) * F)
        assert 2 * 0.25 ** j * nb <= 14 * bb ** xi * math.sqrt(3 ** n) * F * (1 + 1e-12)
        grid += 1
    for bb, g, G in product((1.0, 3.0, 50.0, 1e6), (0.0, 0.4, 2.0), range(0, 30)):
        if G <= g * math.log(bb) + 1e-12:
            assert math.sqrt(3 ** G) <= bb ** (g * math.log(3) / 2) * (1 + 1e-9)
            grid += 1
    for bb, K, theta, eps, J in product((1.0, 3.0, 50.0, 1e6), (1, 5), (0.0, 0.5), (0.1, 0.7), range(0, 12)):
        if J <= eps * math.log(bb) + 1e-12:
            lhs = 2 ** (theta * (2 * J + 1) / K)
            assert lhs <= 2 ** (theta / K) * bb ** (2 * theta * eps * math.log(2) / K) * (1 + 1e-9)
            grid += 1
    for bb, K, rho, c0, x in product((1.0, 3.0, 50.0, 1e6), (1, 3, 8), (0.0, 0.3, 0.9), (0.5, 2.9), range(0, 60)):
        if c0 * math.log(bb) <= x:
            rp = max(rho, 0.5)
            assert rho ** (x // K) <= bb ** (c0 * math.log(rp) / K) / rp * (1 + 1e-9)
            grid += 1
    return families, worst, grid


def overlap_tail_check(max_exp: int = 3, max_len: int = 10, max_shift: int = 8) -> tuple[int, float, int]:
    """End of the proof of Theorem 6.6. On good first passages over s, t in {4, 8} with b = 4,
    c = 8 (both assignments of the levels): the shifts J < j <= n contribute at most
    (2/3) 4^(-J) n n' (pi^2/2) (1 + B)(1 + B') with B = B' = b^((1+delta)alpha) >= every offset, and
    sum_{J<j<=n} w_j = (2/3)(4^(-J) - 4^(-n)). On a grid: (1/4)^floor(eps log b) <= 4 b^(-eps log 4)."""
    import math
    from itertools import product

    mu = math.log(3) - 4 / 3 * math.log(2)

    def data(w):
        B, partial = Fraction(0), 0
        for i, a in enumerate(w, start=1):
            partial += a
            B += Fraction(3 ** (i - 1), 2 ** partial)
        D = sum(w)
        return len(w), D, B, Fraction(3 ** len(w), 2 ** D), int(B * 2 ** D)

    def cyl(d, m):
        return d[4] * pow(2 ** d[1], -1, 3 ** m) % 3 ** m

    def first_passages(s):
        out, stack = [], [((), Fraction(1))]
        while stack:
            w, A = stack.pop()
            if len(w) == max_len:
                continue
            for a in range(1, max_exp + 1):
                A2 = A * 3 / 2 ** a
                if A2 > s:
                    out.append(w + (a,))
                else:
                    stack.append((w + (a,), A2))
        return out

    omega, alpha, delta, b, c = 1.0, 1.5, 0.5, 4, 8
    fam = {s: [d for d in map(data, first_passages(s))
               if (1 - omega) * math.log(s) / mu <= d[0] <= (1 + omega) * math.log(s) / mu
               and float(d[2] / d[3]) <= s ** alpha] for s in (b, c)}
    Bbound = b ** ((1 + delta) * alpha)
    cases, worst = 0, 0.0
    for s, t in ((b, c), (c, b), (b, b), (c, c)):
        W, Wp = fam[s], fam[t]
        assert all(float(d[2] / d[3]) <= Bbound for d in W + Wp)
        nW, nV = len({d[0] for d in W}), len({d[0] for d in Wp})
        overlap = []
        for j in range(max_shift + 1):
            cj = (4 ** j - 1) // 3
            tot = Fraction(0)
            for dw in W:
                for dv in Wp:
                    m = min(dw[0], dv[0])
                    if (4 ** j * cyl(dw, m) + cj - cyl(dv, m)) % 3 ** m == 0:
                        tot += dw[3] * dv[3] / 3 ** max(dw[0], dv[0])
            overlap.append(tot)
            assert float(tot) <= nW * nV * math.pi ** 2 / 2 * (1 + Bbound) ** 2
        for J in range(max_shift + 1):
            for n in range(max_shift + 1):
                tail = sum((2 * Fraction(1, 4 ** j) * overlap[j] for j in range(J + 1, n + 1)), Fraction(0))
                weights = sum((2 * Fraction(1, 4 ** j) for j in range(J + 1, n + 1)), Fraction(0))
                assert weights == (Fraction(2, 3) * (Fraction(1, 4 ** J) - Fraction(1, 4 ** n)) if n >= J else 0)
                bound = 2 / 3 * 0.25 ** J * nW * nV * math.pi ** 2 / 2 * (1 + Bbound) ** 2
                assert float(tail) <= bound
                if tail:
                    worst = max(worst, float(tail) / bound)
                cases += 1
    grid = 0
    for bb, eps in product((1.0, 2.0, 7.0, 1e3, 1e9), (0.0, 0.1, 0.5, 0.71, 2.0)):
        J = math.floor(eps * math.log(bb))
        assert 0.25 ** J <= 4 * bb ** (-eps * math.log(4)) * (1 + 1e-12)
        grid += 1
    return cases, worst, grid


def carry_overlap_power_check() -> tuple[int, int, float]:
    """Parameter choice of Theorem 6.6 (CarryOverlapPower): eps0 = min(1/(8mu), c0 lam/(8 log 2)),
    m = min(kappa2, eps0 log 4), t = min(1/4, m/(16 + 8 log 3/mu)) satisfy the hypotheses of
    overlap_power, both exponents with omega = alpha = delta = t are at most -3m/4, and
    1 + log b <= (1 + 1/eta) b^eta; kappa1 = m/2."""
    import math
    from itertools import product

    mu = math.log(3) - 4 / 3 * math.log(2)
    c0 = 1 / (2 * mu)
    cases = 0
    smallest = math.inf
    for lam, theta, K in product((1e-4, 2.6e-3, 0.05, 0.69), (0.0, 0.3, 0.999), (1, 12, 16)):
        eps0 = min(1 / (8 * mu), c0 * lam / (8 * math.log(2)))
        kappa2 = 3 * c0 * lam / (4 * K)
        m = min(kappa2, eps0 * math.log(4))
        t = min(0.25, m / (16 + 8 * math.log(3) / mu))
        assert 0 < eps0 <= 1 / (8 * mu)
        assert 2 * theta * eps0 * math.log(2) / K <= c0 * lam / (4 * K) * (1 + 1e-12)
        assert 0 < t <= 0.25 and t * (16 + 8 * math.log(3) / mu) <= m * (1 + 1e-12)
        near = t + (1 + t) * t + (2 * t + t + t * t) * math.log(3) / (2 * mu) - kappa2
        tail = 2 * ((1 + t) * t) - eps0 * math.log(4)
        assert near <= -3 * m / 4 + 1e-15 and tail <= -3 * m / 4 + 1e-15
        smallest = min(smallest, m / 2)
        cases += 1
    grid = 0
    for b, eta in product((1.0, 1.5, 10.0, 1e3, 1e9, 1e30), (1e-3, 0.05, 0.5, 2.0)):
        assert 1 + math.log(b) <= (1 + 1 / eta) * b ** eta * (1 + 1e-12)
        grid += 1
    return cases, grid, smallest


def good_passages_check(alpha: float = 1.5) -> tuple[int, int, int, float]:
    """T_s^good is finite (GoodPassages): every first passage over s >= 1 has D < 2k, so exponents
    are at most 2 lenBound; enumerating all first passages of length <= lenBound with exponent cap
    2 lenBound or 3 lenBound gives the same family, with one division total per length. For
    T_2^good and T_4^good (omega = 0.25) the partial sums of O(b,c) + O(c,b) over 1 <= j <= n increase
    and the increments beyond J stay within the tail bound."""
    import math

    mu = math.log(3) - 4 / 3 * math.log(2)

    def fps(s, L, cap):
        out, stack = [], [((), Fraction(1))]
        while stack:
            w, A = stack.pop()
            rem = L - len(w)
            if rem == 0:
                continue
            for a in range(1, cap + 1):
                A2 = A * 3 / 2 ** a
                if A2 > s:
                    out.append(w + (a,))
                    continue
                if A2 * Fraction(3, 2) ** (rem - 1) <= s:
                    break
                stack.append((w + (a,), A2))
        return out

    def data(w):
        B, partial = Fraction(0), 0
        for i, a in enumerate(w, start=1):
            partial += a
            B += Fraction(3 ** (i - 1), 2 ** partial)
        D = sum(w)
        return len(w), D, B, Fraction(3 ** len(w), 2 ** D), int(B * 2 ** D)

    def cyl(d, m):
        return d[4] * pow(2 ** d[1], -1, 3 ** m) % 3 ** m

    total_words = 0
    for s, omega in ((2, 0.25), (4, 0.25), (8, 0.1), (8, 0.25)):
        L = math.floor((1 + omega) * math.log(s) / mu)
        a, b = fps(s, L, 2 * L), fps(s, L, 3 * L)
        assert set(a) == set(b)
        totals = {}
        for w in a:
            assert sum(w) < 2 * len(w)
            assert totals.setdefault(len(w), sum(w)) == sum(w)
        total_words += len(a)
    omega = 0.25
    good = {}
    for s in (2, 4):
        L = math.floor((1 + omega) * math.log(s) / mu)
        good[s] = [d for d in map(data, fps(s, L, 2 * L))
                   if (1 - omega) * math.log(s) / mu <= d[0] <= (1 + omega) * math.log(s) / mu
                   and float(d[2] / d[3]) <= s ** alpha]

    def overlap(W, Wp, j):
        cj = (4 ** j - 1) // 3
        tot = Fraction(0)
        for dw in W:
            for dv in Wp:
                m = min(dw[0], dv[0])
                if (4 ** j * cyl(dw, m) + cj - cyl(dv, m)) % 3 ** m == 0:
                    tot += dw[3] * dv[3] / 3 ** max(dw[0], dv[0])
        return tot

    W, Wp = good[2], good[4]
    nW, nV = len({d[0] for d in W}), len({d[0] for d in Wp})
    B = max(float(d[2] / d[3]) for d in W + Wp)
    partial, sums = Fraction(0), []
    for j in range(1, 13):
        partial += 2 * Fraction(1, 4 ** j) * (overlap(W, Wp, j) + overlap(Wp, W, j))
        sums.append(partial)
    assert all(x <= y for x, y in zip(sums, sums[1:]))
    J = 4
    tail_bound = 2 * (2 / 3 * 0.25 ** J * nW * nV * math.pi ** 2 / 2 * (1 + B) ** 2)
    assert float(sums[-1] - sums[J - 1]) <= tail_bound
    return total_words, len(W), len(Wp), float(sums[-1])


def haar_model_check(N: int = 4, M: int = 7, max_j: int = 3) -> tuple[int, int]:
    """Haar identification (HaarModel), with Z_3 truncated at precision 3^M, M > N, where the Haar
    measure is the uniform measure on Z/3^M: every fibre of Z/3^M -> Z/3^N has 3^(M-N) points
    (measure 3^-N); HP_W(z) depends only on z mod 3^N (HP_eq); (4^j z + c_j) mod 3^N =
    4^j (z mod 3^N) + c_j (toZModPow_gP); and the average of H_W (H_W' o g_2j) over Z/3^M equals
    the discrete integral over residues modulo 3^N (integral_overlap)."""
    from itertools import product

    def data(w):
        B, partial = Fraction(0), 0
        for i, a in enumerate(w, start=1):
            partial += a
            B += Fraction(3 ** (i - 1), 2 ** partial)
        D = sum(w)
        return len(w), D, Fraction(3 ** len(w), 2 ** D), int(B * 2 ** D)

    words = [data(w) for n in range(1, N + 1) for w in product(range(1, 3), repeat=n)]
    cyls = [(d[0], d[2], d[3] * pow(2 ** d[1], -1, 3 ** d[0]) % 3 ** d[0]) for d in words]
    W, Wp = cyls[::2], cyls[1::2]

    def H(fam, z):
        return sum((A for k, A, r in fam if z % 3 ** k == r), Fraction(0))

    fibre = {}
    for z in range(3 ** M):
        fibre[z % 3 ** N] = fibre.get(z % 3 ** N, 0) + 1
    assert len(fibre) == 3 ** N and set(fibre.values()) == {3 ** (M - N)}
    instances = 0
    for j in range(1, max_j + 1):
        cj = (4 ** j - 1) // 3
        haar = Fraction(0)
        for z in range(3 ** M):
            r = z % 3 ** N
            assert H(W, z) == H(W, r)
            assert (4 ** j * z + cj) % 3 ** N == (4 ** j * r + cj) % 3 ** N
            haar += H(W, z) * H(Wp, 4 ** j * z + cj)
        haar /= 3 ** M
        discrete = sum((H(W, x) * H(Wp, 4 ** j * x + cj) for x in range(3 ** N)), Fraction(0)) / 3 ** N
        assert haar == discrete
        instances += 1
    return 3 ** M, instances


def record_moment_check(max_len: int = 4, max_exp: int = 14) -> list[float]:
    """Lemma 2.1(3): E_*[V_k^p 1_Rec] <= (p / (3(1 - tbar)))^p, tilted law P(a=j) = 3*4^{-j}
    (exponents truncated at max_exp, which only lowers the left side)."""
    tbar = 245361 / 258500
    worst = []
    for p in (1, 2, 3):
        bound = (p / (3 * (1 - tbar))) ** p
        for k in range(1, max_len + 1):
            total = 0.0
            stack = [(0, 1.0, 1.0, 0.0, 1.0)]
            while stack:
                depth, prob, A, B, top = stack.pop()
                if depth == k:
                    if A >= top:
                        total += prob * (B / A) ** p
                    continue
                for a in range(1, max_exp):
                    A2 = A * 3 / 2 ** a
                    stack.append((depth + 1, prob * 3 * 4.0 ** (-a), A2, B + A2 / 3, max(top, A2)))
            assert total <= bound, (p, k, total, bound)
        worst.append(total)
    return worst


def bit_sums_check(max_k: int = 12) -> tuple[int, float, float]:
    """Sums over bit strings (BitSums), by exhaustive enumeration with exact rationals: bits are read
    front to back with weights 1/4 (bit 0) and 3/4 (bit 1), P(b::l) = c_b P(l) and
    Y(b::l) = b + Y(l)/c_b with c_0 = 1/2, c_1 = 3/2. Checks E P^(-1/2) = rho^K (bitE_inv_sqrt_P),
    rho <= 0.97 (rho_le), the Chernoff bound P(P_K < x) <= sqrt(x) rho^K (chernoff), E sqrt(Y_K) <= 25
    (moment_le), the tail P(Y_K >= R) <= 25/sqrt(R) (tail_le), the first-bit identity of the
    small-ball mass (smallBall_succ, exactly), smallBall_neg and smallBall_tail."""
    from itertools import product
    from math import sqrt

    c = {0: Fraction(1, 2), 1: Fraction(3, 2)}
    w = {0: Fraction(1, 4), 1: Fraction(3, 4)}
    rho = 0.25 * sqrt(2) + 0.75 * sqrt(2 / 3)
    assert rho <= 0.97, rho

    def strings(k):
        for bits in product((0, 1), repeat=k):
            weight, P, Y = Fraction(1), Fraction(1), Fraction(0)
            for b in reversed(bits):  # build from the back: Y(b::l) = b + Y(l)/c_b
                P = c[b] * P
                Y = b + Y / c[b]
            for b in bits:
                weight *= w[b]
            yield weight, P, Y

    def ball(k, s, d):
        return sum(wt for wt, _, Y in strings(k) if abs(Y - s) <= d)

    checks, worst_moment = 0, 0.0
    for k in range(max_k + 1):
        data = list(strings(k))
        assert sum(wt for wt, _, _ in data) == 1
        e = sum(float(wt) / sqrt(float(P)) for wt, P, _ in data)
        assert abs(e - rho ** k) <= 1e-12 * max(1.0, rho ** k), (k, e)
        for x in (0.01, 0.1, 0.5, 1.0, 2.0, 10.0):
            mass = sum(float(wt) for wt, P, _ in data if P < x)
            assert mass <= sqrt(x) * rho ** k + 1e-12, (k, x)
            checks += 1
        moment = sum(float(wt) * sqrt(float(Y)) for wt, _, Y in data)
        worst_moment = max(worst_moment, moment)
        assert moment <= 25, (k, moment)
        for R in (1, 4, 25, 100, 1000):
            mass = sum(float(wt) for wt, _, Y in data if Y >= R)
            assert mass <= 25 / sqrt(R) + 1e-12, (k, R)
            checks += 1
    grid_s = [Fraction(n, 4) for n in range(-8, 41)]
    grid_d = [Fraction(1, 16), Fraction(1, 4), Fraction(1), Fraction(5, 2)]
    for k in range(max_k - 3):
        for s in grid_s:
            for d in grid_d:
                lhs = ball(k + 1, s, d)
                rhs = w[0] * ball(k, s / 2, d / 2) + w[1] * ball(k, 3 * (s - 1) / 2, 3 * d / 2)
                assert lhs == rhs, (k, s, d)
                if s + d < 0:
                    assert lhs == 0
                checks += 1
    return checks, worst_moment, rho


def small_ball_check(max_k: int = 14) -> tuple[float, float, int, int]:
    """Uniform small-ball bound (SmallBall). By exhaustive enumeration of the 2^K values of Y_K with
    their weights: the largest mass of a ball of radius d, over all centres, decreases with d at
    every K up to 14 (uniform_small_ball). With exact rationals: K steps of T s = 3(s-1)/2 give
    3 + (3/2)^K (s - 3) (ball_chain); the deficit step of ball_child at random masses; and for the
    step count n of the proof, a ball of radius 1/2 around 3 + (3/2)^n (u - 3) with |u - 3| >= 1
    lies left of 0 or beyond the tail radius R = (100/alpha)^2, where 25/sqrt(R) = alpha/4
    (ball_escape)."""
    import random
    from bisect import bisect_left, bisect_right
    from itertools import product

    def values(k):
        out = []
        for bits in product((0, 1), repeat=k):
            Y = Fraction(0)
            for b in reversed(bits):
                Y = b + Y / (Fraction(3, 2) if b else Fraction(1, 2))
            weight = Fraction(3 ** sum(bits), 4 ** k)
            out.append((float(Y), float(weight)))
        out.sort()
        return out

    def sup_mass(vals, d):
        ys = [y for y, _ in vals]
        cum = [0.0]
        for _, w in vals:
            cum.append(cum[-1] + w)
        best = 0.0
        for i, y in enumerate(ys):  # balls whose left end is a value
            j = bisect_right(ys, y + 2 * d)
            best = max(best, cum[j] - cum[i])
        return best

    radii = [0.5, 0.125, 1 / 32, 1 / 128]
    sup_last = []
    for k in range(4, max_k + 1):
        vals = values(k)
        sups = [sup_mass(vals, d) for d in radii]
        assert all(a >= b - 1e-15 for a, b in zip(sups, sups[1:])), (k, sups)
        sup_last = sups
    rng = random.Random(7)
    for _ in range(200):
        s = Fraction(rng.randint(-400, 400), rng.randint(1, 50))
        n = rng.randint(0, 10)
        x = s
        for _ in range(n):
            x = 3 * (x - 1) / 2
        assert x == 3 + Fraction(3, 2) ** n * (s - 3)
        alpha, eta = Fraction(rng.randint(1, 100), 100), Fraction(rng.randint(1, 100), 10 ** 4)
        delta = eta * rng.randint(1, 10)
        A = alpha + eta - Fraction(rng.randint(1, 10 ** 4), 10 ** 6)
        B = alpha + eta - Fraction(rng.randint(1, 10 ** 4), 10 ** 6)
        if A / 4 + 3 * B / 4 >= alpha - delta:
            assert A >= alpha - 7 * delta and B >= alpha - 7 * delta
    escapes = 0
    for alpha in [Fraction(1, 2), Fraction(1, 10), Fraction(1, 100)]:
        R = (100 / alpha) ** 2
        n = 0
        while Fraction(3, 2) ** n <= max(4, R):
            n += 1
        q = Fraction(3, 2) ** n
        assert 25 / (100 / alpha) == alpha / 4
        for u in [Fraction(m, 8) for m in range(-80, 120)]:
            if abs(u - 3) >= 1:
                p = 3 + q * (u - 3)
                assert p + Fraction(1, 2) < 0 or p - Fraction(1, 2) >= R
                escapes += 1
    return sup_last[0], sup_last[-1], max_k, escapes


def virtual_drift_check() -> tuple[int, int, float]:
    """Virtual block drift (VirtualDrift). Exact rationals: K equal-bit steps t -> tNext(q, t, b, b)
    give t_K = P_K (t - (1 - 3^q) Y_K) (vt_eq) for q in -3..3 and all strings of length <= 6; the
    slope factor |1 - 3^q| / max(1, 3^q) lies in [2/3, 1] for 0 < |q| <= 12 (slope_bounds);
    P(P_K < (53/50)^K) <= (9991/10000)^K for K <= 80 (growth_tail). Floats: one equal-bit step
    lowers the potential by at most log 4 (pot_vt_ge); the gains of gain_zero and gain_ne at random
    data; and, as a sanity check only, E exp(-(V(q, t_K) - V(q, t))/K) < 1 at K = 12 on a grid of
    states (the proof does not compute K)."""
    import random
    from itertools import product
    from math import comb, exp, log

    def tnext(q, t, b):
        return (Fraction(3) ** (q + b) * b + 3 ** b * t - 3 ** b * b) / 2

    def PY(bits):
        P, Y = Fraction(1), Fraction(0)
        for b in reversed(bits):
            c = Fraction(3, 2) if b else Fraction(1, 2)
            P, Y = c * P, b + Y / c
        return P, Y

    rng = random.Random(11)
    exact = 0
    for q in range(-3, 4):
        u = Fraction(3) ** q
        for _ in range(4):
            t0 = Fraction(rng.randint(-50, 50), rng.randint(1, 9))
            for k in range(7):
                for bits in product((0, 1), repeat=k):
                    t = t0
                    for b in bits:
                        t = tnext(q, t, b)
                    P, Y = PY(bits)
                    assert t == P * (t0 - (1 - u) * Y)
                    exact += 1
    for q in range(-12, 13):
        if q:
            u = Fraction(3) ** q
            c = abs(1 - u) / max(1, u)
            assert Fraction(2, 3) <= c <= 1, q
    for k in range(81):
        mass = sum(Fraction(comb(k, m) * 3 ** m, 4 ** k) for m in range(k + 1)
                   if 3 ** m * 50 ** k < 53 ** k * 2 ** k)
        assert mass <= Fraction(9991, 10000) ** k, k

    def pot(q, t):
        return log(1 + abs(t) / max(1.0, 3.0 ** q))

    for _ in range(2000):
        q = rng.randint(-6, 6)
        t = rng.uniform(-100, 100)
        b = rng.randint(0, 1)
        t1 = float(tnext(q, Fraction(t), b))
        assert pot(q, t1) >= pot(q, t) - log(4) - 1e-12
        P, Y, xi = rng.uniform(0.01, 50), rng.uniform(0, 10), rng.uniform(0.01, 0.5)
        if abs(t) >= 1:
            assert log(P) - log(2) <= pot(0, P * t) - pot(0, t) + 1e-12
        if q != 0:
            u = 3.0 ** q
            s = t / (1 - u)
            if xi * (1 + abs(s)) <= abs(s - Y):
                assert log(P) - log(3 / xi) <= pot(q, P * (t - (1 - u) * Y)) - pot(q, t) + 1e-9
    K = 12
    data = []
    for bits in product((0, 1), repeat=K):
        P, Y = PY(bits)
        data.append((3 ** sum(bits) / 4 ** K, float(P), float(Y)))
    worst = 0.0
    for q in range(-4, 5):
        u = 3.0 ** q
        for t in [x / 4 for x in range(-40, 41)] + [1e3, -1e3, 1e6]:
            if q == 0 and abs(t) < 1:
                continue
            e = sum(w * exp(-(pot(q, P * (t - (1 - u) * Y)) - pot(q, t)) / K) for w, P, Y in data)
            worst = max(worst, e)
    assert worst < 1, worst
    return exact, 80, worst


def block_drift_check(K: int = 8) -> tuple[int, int, float]:
    """Genuine against virtual equal-bit paths (BlockDrift.it_Ek_le). On lattice states (q, tau),
    t = tau 3^min(q,0), the kernel Ek moves from an even tau with weights 1/4, 3/4 to (q, tau') with
    tau' 3^min(q,0) = tNext(q, t, b, b), kills (0,0) and stops at odd tau. With exact rationals:
    every tau' is an integer; along a path that stays alive the lattice translation equals the
    virtual one P_n (t - (1 - 3^q) Y_n); and E^K f(s) <= sum_l w(l) f(q, vt(t, l)) for
    f = exp(-V/K). States with q = 0 and tau != 0 have |t| >= 1 (block_drift)."""
    from itertools import product
    from math import exp, log

    def tnext(q, t, b):
        return (Fraction(3) ** (q + b) * b + 3 ** b * t - 3 ** b * b) / 2

    def f(q, t):
        return exp(-log(1 + abs(float(t)) / max(1.0, 3.0 ** q)) / K)

    def genuine(q, tau, n):
        if (q, tau) == (0, 0) or tau % 2:
            return 0.0, 0
        total, alive = 0.0, 0
        scale = Fraction(3) ** min(q, 0)
        for b, w in ((0, 0.25), (1, 0.75)):
            t1 = tnext(q, tau * scale, b)
            tau1 = t1 / scale
            assert tau1.denominator == 1
            tau1 = int(tau1)
            if (q, tau1) == (0, 0):
                continue
            if n == 1:
                total += w * f(q, tau1 * scale)
                alive += 1
            else:
                v, a = genuine(q, tau1, n - 1)
                total += w * v
                alive += a
        return total, alive

    def virtual(q, t):
        s = 0.0
        for bits in product((0, 1), repeat=K):
            x = t
            for b in bits:
                x = tnext(q, x, b)
            P, Y = Fraction(1), Fraction(0)
            for b in reversed(bits):
                c = Fraction(3, 2) if b else Fraction(1, 2)
                P, Y = c * P, b + Y / c
            assert x == P * (t - (1 - Fraction(3) ** q) * Y)
            s += 3 ** sum(bits) / 4 ** K * f(q, x)
        return s

    states, paths, worst = 0, 0, 0.0
    for q in range(-2, 3):
        for tau in range(-12, 13, 2):
            if (q, tau) == (0, 0):
                continue
            t = tau * Fraction(3) ** min(q, 0)
            if q == 0:
                assert abs(t) >= 1
            g, alive = genuine(q, tau, K)
            v = virtual(q, t)
            assert g <= v + 1e-12, (q, tau, g, v)
            worst = max(worst, g / v)
            states += 1
            paths += alive
    return states, paths, worst


def main() -> None:
    tested = 0
    for c in (-1, 1, 3, 5, 13, 29):
        for n in range(-200, 201):
            a = step(c, n)
            assert n in predecessors(c, a)
            assert (n == 2 * a) or (n % 2 == 1 and 3 * n + c == 2 * a)
            tested += 1
        for a in range(-200, 201):
            for n in candidates(c, a):
                assert (n in predecessors(c, a)) == (step(c, n) == a)
                tested += 1
    for c in (-1, 1, 5, 13):
        for n in range(1, 150):
            assert step(c, n) > 0
        for n in range(1, 30):
            for a in range(1, 30):
                for N in range(5):
                    assert reaches_within(c, n, a, N + 1) == (
                        n == a or reaches_within(c, step(c, n), a, N)
                    )
                    tested += 1
    source = range(1, 40)
    c, a, N = -1, 17, 8
    w = lambda n: Fraction(n * n + 1, 39 * (39 + 1))
    lhs = sum((w(n) for n in source if reaches_within(c, n, a, N + 1)), Fraction(0))
    rhs = sum((w(n) for n in source if n == a or reaches_within(c, step(c, n), a, N)), Fraction(0))
    assert lhs == rhs
    spacing = offset_spacing_check()
    print(f"PASS: {tested} finite arithmetic and recursion checks; weighted identity holds.")
    print(f"PASS: {spacing} neighbouring pairs satisfy the offset spacing |V_w - V_v| >= 2.")
    worst = tilted_aggregation_check()
    print(f"PASS: tilted aggregation holds on all tested families (largest ratio {worst:.4f} <= pi^2/2).")
    energies = positive_energy_check()
    print("PASS: positive energy identity at levels 0-4; E_1..E_5 =",
          ", ".join(f"{e:.6f}" for e in energies))
    moments = record_moment_check()
    print("PASS: record moments below (p/(3(1-tbar)))^p; at k=4 for p=1,2,3:",
          ", ".join(f"{m:.4f}" for m in moments))
    quarter = quarter_shift_check()
    print(f"PASS: quarter shift and zero mass on 3Z at {quarter} residues (levels 0-5);"
          " order of 4 modulo 3^(n+1) is 3^n for n < 8.")
    cap = cap_bound_check()
    print(f"PASS: cap bound (7n+1) b (1+n/6) + 1 on all cylinders, n <= 5, b in 1..32"
          f" (largest ratio {cap:.4f}); one total at most b (1+n/6).")
    passages = first_passage_check()
    print(f"PASS: {passages} first passages over 2^s: last exponent 1, b < A <= 3b/2, record,"
          " cap in [4/3, 2), one level only, finite shell identity.")
    codes = binary_code_check()
    print(f"PASS: exact reverse binary coding at {codes} words and strings: block code, zero tail,"
          " weight 3^k 4^(-D), bijection for D <= 12.")
    tails = code_tail_check()
    print(f"PASS: {tails} numerators whose code ends within L <= 10 bits lie in [0, (2^L - 1) 3^m].")
    pairs = carry_shift_check()
    print(f"PASS: removed shift at {pairs} random carry pairs: relation, |D_x - (D_y - d)| = 2|j|,"
          " v_2(C*) = d + m, stripped decomposition with shift factor 3^b/2, |C_m| <= 4^|j| - 1.")
    lemma, negative, ratio = stripped_lemma_check()
    print(f"PASS: Lemma 6.1 on {lemma} compatible pairs ({negative} with e < 0): lattice, (q,t) != (0,0),"
          f" parity decisions, endpoint size <= 2^(2|j|+1) (largest ratio {ratio:.4f}).")
    cases, error = hellinger_check()
    print(f"PASS: Hellinger identity for {cases} pairs (u, t), N <= 7 (largest error {error:.1e});"
          " mass on r_N >= R at most lambda^R.")
    fixed, groups, largest, beyond, ratio = fixed_carry_check()
    print(f"PASS: Proposition 5.3 on {fixed} compatible pairs in {groups} fixed-carry groups (up to"
          f" {largest} pairs each, {beyond} with d > D_y): common translation tau, total weight at most"
          f" 3^(-(l-k)/2), weight on r >= R at most 3^(-(l-k)/2) lambda^R (largest ratio {ratio:.4f}).")
    cpairs, cclasses, cratio = carry_count_check()
    print(f"PASS: Lemma 5.4 on {cpairs} compatible pairs of first passages (b <= 16, c <= 4b):"
          f" |Z| <= 3 3^(l-k) 4^|j| b^delta b^((1+delta)alpha) (largest ratio {cratio:.4f}),"
          f" carries per class at most 2M + 1 ({cclasses} classes), m >= min(D_w, D_v) - 2|j|.")
    nstates, dratio = raw_contraction_check()
    print(f"PASS: Proposition 6.4 transfer on {nstates} lattice states: lattice preserved, |dV| <= log 4;"
          f" numerical block drift E^8 F <= F/2 on these states (largest ratio {dratio:.4f};"
          " Lemma 6.2 is an assumption of raw_contract).")
    bstates, binst, bdev = path_bridge_check()
    print(f"PASS: path bridge on {bstates} lattice states: integer lattice update, step relation of T"
          f" in the stripped relation, and the bridge with equality over all residues mod 2^m, m <= 6"
          f" ({binst} instances, largest deviation {bdev:.1e}).")
    rpairs, rgroups, rsteps = carry_raw_check()
    print(f"PASS: Proposition 6.5 on {rpairs} compatible pairs in {rgroups} fixed-carry groups"
          f" ({rsteps} joint steps): common starting state, start relation modulo 2^m, lattice,"
          " no killing, parity, endpoint bound, and the matching reduction over classes of x mod 2^m.")
    owords, oinst, ocs, ol2 = overlap_model_check()
    print(f"PASS: overlap model on residues mod 3^4 ({owords} words, {oinst} family pairs and shifts):"
          " exact identity with the sum over compatible pairs, g_2j permutes the residues,"
          f" Cauchy-Schwarz (largest ratio {ocs:.4f} off the trivial j = 0 diagonal), L2 bound (largest ratio {ol2:.4f}),"
          " tilted mass at most one per length.")
    nbridge, nsmall, npairs, nclasses, nratio = near_shift_check()
    print(f"PASS: near shifts: integral carry at {nbridge} compatible (pair, shift) instances on"
          f" {nsmall} short words, both orientations; on {npairs} compatible pairs of good first"
          f" passages over b = 4 and c in {{4, 8}}, both assignments: one total per length, class weight"
          f" <= 3^(-|l-k|/2), {nclasses} classes within the count of Lemma 5.4, overlap within"
          f" nearBound at theta = 0, rho = 1 (largest ratio {nratio:.2e}).")
    sfam, sratio, sgrid = near_sum_check()
    print(f"PASS: near sum: splitting by lengths and sum over 1 <= j <= J within J n n' 14 b^xi 3^(G/2)"
          f" at theta = 0, rho = 1 ({sfam} cases, largest ratio {sratio:.2e}); weight cancels 4^j and"
          f" powers of b for 3^(G/2), 2^(theta(2J+1)/K), rho^floor(x/K) at {sgrid} grid points.")
    tcases, tratio, tgrid = overlap_tail_check()
    print(f"PASS: shift tail on good first passages over levels in {{4, 8}}, both assignments:"
          f" sum over J < j <= n within (2/3) 4^(-J) n n' (pi^2/2)(1+B)^2 ({tcases} cases, largest"
          f" ratio {tratio:.2e}), closed form of the weights, (1/4)^floor(eps log b) <= 4 b^(-eps log 4)"
          f" at {tgrid} grid points.")
    pcases, pgrid, pkappa = carry_overlap_power_check()
    print(f"PASS: Theorem 6.6 parameters on {pcases} choices of (|log rho'|, theta, K): hypotheses of"
          f" overlap_power, near and tail exponents <= -3m/4, kappa1 = m/2 > 0 (smallest {pkappa:.2e});"
          f" 1 + log b <= (1 + 1/eta) b^eta at {pgrid} grid points.")
    gwords, g2, g4, gsum = good_passages_check()
    print(f"PASS: T_s^good finite: {gwords} first passages over s in {{2, 4, 8}} have D < 2k, one total per"
          f" length, and the exponent cap 2 lenBound loses none; series O(2,4) + O(4,2) over"
          f" |T_2^good| = {g2}, |T_4^good| = {g4} increases to {gsum:.3e} with the tail within its bound.")
    hpoints, hshifts = haar_model_check()
    print(f"PASS: Haar model on Z_3 truncated to {hpoints} points: fibres of Z/3^M -> Z/3^4 of equal"
          f" size, H_W and the shift factor through the residue mod 3^4, and the average equals the"
          f" discrete integral exactly for {hshifts} shifts.")
    bchecks, bmoment, brho = bit_sums_check()
    print(f"PASS: bit sums over up to 12 bits, exact rationals: E P_K^(-1/2) = rho^K with"
          f" rho = {brho:.4f} <= 0.97, Chernoff and tail bounds, E sqrt(Y_K) <= 25 (largest"
          f" {bmoment:.3f}), first-bit identity of the small-ball mass ({bchecks} checks).")
    ssup_big, ssup_small, sk, sesc = small_ball_check()
    print(f"PASS: small balls: the largest mass of a ball around any centre decreases with the radius"
          f" for K <= {sk} (at K = {sk}: {ssup_big:.3f} at d = 1/2, {ssup_small:.4f} at d = 1/128);"
          f" T^n s = 3 + (3/2)^n (s - 3), the deficit step, and {sesc} escapes left of 0 or beyond the"
          f" tail radius, all exact.")
    vexact, vk, vworst = virtual_drift_check()
    print(f"PASS: virtual drift: t_K = P_K (t - (1 - 3^q) Y_K) exactly in {vexact} cases, slope factor in"
          f" [2/3, 1], P(P_K < (53/50)^K) <= (9991/10000)^K for K <= {vk}, step drop <= log 4 and the"
          f" gains at random data; at K = 12 the drift ratio on a grid of states is {vworst:.3f} < 1"
          f" (sanity check, K is not computed in the proof).")
    bstates, bpaths, bworst = block_drift_check()
    print(f"PASS: genuine against virtual paths at K = 8 on {bstates} lattice states: lattice steps stay"
          f" integral, the virtual translation is P_n (t - (1 - 3^q) Y_n) exactly, and E^K F <= the"
          f" virtual sum ({bpaths} surviving last steps, largest ratio {bworst:.3f}).")
    print("Note: these tests do not type-check Lean and are not certificates.")


if __name__ == "__main__":
    main()
