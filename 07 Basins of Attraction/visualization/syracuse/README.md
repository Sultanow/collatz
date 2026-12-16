# Syracuse higher collision moments — 16 December 2026

## Overleaf integration
The live connector rejected its documented `project_id` argument at the backend, while the alternative `projectId` was rejected at the tool schema. No live project edits were made. This patch is a proposed extension for the Farrior–Sultanow manuscript following the existing qualitative-limit section. Upload:

- `research/higher-collision-moments.tex`
- `figures/higher-collision-moments.tex`

In `main.tex`, immediately after `\input{research/qualitative-limit}` add:

```latex
\input{research/higher-collision-moments}
```

The extension uses the existing theorem environments, macros and labels `lem:overlap-jmd`, `lem:capped-sup`, `lem:capped-mix`, `prop:collision-moment-rate`. No existing text is replaced. Update the abstract/status table after confirming the new propositions: finite-depth moment dichotomy; first-return pressure obstruction at p0=5419/4000; equivalent positive historical-maximum collision-tail criterion, with higher-moment finiteness still open. The patch and its figure were compiled in an isolated amsart harness with reference stubs, not the full live manuscript.

## Reproduction (GitHub: visualization/syracuse/)
The `research` folder contains the moment and simultaneous-density-tail calculations, exact return enumeration, integer certificate, checks and data. Copy these files into the existing research folder. `exact_return_cycles.py` is the unchanged helper from the previous return-cycle package; retain the identical existing file if already present. The old `energy_increment_reference.csv` is a copy of the prior certified integer_variation.csv used for the descriptive fits.

```sh
cd research
g++ -O3 -march=native -fopenmp -std=c++17 higher_collision.cpp -o higher_collision
OMP_NUM_THREADS=5 ./higher_collision 17 > higher_collision.csv
OMP_NUM_THREADS=5 ./higher_collision 17 tails > higher_collision_tails.csv
python moment_pressure.py
python verify_higher_collision.py
python fit_energy_increments.py
```

To compare with the previous energy intervals, optionally pass the previous ZIP to `verify_higher_collision.py` as the first argument. The exact return counts are produced by enumerating all compositions at k<=8, D<=k+14 and checking rational transitions. `verify_higher_collision.py` verifies all dyadic weight lower bounds by integer powers and their sum > 1, plus the strict comparison of p0 with p*. The pressure root near 1.354749428 is only a numerical diagnostic; the certified rational bound is 1.35475.

The full moment calculation uses fixed-point input probabilities, double-precision powers, geometric block filtering with 32 future terms and double-precision reductions. The two error-bound columns refer to the mathematical filter and lag tail for the rounded density, not full rounding intervals. The tail diagnostic uses strict threshold tests on rounded densities. Neither finite experiment proves asymptotic bounds. The rate fit uses existing certified increment midpoints, not a new estimate of I. All proofs are proposed for joint verification; the stopped-shell theorem remains subject to expert review.
