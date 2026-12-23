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
    print("Note: these tests do not type-check Lean and are not certificates.")


if __name__ == "__main__":
    main()
