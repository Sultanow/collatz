#!/usr/bin/env python3
"""Finite Syracuse laws, Fourier coefficients and affine correlations (float64)."""
import argparse
import csv
import json
from pathlib import Path
import platform
import numpy as np
import scipy
from scipy.signal import lfilter


def powers_of_two(q):
    """All units modulo 3**n, in the order 2**k."""
    L = 2 * q // 3
    u = np.empty(L, dtype=np.int64)
    x = 1
    for k in range(L):
        u[k] = x
        x = (2 * x) % q
    assert x == 1
    return u


def next_law(p, units):
    """Sum the infinite geometric distribution by a periodic linear filter.

    If b[k] is the law of 1+3*S at unit 2**k, the desired probabilities
    satisfy r[k] = (b[k+1] + r[k+1])/2, indices taken modulo L.
    The second term below enforces the periodic boundary exactly in real
    arithmetic. No geometric truncation or Monte Carlo is used.
    """
    q = 3 * len(p)
    base = np.zeros(q)
    base[1::3] = p
    b = base[units]
    y = lfilter([0.5], [1., -0.5], np.roll(b, -1)[::-1])
    L = len(y)
    y += (y[-1] / (1. - 2.**(-L))) * np.exp2(-np.arange(1, L + 1, dtype=float))
    out = np.zeros(q)
    out[units] = y[::-1]
    return out


def direct_law(p):
    """Independent low-level check using all residues of the exponent period."""
    q = 3 * len(p)
    L = 2 * q // 3
    result = np.zeros(q)
    x = 1 + 3 * np.arange(len(p), dtype=np.int64)
    a_inv = 1
    inv2 = pow(2, -1, q)
    for a in range(1, L + 1):
        a_inv = a_inv * inv2 % q
        result[(a_inv * x) % q] += (2.**(-a) / (1. - 2.**(-L))) * p
    return result


def v3(k):
    v = 0
    while k % 3 == 0:
        k //= 3
        v += 1
    return v


def write_csv(path, rows):
    with path.open('w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)


def main():
    a = argparse.ArgumentParser(description=__doc__)
    a.add_argument('--n-max', type=int, default=13)
    a.add_argument('--k-max', type=int, default=60)
    a.add_argument('--corr-level', type=int, default=10)
    a.add_argument('--d-max', type=int, default=60)
    a.add_argument('--output', type=Path, default=Path('data'))
    args = a.parse_args()
    if not (1 <= args.n_max <= 15 and args.k_max >= 0 and args.corr_level >= 1 and args.d_max >= 2):
        a.error('require 1 <= n-max <= 15, k-max >= 0, corr-level >= 1, d-max >= 2')
    args.output.mkdir(parents=True, exist_ok=True)
    p = np.ones(1)
    H_prev = 1.
    energy_rows, coeff_rows, corr_rows = [], [], []
    for n in range(1, args.n_max + 1):
        q = 3**n
        units = powers_of_two(q)
        nxt = next_law(p, units)
        mass_error = abs(nxt.sum() - 1.)
        project_error = np.max(np.abs(nxt.reshape(3, -1).sum(axis=0) - p))
        assert mass_error < 1e-12 and project_error < 1e-12 and nxt.min() >= 0.
        direct_error = None
        if n <= 5:
            direct_error = float(np.max(np.abs(nxt - direct_law(p))))
            assert direct_error < 1e-14
        p = nxt
        # ifft has the positive exponential sign in the paper.
        chi = np.fft.ifft(p) * q
        mag = np.abs(chi[units])
        H = q * np.dot(p, p)
        E = np.dot(mag, mag)
        parseval_error = abs(E - (H - H_prev))
        assert parseval_error < 1e-10
        k_maximum = int(np.argmax(mag))
        # Conjugate partners necessarily tie; canonicalize to the first half.
        half = len(units) // 2
        k_maximum = int(np.argmax(mag[:half]))
        energy_rows.append(dict(n=n, modulus=q, primitive_count=len(units), E_n=E,
            H2=H, max_magnitude=mag[k_maximum], max_k_representative=k_maximum,
            max_xi=int(units[k_maximum]), rms=np.sqrt(E/len(units)),
            mass_error=mass_error, projective_max_error=project_error,
            parseval_abs_error=parseval_error, independent_max_error=direct_error))
        H_prev = H
        for k in range(min(args.k_max+1, len(units))):
            c = chi[units[k]]
            coeff_rows.append(dict(n=n, xi=int(units[k]), k=k, family=k,
                 offset=k-n*np.log2(3), real=c.real, imag=c.imag, magnitude=abs(c),
                 energy_contribution=abs(c)**2, phase=np.angle(c),
                 is_global_max_tie=int(abs(abs(c)-mag[k_maximum]) < 1e-13)))
        if n <= args.corr_level:
            x = np.arange(q, dtype=np.int64)
            for d in range(2, args.d_max+1, 2):
                u = pow(2, d, q)
                t = (pow(2,d,3*q)-1)//3
                cor = q * np.dot(p, p[(u*x+t) % q])
                corr_rows.append(dict(m=n,d=d,correlation=cor,v3_d_over_2=v3(d//2)))
        print(f'n={n:2d} E_n={E:.10f} max={mag[k_maximum]:.8g} k={k_maximum}', flush=True)
    write_csv(args.output/'fourier_coefficients.csv', coeff_rows)
    write_csv(args.output/'primitive_energy.csv', energy_rows)
    write_csv(args.output/'affine_correlations.csv', corr_rows)
    metadata = dict(method='periodic geometric recurrence and full inverse FFT; no sampling',
        parameters={k:str(v) if isinstance(v,Path) else v for k,v in vars(args).items()},
        python=platform.python_version(), numpy=np.__version__, scipy=scipy.__version__,
        arithmetic='IEEE float64 / complex128; consistency checks are not rigorous rounding bounds',
        max_parseval_abs_error=max(r['parseval_abs_error'] for r in energy_rows),
        max_projective_abs_error=max(r['projective_max_error'] for r in energy_rows),
        max_independent_abs_error=max(r['independent_max_error'] for r in energy_rows if r['independent_max_error'] is not None))
    (args.output/'metadata.json').write_text(json.dumps(metadata,indent=2)+'\n')

if __name__ == '__main__':
    main()
