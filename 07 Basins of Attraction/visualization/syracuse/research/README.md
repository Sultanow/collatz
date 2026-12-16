# Farrior Investigation 080 and phase-cancellation update

Source: Joshua Farrior's two emails, 16 December 2026; new integration and exact quarter-energy identity in the joint draft. Priority audit remains pending.

## Overleaf
- Upload `collective-stability-phase.tex` into `research/` and add `\input{research/collective-stability-phase}` immediately after `\input{research/binary-carry-renewal}` in main.tex.
- Optional: replace `research/binary-carry-renewal.tex` with the supplied version ONLY if there have been no intervening edits. Otherwise replace the Hellinger-weight sentence in Proposition 13.23 manually. The supplied replacement changes only that sentence to an explicit pathwise inequality; it does not change the mathematical hypotheses.
- Existing labels from the main draft: `lem:overlap-jmd`, `prop:collision-moment-rate`, `thm:qualitative-limit`, `cor:carry-superpolynomial`. Recompile twice to resolve cross-references.
- The isolated LaTeX test uses stub labels for these external references. No full manuscript build or live edit was possible because Overleaf still rejects the project_id argument.
- The current statement of the quantitative theorem remains under independent verification. Do not mark the new conditional rates unconditional.

## Reproduction
`OPENBLAS_NUM_THREADS=1 python verify_phase.py`
Requires Python, NumPy, SciPy. `syracuse_law.py` reuses the previously published finite cyclic filter; `verify_phase.py` compares Fourier sums against direct signed density dot products, and checks the signed affine recursion. Numerical results are float64, not interval certificates. The identity was also checked in its simplified quarter-energy form at levels 2–13 to absolute tolerance 1e-12.
