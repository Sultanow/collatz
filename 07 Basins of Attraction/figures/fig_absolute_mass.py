#!/usr/bin/env python3
"""Figure 1 of the journal note (docs/journal/crmath): the absolute backward-mass prediction of
Conjecture 6.1 against the measured basin densities, one point per primitive cycle.

Prediction: (3/log(4/3)) times the mean mass M_d of the levels 60..69 of the backward tree
(Run F, backward_mass.c, per-level output). Measurement: the absolute basin share of Run D
(column "share"). The cycles are the 410 primitive cycles of the 98 maps with at least two
primitive cycles, as in predictions_D70.csv. Nothing is fitted or normalised. Colour: c.

Usage:  python3 fig_crmath_absolute_mass.py [RESULTS_DIR] [OUTPUT_PDF]
        defaults: ../results/landscape  ../docs/journal/crmath/fig1_absolute_mass.pdf
"""
import csv
import math
import os
import statistics
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

src = sys.argv[1] if len(sys.argv) > 1 else "../results/landscape"
dst = sys.argv[2] if len(sys.argv) > 2 else "../docs/journal/crmath/fig1_absolute_mass.pdf"
A, B = 60, 70
KAPPA = 3 / math.log(4 / 3)

mass = {}
with open(os.path.join(src, "backward_mass_D70.csv")) as f:
    for c, m, d, v in csv.reader(f):
        mass.setdefault((int(c), int(m)), {})[int(d)] = float(v)
with open(os.path.join(src, "landscape_shares.csv")) as f:
    share = {(int(r["c"]), int(r["cycle_min"])): float(r["share"]) for r in csv.DictReader(f)}
with open(os.path.join(src, "predictions_D70.csv")) as f:
    keys = [(int(r["c"]), int(r["cycle_min"])) for r in csv.DictReader(f)]

x, y, col = [], [], []
for k in keys:
    m = sum(mass[k][d] for d in range(A, B)) / (B - A)
    x.append(KAPPA * m)
    y.append(share[k])
    col.append(k[0])
dev = sorted(abs(math.log(p / s)) for p, s in zip(x, y))
print(f"{len(x)} cycles; median |log(predicted/measured)| {statistics.median(dev):.4f}; "
      f"median measured/mass {statistics.median(s / (p / KAPPA) for p, s in zip(x, y)):.3f}")

plt.rcParams.update({"font.family": "Liberation Sans", "font.size": 9, "pdf.fonttype": 42})
fig, ax = plt.subplots(figsize=(4.4, 3.6))
sc = ax.scatter(x, y, c=col, s=7, cmap="viridis", vmin=1, vmax=400, linewidths=0)
lo = min(min(x), min(y)) / 1.5
ax.plot([lo, 1.2], [lo, 1.2], color="grey", lw=0.8, ls="--")
ax.set_xscale("log")
ax.set_yscale("log")
ax.set_xlim(lo, 1.2)
ax.set_ylim(lo, 1.2)
ax.set_xlabel("predicted density: 3/log(4/3) \u00b7 mean mass of levels 60\u201369")
ax.set_ylabel("measured basin density")
fig.colorbar(sc, ax=ax, label="c")
fig.tight_layout()
fig.savefig(dst)
print(f"figure written to {dst}")
