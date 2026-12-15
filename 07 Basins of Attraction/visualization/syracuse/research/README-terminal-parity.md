# Parity-resolved terminal fibers and fixed-point renewal

Companion to Section 22 of the collaborative working draft. No convergence theorem or asymptotic geometric decay is claimed. This extension independently computes the full six-state terminal prefix law, not a pruned beam. It retains one extra ternary digit and the parity of the total division exponent. The geometric branches and all energy-map weights are summed by cyclic filters, with downward fixed-point rounding.

## Reproduce

Run in the existing `visualization/syracuse/research/` directory, alongside the preceding integer-fibers extension (particularly `integer_variation.csv`). Requires C++17 with GCC/Clang unsigned 128-bit integer support and Python 3 (standard library only).

```bash
g++ -O3 -std=c++17 terminal_fibers.cpp -o terminal_fibers
./terminal_fibers 15 > terminal_fibers_raw.csv
python certify_terminal_fibers.py
python verify_terminal_fibers.py
python renewal_terminal_diagnostics.py
```

The argument is prefix length `k`; reported energy level is `n=k+1`. The verified run through k=15 took about 12.4 s and 1.0 GiB peak RSS in the test container. k=16 was attempted but hit the execution limit; no output from that incomplete level is used. Work and storage still grow as O(3^(k+1)).

- `terminal_fibers_raw.csv`: exact integer dot-product numerators for all six states, two starting laws, k=0..15.
- `terminal_fibers_certified.csv`: outward-rounded rational intervals for primitive norm, signed terminal pairing and total mass.
- `terminal_renewal_certified.csv`: primitive norms of the g2 exit law and the energy mixture with the j=1 term removed.
- `verify_terminal_fibers.py`: independent exact finite-period sums for 48 state intervals (k=0..3).

State error bounds: for scale P=2^63, energy mixture error per entry <= 3^k(1+5k/3)/P and single g2 error <= 2k*3^k/P. The fiber norm error is <= 2 sqrt(2) times the state error. For difference measures the component error interval length is the sum of the scaled state error bounds; constants in each fiber cancel in the projection. Rational square-root bounds are obtained using integer square roots. The reference checks compare the signed intervals against previous independent energy and moment intervals when available.
