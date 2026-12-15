# Syracuse energy research extensions

Experimental tools accompanying the December 2026 working draft. No asymptotic conclusion or machine-checked proof is asserted here. Run from this directory; the angular diagnostics read the original visualization toolkit's `../data` directory.

```bash
python certified_energy.py --self-test
python conditioned_energy.py --self-test
python certified_energy.py --levels 8 --D 56 --A 16 --terminal 7
python certified_energy.py --levels 8 10 13 20 50 200 --D 24 --A 12 --beam 512 --terminal 4
python conditioned_energy.py --n-max 9 --s-max 30 > conditioned.csv
python angular_moments.py --data ../data --output angular_moments.csv
```

Python 3.10+ and NumPy for the composition counter. Exact-rational certificates use an unconditional Cauchy–Schwarz collision bound and charge every omitted transition or state. The dense terminal method is deliberately limited to level seven. At depth 200 the beam interval is enormous: running at high depth is not the same as resolving energy there. The conditional benchmark uses exact composition counts and the coarse projection of the SAME conditional law. The angular diagnostics use floating-point exports, not certified rounding bounds. Existing visualization data are pinned at commit c94f129628d627691d8fdecea94af8acf8748c87.

The Lean file is an uncompiled specification scaffold, not a formalization of the Syracuse theorem. See blueprint.md. Independent proof and priority review remain necessary.
