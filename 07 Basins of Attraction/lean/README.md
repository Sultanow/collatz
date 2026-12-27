# Lean 4 foundation for Same Shadows, Different Forests

## Scope (intentionally narrow)

The Lean files formalise the **accelerated integer map** `step c n` and prove:

1. `step_two_mul`: every target `a` has even predecessor `2*a`;
2. `step_eq_iff`: for odd `c`, every immediate predecessor is either `2*a`
   or an odd integer `n` satisfying `3*n+c=2*a`;
3. `mem_predecessors_iff`: the finite predecessor enumerator is complete;
4. `step_pos`: the accelerated map preserves positive inputs for `c >= -1`;
5. `reachesWithin_succ_iff`: finite-horizon hitting events obey an exact recursion;
6. `finite_hitting_mass`: weighted counts over any finite sample obey that recursion.

**Not proved here:** existence or positivity of logarithmic/natural densities,
`h(a)` potential existence, infinite-level basin conservation, GGM/Mazur/El
Jaouhari results, coupling/renewal lemmas, Theorem 2, or tail estimates.
The finite weighted identity must **not** be described as a formalisation of
those analytic claims.

`step` has domain `Int`; the positive-input forward invariance of the range
`c >= -1` is made explicit by `step_pos`.

## Version pinning and local verification

The toolchain is Lean **v4.35.0**; Mathlib uses its corresponding **v4.35.0**
release commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. Once dependencies resolve, commit the generated `lake-manifest.json`
so the exact Mathlib Git revision and transitive dependencies are locked.

Run in this directory:

```bash
lake update
lake exe cache get
lake build CollatzBasins
lake env lean AxiomAudit.lean
lake check
python tests/smoke_check.py
```

On Windows PowerShell, use the same `lake` commands after installing elan
through the official Lean 4 / VS Code extension.

On every push and pull request, GitHub Actions rejects proof placeholders,
explicit axioms and native evaluation, checks that every module is imported,
runs the arithmetic smoke tests, builds all modules and enforces the axiom audit.
The independent sandboxed replay (`lake check`) runs only when the workflow is
started by hand with `deep_check` enabled. **Do not call a result Lean-certified
until these checks are green.** Protect `master`
if possible and require the `kernel-check` workflow before merging.

## Current verification status

