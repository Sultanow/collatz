# Syracuse spectral visualization

Companion code for *Uniform Fourier Energy and Spectral Regularity of the 3-Adic Syracuse Law* (Joshua Farrior and Eldar Sultanow). This replaces the earlier synthetic-data prototype. All numerical figures use computed finite-level Syracuse laws; the stopped-shell figure is an explanatory schematic.

## Reproduction

```sh
python -m pip install -r requirements.txt
python compute.py --n-max 13 --k-max 60 --corr-level 10 --d-max 60 --output data
python plot.py --data data --output figures --html
```

The recursion uses `S_n = 2^{-a}(1+3 S_{n-1}') mod 3^n` and folds the geometric law exactly over the period `L=2*3**(n-1)`. Let `b[k]` be the mass of `1+3*S_{n-1}'` at `2**k mod 3**n`. Then `r[k]=(b[k+1]+r[k+1])/2`, with cyclic indices. The positive cyclic filter computes its unique solution; a full inverse FFT gives the Fourier coefficients with the positive exponential sign used in the paper. There is no Monte Carlo or deliberate geometric truncation. Computation is float64/complex128, not certified interval arithmetic. Checks: normalization, projective consistency, Parseval, and an independent period-sum implementation for levels 1–5. The full distribution requires O(3**n) memory and O(n*3**n) FFT arithmetic; n=13 is the default, not an asymptotic algorithm. Correlations use modular affine permutations and a dot product for each d. The plotted exponent window is not the whole spectrum, but E_n and the numerical global maximum are computed over all unit frequencies at each level. Conjugate partners tie; one representative in the first half of the discrete-log period is reported.

## Export contract (CSV, UTF-8)

- `fourier_coefficients.csv`: `n,xi,k,family,offset,real,imag,magnitude,energy_contribution,phase,is_global_max_tie`. Here `family=k` is a discrete-log coordinate, **not** an established mathematical clustering; `offset=k-n*log2(3)`. Frequencies are canonical and unique within each level, `xi=2**k mod 3**n`. `phase` in radians; `energy_contribution=abs(chi)**2`; the tie flag uses an absolute 1e-13 tolerance. For n=1..13 the export includes k=0..min(60,L-1).
- `primitive_energy.csv`: `n,modulus,primitive_count,E_n,H2,max_magnitude,max_k_representative,max_xi,rms,mass_error,projective_max_error,parseval_abs_error,independent_max_error`. E_n is **unnormalized** sum over all primitive frequencies, not just exported window. RMS=sqrt(E_n/primitive_count). Independent error is blank above level 5.
- `affine_correlations.csv`: `m,d,correlation,v3_d_over_2`. Correlation = `3**m * sum_x p_m(x)*p_m(g_d(x))`, where `g_d(x)=2**d*x+(2**d-1)/3`; even d=2..60, m=1..10.
- `metadata.json`: parameters, arithmetic and consistency residuals. Record the Git commit used in any public paper release. No error residual here is a rigorous rounding certificate.

The plotting module accepts these same columns from alternate computation pipelines. Use only finite, nonnegative magnitudes, one row per (n,k), and consecutive levels for the heatmap; do not silently fill missing frequencies with zero. Future high-depth window-only exports must not claim global maxima or total E_n without a separate full-spectrum computation or proof. Do not mix those with the finite full-spectrum benchmark without labeling their scope.

## Figures

`figures/` includes PDF and PNG exports: Fourier heatmap, 3D scatter, primitive energy, affine correlation heatmap and stopped-shell proof schematic. The HTML scatter is self-contained and rotatable offline. The line in the 3D plot joins computed maximizer representatives only as a visual guide. Figures are numerical evidence, not proof of convergence or of the uniform-energy theorem. The paper's mathematical review status is unchanged.

Suggested repository destination: `07 Basins of Attraction/visualization/syracuse/`. The parent directory is already cited in the manuscript; update to a commit permalink after committing. Upload the figure PDFs into the Overleaf `figures/` folder. No binary upload via Overleaf MCP is assumed.
