# Syracuse arithmetic partner rarity / reverse parity transfer

16 December 2026. Companion to the Farrior–Sultanow working manuscript (v10 framework). The new section proves an exact binary encoding of the tilted words, an affine Hellinger identity and a fixed-carry reduction. High-discordance and zero-discordance sectors have a power saving for suitable small regularization parameters. The sparse nonzero-discordance sector is **open**; neither the higher collision moment nor a convergence rate is proved.

## Overleaf
Upload `research/partner-rarity.tex` to the existing `research/` folder and add the last input immediately after the two preceding sections in `main.tex`:

```latex
\input{research/higher-collision-moments}
\input{research/maximum-tail}
\input{research/partner-rarity}
```

The file contains its own table, with no external image/data dependencies. Cross-references refer to the prior main manuscript and `maximum-tail.tex`. An isolated two-pass AMS article test compiles without LaTeX errors or overfull boxes; expected unresolved references to the preceding sections remain in that test. The live Overleaf connector still rejects the project parameter, so no remote file or full manuscript has been changed or compiled.

## Reproduction
From `research/` (Python standard library only):

```sh
python partner_rarity.py --draws 100000 --all-draws 30000 --omega 0.5 --workers 5 --output partner_results.json
python verify_reverse_parity.py
```

The recorded run took 26.48 seconds elapsed with five worker processes. Each result includes the fixed seed, scales, sample sizes, good-word length bounds, counts by direction and shorter length, raw candidate attrition counters and the aligned discordance counts of each successful pair. The sign of a search in `counts` is from longer to shorter; `hit_details.j` uses the opposite direction in the congruence from shorter to longer. Adjacent-scale experiments include both assignments of the two thresholds to the longer word. The regularization choice is alpha=1/5, omega=1/2. Candidate offset bounds and all word/carry tests are integer exact; the stochastic sampling is not a certificate of probabilities. The Hellinger normalization tests use fractions. The record of 83 matches counts repeat draws and multiple partners, not distinct word pairs. The control draws are uniform target residues, not a surrogate for the tilted target distribution.

## Editorial checks from the blueprints
- The self-loop threshold is p_* = log(3)/log(9/4) = 1.3547556457..., whereas the finite-return pressure root is approximately 1.354749428. The certified upper obstruction is 5419/4000 = 1.35475. Do not equate p_* with the pressure root.
- Typical tilted total per letter is 4/3, not 1.377.
- Reverse integer reconstruction ends at Gamma_1=1; the total then determines a_1. It is not a random independent survival process after the available lift bits have been fixed.
- A specified reverse suffix determines a residue modulo a power of two, not the global surviving candidate. Reduction modulo 3^r determines the early forward contribution, not the final reverse suffix by itself. A small exponent bound O(r) does not by itself remove a modulus.
- The full pair-cylinder mass at lengths k<=l uses Haar factor 3^{-l}, not 3^{-k}. The new square-root tilted identity avoids the amplitude-ratio loss.
- The earlier ternary primitive contraction does not directly bound this positive tilted collision event. The new binary Hellinger identity is a distinct mechanism.
- The recommended Abstract/Problem 13.7/status-table updates from the previous README remain manual if not already applied. The additional status entry for this section should say: `Reverse binary Hellinger identity; sparse-discordance reduction & Exact identities and sufficient reduction; Section~\ref{sec:reverse-partner}`.
