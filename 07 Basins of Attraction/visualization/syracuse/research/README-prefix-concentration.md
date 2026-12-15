# Intermediate prefix concentration

Research extension to Section 23 of the joint Syracuse manuscript. This package adds a deterministic finite-resolution diagnostic of the entire intermediate affine state array, not a proof of asymptotic mixing.

## Run

From `visualization/syracuse/research/`, with Python 3 and NumPy/SciPy installed:

```bash
python prefix_concentration.py --self-test
python prefix_concentration.py --output prefix_concentration.csv
python verify_prefix_concentration.py
```

The verification command expects `next_energy_certificates.csv` and `terminal_fibers_certified.csv` from the previous research extensions in the same directory. To limit BLAS threads on Linux, optionally set `OPENBLAS_NUM_THREADS=1`.

The default sweep covers 49 `(k,m)` pairs, for `m=1,...,5` and respective maximal `k=13,11,9,7,4`. The largest exponent-class by residue arrays contain 9,565,938 entries. Several such arrays are held simultaneously, so RAM scales as O(L * 3^(k+m)), where L=2*3^(m-1). The computation is still exponential, and is not a replacement for a high-depth sparse solver.

## Method

- Retain `D_k mod L` and the prefix sum modulo `Q=3^(k+m)` before reduction.
- Evaluate the complete geometric exponent and initial-shift series by cyclic linear filters (up to floating-point rounding; no intentional cutoff or beam pruning).
- Compute the finite affine state masses using block FFTs on the high `m` ternary digits and correlations across coarse residues.
- Evaluate the joint primitive norm, mixed primitive norm, full joint norm, multiplier marginal norm, and conditional collision defect. Check the collision identity in double precision.

All new numerical diagnostics use double precision. They are **not rigorous error intervals**. Small direct finite-period transfer enumeration independently checks 252 state masses (max absolute residual 1.67e-16). The 49 total masses and the 14 mixed primitive norms at m=1 agree with previously certified intervals to within 3e-16 after conversion to double precision. The previous certificates remain independent.

## Output

`prefix_concentration.csv` records the prefix length `k`, terminal depth `m`, `n=k+m`, initial channel, total mass, mixed and joint primitive norms, full joint norm, multiplier marginal norm, the two separate block energies, their Cauchy-Schwarz bound, and the conditional collision defect `joint_primitive**2/multiplier_norm**2`.

The observed scaling collapse of `joint_primitive / 3**m` is finite numerical evidence only. The crucial open goal is a summable bound on the weighted excess of final-digit collisions over one third of the coarse collisions, retaining the multiplier class. The full multiplier distribution cannot be assumed uniformly smoothed at large intermediate depths. The magnitude-only Cauchy-Schwarz estimate is mathematically valid but is too loose for the observed data. No energy limit or geometric rate is proved here.
