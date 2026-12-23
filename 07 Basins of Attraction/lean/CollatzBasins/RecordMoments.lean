import CollatzBasins.PositiveEnergy
import Mathlib.Analysis.MeanInequalitiesPow
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecificLimits.Basic


/-!
# Offset moments on record events

Formal counterpart of input (3) of Lemma 2.1 in Farrior–Sultanow, *Carry-Potential
Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic
Self-Similar Measure*, imported there from the companion preprint (Lemmas 6.1 and 13.13):
on the record events `{A_k = max_{i≤k} A_i}`, every fixed moment of `V_k` is bounded under
the tilted law, uniformly in `k`.

Words are those of `CollatzBasins.PositiveEnergy` (`Words k`), with
`A_w = multiplier w`, `V_w = normOffset w` from `CollatzBasins.OffsetSpacing`. The tilted
law is `P_*(a = j) = 3 · 4^{-j}` for `j ≥ 1` (`tgeom`), with word probability `twt`
(`tsum_twt`: total mass one). `IsRecord w` says `A_{(a₁,…,a_i)} ≤ A_w` for every prefix,
including the empty one, and `recordMoment p k = E_*[V_k^p 1_{Rec_k}]`.

The proof follows the paper: `V_k = (1/3) Σ_i A_i/A_k` (`normOffset_eq_sum`), each ratio is
at most one on a record, so `(A_i/A_k)^p ≤ √(A_i/A_k)`; a weighted power mean with weights
`ρ^{k-1-i}` replaces Minkowski's inequality, and the independent increments give
`E_*[√(A_i/A_k)] = θ^{k-i}` (`tsum_suffix_prod`) with `θ = E_*[(3·2^{-a})^{-1/2}] ≤ t̄ < 1`,
`t̄ = 245361/258500` (`theta_le`). The result is

`E_*[V_k^p 1_{Rec_k}] ≤ (p / (3(1 - t̄)))^p` for all `p ≥ 1` and `k` (`record_moment_bound`).

Nothing is left unformalized in this statement: all sums are sums of nonnegative terms in
`ℝ≥0∞` over words.
-/

namespace CollatzBasins

namespace RecordMoments

open OffsetSpacing PositiveEnergy Finset
open scoped ENNReal

/-! ### Multipliers along a word -/

theorem multiplier_pos (w : List ℕ) : 0 < multiplier w := by
  rw [multiplier_eq]; positivity

theorem multiplier_append (u v : List ℕ) :
    multiplier (u ++ v) = multiplier u * multiplier v := by
  induction u with
  | nil => simp [multiplier]
  | cons a u ih =>
    simp only [List.cons_append, multiplier, ih]
    ring

/-- `V_{a::w} = V_w + 1 / (3 A_w)`. -/
theorem normOffset_cons (a : ℕ) (w : List ℕ) :
    normOffset (a :: w) = normOffset w + 1 / (3 * multiplier w) := by
  have h := (multiplier_pos w).ne'
  simp only [normOffset, offset, multiplier]
  field_simp
  ring

/-- `A_k / A_i = A_{(a_{i+1}, …, a_k)}`: the ratio `A_i / A_k` for the prefix of length
`i + 1`. -/
noncomputable def ratio (i : ℕ) (w : List ℕ) : ℝ := ((multiplier (w.drop (i + 1)) : ℚ) : ℝ)⁻¹

