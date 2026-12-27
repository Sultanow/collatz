import CollatzBasins.SmallBall
import CollatzBasins.CarryAlgebra

/-!
# The virtual block drift (Lemma 6.2, block L3)

Third building block of the block drift (Lemma 6.2) in Farrior–Sultanow, *Carry-Potential
Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic
Self-Similar Measure*. With equal bits imposed, the slope `u = 3^q` stays fixed and the stripped
translation evolves as `t ↦ c_β (t - β (1 - u))` (`tNext_eq`), so after the bits of `l`

  `t_K = P_K (t - (1 - u) Y_K)`   (`vt_eq`),

with `P_K`, `Y_K` as in `BitSums`. The main result `virtual_drift` is the first statement of
Lemma 6.2: there are `K ≥ 1` and `γ < 1` with `E exp(-V(q, t_K)/K) ≤ γ exp(-V(q, t)/K)` for every
state with `t ≠ 0` when `q = 0`. Ingredients:

* `growth_tail`: `P(P_K < (53/50)^K) ≤ (9991/10000)^K`, from the Chernoff bound;
* `rel_small_ball`: the relative small-ball estimate (6.5),
  `P(|s - Y_N| < ξ (1 + |s|)) ≤ η` for all `N ≥ N₀` and all `s`, from `uniform_small_ball` and the
  tail bound;
* `gain_zero`, `gain_ne`: on the good events the potential grows by at least `log P_K - log (3/ξ)`
  (`q = 0`: `t_K = P_K t`; `q ≠ 0`: the fixed point `s = t/(1 - u)` and the slope factor
  `|1 - u| / max(1, u) ∈ [2/3, 1]`, `slope_bounds`);
* `pot_vt_ge`: it never drops by more than `K log 4`.
-/

namespace CollatzBasins

namespace VirtualDrift

open BitSums StrippedCarry

/-- The virtual equal-bit translation after the bits of `l`, first bit first. -/
noncomputable def vt (q : ℤ) : ℝ → List Bool → ℝ
  | t, [] => t
  | t, β :: l => vt q (tNext q t β.toNat β.toNat) l

theorem tNext_eq (q : ℤ) (t : ℝ) (β : Bool) :
    tNext q t β.toNat β.toNat = cB β * (t - (1 - (3 : ℝ) ^ q) * bv β) := by
  cases β
  · simp only [tNext, cB, bv, Bool.toNat_false, Nat.cast_zero, mul_zero, pow_zero, one_mul,
      sub_zero, zero_add, Bool.false_eq_true, ↓reduceIte]
    ring
  · simp only [tNext, cB, bv, Bool.toNat_true, Nat.cast_one, pow_one, mul_one, ↓reduceIte]
    rw [zpow_add₀ (by norm_num : (3 : ℝ) ≠ 0), zpow_one]
    ring

/-- `t_K = P_K (t - (1 - 3^q) Y_K)`. -/
theorem vt_eq (q : ℤ) : ∀ (t : ℝ) (l : List Bool), vt q t l = Pb l * (t - (1 - (3 : ℝ) ^ q) * Yb l)
  | t, [] => by simp [vt, Pb, Yb]
  | t, β :: l => by
    simp only [vt]
    rw [vt_eq q _ l, tNext_eq]
    have hc := (cB_pos β).ne'
    simp only [Pb, Yb]
    field_simp
    ring

/-- The potential drops by at most `log 4` per step. -/
theorem pot_vt_ge (q : ℤ) :
    ∀ (t : ℝ) (l : List Bool), pot q t - l.length * Real.log 4 ≤ pot q (vt q t l)
  | t, [] => by simp [vt]
  | t, β :: l => by
    have h := pot_step q t β.toNat β.toNat (Bool.toNat_le β) (Bool.toNat_le β)
    have hq : qNext q β.toNat β.toNat = q := by unfold qNext; ring
    rw [hq] at h
    have ih := pot_vt_ge q (tNext q t β.toNat β.toNat) l
    have h1 := (abs_le.mp h).1
    simp only [vt, List.length_cons, Nat.cast_add, Nat.cast_one]
    linarith

