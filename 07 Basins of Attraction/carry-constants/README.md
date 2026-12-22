# carry-constants

Computer-assisted bounds for the equal-bit block constant of the carry-potential argument in

J. Farrior and E. Sultanow, *Carry-Potential Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic Self-Similar Measure* (Remarks 6.7 and 6.8).

The scripts were written by Joshua Farrior. They bound

    gamma_K = sup over states of  E exp(-(V(q,t_K) - V(q,t))/K)

for K virtual equal-bit steps with bit weights 1/4 and 3/4, over all 2^K bit strings. The supremum covers the case q = 0 (integer translation) and the case q != 0, with the slope factor c_q relaxed to the interval [2/3, 1]. All arithmetic is floating point with outward rounding (`numpy.nextafter`). The path data P, Q are exact dyadic numbers for these K.

These are computer-assisted bounds, not Lean certificates. The qualitative theorem of the paper uses only the existence of K and gamma (Lemma 6.2).

## Results

| K  | gamma upper bound | theta   | rho upper bound | branch-and-bound (`outward_cert.py`) | endpoint algorithm (`endpoint_gamma_cert.py`) |
|----|-------------------|---------|-----------------|--------------------------------------|-----------------------------------------------|
| 12 | 0.95696           | 0.05845 | 0.99744         | yes, 12031 cells                     | yes, 8303 cells (run twice)                   |
| 14 | 0.94149           | 0.05805 | 0.99651         | yes, 46837 cells (run twice)         | yes, 31153 cells                              |
| 16 | 0.93077           | 0.05775 | 0.99587         | yes, 71429 cells                     | not yet run                                   |

`rho` is the factor max(gamma^theta, theta*gamma^theta + (sqrt(3)/2)*4^theta) of the mass-potential lemma.

`verify_collision_improvement.py` checks, in 55-digit interval arithmetic (mpmath), the parameter conditions of Remark 6.8 for the three rows. With the K = 14 row it gives, conditional on the block bound and the analytical inputs of the paper, D(B) = O(B^(-1.5e-8)), J_(1+3e-9) < infinity and p_c > 1 + 3.74999e-9.

## Files

| File | Content |
|------|---------|
| `c2_gamma.py` | path enumeration (P, Q, W) and sampled maxima |
| `outward_cert.py` | branch-and-bound certificate: `python outward_cert.py K target` |
| `endpoint_gamma_cert.py` | endpoint certificate: `python endpoint_gamma_cert.py K target` |
| `verify_collision_improvement.py` | interval check of the parameter conditions of Remark 6.8 |
| `sample_large_K.py`, `theta_sensitivity.py` | double-precision explorations (K = 18, 20; choice of theta), not proofs |
| `prior_outward_runs.jsonl`, `k12_outward.jsonl`, `k14_rerun.log` | branch-and-bound runs (Farrior) |
| `k12_fresh.log` | endpoint run for K = 12 (Farrior, 20 December 2026) |
| `k12_endpoint_rerun_2026-12-22.log`, `k14_endpoint_2026-12-22.log` | endpoint runs for K = 12 and K = 14 on a separate machine (22 December 2026) |
| `parameter_recheck.log` | output of `verify_collision_improvement.py` |
| `large_K_samples.log`, `theta_sensitivity.log` | output of the explorations |

Requirements: Python 3, NumPy, mpmath. Run the scripts from this folder. The K = 14 endpoint run takes about four minutes on two cores, the K = 16 runs considerably longer.