/-- `V_k = (1/3) Σ_{i=1}^{k} A_i / A_k`. -/
theorem normOffset_eq_sum (w : List ℕ) :
    (normOffset w : ℝ) = 1 / 3 * ∑ i ∈ range w.length, ratio i w := by
  induction w with
  | nil => simp [normOffset, offset]
  | cons a w ih =>
    rw [normOffset_cons, List.length_cons, sum_range_succ']
    have h0 : ratio 0 (a :: w) = ((multiplier w : ℚ) : ℝ)⁻¹ := by simp [ratio]
    have hs : ∀ i, ratio (i + 1) (a :: w) = ratio i w := fun i => by simp [ratio]
    simp only [hs, h0]
    push_cast
    rw [ih]
    have := (multiplier_pos w).ne'
    have : ((multiplier w : ℚ) : ℝ) ≠ 0 := by exact_mod_cast this
    field_simp

/-- The record event `A_k = max_{i ≤ k} A_i`. -/
def IsRecord (w : List ℕ) : Prop := ∀ i ≤ w.length, multiplier (w.take i) ≤ multiplier w

theorem ratio_pos (i : ℕ) (w : List ℕ) : 0 < ratio i w := by
  have := multiplier_pos (w.drop (i + 1))
  unfold ratio; positivity

theorem ratio_le_one {w : List ℕ} (hw : IsRecord w) {i : ℕ} (hi : i < w.length) :
    ratio i w ≤ 1 := by
  have hsplit := multiplier_append (w.take (i + 1)) (w.drop (i + 1))
  rw [List.take_append_drop] at hsplit
  have hle := hw (i + 1) hi
  have hpos := multiplier_pos (w.take (i + 1))
  have h1 : 1 ≤ multiplier (w.drop (i + 1)) := by
    by_contra h
    rw [not_le] at h
    have := mul_lt_mul_of_pos_left h hpos
    linarith
  unfold ratio
  have : (1 : ℝ) ≤ ((multiplier (w.drop (i + 1)) : ℚ) : ℝ) := by exact_mod_cast h1
  exact inv_le_one_of_one_le₀ this

/-! ### Weighted power mean -/

/-- `(Σ z_i)^p ≤ Λ^{p-1} Σ z_i^p / λ_i^{p-1}` with `Λ = Σ λ_i`, for positive weights. -/
theorem pow_sum_le_weighted (n p : ℕ) (hp : 1 ≤ p) (lam z : ℕ → ℝ) (hlam : ∀ i, 0 < lam i)
    (hz : ∀ i, 0 ≤ z i) :
    (∑ i ∈ range n, z i) ^ p ≤
      (∑ i ∈ range n, lam i) ^ (p - 1) * ∑ i ∈ range n, z i ^ p / lam i ^ (p - 1) := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · simp [zero_pow (show p ≠ 0 by omega)]
  set L := ∑ i ∈ range n, lam i with hL
  have hL0 : 0 < L := sum_pos (fun i _ => hlam i) (nonempty_range_iff.mpr hn.ne')
  have hw : ∑ i ∈ range n, lam i / L = 1 := by
    simp_rw [div_eq_mul_inv]
    rw [← sum_mul, ← hL, mul_inv_cancel₀ hL0.ne']
  have key := Real.pow_arith_mean_le_arith_mean_pow (range n) (fun i => lam i / L)
    (fun i => L * z i / lam i) (fun i _ => (div_pos (hlam i) hL0).le) hw
    (fun i _ => div_nonneg (mul_nonneg hL0.le (hz i)) (hlam i).le) p
  have hlhs : ∑ i ∈ range n, lam i / L * (L * z i / lam i) = ∑ i ∈ range n, z i := by
    refine sum_congr rfl fun i _ => ?_
    have := (hlam i).ne'
    field_simp
  rw [hlhs] at key
  refine key.trans (le_of_eq ?_)
  rw [mul_sum]
  refine sum_congr rfl fun i _ => ?_
  obtain ⟨q, rfl⟩ : ∃ q, p = q + 1 := ⟨p - 1, by omega⟩
  simp only [Nat.add_sub_cancel]
  have hl := (hlam i).ne'
  have hL := hL0.ne'
  rw [div_pow, mul_pow, pow_succ L, pow_succ (lam i)]
  field_simp

/-! ### Pointwise bound on record events -/

/-- On a record, `V_k^p ≤ 3^{-p} Λ^{p-1} Σ_i √(A_i/A_k) / λ_i^{p-1}`. -/
theorem record_pointwise (p : ℕ) (hp : 1 ≤ p) (lam : ℕ → ℝ) (hlam : ∀ i, 0 < lam i)
    {w : List ℕ} (hw : IsRecord w) :
    (normOffset w : ℝ) ^ p ≤ (1 / 3) ^ p * (∑ i ∈ range w.length, lam i) ^ (p - 1) *
      ∑ i ∈ range w.length, Real.sqrt (ratio i w) / lam i ^ (p - 1) := by
  rw [normOffset_eq_sum, mul_pow, mul_assoc]
  refine mul_le_mul_of_nonneg_left ?_ (by positivity)
  refine (pow_sum_le_weighted _ p hp lam (fun i => ratio i w) hlam
    (fun i => (ratio_pos i w).le)).trans ?_
  refine mul_le_mul_of_nonneg_left (sum_le_sum fun i hi => ?_)
    (pow_nonneg (sum_nonneg fun i _ => (hlam i).le) _)
  refine div_le_div_of_nonneg_right ?_ (pow_pos (hlam i) _).le
  have h0 := (ratio_pos i w).le
  have h1 := ratio_le_one hw (mem_range.mp hi)
  calc ratio i w ^ p ≤ ratio i w := pow_le_of_le_one h0 h1 (by omega)
    _ ≤ Real.sqrt (ratio i w) := by
      rw [Real.le_sqrt h0 h0]; nlinarith

/-! ### The tilted law and suffix products -/

/-- The tilted exponent law `P_*(a = j) = 3 · 4^{-j}` for `j ≥ 1`. -/
noncomputable def tgeom (a : ℕ) : ℝ≥0∞ := if a = 0 then 0 else 3 * 4⁻¹ ^ a

/-- The tilted probability `P_*(w) = Π 3 · 4^{-aᵢ}` of a word. -/
noncomputable def twt (w : List ℕ) : ℝ≥0∞ := (w.map tgeom).prod

theorem twt_cons (a : ℕ) (w : List ℕ) : twt (a :: w) = tgeom a * twt w := by
  simp [twt]

theorem tsum_tgeom : ∑' a, tgeom a = 1 := by
  rw [tsum_eq_zero_add' ENNReal.summable]
  have h0 : tgeom 0 = 0 := by simp [tgeom]
  have hs : ∀ a : ℕ, tgeom (a + 1) = 3 * 4⁻¹ ^ (a + 1) := fun a => by simp [tgeom]
  simp_rw [h0, zero_add, hs]
  rw [ENNReal.tsum_mul_left, ENNReal.tsum_geometric_add_one, quarter_geom,
    ENNReal.mul_inv_cancel (by norm_num) (by norm_num)]

/-- Expectation of a product over the last `k - j` exponents: `E_*[Π φ(aᵢ)] = θ^{k-j}`. -/
theorem tsum_suffix_prod (φ : ℕ → ℝ≥0∞) (k : ℕ) :
    ∀ j : ℕ, ∑' w : Words k, twt w.1 * ((w.1.drop j).map φ).prod =
      (∑' a, tgeom a * φ a) ^ (k - j) := by
  induction k with
  | zero =>
    intro j
    rw [tsum_eq_single (⟨[], rfl⟩ : Words 0)]
    · simp [twt]
    · intro w hw
      exact absurd (Subtype.ext (List.eq_nil_of_length_eq_zero w.2)) hw
  | succ k ih =>
    intro j
    rw [← (consEquiv k).tsum_eq, ENNReal.tsum_prod']
    have hw : ∀ (a : ℕ) (w : Words k), (consEquiv k (a, w)).1 = a :: w.1 := fun _ _ => rfl
    simp_rw [hw, twt_cons]
    rcases j with _ | j
    · simp only [List.drop_zero, List.map_cons, List.prod_cons]
      have : ∀ (a : ℕ) (w : Words k), tgeom a * twt w.1 * (φ a * (w.1.map φ).prod) =
          tgeom a * φ a * (twt w.1 * ((w.1.drop 0).map φ).prod) := by
        intro a w; simp only [List.drop_zero]; ring
      simp_rw [this, ENNReal.tsum_mul_left, ih 0, ENNReal.tsum_mul_right, Nat.sub_zero, pow_succ]
      ring
    · simp only [List.drop_succ_cons]
      simp_rw [mul_assoc, ENNReal.tsum_mul_left, ih j, ENNReal.tsum_mul_right, tsum_tgeom, one_mul,
        Nat.add_sub_add_right]

/-- The tilted law of a word of length `k` is a probability distribution. -/
theorem tsum_twt (k : ℕ) : ∑' w : Words k, twt w.1 = 1 := by
  have h := tsum_suffix_prod (fun _ => 1) k 0
  simp only [mul_one, tsum_tgeom, one_pow, List.drop_zero] at h
  simpa using h

/-! ### `√(A_i/A_k)` as a product over the suffix -/

/-- The factor `√(2^a / 3) = (3 · 2^{-a})^{-1/2}` contributed by one exponent. -/
noncomputable def φ (a : ℕ) : ℝ≥0∞ := ENNReal.ofReal (Real.sqrt (2 ^ a / 3))

theorem sqrt_inv_multiplier (v : List ℕ) :
    ENNReal.ofReal (Real.sqrt (((multiplier v : ℚ) : ℝ)⁻¹)) = (v.map φ).prod := by
  induction v with
  | nil => simp [multiplier]
  | cons a v ih =>
    have hM := (multiplier_pos v)
    have hM' : (0 : ℝ) < ((multiplier v : ℚ) : ℝ) := by exact_mod_cast hM
    have hcast : (((multiplier (a :: v) : ℚ) : ℝ))⁻¹ =
        (2 : ℝ) ^ a / 3 * (((multiplier v : ℚ) : ℝ))⁻¹ := by
      simp only [multiplier]
      push_cast
      field_simp
    rw [hcast, Real.sqrt_mul (by positivity), ENNReal.ofReal_mul (Real.sqrt_nonneg _), ih]
    simp [φ]

theorem sqrt_ratio (i : ℕ) (w : List ℕ) :
    ENNReal.ofReal (Real.sqrt (ratio i w)) = ((w.drop (i + 1)).map φ).prod :=
  sqrt_inv_multiplier _

/-! ### The constant `θ = E_*[(3 · 2^{-a})^{-1/2}] < 1` -/

/-- A rational upper bound for `θ = √3 / (2√2 - 1) ≈ 0.947`. -/
noncomputable def tbar : ℝ := 245361 / 258500

theorem sqrt_bound (n : ℕ) : Real.sqrt (2 ^ n / 3) ≤ 289 / 500 * (283 / 200) ^ n := by
  rw [Real.sqrt_le_left (by positivity)]
  have h2 : (2 : ℝ) ^ n ≤ ((283 / 200) ^ 2) ^ n :=
    pow_le_pow_left₀ (by norm_num) (by norm_num) n
  have h0 : (0 : ℝ) ≤ 2 ^ n := by positivity
  rw [mul_pow, ← pow_mul, mul_comm n 2, pow_mul]
  nlinarith

theorem theta_le : ∑' a, tgeom a * φ a ≤ ENNReal.ofReal tbar := by
  rw [tsum_eq_zero_add' ENNReal.summable]
  have h0 : tgeom 0 = 0 := by simp [tgeom]
  rw [h0, zero_mul, zero_add]
  have hterm : ∀ b : ℕ, tgeom (b + 1) * φ (b + 1) ≤
      ENNReal.ofReal (867 / 500 * (283 / 800) ^ (b + 1)) := by
    intro b
    have h14 : ENNReal.ofReal (1 / 4) = 4⁻¹ := by
      rw [one_div, ENNReal.ofReal_inv_of_pos (by norm_num)]; simp
    have ht : tgeom (b + 1) = ENNReal.ofReal (3 * (1 / 4) ^ (b + 1)) := by
      rw [ENNReal.ofReal_mul (by norm_num), ENNReal.ofReal_pow (by norm_num), h14]
      simp [tgeom]
    rw [ht, φ, ← ENNReal.ofReal_mul (by positivity)]
    refine ENNReal.ofReal_le_ofReal ?_
    calc 3 * (1 / 4 : ℝ) ^ (b + 1) * Real.sqrt (2 ^ (b + 1) / 3)
        ≤ 3 * (1 / 4 : ℝ) ^ (b + 1) * (289 / 500 * (283 / 200) ^ (b + 1)) :=
          mul_le_mul_of_nonneg_left (sqrt_bound _) (by positivity)
      _ = 867 / 500 * (283 / 800) ^ (b + 1) := by
          rw [show (283 / 800 : ℝ) = 1 / 4 * (283 / 200) by norm_num, mul_pow]; ring
  have hg : Summable fun b : ℕ => (283 / 800 : ℝ) ^ b :=
    summable_geometric_of_lt_one (by norm_num) (by norm_num)
  have hsum : Summable fun b : ℕ => (867 / 500 : ℝ) * (283 / 800) ^ (b + 1) :=
    (hg.mul_left (867 / 500 * (283 / 800))).congr fun b => by ring
  refine (ENNReal.tsum_le_tsum hterm).trans (le_of_eq ?_)
  rw [← ENNReal.ofReal_tsum_of_nonneg (fun b => by positivity) hsum]
  congr 1
  have : ∀ b : ℕ, (867 / 500 : ℝ) * (283 / 800) ^ (b + 1) = 867 / 500 * (283 / 800) * (283 / 800) ^ b :=
    fun b => by ring
  simp_rw [this]
  rw [tsum_mul_left, tsum_geometric_of_lt_one (by norm_num) (by norm_num), tbar]
  norm_num

/-! ### Moments on record events -/

open Classical in
/-- `E_*[V_k^p 1_{Rec_k}]` under the tilted law. -/
noncomputable def recordMoment (p k : ℕ) : ℝ≥0∞ :=
  ∑' w : Words k, twt w.1 * if IsRecord w.1 then ENNReal.ofReal ((normOffset w.1 : ℝ) ^ p) else 0

theorem tbar_lt_one : tbar < 1 := by norm_num [tbar]

/-- `ρ_p = 1 - (1 - t̄)/p`, so that `t̄ ≤ ρ_p^p` by Bernoulli's inequality. -/
noncomputable def rho (p : ℕ) : ℝ := 1 - (1 - tbar) / p

theorem rho_pos {p : ℕ} (hp : 1 ≤ p) : 0 < rho p := by
  have hp' : (1 : ℝ) ≤ p := by exact_mod_cast hp
  have h1 : (1 - tbar) / p ≤ 1 - tbar := div_le_self (by norm_num [tbar]) hp'
  have h2 := tbar_lt_one
  unfold rho; norm_num [tbar] at h1 ⊢; linarith

theorem one_sub_rho (p : ℕ) : 1 - rho p = (1 - tbar) / p := by
  unfold rho; ring

theorem tbar_le_rho_pow {p : ℕ} (hp : 1 ≤ p) : tbar ≤ rho p ^ p := by
  have hp' : (0 : ℝ) < p := by exact_mod_cast hp
  have hp1 : (1 : ℝ) ≤ p := by exact_mod_cast hp
  have hb := one_add_mul_le_pow (a := -((1 - tbar) / p)) (by
    have : (1 - tbar) / p ≤ 2 := by
      rw [div_le_iff₀ hp']; norm_num [tbar]; linarith
    linarith) p
  have : (1 : ℝ) + p * -((1 - tbar) / p) = tbar := by field_simp; ring
  rw [this] at hb
  unfold rho
  convert hb using 2

/-- `Σ_{i<k} ρ^{k-1-i} ≤ p / (1 - t̄)`. -/
theorem sum_lam_le {p : ℕ} (hp : 1 ≤ p) (k : ℕ) :
    ∑ i ∈ range k, rho p ^ (k - 1 - i) ≤ p / (1 - tbar) := by
  have h0 := rho_pos hp
  have h1 : rho p < 1 := by
    have : 0 < (1 - tbar) / p := div_pos (by norm_num [tbar]) (by exact_mod_cast hp)
    linarith [one_sub_rho p]
  rw [sum_range_reflect (fun m => rho p ^ m) k]
  have hg := geom_sum_mul_of_le_one h1.le k
  have hpos : 0 < 1 - rho p := by linarith
  have hne : (1 : ℝ) - tbar ≠ 0 := by norm_num [tbar]
  have hpne : (p : ℝ) ≠ 0 := by exact_mod_cast (show p ≠ 0 by omega)
  have hrw : (p : ℝ) / (1 - tbar) = 1 / (1 - rho p) := by
    rw [one_sub_rho]; field_simp
  rw [hrw, le_div_iff₀ hpos, hg]
  have : 0 ≤ rho p ^ k := pow_nonneg h0.le k
  linarith

open Classical in
/-- **Moments on record events** (Lemma 2.1(3) of the carry-potential paper, after Lemmas 6.1
and 13.13 of the companion preprint): for every `p ≥ 1` and every `k`,
`E_*[V_k^p 1_{Rec_k}] ≤ (p / (3(1 - t̄)))^p` with `t̄ = 245361/258500`. -/
theorem record_moment_bound (p : ℕ) (hp : 1 ≤ p) (k : ℕ) :
    recordMoment p k ≤ ENNReal.ofReal ((p / (3 * (1 - tbar))) ^ p) := by
  set ρ := rho p with hρ
  have hρ0 := rho_pos hp
  set lam : ℕ → ℝ := fun i => ρ ^ (k - 1 - i) with hlamdef
  have hlam : ∀ i, 0 < lam i := fun i => pow_pos hρ0 _
  set L := ∑ i ∈ range k, lam i with hL
  have hL0 : 0 ≤ L := sum_nonneg fun i _ => (hlam i).le
  set c : ℝ := (1 / 3) ^ p * L ^ (p - 1) with hc
  have hc0 : 0 ≤ c := by positivity
  set a : ℕ → ℝ := fun i => c / lam i ^ (p - 1) with ha
  have ha0 : ∀ i, 0 ≤ a i := fun i => div_nonneg hc0 (pow_pos (hlam i) _).le
  -- pointwise bound
  have hpt : ∀ w : Words k,
      (if IsRecord w.1 then ENNReal.ofReal ((normOffset w.1 : ℝ) ^ p) else 0) ≤
        ∑ i ∈ range k, ENNReal.ofReal (a i) * ENNReal.ofReal (Real.sqrt (ratio i w.1)) := by
    intro w
    split_ifs with hrec
    · have h := record_pointwise p hp lam hlam hrec
      rw [w.2] at h
      refine (ENNReal.ofReal_le_ofReal h).trans (le_of_eq ?_)
      rw [mul_sum, ENNReal.ofReal_sum_of_nonneg (fun i _ => by
        have := hlam i; positivity)]
      refine sum_congr rfl fun i _ => ?_
      rw [← ENNReal.ofReal_mul (ha0 i)]
      congr 1
      simp only [ha, hc]
      ring
    · positivity
  -- the real bound at the end
  have hreal : ∑ i ∈ range k, a i * (ρ ^ p) ^ (k - (i + 1)) ≤ (p / (3 * (1 - tbar))) ^ p := by
    have hterm : ∀ i ∈ range k, a i * (ρ ^ p) ^ (k - (i + 1)) = c * lam i := by
      intro i _
      have hm : k - (i + 1) = k - 1 - i := by omega
      obtain ⟨q, hq⟩ : ∃ q, p = q + 1 := ⟨p - 1, by omega⟩
      have hX : ρ ^ ((k - 1 - i) * q) ≠ 0 := pow_ne_zero _ hρ0.ne'
      simp only [ha, hlamdef, hm, hq, Nat.add_sub_cancel, ← pow_mul]
      rw [show (q + 1) * (k - 1 - i) = (k - 1 - i) * q + (k - 1 - i) by ring, pow_add]
      field_simp
    rw [sum_congr rfl hterm, ← mul_sum, ← hL]
    have hcL : c * L = (L / 3) ^ p := by
      rw [hc, mul_assoc, ← pow_succ, Nat.sub_add_cancel hp]; ring
    rw [hcL]
    have hne : (1 : ℝ) - tbar ≠ 0 := by norm_num [tbar]
    have hLb : L ≤ p / (1 - tbar) := sum_lam_le hp k
    have h3 : L / 3 ≤ p / (3 * (1 - tbar)) := by
      rw [div_le_iff₀ (by norm_num : (0 : ℝ) < 3)]
      calc L ≤ p / (1 - tbar) := hLb
        _ = p / (3 * (1 - tbar)) * 3 := by field_simp
    exact pow_le_pow_left₀ (by positivity) h3 p
  calc recordMoment p k
      ≤ ∑' w : Words k, twt w.1 *
          ∑ i ∈ range k, ENNReal.ofReal (a i) * ENNReal.ofReal (Real.sqrt (ratio i w.1)) :=
        ENNReal.tsum_le_tsum fun w => by gcongr; exact hpt w
    _ = ∑ i ∈ range k, ENNReal.ofReal (a i) *
          ∑' w : Words k, twt w.1 * ((w.1.drop (i + 1)).map φ).prod := by
        simp_rw [mul_sum]
        rw [Summable.tsum_finsetSum (fun _ _ => ENNReal.summable)]
        refine sum_congr rfl fun i _ => ?_
        rw [← ENNReal.tsum_mul_left]
        refine tsum_congr fun w => ?_
        rw [sqrt_ratio]
        ring
    _ = ∑ i ∈ range k, ENNReal.ofReal (a i) * (∑' b, tgeom b * φ b) ^ (k - (i + 1)) := by
        simp_rw [tsum_suffix_prod]
    _ ≤ ∑ i ∈ range k, ENNReal.ofReal (a i) * ENNReal.ofReal (ρ ^ p) ^ (k - (i + 1)) := by
        gcongr
        exact theta_le.trans (ENNReal.ofReal_le_ofReal (tbar_le_rho_pow hp))
    _ = ENNReal.ofReal (∑ i ∈ range k, a i * (ρ ^ p) ^ (k - (i + 1))) := by
        rw [ENNReal.ofReal_sum_of_nonneg (fun i _ => by have := ha0 i; positivity)]
        refine sum_congr rfl fun i _ => ?_
        rw [ENNReal.ofReal_mul (ha0 i), ENNReal.ofReal_pow (pow_nonneg hρ0.le p) (k - (i + 1))]
    _ ≤ ENNReal.ofReal ((p / (3 * (1 - tbar))) ^ p) := ENNReal.ofReal_le_ofReal hreal

end RecordMoments

end CollatzBasins