/-- Monotonicity of `bitE K` needs the bound only on strings of length `K`. -/
theorem bitE_mono_len : ∀ (K : ℕ) {f g : List Bool → ℝ},
    (∀ l, l.length = K → f l ≤ g l) → bitE K f ≤ bitE K g
  | 0, f, g, h => h [] rfl
  | K + 1, f, g, h => by
    simp only [bitE]
    have h0 := bitE_mono_len K (f := fun l => f (false :: l)) (g := fun l => g (false :: l))
      (fun l hl => h _ (by simp [hl]))
    have h1 := bitE_mono_len K (f := fun l => f (true :: l)) (g := fun l => g (true :: l))
      (fun l hl => h _ (by simp [hl]))
    linarith

/-- **Growth of the product.** `P(P_K < (53/50)^K) ≤ (9991/10000)^K`. -/
theorem growth_tail (N : ℕ) :
    bitE N (fun l => if Pb l < (53 / 50 : ℝ) ^ N then 1 else 0) ≤ (9991 / 10000 : ℝ) ^ N := by
  refine (chernoff N _).trans ?_
  have h1 : Real.sqrt ((53 / 50 : ℝ) ^ N) ≤ (103 / 100) ^ N := by
    rw [Real.sqrt_le_left (by positivity)]
    calc (53 / 50 : ℝ) ^ N ≤ ((103 / 100) ^ 2) ^ N := pow_le_pow_left₀ (by norm_num) (by norm_num) N
      _ = ((103 / 100) ^ N) ^ 2 := by rw [← pow_mul, ← pow_mul, mul_comm]
  have h2 : rho ^ N ≤ (97 / 100) ^ N := pow_le_pow_left₀ rho_pos.le rho_le N
  calc Real.sqrt ((53 / 50 : ℝ) ^ N) * rho ^ N ≤ (103 / 100) ^ N * (97 / 100) ^ N :=
        mul_le_mul h1 h2 (pow_nonneg rho_pos.le N) (by positivity)
    _ = (9991 / 10000) ^ N := by rw [← mul_pow]; norm_num

/-- **Relative small-ball estimate** (6.5): for every `η > 0` there are `0 < ξ ≤ 1/2` and `N₀`
with `P(|s - Y_N| < ξ (1 + |s|)) ≤ η` for all `N ≥ N₀` and all real `s`. -/
theorem rel_small_ball {η : ℝ} (hη : 0 < η) :
    ∃ ξ : ℝ, 0 < ξ ∧ ξ ≤ 1 / 2 ∧ ∃ N₀ : ℕ, ∀ N ≥ N₀, ∀ s : ℝ,
      bitE N (fun l => if |s - Yb l| < ξ * (1 + |s|) then 1 else 0) ≤ η := by
  obtain ⟨d, hd, K₀, hK₀⟩ := SmallBall.uniform_small_ball hη
  set R : ℝ := (100 / η) ^ 2 with hRdef
  have hR : 0 < R := by positivity
  have htail : 25 / Real.sqrt R ≤ η := by
    rw [hRdef, Real.sqrt_sq (by positivity)]
    have : 25 / (100 / η) = η / 4 := by field_simp; ring
    rw [this]; linarith
  have hξ0 : 0 < min (1 / 2 : ℝ) (d / (2 * R + 3)) := lt_min (by norm_num) (by positivity)
  refine ⟨min (1 / 2) (d / (2 * R + 3)), hξ0, min_le_left _ _, K₀, fun N hN s => ?_⟩
  set ξ := min (1 / 2 : ℝ) (d / (2 * R + 3)) with hξdef
  have hξ1 : ξ ≤ 1 / 2 := min_le_left _ _
  have hξ2 : ξ ≤ d / (2 * R + 3) := min_le_right _ _
  rcases le_or_gt |s| (2 * R + 2) with hs | hs
  · -- a centre of moderate size: inside the ball of radius `d`
    refine le_trans (bitE_mono N fun l => ?_) (hK₀ N hN s)
    have hξs : ξ * (1 + |s|) ≤ d := by
      calc ξ * (1 + |s|) ≤ d / (2 * R + 3) * (2 * R + 3) :=
            mul_le_mul hξ2 (by linarith) (by positivity) (by positivity)
        _ = d := by field_simp
    split_ifs with h1 h2 <;> try norm_num
    exact h2 (by rw [abs_sub_comm]; linarith)
  · rcases lt_abs.mp hs with hs' | hs'
    · -- far right: the tail
      refine le_trans (bitE_mono N fun l => ?_) ((tail_le N hR).trans htail)
      have habs : |s| = s := abs_of_pos (by linarith)
      split_ifs with h1 h2 <;> try norm_num
      apply h2
      rw [habs] at h1
      have h3 := (abs_lt.mp h1).2
      nlinarith [mul_le_mul_of_nonneg_right hξ1 (by linarith : (0 : ℝ) ≤ 1 + s)]
    · -- far left: no mass
      have hz : (fun l => if |s - Yb l| < ξ * (1 + |s|) then (1 : ℝ) else 0) = fun _ => 0 := by
        funext l
        have hY := Yb_nonneg l
        have habs : |s| = -s := abs_of_neg (by linarith)
        rw [ite_eq_right_iff]
        intro h1
        exfalso
        rw [habs] at h1
        have h3 := (abs_lt.mp h1).1
        nlinarith [mul_le_mul_of_nonneg_right hξ1 (by linarith : (0 : ℝ) ≤ 1 + -s)]
      rw [hz, bitE_const]
      exact hη.le

