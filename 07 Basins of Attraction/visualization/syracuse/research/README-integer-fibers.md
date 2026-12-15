# Integer-shift convergence programme (December 2026)

Companion to `research/integer-fibers.tex` in the collaborative manuscript. This update adds files to the existing `visualization/syracuse/research/` directory; it replaces none of the earlier scripts. The new analytical criterion is conditional on a primitive translation-fiber mixing estimate that remains unproved. The finite arithmetic certificates do not use the candidate uniform shell bound.

## Reproduction

Run in the existing `research/` directory. Python 3.10+ and a C++17 compiler supporting `__uint128_t` (GCC or Clang on a 64-bit platform) are required. The exact-rational checks and prefix solver import `certified_energy.py` from the preceding research package. No NumPy, FFT, floating-point probabilities, or third-party packages are needed for these new scripts.

```bash
g++ -O3 -std=c++17 integer_shells.cpp -o integer_shells
./integer_shells 17 30 > integer_shells_raw.csv
python certify_integer_shells.py
python verify_integer_shells.py
python prefix_fibers.py --levels 4 5 6 7 8 --terminal 3 --J 20 --A 14 --beam 16000 > prefix_fibers.jsonl
```

The integer filter computes lower approximations to finite probabilities at scale 2^63. At each level n the pointwise absolute error is at most n/2^63; each correlation error is at most 3^n n (1 + approximate mass)/2^63. Dot products fit in unsigned 128 bits; the Python postprocessor uses arbitrary-precision rational arithmetic. Decimal endpoints are outward-rounded. The independent exact-rational verification checks all 217 correlation intervals through level seven. The prefix solver accounts for all omitted initial seed weights, exponent pairs and beam states, using certified finite E_r upper bounds from `integer_variation.csv` rather than an assumed global cap. Its projected fiber norm estimates use upward rational square-root bounds.

## Outputs

- `integer_shells_raw.csv`: exact integer masses and dot-product accumulators for 17 levels and shifts 0–30.
- `integer_moments.csv`: simultaneous finite correlation and signed-moment intervals for the listed shifts.
- `integer_variation.csv`: finite energy, next increment, weighted absolute variation and first-moment intervals; the infinite weighted sum tail is bounded analytically.
- `next_energy_certificates.csv`: direct positive-correlation certificates for E_2 through E_18, intersected with the independently computed shell intervals where available.
- `prefix_fibers.jsonl`: rationally certified upper bounds and signed transfer intervals, terminal depth 3.

## Results and limitations

E_18 is enclosed in [0.4722334571735, 0.4722334574910], without materializing the level-18 probability array. The run through level 17 (129,140,163 residues, shifts 0–30) took 15.23 seconds wall time and 2,019,424 KiB peak RSS in the test container. This is one measurement, not a general performance guarantee. The method is dense and uses two arrays at the final level; memory is O(3^n). Level 18 would require approximately 5.77 GiB for these two arrays alone. Accuracy also degrades as 3^n n / 2^63 grows. The code accepts levels up to 18; for higher levels a larger-memory/precision implementation is needed. The prefix experiment illustrates the primitive projection but relies on finite reference energy caps; it is not an efficient independent high-depth solver. No convergence or eventual monotonicity theorem is asserted by these finite results.
