# Primitive affine contraction and exact-return renewal

Companion code for Section 23 of the private collaborative working draft (December 2026). The new analytic theorem bounds the primitive-translation component of the normalized joint affine L2 density transfer by 5/sqrt(27). This is a contraction across decreasing residue depths, not a spectral gap on a fixed state space; the norm of the concentrated prefix law at an intermediate resolution still has to be controlled. No convergence of the energy sequence is claimed.

## Reproduce

Run in the existing `visualization/syracuse/research/` directory. Python 3.10+ and NumPy are required for the finite matrix diagnostics; the first-return enumerator uses only the standard library.

```bash
python primitive_contraction.py --exact-only
python primitive_contraction.py --levels 2 3 4 --output primitive_contraction.csv
python exact_return_cycles.py --k-max 8 --extra 14 --output exact_return_cycles.csv
```

- `primitive_contraction.py`: finite density transfers with the full periodic geometric exponent law; exact rational projection and inequality checks at m=2,3, plus numerical singular-value diagnostics at m=2,3,4. Includes an exact adjoint test vector disproving a universal 3/4 norm bound: squared ratio 3463625/5771307 > 9/16. Also verifies a nontrivial exact return of length six. No floating-point singular value is used as a proof of a norm bound.
- `primitive_contraction.csv`: numerical norms, matrix dimensions, parity-stack diagnostic and projection residuals.
- `exact_return_cycles.py`: exact numerator matching at each fixed length and division total. Checks all retained candidate returns via the rational affine recursion and counts first returns. Bounds omitted totals using the tilted negative-binomial distribution and the necessary last exponent condition a_k >= 2. A nontrivial first return of length five is included (no claim of minimality). At each k>=2 the cutoff is Dmax=k+14 in the archived run.
- `exact_return_cycles.csv`: exact rational lower and upper endpoints, outward-rounded decimals, counts and example words. These are finite-length bounds; they do not certify an infinite tail or a strict return defect.
- `test_run.txt`: output of the reproduced diagnostics and enumeration.

The analytic first-return argument in the manuscript gives total nontrivial first-return weight at most 1/4, unconditionally. The exact return class excludes near-returns at finite precision. To prove convergence, the primitive norm of the remaining histories must still be estimated. The code does not establish that the total first-return weight is strictly below one or that the actual starting channels have a uniform geometric mixing rate.
