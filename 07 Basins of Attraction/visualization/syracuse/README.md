# Syracuse binary carry renewal: proposed rate proof

16 December 2026. Companion to the Farrior–Sultanow manuscript, following Sections 13.5–13.7 (v11). **New proposed mathematical proof, not externally refereed.** Under the previous stopped-shell/overlap inputs, the new section proves a power-saving typical-cylinder overlap estimate, hence a positive maximum-tail exponent, finite weighted collision moment at some exponent p>1, and superpolynomial convergence. The existence proof for the uniform block length is non-effective as written: no numerical value of the admissible p or the asymptotic constants is claimed. This package neither establishes the original stopped-shell theorem independently nor establishes novelty relative to all literature.

## Overleaf integration

The live connector still rejects the project parameter, so the remote project was not edited or compiled. Upload `research/binary-carry-renewal.tex` to the existing `research/` folder. Add the final input in `main.tex`:

```latex
\input{research/higher-collision-moments}
\input{research/maximum-tail}
\input{research/partner-rarity}
\input{research/binary-carry-renewal}
```

This section has no external data, figure or package dependency beyond the existing AMS/LaTeX preamble. It is intended as Section 13.8. The isolated two-pass compile (AMS article with existing geometry) had no LaTeX errors or overfull boxes. References to preceding manuscript sections are expected to be unresolved in the isolated test. Full compilation of the live document is still required. See `editorial-update.md` for precise abstract, status table and open-problem updates; do not overwrite the latest main.tex with an older local copy.

## Proof architecture / audit checklist

1. Write the integer-carry affine relation before alignment as a slope plus a stripped constant and the term containing c_j=(4^j−1)/3. Verify that the latter has 2-adic valuation exactly d+m; it is invisible for all compared bits but nonzero at the endpoint.
2. Verify preservation of t in 3^{min(q,0)} Z by compatible binary transitions, and that q equals the difference of remaining one counts. The stripped identity state is absorbing and impossible on an actual pair: if q=0 at the final comparison then both actual iterates are zero, contradicting the nonzero removed shift if t=0.
3. Normalize the real carry by max(1,3^q). Its logarithmic potential has a uniform one-step change bounded by log 4. For equal bits at q!=0, the real fixed point t/(1−3^q) follows s -> (3^a/2)(s−a). For q=0 the stripped t is a nonzero integer and follows t -> (3^a/2)t.
4. Under virtual iid equal bits with p1=3/4, the inverse perpetuity converges and is non-atomic (a maximum atom would have both inverse images of equal mass). This yields uniform real expansion with high probability in a sufficiently long fixed block, and thus the negative exponential moment bound. A genuine equal-bit block is a subevent of this virtual experiment; no independent survival assumption is made under actual partner conditioning.
5. In normalized Hellinger probability, clean blocks cost gamma<1, bad blocks cost at most 4 after potential weighting. A small fraction of bad blocks is paid for by binary entropy. The endpoint potential is at most (4|j|+3) log 2, permitting removal of the weight for actual pairs. Transfer via the prior partial matching to fixed-carry overlaps.
6. Choose constants in the order: fixed block; sparse fraction; small shift cutoff; then sufficiently small positive regularization parameters. The carry count and geometric shift weights pay the remaining summation. The previous shell-to-cylinder and positive-tail reductions finish the rate proof, if their assumptions and the new proof are validated.

## Reproduction

All scripts use Python's standard library. From `research/`:

```sh
python verify_carry_potential.py
python sparse_diagnostics.py --draws 100000 --adjacent 50000 --workers 5 --output sparse_diagnostics.json
```

`partner_rarity.py` is the prior exact decoder included unchanged for reproducibility. The verification checks 1,281 compatible small pairs with nonempty aligned comparisons, including 297 zero-discordance pairs, and 15,238 rational state transitions. The new Monte Carlo diagnostic uses omega=1/5, alpha=1/10, six signed shifts and all permissible shorter lengths; exact integer arithmetic decides the good-word cutoff and each candidate, and every hit is rechecked using fractions. There were 500,000 draws, 142,029 good longer words, 21 hits, all |j|=1; observed r/m ranges from 0.18919 to 1/3. None has 0<r<=m/10. The diagnostic cutoff is not the existential theorem cutoff. These finite observations are not probability or asymptotic certificates. Seeds and counts are in the scripts and JSON. Recorded execution time for the diagnostic: 6.62 seconds with five workers.