**Kernel-checked foundation snapshot:** The GitHub Actions workflow
[`collatz-lean`](https://github.com/Sultanow/collatz/actions/workflows/collatz-lean.yml)
succeeded at commit [`4ec912525812afb5d85f6a47450a7b5550821dda`](https://github.com/Sultanow/collatz/commit/4ec912525812afb5d85f6a47450a7b5550821dda)
(2026-11-15; Lean v4.35.0; Mathlib `56a005855ea17e0b0958f73ec801ae140b0a1679`).
The build and `lake check` succeeded; the source scan found no unfinished
proof declarations, and the audit reported only `propext`, `Quot.sound`,
and `Classical.choice` for the declarations checked in that run.

**Carry-potential modules:** The push workflow succeeded with `MassPotential`
and `CarryAlgebra` at commit
[`bb86ca3`](https://github.com/Sultanow/collatz/commit/bb86ca31572025c4ac775e8d43d5fcb04a9bf3cc)
(2026-12-19) and with `OffsetSpacing` at commit
[`fd6b96e`](https://github.com/Sultanow/collatz/commit/fd6b96e62ce3f28aab9d0853c96edafc7dc71d09)
(2026-12-23; 59 theorems in the axiom audit, only `propext`, `Classical.choice`
and `Quot.sound`) and with `TiltedAggregation` at commit
[`fe8d3c0`](https://github.com/Sultanow/collatz/commit/fe8d3c07a4987ded2dc7c82f61292b95ee460fb8)
(2026-12-23) and with `PositiveEnergy` at commit
[`2f54d3e`](https://github.com/Sultanow/collatz/commit/2f54d3ef4b6cd6a882c6dc24b12f8f76b9528bb6)
(2026-12-23) and with `RecordMoments` at commit
[`b2ff653`](https://github.com/Sultanow/collatz/commit/b2ff653a91a803d83078f1f97ac7c10f34875059)
(2026-12-23), and with the constant `π²/2` in `TiltedAggregation` at commit
[`b1bfeac`](https://github.com/Sultanow/collatz/commit/b1bfeaccdfc3e5fd1d9b0ff455b44a81705bb739)
(2026-12-23), with `QuarterShift` at commit
[`d53ea93`](https://github.com/Sultanow/collatz/commit/d53ea93e2e81b92b3c8afcb2f605efbd9c9709f8)
(2026-12-23), with `CapBound` at commit
[`7ebe0ae`](https://github.com/Sultanow/collatz/commit/7ebe0ae7c8ab4c56ea6cf5b6cd2cb09a0052a1be)
(2026-12-23), with `FirstPassage` at commit
[`7c17773`](https://github.com/Sultanow/collatz/commit/7c1777347032d294c4d56c6c4f4a6ebf96cb972f)
(2026-12-23), with `BinaryCode` at commit
[`e7b44a4`](https://github.com/Sultanow/collatz/commit/e7b44a4117651ca1e71908c2327c95662483c603)
(2026-12-23), with `CodeTail` at commit
[`f15edfe`](https://github.com/Sultanow/collatz/commit/f15edfec23dd6b953db1c866559ad4558c7b4f48)
(2026-12-23), with `CarryShift` at commit
[`53a6e22`](https://github.com/Sultanow/collatz/commit/53a6e222ead2624dde882013ebe6759b3ef7dfda)
(2026-12-26), with `StrippedLemma` at commit
[`c53f4f7`](https://github.com/Sultanow/collatz/commit/c53f4f755c71441b90f4c26f22f0ebf7b57117ae)
(2026-12-26), with `Hellinger` at commit
[`3ba6b50`](https://github.com/Sultanow/collatz/commit/3ba6b50c65e6fec97ad1dff9906e0775c9f4ee29)
(2026-12-26), with `FixedCarry` at commit
[`fff137e`](https://github.com/Sultanow/collatz/commit/fff137e4eaffae16a395ae08443e8847025d0adc)
(2026-12-26), with its unrestricted bound at commit
[`65f9f53`](https://github.com/Sultanow/collatz/commit/65f9f5348cb875e584c30457cc13e73bd865c898)
(2026-12-26) and with `CarryCount` at commit
[`718989a`](https://github.com/Sultanow/collatz/commit/718989a4ed12148e5e4e91b5bd9ce8bce67708c9)
(2026-12-26), with `RawContraction` at commit
[`e5a779a`](https://github.com/Sultanow/collatz/commit/e5a779a681d5d13f7b44e52b8459879fdaf7d187)
(2026-12-27) and with `PathBridge` at commit
[`bd24cd9`](https://github.com/Sultanow/collatz/commit/bd24cd9860e4cd7ea94d5c2e52912d15b8528722)
(2026-12-27). The manual sandboxed replay was not run at these commits.

**Certification boundary:** This records the precise commits above, not all
future changes to `master`. Later-added modules require their own successful
kernel-check run and commit-specific reference. The formalised results are
finite predecessor/hitting identities; logarithmic-density existence,
renewal/coupling results, the Syracuse profile and asymptotic tail bounds are
**not** covered by this certificate.

The next formalisation milestones are: disjoint predecessor-basin
partition for nonperiodic targets, finite backward-level flow, and then
an explicitly axiom-tracked interface for logarithmic-density existence.

## Carry-potential modules (Farrior–Sultanow)

`CollatzBasins/MassPotential.lean`, `CollatzBasins/CarryAlgebra.lean`,
`CollatzBasins/OffsetSpacing.lean`, `CollatzBasins/TiltedAggregation.lean`,
`CollatzBasins/PositiveEnergy.lean`, `CollatzBasins/RecordMoments.lean`,
`CollatzBasins/QuarterShift.lean`, `CollatzBasins/CapBound.lean`,
`CollatzBasins/FirstPassage.lean`, `CollatzBasins/BinaryCode.lean`,
`CollatzBasins/CodeTail.lean`, `CollatzBasins/CarryShift.lean`,
`CollatzBasins/StrippedLemma.lean`, `CollatzBasins/Hellinger.lean`,
`CollatzBasins/FixedCarry.lean`, `CollatzBasins/CarryCount.lean`,
`CollatzBasins/RawContraction.lean`, `CollatzBasins/PathBridge.lean`,
`CollatzBasins/CarryRaw.lean`, `CollatzBasins/OverlapModel.lean`,
`CollatzBasins/NearShift.lean`, `CollatzBasins/NearSum.lean`,
`CollatzBasins/OverlapTail.lean`, `CollatzBasins/CarryOverlapPower.lean`,
`CollatzBasins/GoodPassages.lean` and `CollatzBasins/HaarModel.lean` support
the paper *Carry-Potential Contraction and Superpolynomial Convergence of
Primitive Fourier Energy for a Critical 3-Adic Self-Similar Measure*.

**Formalised:**
1. `mass_potential_contraction`: for nonnegative row-finite kernels `E`, `D` with
   `(E + D) 1 ≤ 1`, `0 ≤ λ ≤ 1`, a positive `F` with `E^K F ≤ γ F` and
   `F y ≤ e^c F x` along every transition,
   `(E + λD)^K F^θ ≤ max(γ^θ, θγ^θ + λe^{cθK}) F^θ`;
   `exists_contraction_exponent` and `raw_contraction` give a factor below one
   for `γ < 1`, `λ < 1`;
2. `expectation_split`, `block_drift_constant`: the finite last step of the
   block-drift estimate;
3. `step_relation`, `absorbing`, `lattice_step`: exact update, absorbing identity
   state and lattice preservation of the stripped carry transfer;
4. `pot_step`: `|V(q',t') - V(q,t)| ≤ log 4` for `V(q,t) = log(1 + |t|/max(1,3^q))`;
5. `endpoint_bound`, `pot_endpoint`: `V ≤ (4j+3) log 2` from the stated size
   bounds of the terminal iterates and the removed shift;
6. `hellinger_lambda`, `hellinger_lambda_lt_one`, `hellinger_unequal_normalized`;
7. `no_closed_finite_set`: combinatorial core of the non-atomicity argument;
8. `offset_spacing` (Table 1, row 1; imported in the paper as Lemma 2.1(1)):
   distinct words of equal length and division total whose offsets lie in the
   same 3-adic cylinder, i.e. `B_w - B_v = 3^k m / 2^e`, satisfy
   `|V_w - V_v| ≥ 2`; with `numer_snoc`, `numer_odd`, `numer_injective` for the
   odd integer numerator `Γ_w = 2^D B_w` and `normOffset_eq` for `V_w = Γ_w / 3^k`;
9. `tilted_aggregation` (Table 1, row 2; Lemma 2.1(2)): for a finite family `W` of
   words of length `k`, `3^{-k} Σ_r (Σ_{cylinder k w = r} A_w)^2 ≤ (π^2/2) Σ_{w∈W} P_*(w)(1 + V_w^2)`
   with the tilted law `P_*(w) = Π 3·4^{-aᵢ}`; the left side is `‖Σ_{w∈W} A_w 1_{I_w}‖₂^2`
   written as a sum over the residue classes mod `3^k`. Ingredients: `sum_sq_succ_le_spaced`
   (`Σ_{l≤N} l^2 ≤ Σ (1 + V^2)` for 2-spaced offsets) and `geometric_mult_sq`
   (`(Σ u_d N_d)^2 ≤ 3c Σ_d u_d^2 Σ_{l≤N_d} l^2`, with `c = π^2/6` from `hasSum_zeta_two`).
   The constant `π^2/2` sharpens the `π^2` of the paper (improvement by J. Farrior).
   Not formalised: the identification with the Haar `L²` norm on `ℤ₃` and the passage
   to infinite families.
10. `positive_energy` (Table 1, row 4; equation (2.2)): with the geometric exponent
   law `P(a = j) = 2^{-j}`, `law n x = P(S_n ≡ x mod 3^n)`, `H2 n = 3^n Σ_x law(x)^2` and
   `Cor n h = 3^n Σ_x law(x) law(h x)`,
   `H2 (n+1) = H2 n + Σ_{j≥1} 2·4^{-j} Cor n (g_{2j})`, `g_d(y) = 2^d y + (2^d - 1)/3`;
   all sums are in `ℝ≥0∞`, and `sum_law` shows that `law n` is a probability distribution.
   Ingredients: the self-similarity `res_cons`, the mod-3 compatibility `cons_eq_iff` and
   the regrouping `geom_pair_sum`. Not formalised: the identification of these finite sums
   with the Haar integrals of `f_n = 3^n law n` on `ℤ₃`.
11. `record_moment_bound` (Table 1, row 3; Lemma 2.1(3)): under the tilted law
   `P_*(a = j) = 3·4^{-j}`, on the record event `A_k = max_{i≤k} A_i`,
   `E_*[V_k^p 1_{Rec_k}] ≤ (p / (3(1 - t̄)))^p` for all `p ≥ 1` and `k`, with
   `t̄ = 245361/258500 ≥ E_*[(3·2^{-a})^{-1/2}]` (`theta_le`). Ingredients:
   `normOffset_eq_sum` (`V_k = (1/3) Σ A_i/A_k`), the weighted power mean
   `pow_sum_le_weighted` and the suffix factorisation `tsum_suffix_prod`. Nothing is left
   unformalised in this statement.
12. `quarter_shift` (Table 1, row 5, finite-level core of Appendix A.5): with `law` as in
   item 10, `4⁻¹ · law n x ≤ law n (x/4)` for every `n` and every residue `x` modulo `3^n`,
   iterated in `quarter_shift_pow`; `law_eq_zero_of_three_dvd`: `law (n+1) x = 0` for
   `x ≡ 0 mod 3`; `orderOf_four`: the order of `4` modulo `3^(n+1)` is `3^n` (from Mathlib's
   `ZMod.orderOf_one_add_prime`). Not formalised: the passage to the density `f`, the
   ergodicity argument and the overlap bound itself, which Appendix A.5 proves in writing.
13. `cap_sup_bound` (Table 1, row 9, first paragraph of Appendix A.6): every finite family
   of words of length `n` in one cylinder whose prefix multipliers are all at most `b`
   carries `Σ A_w ≤ (7n + 1) b (1 + n/6) + 1`. Ingredients: `offset_eq_sum`
   (`B_w = (1/3) Σ A_{w.take i}`), the multiplicity bound `card_mul_le` from the offset
   spacing, `cap_multiplicity` (one total: `Σ A_w ≤ b (1 + n/6)`) and the Chernoff tail
   `chernoff_tail` (totals `D > 8n`: `Σ A_w ≤ 1`). Not formalised: the identification of
   `P_n σ_b` with these sums and the `L¹`/`L^r` half of Appendix A.6, which uses Tao's
   mixing estimate.
14. First passages (Table 1, row 10, combinatorial part of Appendix A.7): a word `w` with
   `A_w > b` whose proper prefixes all have multiplier at most `b` ends with exponent `1` and
   has `b < A_w ≤ 3b/2` (`first_passage_shape`), is a record (`first_passage_isRecord`), has
   suffix cap `2b/A_w ∈ [4/3, 2)` (`first_passage_cap`) and is a first passage over at most
   one dyadic level `2^s` (`first_passage_dyadic_unique`). `shell_iff` is the shell identity
   at finite horizon: all prefix multipliers of `w ++ v` are at most `2b` exactly when all
   prefix multipliers of `v` are at most `2b/A_w`. Not formalised: the independence of the
   suffix and the resulting identity of subdensities.
15. `code_numer` (Lemma 5.1, exact reverse binary coding): on `x = N/3^m` the map
   `T(x) = 3^β (x - β)/2`, `β = x mod 2`, acts on the numerator by `step m` and the parity of
   `x` in `ℤ₂` is that of `N` (`step_spec`). For `X_w = Γ_w/3^{k-1}` the first `D` bits are
   `1 0^{a_k-1} ⋯ 1 0^{a_1-1}` and the `D`-th iterate is `0` (`code_zero`: all later bits
   vanish); `weight_wordCode`: the bit weights `3/4`, `1/4` multiply to `3^k 4^{-D} = P_*(w)`;
   `wordCode_injective` and `wordCode_decode`: at fixed `D` the coding is a bijection between
   compositions of `D` and `0/1` strings of length `D` beginning with `1`. The same statement
   for `X_w` in the ring of 2-adic integers is in item 19.
16. `iterate_bound` (size of the endpoint iterates in the proof of Lemma 6.1(3)): if the code
   of `x = N/3^m` ends within `L` bits, `(step m)^[L] N = 0`, then `0 ≤ x ≤ 2^L - 1`
   (`iterate_mem_Icc`); with `L = 2j`, `|x| ≤ 4^j` (`abs_le_four_pow_real`), which is the
   hypothesis `hx`, `hy` of `endpoint_bound`.
17. The removed shift of the integer carry (Section 5.3 and Lemma 6.1(2),(3)): the relation
   `y = 2^d 3^{q_*} x + t_* + C_*` between `X_w` and `X_v` in both orientations
   (`relation_pos`, `relation_neg`); the code lengths `|D_x - (D_y - d)| = 2|j|`
   (`abs_code_length`); `v₂(c_j) = min(0, 2j)` (`padicValRat_cj`) and `v₂(C_*) = d + m`
   (`val_shift_pos`, `val_shift_neg`); each output bit multiplies the shift by `3^b/2` while
   `(q, t)` follows the stripped transfer (`shift_step`), so its valuation after `i` steps is
   `d + m - i` (`val_shift_iter`); and at the endpoint `|C_m| ≤ 4^{|j|} - 1`
   (`endpoint_shift_pos`, `endpoint_shift_neg`), sharper than the hypothesis
   `|C_m| ≤ 4^j (1 + 4^j)` of `endpoint_bound` (`le_paper_bound`). The ones read from `y` are
   at most the length of its word (`count_one_take_wordCode`).
18. `stripped_carry_pos`, `stripped_carry_neg` (Lemma 6.1, complete, for the two
   orientations `e ≥ 0` and `e < 0`): for nonempty words with positive exponents, `j ≠ 0`,
   an integral carry `Z` and `m = min(D_x, D_y - d)`, the states `(q_i, t_i)` of the stripped
   transfer satisfy the decomposition (6.1), `t_i ∈ 3^{min(q_i,0)} ℤ`, `(q_i, t_i) ≠ (0, 0)`
   for `i ≤ m`, and for `i < m` the bits of `x_i` and `y_i` differ exactly when the integer
   `3^{-min(q_i,0)} t_i` is odd (`Stripped`), and
   `V(q_m, t_m) ≤ (2|j| + 1) log 2` (`Stripped.potential_sharp`; `Stripped.potential` is the
   weaker constant `4|j| + 3` of earlier versions of the paper). `state_align` and `state_joint` identify the state with the
   alignment and with the update (6.2). The iterates are those of `T` on numerators over
   `3^{k-1}` as in item 15.
19. `hellinger_identity` (Proposition 5.2, on Mathlib's `ℤ_[2]`): for a 2-adic unit `u`,
   `t ∈ ℤ_[2]` and `N ≥ 0`, the sum of `√(π_N(x) π_N(u x + t)) λ^{-r_N}` over `x mod 2^N` is
   `1`, with `λ = √3/2`; `hellinger_mass_le`: the sum of `√(π_N(x) π_N(u x + t))` over
   `{r_N ≥ R}` is at most `λ^R`. The proof uses the symmetric form `sum_term_affine` for two affine
   images `v z + s`, `u z + t`. `bits_eq_iff`: the first `N` bits determine `x mod 2^N` and
   conversely, so the sums do not depend on the representatives (`term_congr`).
   `T_of_numer`, `code_of_numer` identify `T` on `ℤ_[2]` with `step m` on numerators, and
   `code_X`, `iterate_X`, `piN_X` are Lemma 5.1 for `X_w ∈ ℤ_[2]`.
20. `fixed_carry_pos`, `fixed_carry_neg` (Proposition 5.3, for the two orientations
   `e ≥ 0` and `e < 0`): for fixed lengths `k, l`, totals `D_w, D_v`, shift `j` and integral
   carry `Z`, and any finite set of compatible pairs (`Compatible`), the pairs with at least
   `R` discordances between the `m` bits of `x` and the bits `d, …, d + m - 1` of `y`
   (`m ≤ D_x`, `d + m ≤ D_y`) have total weight `A_w A_v 3^{-l} = 3^k 2^{-D_w-D_v}` at most
   `3^{-(l-k)/2} λ^R`. The core is `matching_bound`: if `y = 2^d u x + t` with a 2-adic unit
   `u` and the `x`-codes of length `D_x` and the `y`-codes of length `D_y` are distinct, the
   Hellinger mass of these pairs is at most `λ^R`; the proof groups the pairs by
   `x mod 2^m` (`sum_piN_class`), applies Cauchy–Schwarz in each class and then
   `hellinger_mass_le`, after the alignment `T^d (2^d z + t) = 3^s z + T^d t`
   (`T_iter_two_pow`). `fixed_carry_core` obtains the common translation `t` from the rational
   relation of item 17 through the embedding `ℤ_[2] → ℚ_[2]`, and `X_inj` turns the
   injectivity of the binary code (item 15) into distinct codes of the pairs.
   `fixed_carry_total` is the unrestricted bound: all compatible pairs together have weight at
   most `3^{-(l-k)/2}`, in both orientations and with no condition on the code lengths, also
   when `d > D_y` (`matching_total`: Cauchy–Schwarz and `sum_piN_le` on both sides).
21. Lemma 5.4 with explicit constants (`CarryCount`). A word is good at the scale `s` for
   `ω, α` (`Good`) if `(1-ω) log s / μ_* ≤ ℓ(w) ≤ (1+ω) log s / μ_*` and `V_w ≤ s^α`, with
   `μ_* = log 3 - (4/3) log 2 > 0` (`muStar_pos`). For scales in `[b, c]`, `c ≤ b^{1+δ}`:
   both lengths are at most `(1+ω)(1+δ) log b / μ_*` (`length_le`) and
   `l - k ≤ (2ω + δ + ωδ) log b / μ_*`, with no additive constant (`length_diff`); for a
   compatible pair of good first passages (`FirstPassage.IsFirstPassage`) with `k ≤ l`,
   `b ≥ 1` and `α, δ ≥ 0`, `|Z| ≤ 3 · 3^{l-k} 4^{|j|} b^{δ+(1+δ)α}` (`carry_bound`), so the
   admissible carries are at most `6 · 3^{l-k} 4^{|j|} b^{δ+(1+δ)α} + 1` in number
   (`carry_count`); and `min(D_x, D_y - d) ≥ min(D_w, D_v) - 2|j|` in both orientations
   (`compared_bits_pos`, `compared_bits_neg`). The real-arithmetic core is `carry_core`.
22. `raw_contract` (Proposition 6.4, `RawContraction`): the mass-potential lemma (item 1) applied
   to the stripped transfer on the lattice states `(q, τ) ∈ ℤ × ℤ`, `t = τ 3^{min(q,0)}`. The
   equal-bit kernel `Ek` (weights `1/4`, `3/4`, acting at even `τ`) and the unequal-bit kernel
   `Dk` (weights `1/2`, `1/2`, acting at odd `τ`) are killed at `(0,0)`; the next state is given
   by `lattice_step` (item 3), so `tr (next s a b) = tNext` (`tr_next`). Proved:
   `(E + D) 1 ≤ 1` (`sub_markov`), at most one kernel acts at each state (`exclusive`), every
   transition reads a parity-compatible bit pair (`transition`), and
   `F(y) ≤ e^{log 4 / K} F(x)` along transitions for `F = exp(-V/K)` (`step_bound`, from
   `pot_step`). Given the block drift `E^K F ≤ γ F` at every state `≠ (0,0)` with `K ≥ 1` and
   `γ < 1` (Lemma 6.2, a hypothesis), there are `θ, ρ ∈ (0,1)` with
   `(Ek + λ Dk)^K g ≤ ρ g` for `g = exp(-θ V / K)`, `λ = √3/2`, and
   `(Ek + λ Dk)^r g ≤ 4^{θ r / K} g` for every `r`.

23. The path bridge (`PathBridge`), the first half of Proposition 6.5. `SRel s x y` is the
   stripped relation `y = 3^q x + τ 3^{min(q,0)}` of the lattice state `s = (q, τ)` in `ℤ_[2]`,
   written as `3^{max(-q,0)} y = 3^{max(q,0)} x + τ`. The bits satisfy `a + τ - b ≡ 0 mod 2`
   (`srel_parity`), and `T x, T y` are in the relation of `next s a b` (`srel_step`, from the
   integer form `two_mul_next` of the lattice update); `st i s x y` is the state after `i`
   joint steps (`srel_st`). At a state `≠ (0,0)` the raw transfer `E + λ D` has the successors
   `next s a (pb s a)`, `a = 0, 1`, with the Hellinger weights `√(π(a) π(pb s a))`
   (`kernel_eval`). `bridge`: for a finite family of pairs in the relation of `s` with distinct
   `x`-codes of length `m` whose paths avoid `(0,0)` for `m` steps, and every `G ≥ 0`,
   `Σ √(π_m(x) π_m(y)) G(st m s x y) ≤ (E + λ D)^m G (s)`. `kernel_iterate`: the two bounds of
   `raw_contract` give `(E + λ D)^m G ≤ 4^θ ρ^{⌊m/K⌋} G` for every `m`.

24. `carry_raw` (Proposition 6.5, `CarryRaw`): given the block drift of Lemma 6.2, there are
   `θ, ρ ∈ (0,1)` (those of `raw_contract`) such that, for fixed lengths, totals, `j ≠ 0` and
   carry `Z`, every finite set of compatible pairs has total weight at most
   `4^θ 2^{θ(2|j|+1)/K} ρ^{⌊m/K⌋} 3^{-(l-k)/2}`, in both orientations (`carry_raw_pos`,
   `carry_raw_neg`), with `m = min(D_x, D_y - d)`. The three representations are identified:
   relation (6.1) at `i = 0` is the stripped relation of `σ₀ = toLat (state d)` modulo `2^m` in
   `ℤ_[2]` (`srel_start`, `srel_of_mod`); the bridge states are the stripped states,
   `st i σ₀ x (T^d y) = toLat (state (d + i))` for `i ≤ m` (`st_state`, from `state_joint`,
   lattice (1) and parity (2)), so actual paths are never killed and end with
   `g ≥ 2^{-θ(2|j|+1)/K}` (`g_endpoint`, from (3)); the starting state depends only on the first
   `d` bits of `y` (`state_common`). `raw_core` groups the pairs by `x mod 2^m`, applies
   Cauchy–Schwarz in each class and the path bridge to one representative per class.
25. The finite overlap model of Section 4.3 (`OverlapModel`), the first part of Theorem 6.6.
   On residues modulo `3^N`, `H W x = Σ_{w ∈ W} A_w 1_{I_w}(x)` with the cylinder `I_w` of
   `TiltedAggregation`, `g j x = 4^j x + (4^j - 1)/3` and `integ N f = 3^{-N} Σ_{x < 3^N} f x`.
   For all depths `≤ N`, `integ_overlap` gives
   `∫ H_W (H_{W'} ∘ g_{2j}) = Σ_{w, v compatible} A_w A_v 3^{-max(ℓ(w), ℓ(v))}`, the counting
   identity before Proposition 4.3 (`card_pair` counts the residues in two cylinders);
   `sum_g_mod` shows that `g_{2j}` permutes the residues, so `integ_overlap_le` bounds one shift
   by `‖H_W‖₂ ‖H_{W'}‖₂`; `integ_sq_le` gives `‖H_W‖₂² ≤ n (π²/2) Σ_{w ∈ W} P_*(w)(1 + V_w²)`
   for a family with `n` lengths, `sum_tiltedProb_le` tilted mass at most one per length, and
   `integ_sq_le_uniform` `‖H_W‖₂² ≤ n² (π²/2)(1 + B²)` when `V_w ≤ B` on the family.
26. Near shifts at fixed lengths (`NearShift`), the first half of the proof of Theorem 6.6.
   Two cylinders that meet after `g_{2j}` give a compatible pair of Section 5 with an integral
   carry: `Z = Ypos/3^k` with the shorter word first (`compatible_of_compat_le`), and, when the
   word of `H_b` is the longer one, `Z = Yneg/3^l` with the roles swapped and the shift `-j`
   (`compatible_of_compat_ge`). First passages over one level with one length have one division
   total (`sum_eq_of_first_passage`). `class_bound` bounds one carry class by Proposition 6.5
   where `min(D_x, D_y - d) ≥ 0` and by Proposition 5.3 otherwise, with the factor
   `ρ^{⌊(min(k,l) - 2|j|)/K⌋}`. `near_shift_core`: for good first passages over levels `s` and
   `t` in `[b, c]`, `1 ≤ b`, `c ≤ b^{1+δ}`, a shift `j ≥ 1` and lengths `k, l`, the overlap
   `Σ A_w A_v 3^{-max(k,l)}` over the compatible pairs is at most
   `(6·3^{|l-k|} 4^j b^{δ+(1+δ)α} + 1) · 3^{-|l-k|/2} · 4^θ 2^{θ(2j+1)/K} ρ^{⌊(min(k,l)-2j)/K⌋}`,
   given the conclusions of `raw_contract`; `near_shift` takes `θ ∈ (0,1)` and `ρ ∈ [0,1)` from
   the block drift of Lemma 6.2.
27. The near shifts summed (`NearSum`), the near-shift half of the proof of Theorem 6.6. The
   overlap integral at one shift splits into the overlaps at fixed lengths
   (`integ_eq_lengths`); the weight `w_j = 2·4^{-j}` cancels `4^j` (`weighted_near_le`), and
   `near_sum_core` bounds `Σ_{1≤j≤J} w_j ∫ H_W (H_{W'} ∘ g_{2j})` by
   `J n n' · 14 b^{δ+(1+δ)α} 3^{G/2} 4^θ 2^{θ(2J+1)/K} ρ^{⌊(L₀-2J)/K⌋}` when all length gaps are
   at most `G` and all lengths at least `L₀` (`n, n'` the numbers of lengths). `near_power`
   takes `G`, `L₀` and the numbers of lengths from the length range of good first passages
   (`gap_le`, `ceil_le_length`, `card_lengths_le`) and `J = ⌊ε₀ log b⌋`: for `0 ≤ ω ≤ 1/4`,
   `0 ≤ ε₀ ≤ 1/(8μ_*)` and `2θε₀ log 2 / K ≤ c₀|log ρ'|/(4K)`, with `c₀ = 1/(2μ_*)` and
   `ρ' = max(ρ, 1/2)`, the near shifts contribute at most
   `14 ε₀ (1 + (1+ω)(1+δ)/μ_*)² 4^θ 2^{θ/K} ρ'^{-1} (1 + log b)³ b^{ξ₀-κ₂}`,
   `ξ₀ = δ + (1+δ)α + (2ω+δ+ωδ) log 3/(2μ_*)`, `κ₂ = 3c₀|log ρ'|/(4K)`. Items 26 and 27 hold for
   both assignments of the levels `s, t ∈ [b, c]` to the two families.
28. The shift tail (`OverlapTail`), the end of the proof of Theorem 6.6. `sum_wj_Ioc_le`:
   `Σ_{J<j≤n} w_j ≤ (2/3) 4^{-J}`. `far_shift_le` bounds one shift by Cauchy–Schwarz and the
   uniform `L²` bound of item 25, and `tail_le` gives
   `Σ_{J<j≤n} w_j ∫ H_W (H_{W'} ∘ g_{2j}) ≤ (2/3) 4^{-J} n n' (π²/2)(1 + B)(1 + B')` when
   `V_w ≤ B`, `V_v ≤ B'`. `tail_power`: for good first passages over levels in `[b, c]` and
   `J = ⌊ε₀ log b⌋`, with `V ≤ s^α ≤ b^{(1+δ)α}` (`offset_le`) in place of the record moments,
   the tail is at most `(32/3)(π²/2) A² (1 + log b)² b^{2(1+δ)α - ε₀ log 4}`,
   `A = 1 + (1+ω)(1+δ)/μ_*`. `overlap_power`: for every `n`, the weighted overlap
   `Σ_{1≤j≤n} w_j ∫ H_W (H_{W'} ∘ g_{2j})` is at most the bound of `near_power` plus that of
   `tail_power`.
29. Theorem 6.6, power-saving cylinder overlaps, in the finite model and given the block
   drift (`CarryOverlapPower.carry_overlap_power`). For every `K ≥ 1` and `γ ∈ (0,1)` with
   the block drift of Lemma 6.2 there are `ω, α, δ, κ₁ > 0` and `C` such that for
   `1 ≤ b ≤ c ≤ b^{1+δ}`, all finite families `W`, `W'` of good first passages over `b` and
   over `c` with positive exponents, every depth `N ≥` their lengths and every number of
   shifts `n`, `Σ_{1≤j≤n} w_j (∫ H_W (H_{W'} ∘ g_{2j}) + ∫ H_{W'} (H_W ∘ g_{2j})) ≤ C b^{-κ₁}`.
   The parameters (`exists_params`): `ε₀ = min(1/(8μ_*), c₀|log ρ'|/(8 log 2))`,
   `m = min(κ₂, ε₀ log 4)`, `ω = α = δ = t = min(1/4, m/(16 + 8 log 3/μ_*))` and `κ₁ = m/2`;
   with these choices both exponents are at most `-3m/4` (`near_exponent_le`,
   `tail_exponent_le`) and `(1 + log b)³ ≤ (1 + 12/m)³ b^{m/4}` (`one_add_log_cube_le`).
30. Theorem 6.6 for the families of all good first passages, as series over the shifts
   (`GoodPassages.carry_overlap_power_series`). A first passage over `s ≥ 1` has division total
   `D < 2k` (`sum_lt_two_length`), so with the length bound of goodness `T_s^good` is finite:
   `goodFP ω α s` lists it as a `Finset`, with membership exactly positive exponents, first
   passage and goodness (`mem_goodFP`). Given the block drift, for `1 ≤ b ≤ c ≤ b^{1+δ}` and
   every depth `N ≥ ⌊(1+ω) log c / μ_*⌋` the series
   `𝒪(b,c) = Σ_{j≥1} w_j ∫ H_{T_b^good} (H_{T_c^good} ∘ g_{2j})` and `𝒪(c,b)` are summable and
   `𝒪(b,c) + 𝒪(c,b) ≤ C b^{-κ₁}`, with the parameters of item 29.
31. The finite model is the Haar integral on `ℤ₃` (`HaarModel`). `haarZ3` is the additive Haar
   measure on `ℤ₃` with the Borel σ-algebra, normalized by `haar_univ : m(ℤ₃) = 1`; each fibre of
   the reduction `ℤ₃ → ℤ/3^N`, a closed ball of radius `3^{-N}`, has measure `3^{-N}`
   (`haar_fib`, by translation invariance and the partition into `3^N` fibres), so
   `∫ F(z mod 3^N) dm(z) = 3^{-N} Σ_r F(r)` (`integral_comp_toZModPow`) is the discrete integral
   `integ N` (`integ_eq_integral`). With the cylinders `cylP`, densities `HP` and the shift
   `gP j z = 4^j z + (4^j - 1)/3` on `ℤ₃`, `integral_overlap` gives
   `∫_{ℤ₃} H_W (H_{W'} ∘ g_{2j}) dm = integ N (H_W · H_{W'} ∘ g_{2j})` for families of depth at
   most `N`. `carry_overlap_power_haar`: Theorem 6.6 on `ℤ₃`, given the block drift: for
   `1 ≤ b ≤ c ≤ b^{1+δ}` the series `𝒪(b,c) = Σ_{j≥1} w_j ∫_{ℤ₃} H_b (H_c ∘ g_{2j}) dm` over
   `T_b^good`, `T_c^good` and `𝒪(c,b)` converge and `𝒪(b,c) + 𝒪(c,b) ≤ C b^{-κ₁}`.
32. Sums over equal-bit strings (`BitSums`), the first building block of the block drift
   (Lemma 6.2), without measure theory. `bitE K f` is the expectation over `K` bits read front to
   back with weights `1/4` (bit 0) and `3/4` (bit 1); with `c_0 = 1/2`, `c_1 = 3/2` the product
   `P(β :: l) = c_β P(l)` and `Y(β :: l) = β + Y(l)/c_β`. Proved: linearity, monotonicity and
   constants of `bitE`; `E P_K^{-1/2} = ρ^K` with `ρ = (1/4)√2 + (3/4)√(2/3) ≤ 0.97`
   (`bitE_inv_sqrt_P`, `rho_le`); the Chernoff bound `P(P_K < x) ≤ √x ρ^K` (`chernoff`);
   `E √Y_K ≤ 25` (`moment_le`, via `√(a+b) ≤ √a + √b`) and the tail `P(Y_K ≥ R) ≤ 25/√R`
   (`tail_le`); for the small-ball mass `smallBall K s d = P(|Y_K - s| ≤ d)` the first-bit
   identity `smallBall (K+1) s d = (1/4) smallBall K (s/2) (d/2) + (3/4) smallBall K (3(s-1)/2)
   (3d/2)` (`smallBall_succ`), no mass left of `0` (`smallBall_neg`) and its tail
   (`smallBall_tail`).
33. The uniform small-ball bound (`SmallBall.uniform_small_ball`), the second building block of
   the block drift: for every `ε > 0` there are `d > 0` and `K₀` with
   `smallBall K s d = P(|Y_K - s| ≤ d) ≤ ε` for all `K ≥ K₀` and all centres `s`. It is proved for
   the finite sums of item 32, without the limit law of `Y`: with `α` the supremum of the masses
   that persist at every scale and for arbitrarily large `K`, a ball of mass near `α > 0` passes,
   by the first-bit identity, mass at least `α - 7δ` to both children (`ball_child`); the map
   `T s = 3(s-1)/2` gives `T^n s = 3 + (3/2)^n (s - 3)` (`ball_chain`), and after at most one
   halving a fixed number of steps carries the ball left of `0` or beyond the tail radius
   (`ball_escape`), where its mass is below `α/2`.
34. The virtual block drift (`VirtualDrift.virtual_drift`), the first statement of Lemma 6.2. With
   equal bits imposed the slope `u = 3^q` stays fixed and the stripped translation evolves as
   `t ↦ c_β (t - β (1 - u))` (`tNext_eq`), so after the bits of `l` the virtual translation is
   `vt q t l = P_K (t - (1 - u) Y_K)` (`vt_eq`), with `P_K`, `Y_K` as in item 32. Proved: there
   are `K ≥ 1` and `0 < γ < 1` such that for every `q` and every real `t` with `|t| ≥ 1` when
   `q = 0`, `bitE K (exp(-pot q (vt q t l)/K)) ≤ γ exp(-pot q t/K)`. Ingredients:
   `P(P_K < (53/50)^K) ≤ (9991/10000)^K` (`growth_tail`, from `chernoff`); the relative
   small-ball estimate (6.5), `P(|s - Y_N| < ξ (1 + |s|)) ≤ η` for all `N ≥ N₀` and all `s`
   (`rel_small_ball`, from `uniform_small_ball` and `tail_le`); the slope factor
   `|1 - 3^q| / max(1, 3^q) ∈ [2/3, 1]` for `q ≠ 0` (`slope_bounds`); on the good events the
   potential grows by at least `log P_K - log(3/ξ)` (`gain_zero`, `gain_ne`), and it never drops
   by more than `K log 4` (`pot_vt_ge`). The constants are those of the paper's proof with
   `a = log(53/50)/2`, `γ = (1 + e^{-a})/2`; `K` is not computed.

35. The block drift and the unconditional results (`BlockDrift`). Genuine equal-bit paths of the
   lattice kernel `Ek` follow the virtual dynamics of item 34 while they live and are killed
   otherwise, so for every nonnegative `g(q, t)` the `n`-step kernel is at most the virtual sum,
   `it Ek n (g ∘ (q, t)) s ≤ bitE n (g(q_s, vt q_s t_s l))` (`it_Ek_le`). With `virtual_drift`
   this is the block drift `E^K F ≤ γ F` at every state `≠ (0,0)` (`block_drift`), the hypothesis
   `hdrift` of `raw_contract`, `carry_raw` and `carry_overlap_power_haar`. Hence Proposition 6.4
   (`raw_contract_unconditional`), Proposition 6.5 (`carry_raw_unconditional`) and Theorem 6.6 on
   `ℤ₃` with the Haar measure (`carry_overlap_power_unconditional`) hold without hypotheses.

**Not formalised:** the cylinder-overlap reduction, Tao's mixing estimate and every
measure-theoretic statement about the Syracuse law. The block drift, which enters `raw_contract`,
`carry_raw`, `near_shift`, `near_power`, `overlap_power`, `carry_overlap_power`,
`carry_overlap_power_series` and `carry_overlap_power_haar` as a hypothesis, is proved in
`BlockDrift.block_drift` (items 32–35). As above, do not call these modules
Lean-certified before a green, commit-specific kernel-check run.
