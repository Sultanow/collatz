# carry-constants

Computer-assisted bounds for the equal-bit block constant of the carry-potential argument in

J. Farrior and E. Sultanow, *Carry-Potential Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic Self-Similar Measure* (Remarks 6.7 and 6.8),

and a check of an upper bound for the critical collision exponent (section "Upper bound for the critical collision exponent").

The Python scripts were written by Joshua Farrior, the C program `gamma16_cert.c` is an independent second implementation for K = 16. They bound

    gamma_K = sup over states of  E exp(-(V(q,t_K) - V(q,t))/K)

for K virtual equal-bit steps with bit weights 1/4 and 3/4, over all 2^K bit strings. The supremum covers the case q = 0 (integer translation) and the case q != 0, with the slope factor c_q relaxed to the interval [2/3, 1]. All arithmetic is floating point with outward rounding: `numpy.nextafter` in Python, the IEEE 754 mode "round toward +infinity" in C. The path data P, Q are exact dyadic numbers for these K.

These are computer-assisted bounds, not Lean certificates. The qualitative theorem of the paper uses only the existence of K and gamma (Lemma 6.2).

## Results

| K  | gamma upper bound | theta   | rho upper bound | branch-and-bound (`outward_cert.py`) | endpoint algorithm (`endpoint_gamma_cert.py`) |
|----|-------------------|---------|-----------------|--------------------------------------|-----------------------------------------------|
| 12 | 0.95696           | 0.05845 | 0.99744         | yes, 12031 cells                     | yes, 8303 cells (run twice)                   |
| 14 | 0.94149           | 0.05805 | 0.99651         | yes, 46837 cells (run twice)         | yes, 31153 cells                              |
| 16 | 0.93077           | 0.05775 | 0.99587         | yes, 71429 cells                     | yes, 51293 cells (`gamma16_cert.c`)           |

`rho` is the factor max(gamma^theta, theta*gamma^theta + (sqrt(3)/2)*4^theta) of the mass-potential lemma.

`verify_collision_improvement.py` checks, in 55-digit interval arithmetic (mpmath), the parameter conditions of Remark 6.8 for the three rows. With the K = 16 row it gives, conditional on the block bound and the analytical inputs of the paper, D(B) = O(B^(-1.75e-8)), J_(1+3.5e-9) < infinity and p_c > 1 + 4.37499e-9.

Since 26 December 2026 the script uses the endpoint constant (2|j|+1) log 2 of Lemma 6.1(3) in place of (4|j|+3) log 2. This raises R_K by 2 theta epsilon_0 log(2)/K, about 5e-8 for K = 16; the resulting bounds for D(B), J_p and p_c are unchanged, because the margins that determine them do not involve R_K.

## Upper bound for the critical collision exponent

`collision_bound_check.py` (28 December 2026) is an independent check of two divergence certificates by Joshua Farrior for the weighted branch-pair graph of the first-return pressure obstruction in

J. Farrior and E. Sultanow, *Primitive Fourier energy of the 3-adic Syracuse law: a stopped-shell approach to boundedness and superpolynomial convergence*, preprint, Preprints.org, December 2026, https://doi.org/10.20944/preprints202612.2413.v1 (Proposition 13.9),

with the powered pair weights w_p(a,b) = 3^(2p-1) 2^(-p(a+b)). Its states are the affine maps h(y) = 2^q y + t on Z_3 up to inversion. This is legitimate because C_p(h^(-1)) = C_p(h) for every Haar-preserving bijection h of Z_3, so the proof of Proposition 13.9 also applies to first returns to h_0^(-1), h_0(y) = 2y + 1. The four nontrivial returns of the compact certificate end at h_0^(-1), which is why the count of exact returns in the preprint does not contain them.

- Check 1: the five first returns of the compact certificate lift to branch-pair paths, and their pressure at p = 677/500 lies in [1.0005787974130738932..., 1.0005787974130738932...] (50-digit interval arithmetic). Hence J_p = infinity for p >= 1.354.
- Check 2: the strongly connected component of the root in the graph truncated to q <= 20, |t| <= 8192 has 81,392 states and 752,010 labeled edges. An exact integer row-expansion certificate, with the weights rounded down, gives spectral radius at least 1 + 3.8e-8 at p = 1.3467746. The component is strongly connected and contains the root, so its first-return mass exceeds 1, a finite family of first returns has pressure greater than 1, and J_p = infinity for p >= 1.3467746.

Together this gives p_c <= 1.3467746, sharper than the bound 5419/4000 quoted in the paper. The extension to returns up to inversion and the second certificate are not yet part of the paper.

## Files

| File | Content |
|------|---------|
| `c2_gamma.py` | path enumeration (P, Q, W) and sampled maxima |
| `outward_cert.py` | branch-and-bound certificate: `python outward_cert.py K target` |
| `endpoint_gamma_cert.py` | endpoint certificate: `python endpoint_gamma_cert.py K target` |
| `gamma16_cert.c` | endpoint certificate for K = 16 in C; the sixteenth root is four correctly rounded square roots |
| `verify_collision_improvement.py` | interval check of the parameter conditions of Remark 6.8 |
| `sample_large_K.py`, `theta_sensitivity.py` | double-precision explorations (K = 18, 20; choice of theta), not proofs |
| `prior_outward_runs.jsonl`, `k12_outward.jsonl`, `k14_rerun.log` | branch-and-bound runs (Farrior) |
| `k12_fresh.log` | endpoint run for K = 12 (Farrior, 20 December 2026) |
| `k12_endpoint_rerun_2026-12-22.log`, `k14_endpoint_2026-12-22.log` | endpoint runs for K = 12 and K = 14 on a separate machine (22 December 2026) |
| `gamma16_cert_2026-12-22.log` | output of `gamma16_cert.c`, with a negative control below the sampled maximum |
| `parameter_recheck.log` | output of `verify_collision_improvement.py` |
| `large_K_samples.log`, `theta_sensitivity.log` | output of the explorations |
| `collision_bound_check.py` | independent check of the two divergence certificates for the critical collision exponent (five-return certificate and truncated graph) |
| `collision_bound_check_2026-12-28.log` | output of `collision_bound_check.py` |

Requirements: Python 3, NumPy, mpmath; `collision_bound_check.py` also needs SciPy and runs in a few seconds. Run the scripts from this folder. The K = 14 endpoint run takes about four minutes. For the C program:

    gcc -O3 -march=native -fopenmp-simd -frounding-math -ffp-contract=off -o gamma16_cert gamma16_cert.c -lm
    ./gamma16_cert 0.93077

It takes under a minute on one core. Do not compile it with `-ffast-math`.
