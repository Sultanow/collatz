# Angular deficits: computational checks

Supplementary code for

> J. Farrior and E. Sultanow, *Angular Deficits of Forward and Inverse Doubling Orbits Modulo Powers of Three*, manuscript in preparation, 2026.

## Contents

| File | Content |
| --- | --- |
| `angular_checks.py` | Reproduces every computer-assisted step and numerical check of the manuscript: Theorems 1, 3, 4, 5, 6, 7, 9 and 10, Proposition 8, the candidate count after Corollary 5.1, and Tables 1 and 2. |
| `angular_checks.log` | Its output of 22 December 2026 (about 10 seconds). |

Statement and table numbers refer to the manuscript.

## Provenance

- The angular deficits, the results of the manuscript and the original computations of its draft are due to **Joshua Farrior**. Those computations used interval arithmetic in `mpmath.iv` and are not part of this folder.
- `angular_checks.py` is an independent re-implementation written by **Eldar Sultanow** with the assistance of Anthropic Claude, during the review of the draft in December 2026. It uses a different library (Arb ball arithmetic via python-flint, with exact rational phases) and different code, so that the finite computations can be checked independently of the original code.

## Status

The manuscript has not been refereed. The interval parts (Theorems 4 and 7, Proposition 8, Tables 1 and 2) are outward-rounded enclosures. The exhaustive scans for l ≤ 11 (Theorems 1, 5, 9 and 10), the random test of Theorem 6 and the expansion check of Theorem 3 are numerical checks, not proofs.

## Run

```
pip install python-flint mpmath numpy
python angular_checks.py
```