/-- The slope factor `|1 - 3^q| / max(1, 3^q)` lies in `[2/3, 1]` for `q ≠ 0`. -/
theorem slope_bounds {q : ℤ} (hq : q ≠ 0) :
    2 / 3 ≤ |1 - (3 : ℝ) ^ q| / max 1 ((3 : ℝ) ^ q) ∧
      |1 - (3 : ℝ) ^ q| / max 1 ((3 : ℝ) ^ q) ≤ 1 := by
  rcases lt_or_gt_of_ne hq with h | h
  · have hpos : 0 < (3 : ℝ) ^ q := zpow_pos (by norm_num) q
    have hle : (3 : ℝ) ^ q ≤ 3 ^ (-1 : ℤ) := zpow_le_zpow_right₀ (by norm_num) (by omega)
    rw [zpow_neg_one] at hle
    rw [max_eq_left (by linarith), div_one, abs_of_pos (by linarith)]
    constructor <;> linarith
  · have hge : (3 : ℝ) ^ (1 : ℤ) ≤ 3 ^ q := zpow_le_zpow_right₀ (by norm_num) (by omega)
    rw [zpow_one] at hge
    rw [max_eq_right (by linarith), abs_of_neg (by linarith), le_div_iff₀ (by linarith),
      div_le_one (by linarith)]
    constructor <;> linarith

