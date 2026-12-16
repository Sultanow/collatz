# Historical maximum collision tail (16 December 2026)

Companion to Farrior & Sultanow, working manuscript v9. This update adds
first-passage regularization, a sufficient cylinder-overlap estimate, a
one-sided equivalent tail criterion and a fixed-point lower obstruction.
The outstanding arithmetic partner rarity estimate is open. The proof uses
the stopped-shell and cap bounds already in the manuscript; no external
expert audit or Lean verification is claimed.

## Overleaf
Upload `research/maximum-tail.tex` to the existing `research/` folder and
insert immediately after the previous higher-collision input in `main.tex`:

```latex
\input{research/higher-collision-moments}
\input{research/maximum-tail}
```

The file contains its own table, with no external image/data dependencies.
It passed an isolated two-pass LaTeX compile using the existing AMS-style
macros; cross-references to the main manuscript require the full compile.
Live Overleaf fetch remains unavailable due to connector argument validation.

Recommended editorial changes (not automatically applied):
- Abstract: replace the old single-loop bound wording with `a first-return
  pressure certificate proves divergence for $p\geq5419/4000$`.
- Problem 13.7: replace the open interval `$1<p<p_*$` by `$1<p<5419/4000$`.
- In the status table update the higher-moment row to `Open for $1<p<5419/4000$;
  Propositions~\ref{prop:moment-pressure}, \ref{prop:typical-cylinder-overlap}
  and Theorem~\ref{thm:positive-tail-criteria}`. The latter is a reduction,
  not a resolution of the higher-moment problem.
- In Section 13.5 use `w_j=2\cdot4^{-j}` and in the geometric filter sum
  `2\cdot4^{-j}` if explicit multiplication is preferred.
- Distinguish the self-loop obstruction `p_* = log(3)/log(9/4) = 1.3547556457...`
  from the numerical finite-pressure root `1.354749428...` and the certified
  obstruction `p_0 = 5419/4000 = 1.35475`.

## Reproduction
From `research/`:

```sh
g++ -O3 -std=c++17 maximum_tail.cpp -o maximum_tail
(echo n,b,q,mass_numerator,dot_numerator,j1_dot_numerator
 for n in 3 5 8 10 12 13 14 15 16; do ./maximum_tail "$n" 1 6; done
 ./maximum_tail 17 1 3
 ./maximum_tail 17 4 6) > maximum_tail_raw.csv
python certify_maximum_tail.py
```

The n=17 computation needs substantial RAM (about 3.4 GiB observed for the
last three thresholds) and can be slow, particularly for smaller thresholds
using the memory-saving random-access chart filter. At all computed levels,
integer threshold tests omit only branches for which future passage is
impossible. The full unrestricted suffix and infinite shift mixture use
periodic downward fixed-point filters. `maximum_tail_certified.csv` gives
outward decimal intervals, exact crossing probabilities and exact tilted
coverage. The Python script checks all 60 scalar masses independently and
12 small-depth direct rational moments (including their j=1 terms).
Numerical certificates are finite-level only. No uniform power saving is
claimed. Timing log contains the split level-17 run; the first attempt for
all six thresholds timed out after finishing 2,4,8, and a separate run
completed 16,32,64.