/-- The logarithmic gain from a ratio bound. -/
theorem log_ratio_ge {P c d z ξ : ℝ} (hP : 0 < P) (hc : 2 / 3 ≤ c) (hc1 : c ≤ 1) (hξ : 0 < ξ)
    (hz : 0 ≤ z) (hd : ξ * (1 + z) ≤ d) :
    Real.log P - Real.log (3 / ξ) ≤ Real.log (1 + P * c * d) - Real.log (1 + c * z) := by
  have hd0 : 0 ≤ d := le_trans (by positivity) hd
  have hc0 : 0 < c := by linarith
  have hratio : P * ξ / 3 ≤ (1 + P * c * d) / (1 + c * z) := by
    rw [div_le_div_iff₀ (by norm_num) (by positivity)]
    have hPξ : 0 < P * ξ := mul_pos hP hξ
    have hcz : c * z ≤ z := by nlinarith
    have h1 : P * ξ * (1 + c * z) ≤ P * ξ * (1 + z) :=
      mul_le_mul_of_nonneg_left (by linarith) hPξ.le
    have hPc : 0 ≤ P * c := by positivity
    have h2 : P * c * (ξ * (1 + z)) ≤ P * c * d := mul_le_mul_of_nonneg_left hd hPc
    have h3 : P * ξ * (1 + z) ≤ 3 / 2 * (P * c * (ξ * (1 + z))) := by
      have : 0 ≤ P * ξ * (1 + z) := by positivity
      nlinarith
    have h4 : 0 ≤ P * c * d := by positivity
    nlinarith
  have e1 : Real.log P - Real.log (3 / ξ) = Real.log (P * ξ / 3) := by
    rw [← Real.log_div hP.ne' (by positivity)]
    congr 1
    field_simp
  rw [e1, ← Real.log_div (by positivity) (by positivity)]
  exact Real.log_le_log (by positivity) hratio

/-- **Gain at slope `1`.** For `q = 0` and `|t| ≥ 1`, `t_K = P_K t` and the potential grows by at
least `log P_K - log 2`. -/
theorem gain_zero {t : ℝ} (ht : 1 ≤ |t|) (l : List Bool) :
    Real.log (Pb l) - Real.log 2 ≤ pot 0 (vt 0 t l) - pot 0 t := by
  have hP := Pb_pos l
  unfold pot
  rw [vt_eq]
  simp only [zpow_zero, max_self, div_one, sub_self, zero_mul, sub_zero, abs_mul, abs_of_pos hP]
  have h1 : Pb l / 2 ≤ (1 + Pb l * |t|) / (1 + |t|) := by
    rw [div_le_div_iff₀ (by norm_num) (by positivity)]
    nlinarith [mul_le_mul_of_nonneg_left ht hP.le]
  rw [← Real.log_div hP.ne' (by norm_num), ← Real.log_div (by positivity) (by positivity)]
  exact Real.log_le_log (by positivity) h1

/-- **Gain at slope `3^q ≠ 1`.** If the fixed point `s = t/(1 - 3^q)` is at distance at least
`ξ (1 + |s|)` from `Y_K`, the potential grows by at least `log P_K - log (3/ξ)`. -/
theorem gain_ne {q : ℤ} (hq : q ≠ 0) {t ξ : ℝ} (hξ : 0 < ξ) (l : List Bool)
    (h : ξ * (1 + |t / (1 - (3 : ℝ) ^ q)|) ≤ |t / (1 - (3 : ℝ) ^ q) - Yb l|) :
    Real.log (Pb l) - Real.log (3 / ξ) ≤ pot q (vt q t l) - pot q t := by
  obtain ⟨hc, hc1⟩ := slope_bounds hq
  have hP := Pb_pos l
  unfold pot
  rw [vt_eq]
  set u : ℝ := (3 : ℝ) ^ q with hu
  set M : ℝ := max 1 u with hM
  have hM0 : 0 < M := lt_of_lt_of_le one_pos (le_max_left _ _)
  have hu1 : 1 - u ≠ 0 := by
    intro h0
    rw [h0, abs_zero, zero_div] at hc
    linarith
  set s : ℝ := t / (1 - u) with hs
  have hts : t = (1 - u) * s := by rw [hs]; field_simp
  have e1 : |t| / M = |1 - u| / M * |s| := by rw [hts, abs_mul]; ring
  have e2 : |Pb l * (t - (1 - u) * Yb l)| / M = Pb l * (|1 - u| / M) * |s - Yb l| := by
    rw [hts, show Pb l * ((1 - u) * s - (1 - u) * Yb l) = Pb l * ((1 - u) * (s - Yb l)) by ring,
      abs_mul, abs_mul, abs_of_pos hP]
    ring
  rw [e1, e2]
  exact log_ratio_ge hP hc hc1 hξ (abs_nonneg _) h

/-- The pointwise bound behind `virtual_drift`: on strings of length `K`, the ratio
`exp(-V(q, t_K)/K) / exp(-V(q, t)/K)` is at most `e^{-a}` off the two bad events and at most `4`
on them. -/
theorem drift_pointwise {q : ℤ} {t ξ a : ℝ} {K : ℕ} (hK : 0 < K)
    (ha2 : Real.log (53 / 50) = 2 * a)
    (hξ : 0 < ξ) (hξh : ξ ≤ 1 / 2) (hKa : Real.log (3 / ξ) ≤ a * K) (ht : q = 0 → 1 ≤ |t|)
    (l : List Bool) (hl : l.length = K) :
    Real.exp (-(pot q (vt q t l) / K)) ≤ Real.exp (-(pot q t / K)) * (Real.exp (-a) + 4 *
      ((if Pb l < (53 / 50 : ℝ) ^ K then 1 else 0) +
        (if |t / (1 - (3 : ℝ) ^ q) - Yb l| < ξ * (1 + |t / (1 - (3 : ℝ) ^ q)|)
          then 1 else 0))) := by
  have hK' : (0 : ℝ) < K := by exact_mod_cast hK
  set Δ := pot q (vt q t l) - pot q t with hΔ
  have hsplit : Real.exp (-(pot q (vt q t l) / K)) =
      Real.exp (-(pot q t / K)) * Real.exp (-(Δ / K)) := by
    rw [← Real.exp_add]
    congr 1
    rw [hΔ]
    field_simp
    ring
  rw [hsplit]
  apply mul_le_mul_of_nonneg_left _ (Real.exp_pos _).le
  have hea := Real.exp_pos (-a)
  set s : ℝ := t / (1 - (3 : ℝ) ^ q) with hs
  by_cases hbad : Pb l < (53 / 50 : ℝ) ^ K ∨ (q ≠ 0 ∧ |s - Yb l| < ξ * (1 + |s|))
  · have hdrop : -(K * Real.log 4) ≤ Δ := by
      have := pot_vt_ge q t l
      rw [hl] at this
      linarith
    have h4 : Real.exp (-(Δ / K)) ≤ 4 := by
      calc Real.exp (-(Δ / K)) ≤ Real.exp (Real.log 4) := by
            apply Real.exp_le_exp.mpr
            rw [neg_le, le_div_iff₀ hK']
            linarith
        _ = 4 := Real.exp_log (by norm_num)
    split_ifs with h1 h2 h2
    · linarith
    · linarith
    · linarith
    · exfalso
      rcases hbad with h | ⟨_, h⟩
      · exact h1 h
      · exact h2 h
  · push Not at hbad
    have hgain : Real.log (Pb l) - Real.log (3 / ξ) ≤ Δ := by
      by_cases hq : q = 0
      · subst hq
        have h0 := gain_zero (ht rfl) l
        have h2 : Real.log 2 ≤ Real.log (3 / ξ) :=
          Real.log_le_log (by norm_num) (by rw [le_div_iff₀ hξ]; linarith)
        linarith
      · exact gain_ne hq hξ l (hbad.2 hq)
    have hP : 2 * a * K ≤ Real.log (Pb l) := by
      have h0 := Real.log_le_log (by positivity) hbad.1
      rw [Real.log_pow, ha2] at h0
      linarith
    have hΔK : a ≤ Δ / K := by
      rw [le_div_iff₀ hK']
      linarith
    have he : Real.exp (-(Δ / K)) ≤ Real.exp (-a) := Real.exp_le_exp.mpr (by linarith)
    split_ifs <;> linarith

/-- **Virtual block drift** (Lemma 6.2, first statement): there are `K ≥ 1` and `0 < γ < 1` such
that from every state `(q, t)` with `|t| ≥ 1` when `q = 0`, the `K` virtual equal-bit steps
satisfy `E exp(-V(q, t_K)/K) ≤ γ exp(-V(q, t)/K)`. -/
theorem virtual_drift : ∃ K : ℕ, 1 ≤ K ∧ ∃ γ : ℝ, 0 < γ ∧ γ < 1 ∧
    ∀ (q : ℤ) (t : ℝ), (q = 0 → 1 ≤ |t|) →
      bitE K (fun l => Real.exp (-(pot q (vt q t l) / K))) ≤ γ * Real.exp (-(pot q t / K)) := by
  set a : ℝ := Real.log (53 / 50) / 2 with hadef
  have ha : 0 < a := by
    have := Real.log_pos (by norm_num : (1 : ℝ) < 53 / 50)
    positivity
  have ha2 : Real.log (53 / 50) = 2 * a := by rw [hadef]; ring
  have hea : Real.exp (-a) < 1 := by
    calc Real.exp (-a) < Real.exp 0 := Real.exp_lt_exp.mpr (by linarith)
      _ = 1 := Real.exp_zero
  set η : ℝ := (1 - Real.exp (-a)) / 16 with hηdef
  have hη : 0 < η := by
    have : 0 < 1 - Real.exp (-a) := by linarith
    positivity
  obtain ⟨ξ, hξ, hξh, N₀, hN₀⟩ := rel_small_ball hη
  obtain ⟨N₁, hN₁⟩ := exists_pow_lt_of_lt_one hη (by norm_num : (9991 / 10000 : ℝ) < 1)
  obtain ⟨N₂, hN₂⟩ := exists_nat_ge (Real.log (3 / ξ) / a)
  refine ⟨max (max N₀ N₁) (max N₂ 1), le_max_of_le_right (le_max_right _ _),
    (1 + Real.exp (-a)) / 2, by positivity, by linarith, fun q t ht => ?_⟩
  set K : ℕ := max (max N₀ N₁) (max N₂ 1) with hKdef
  have hK0 : N₀ ≤ K := le_max_of_le_left (le_max_left _ _)
  have hK1 : N₁ ≤ K := le_max_of_le_left (le_max_right _ _)
  have hK2 : N₂ ≤ K := le_max_of_le_right (le_max_left _ _)
  have hK3 : 1 ≤ K := le_max_of_le_right (le_max_right _ _)
  have hKa : Real.log (3 / ξ) ≤ a * K := by
    have h1 : Real.log (3 / ξ) / a ≤ K := hN₂.trans (by exact_mod_cast hK2)
    rw [div_le_iff₀ ha] at h1
    linarith
  set s : ℝ := t / (1 - (3 : ℝ) ^ q) with hs
  have hgrowth : bitE K (fun l => if Pb l < (53 / 50 : ℝ) ^ K then 1 else 0) ≤ η :=
    (growth_tail K).trans ((pow_le_pow_of_le_one (by norm_num) (by norm_num) hK1).trans hN₁.le)
  have hball := hN₀ K hK0 s
  have hC := Real.exp_pos (-(pot q t / K))
  calc bitE K (fun l => Real.exp (-(pot q (vt q t l) / K)))
      ≤ bitE K (fun l => Real.exp (-(pot q t / K)) * (Real.exp (-a) + 4 *
          ((if Pb l < (53 / 50 : ℝ) ^ K then 1 else 0) +
            (if |s - Yb l| < ξ * (1 + |s|) then 1 else 0)))) :=
        bitE_mono_len K fun l hl => drift_pointwise hK3 ha2 hξ hξh hKa ht l hl
    _ = Real.exp (-(pot q t / K)) * (Real.exp (-a) + 4 *
          (bitE K (fun l => if Pb l < (53 / 50 : ℝ) ^ K then 1 else 0) +
            bitE K (fun l => if |s - Yb l| < ξ * (1 + |s|) then 1 else 0))) := by
        rw [bitE_smul, bitE_add K (fun _ => Real.exp (-a)), bitE_const, bitE_smul, bitE_add]
    _ ≤ Real.exp (-(pot q t / K)) * (Real.exp (-a) + 4 * (η + η)) := by gcongr
    _ = (1 + Real.exp (-a)) / 2 * Real.exp (-(pot q t / K)) := by rw [hηdef]; ring

end VirtualDrift

end CollatzBasins
