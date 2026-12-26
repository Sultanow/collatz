import CollatzBasins.FixedCarry
import CollatzBasins.FirstPassage
import CollatzBasins.TiltedAggregation

/-!
# Length range and carry count

Formal counterpart of Lemma 5.4 of Farrior–Sultanow, *Carry-Potential Contraction and
Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic Self-Similar
Measure*, with explicit constants.

A first passage `w` over the scale `s` (`FirstPassage.IsFirstPassage`) is *good* for the
parameters `ω, α` if `(1-ω) log s / μ_* ≤ ℓ(w) ≤ (1+ω) log s / μ_*` and `V_w ≤ s^α`, with
`μ_* = log 3 - (4/3) log 2`. For scales `b ≤ s_w, s_v ≤ c ≤ b^{1+δ}` with `b ≥ 1`:

* `length_le`, `length_diff`: both lengths are at most `(1+ω)(1+δ) log b / μ_*`, and
  `l - k ≤ (2ω + δ + ωδ) log b / μ_*` (no additive constant is needed);
* `carry_bound`: for a compatible pair of good first passages with `k ≤ l`,
  `|Z| ≤ 3 · 3^{l-k} · 4^{|j|} · b^{δ + (1+δ)α}`;
* `carry_count`: the admissible carries are at most `6 · 3^{l-k} 4^{|j|} b^{δ+(1+δ)α} + 1` in
  number;
* `compared_bits_pos`, `compared_bits_neg`: `m ≥ min(D_w, D_v) - 2|j|` in both orientations.
-/

namespace CollatzBasins

namespace CarryCount

open OffsetSpacing FixedCarry FirstPassage

/-- `μ_* = log 3 - (4/3) log 2`. -/
noncomputable def muStar : ℝ := Real.log 3 - 4 / 3 * Real.log 2

theorem muStar_pos : 0 < muStar := by
  have h : Real.log ((2 : ℝ) ^ 4) < Real.log ((3 : ℝ) ^ 3) :=
    Real.log_lt_log (by norm_num) (by norm_num)
  rw [Real.log_pow, Real.log_pow] at h
  unfold muStar
  push_cast at h
  linarith

/-- A word is good at the scale `s` for the parameters `ω, α`. -/
def Good (ω α s : ℝ) (w : List ℕ) : Prop :=
  (1 - ω) * Real.log s / muStar ≤ w.length ∧ (w.length : ℝ) ≤ (1 + ω) * Real.log s / muStar ∧
    (normOffset w : ℝ) ≤ s ^ α

/-! ### Lengths -/

theorem log_le_of_scale {b c s δ : ℝ} (hb : 0 < b) (hbs : b ≤ s) (hs : s ≤ c)
    (hc : c ≤ b ^ (1 + δ)) : Real.log s ≤ (1 + δ) * Real.log b := by
  have hs0 : 0 < s := hb.trans_le hbs
  calc Real.log s ≤ Real.log (b ^ (1 + δ)) := Real.log_le_log hs0 (hs.trans hc)
    _ = (1 + δ) * Real.log b := Real.log_rpow hb _

/-- Both lengths are `O(log b)`. -/
theorem length_le {ω α δ b c s : ℝ} {w : List ℕ} (hω : 0 ≤ 1 + ω) (hb : 0 < b) (hbs : b ≤ s)
    (hs : s ≤ c) (hc : c ≤ b ^ (1 + δ)) (hg : Good ω α s w) :
    (w.length : ℝ) ≤ (1 + ω) * (1 + δ) * Real.log b / muStar := by
  have h := log_le_of_scale hb hbs hs hc
  calc (w.length : ℝ) ≤ (1 + ω) * Real.log s / muStar := hg.2.1
    _ ≤ (1 + ω) * ((1 + δ) * Real.log b) / muStar :=
        div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left h hω) muStar_pos.le
    _ = (1 + ω) * (1 + δ) * Real.log b / muStar := by ring

theorem length_ge {ω α b s : ℝ} {w : List ℕ} (hω : ω ≤ 1) (hb : 0 < b) (hbs : b ≤ s)
    (hg : Good ω α s w) : (1 - ω) * Real.log b / muStar ≤ w.length := by
  have h : Real.log b ≤ Real.log s := Real.log_le_log hb hbs
  calc (1 - ω) * Real.log b / muStar ≤ (1 - ω) * Real.log s / muStar :=
        div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left h (by linarith)) muStar_pos.le
    _ ≤ w.length := hg.1

/-- **Length range.** Two good words at scales in `[b, c]`, `c ≤ b^{1+δ}`, differ in length by at
most `(2ω + δ + ωδ) log b / μ_*`. -/
theorem length_diff {ω α δ b c s t : ℝ} {w v : List ℕ} (hω0 : 0 ≤ 1 + ω) (hω1 : ω ≤ 1)
    (hb : 0 < b) (hbs : b ≤ s) (hbt : b ≤ t) (ht : t ≤ c) (hc : c ≤ b ^ (1 + δ))
    (hw : Good ω α s w) (hv : Good ω α t v) :
    (v.length : ℝ) - w.length ≤ (2 * ω + δ + ω * δ) * Real.log b / muStar := by
  have h1 := length_le hω0 hb hbt ht hc hv
  have h2 := length_ge hω1 hb hbs hw
  have e : (1 + ω) * (1 + δ) * Real.log b / muStar - (1 - ω) * Real.log b / muStar =
      (2 * ω + δ + ω * δ) * Real.log b / muStar := by ring
  linarith

/-! ### The carry bound -/

/-- The real-arithmetic core of the carry bound. -/
theorem carry_core {Av Aw Vv Vw c e f G F Q P : ℝ} (hAv : 1 ≤ Av) (hAw : 1 ≤ Aw)
    (hVv0 : 0 ≤ Vv) (hVv : Vv ≤ P) (hVw0 : 0 ≤ Vw) (hVw : Vw ≤ P)
    (hr1 : Aw ≤ 3 / 2 * Q * Av) (hr2 : Av ≤ 3 / 2 * Q * Aw) (he0 : 0 < e) (he : e ≤ F)
    (hf : f ≤ F) (hef : f * e = 1) (hc : |c| ≤ F / 3) (hfc : f * |c| ≤ F / 3) (hG : 1 ≤ G)
    (hF : 1 ≤ F) (hQ : 1 ≤ Q) (hP : 1 ≤ P) :
    max (G / Av) (f / Aw) * (Av * Vv + e * (Aw * Vw) + |c|) ≤ 3 * G * F * Q * P := by
  have hf0 : 0 < f := by
    rcases lt_or_ge 0 f with h | h
    · exact h
    · nlinarith
  have hT0 : 0 ≤ Av * Vv + e * (Aw * Vw) + |c| := by positivity
  have hFQ : 1 ≤ F * Q := one_le_mul_of_one_le_of_one_le hF hQ
  have hPK : P ≤ F * Q * P := by
    have := mul_le_mul_of_nonneg_right hFQ (by linarith : (0 : ℝ) ≤ P)
    linarith
  have hFK : F ≤ F * Q * P := by
    have h1 : F * 1 ≤ F * Q := mul_le_mul_of_nonneg_left hQ (by linarith)
    have h2 : F * Q * 1 ≤ F * Q * P := mul_le_mul_of_nonneg_left hP (by linarith)
    linarith
  have hFQP : 1 ≤ F * Q * P := by linarith
  have hK0 : 0 ≤ F * Q * P := by linarith
  have hAvK : F * Q * P ≤ Av * (F * Q * P) := by
    have := mul_le_mul_of_nonneg_right hAv hK0; linarith
  have hAwK : F * Q * P ≤ Aw * (F * Q * P) := by
    have := mul_le_mul_of_nonneg_right hAw hK0; linarith
  rw [max_mul_of_nonneg _ _ hT0]
  apply max_le
  · rw [div_mul_eq_mul_div, div_le_iff₀ (by linarith)]
    have t1 : Av * Vv ≤ Av * (F * Q * P) :=
      mul_le_mul_of_nonneg_left (hVv.trans hPK) (by linarith)
    have t2 : e * (Aw * Vw) ≤ 3 / 2 * Av * (F * Q * P) := by
      have a1 : Aw * Vw ≤ 3 / 2 * Q * Av * P := mul_le_mul hr1 hVw hVw0 (by nlinarith)
      have a2 : e * (Aw * Vw) ≤ F * (3 / 2 * Q * Av * P) :=
        mul_le_mul he a1 (by positivity) (by linarith)
      nlinarith
    have t3 : |c| ≤ 1 / 3 * Av * (F * Q * P) := by linarith
    have hT : Av * Vv + e * (Aw * Vw) + |c| ≤ 17 / 6 * Av * (F * Q * P) := by linarith
    calc G * (Av * Vv + e * (Aw * Vw) + |c|) ≤ G * (17 / 6 * Av * (F * Q * P)) :=
          mul_le_mul_of_nonneg_left hT (by linarith)
      _ ≤ 3 * G * F * Q * P * Av := by nlinarith
  · rw [div_mul_eq_mul_div, div_le_iff₀ (by linarith)]
    have t1 : f * (Av * Vv) ≤ 3 / 2 * Aw * (F * Q * P) := by
      have a1 : Av * Vv ≤ 3 / 2 * Q * Aw * P := mul_le_mul hr2 hVv hVv0 (by nlinarith)
      have a2 : f * (Av * Vv) ≤ F * (3 / 2 * Q * Aw * P) :=
        mul_le_mul hf a1 (by positivity) (by linarith)
      nlinarith
    have t2 : f * (e * (Aw * Vw)) ≤ Aw * (F * Q * P) := by
      rw [← mul_assoc, hef, one_mul]
      exact mul_le_mul_of_nonneg_left (hVw.trans hPK) (by linarith)
    have t3 : f * |c| ≤ 1 / 3 * Aw * (F * Q * P) := by linarith
    have hT : f * (Av * Vv + e * (Aw * Vw) + |c|) ≤ 17 / 6 * Aw * (F * Q * P) := by
      rw [mul_add, mul_add]; linarith
    calc f * (Av * Vv + e * (Aw * Vw) + |c|) ≤ 17 / 6 * Aw * (F * Q * P) := hT
      _ ≤ 3 * G * F * Q * P * Aw := by nlinarith

/-- `|1 - x| ≤ max(1, x)` for `x ≥ 0`, in the form used for `c_j`. -/
theorem abs_one_sub_le {x F : ℝ} (hx : 0 ≤ x) (hxF : x ≤ F) (hF : 1 ≤ F) : |x - 1| ≤ F := by
  rw [abs_le]; constructor <;> linarith

theorem four_zpow_le (j : ℤ) : (4 : ℝ) ^ j ≤ 4 ^ j.natAbs := by
  rw [← zpow_natCast]
  exact zpow_le_zpow_right₀ (by norm_num) (by omega)

/-- **Carry bound** (Lemma 5.4). Let `w, v` be first passages over the scales `s_w, s_v ∈ [b, c]`,
good for `ω, α`, of lengths `k ≤ l`, with `b ≥ 1`, `c ≤ b^{1+δ}`, `α, δ ≥ 0`, and let `(w, v)` be
compatible with carry `Z`. Then `|Z| ≤ 3 · 3^{l-k} · 4^{|j|} · b^{δ + (1+δ)α}`. -/
theorem carry_bound {ω α δ : ℝ} {b c sw sv : ℚ} {k l Dw Dv : ℕ} {j Z : ℤ}
    {p : List ℕ × List ℕ} (hb : 1 ≤ (b : ℝ)) (hα : 0 ≤ α) (hδ : 0 ≤ δ)
    (hc : (c : ℝ) ≤ (b : ℝ) ^ (1 + δ)) (hbw : b ≤ sw) (hwc : sw ≤ c) (hbv : b ≤ sv)
    (hvc : sv ≤ c) (hkl : k ≤ l) (hp : Compatible k l Dw Dv j Z p)
    (hfw : IsFirstPassage sw p.1) (hfv : IsFirstPassage sv p.2)
    (hgw : Good ω α sw p.1) (hgv : Good ω α sv p.2) :
    |(Z : ℝ)| ≤ 3 * 3 ^ (l - k) * 4 ^ j.natAbs * (b : ℝ) ^ (δ + (1 + δ) * α) := by
  obtain ⟨hw, hv, pw, pv, hk, hl, hDw, hDv, hZ⟩ := hp
  obtain ⟨_, _, _, _, hAw1, hAw2⟩ := first_passage_shape hfw pw
  obtain ⟨_, _, _, _, hAv1, hAv2⟩ := first_passage_shape hfv pv
  have hb0 : (0 : ℝ) < b := by linarith
  -- real versions of the quantities
  set Aw : ℝ := (multiplier p.1 : ℝ) with hAw
  set Av : ℝ := (multiplier p.2 : ℝ) with hAv
  set Vw : ℝ := (normOffset p.1 : ℝ) with hVw
  set Vv : ℝ := (normOffset p.2 : ℝ) with hVv
  have hAw0 : 0 < Aw := by rw [hAw]; exact_mod_cast RecordMoments.multiplier_pos _
  have hAv0 : 0 < Av := by rw [hAv]; exact_mod_cast RecordMoments.multiplier_pos _
  have hbw' : (b : ℝ) ≤ sw := by exact_mod_cast hbw
  have hwc' : (sw : ℝ) ≤ c := by exact_mod_cast hwc
  have hbv' : (b : ℝ) ≤ sv := by exact_mod_cast hbv
  have hvc' : (sv : ℝ) ≤ c := by exact_mod_cast hvc
  have hAw1' : (sw : ℝ) < Aw := by rw [hAw]; exact_mod_cast hAw1
  have hAw2' : Aw ≤ 3 / 2 * sw := by
    have h := (Rat.cast_le (K := ℝ)).mpr hAw2; push_cast at h; rw [hAw]; exact h
  have hAv1' : (sv : ℝ) < Av := by rw [hAv]; exact_mod_cast hAv1
  have hAv2' : Av ≤ 3 / 2 * sv := by
    have h := (Rat.cast_le (K := ℝ)).mpr hAv2; push_cast at h; rw [hAv]; exact h
  set Q : ℝ := (b : ℝ) ^ δ with hQ
  set P : ℝ := (b : ℝ) ^ ((1 + δ) * α) with hP
  have hQ1 : 1 ≤ Q := Real.one_le_rpow hb hδ
  have hP1 : 1 ≤ P := Real.one_le_rpow hb (by positivity)
  have hcQ : (c : ℝ) ≤ b * Q := by
    rw [hQ, ← Real.rpow_one_add' hb0.le (by linarith)]
    exact hc
  have hV : ∀ s : ℚ, b ≤ s → s ≤ c → ∀ w : List ℕ, Good ω α s w → (normOffset w : ℝ) ≤ P := by
    intro s hbs hsc w hg
    have hs0 : (0 : ℝ) ≤ s := by have : (b : ℝ) ≤ s := by exact_mod_cast hbs
                                 linarith
    calc (normOffset w : ℝ) ≤ (s : ℝ) ^ α := hg.2.2
      _ ≤ (c : ℝ) ^ α := Real.rpow_le_rpow hs0 (by exact_mod_cast hsc) hα
      _ ≤ ((b : ℝ) ^ (1 + δ)) ^ α := Real.rpow_le_rpow (by linarith) hc hα
      _ = P := by rw [hP, ← Real.rpow_mul hb0.le]
  have hVw0 : 0 ≤ Vw := by rw [hVw]; exact_mod_cast TiltedAggregation.normOffset_nonneg _
  have hVv0 : 0 ≤ Vv := by rw [hVv]; exact_mod_cast TiltedAggregation.normOffset_nonneg _
  have hVwP : Vw ≤ P := hV sw hbw hwc p.1 hgw
  have hVvP : Vv ≤ P := hV sv hbv hvc p.2 hgv
  -- offsets as `A V`
  have hBw : (offset p.1 : ℝ) = Aw * Vw := by
    have h : Vw = (offset p.1 : ℝ) / Aw := by rw [hVw, hAw, normOffset, Rat.cast_div]
    rw [h, mul_div_assoc', mul_div_cancel_left₀ _ hAw0.ne']
  have hBv : (offset p.2 : ℝ) = Av * Vv := by
    have h : Vv = (offset p.2 : ℝ) / Av := by rw [hVv, hAv, normOffset, Rat.cast_div]
    rw [h, mul_div_assoc', mul_div_cancel_left₀ _ hAv0.ne']
  -- the carry in ℝ
  have hZr : (Z : ℝ) = (2 : ℝ) ^ max (p.2.sum : ℤ) (p.1.sum - 2 * j) *
      ((offset p.2 : ℝ) - 4 ^ j * (offset p.1 : ℝ) - (CarryShift.cj j : ℝ)) / 3 ^ p.1.length := by
    have := congrArg (Rat.cast : ℚ → ℝ) hZ
    simp only [Rat.cast_div, Rat.cast_mul, Rat.cast_sub, Rat.cast_zpow, Rat.cast_pow,
      Rat.cast_ofNat, Rat.cast_intCast] at this
    exact this.symm
  have hcj : (CarryShift.cj j : ℝ) = ((4 : ℝ) ^ j - 1) / 3 := by
    rw [CarryShift.cj]
    simp only [Rat.cast_div, Rat.cast_sub, Rat.cast_zpow, Rat.cast_ofNat, Rat.cast_one]
  set e : ℝ := (4 : ℝ) ^ j with he
  set f : ℝ := (4 : ℝ) ^ (-j) with hf
  set F : ℝ := (4 : ℝ) ^ j.natAbs with hF
  have he0 : 0 < e := by positivity
  have hef : f * e = 1 := by rw [hf, he, ← zpow_add₀ (by norm_num), neg_add_cancel, zpow_zero]
  have heF : e ≤ F := four_zpow_le j
  have hfF : f ≤ F := by
    have := four_zpow_le (-j); rwa [Int.natAbs_neg] at this
  have hF1 : 1 ≤ F := one_le_pow₀ (by norm_num)
  have hc3 : |(CarryShift.cj j : ℝ)| ≤ F / 3 := by
    rw [hcj, abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 3)]
    exact div_le_div_of_nonneg_right (abs_one_sub_le he0.le heF hF1) (by norm_num)
  have hfc3 : f * |(CarryShift.cj j : ℝ)| ≤ F / 3 := by
    have hf0 : 0 < f := by positivity
    have h1 : f * |(CarryShift.cj j : ℝ)| = |f * (CarryShift.cj j : ℝ)| := by
      rw [abs_mul, abs_of_pos hf0]
    have h2 : f * (CarryShift.cj j : ℝ) = (1 - f) / 3 := by
      rw [hcj, mul_div_assoc', mul_sub, hef, mul_one]
    rw [h1, h2, abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 3), abs_sub_comm]
    exact div_le_div_of_nonneg_right (abs_one_sub_le hf0.le hfF hF1) (by norm_num)
  -- the factor 2^L / 3^k
  have hL : (2 : ℝ) ^ max (p.2.sum : ℤ) (p.1.sum - 2 * j) =
      max ((2 : ℝ) ^ (p.2.sum : ℤ)) ((2 : ℝ) ^ ((p.1.sum : ℤ) - 2 * j)) :=
    Monotone.map_max (fun _ _ h => zpow_le_zpow_right₀ (by norm_num) h)
  set G : ℝ := (3 : ℝ) ^ (l - k) with hG
  have hG1 : 1 ≤ G := one_le_pow₀ (by norm_num)
  have h3 : (3 : ℝ) ^ l = 3 ^ (l - k) * 3 ^ k := by rw [← pow_add, Nat.sub_add_cancel hkl]
  have hX : (2 : ℝ) ^ (p.2.sum : ℤ) / 3 ^ p.1.length = G / Av := by
    rw [hAv, multiplier_eq, hG, hk, zpow_natCast]
    simp only [Rat.cast_div, Rat.cast_pow, Rat.cast_ofNat]
    rw [hl, h3]
    field_simp
  have hY : (2 : ℝ) ^ ((p.1.sum : ℤ) - 2 * j) / 3 ^ p.1.length = f / Aw := by
    rw [hAw, multiplier_eq, hf, hk]
    simp only [Rat.cast_div, Rat.cast_pow, Rat.cast_ofNat]
    have h4 : (2 : ℝ) ^ (2 * j) = 4 ^ j := by rw [zpow_mul]; norm_num
    rw [zpow_sub₀ (by norm_num), zpow_natCast, h4, zpow_neg]
    field_simp
  -- assemble
  have hT : |(offset p.2 : ℝ) - e * (offset p.1 : ℝ) - (CarryShift.cj j : ℝ)| ≤
      Av * Vv + e * (Aw * Vw) + |(CarryShift.cj j : ℝ)| := by
    rw [hBv, hBw]
    calc _ ≤ |Av * Vv - e * (Aw * Vw)| + |(CarryShift.cj j : ℝ)| := abs_sub _ _
      _ ≤ |Av * Vv| + |e * (Aw * Vw)| + |(CarryShift.cj j : ℝ)| := by gcongr; exact abs_sub _ _
      _ = _ := by rw [abs_of_nonneg (by positivity), abs_of_nonneg (by positivity)]
  have hZabs : |(Z : ℝ)| ≤ max (G / Av) (f / Aw) * (Av * Vv + e * (Aw * Vw) +
      |(CarryShift.cj j : ℝ)|) := by
    rw [hZr, abs_div, abs_mul,
      abs_of_pos (by positivity : (0 : ℝ) < (2 : ℝ) ^ max (p.2.sum : ℤ) (p.1.sum - 2 * j)),
      abs_of_pos (by positivity : (0 : ℝ) < 3 ^ p.1.length), mul_div_right_comm, hL,
      ← max_div_div_right (by positivity : (0 : ℝ) ≤ 3 ^ p.1.length), hX, hY]
    exact mul_le_mul_of_nonneg_left hT (le_max_of_le_left (div_nonneg (by linarith) hAv0.le))
  have hr1 : Aw ≤ 3 / 2 * Q * Av := by
    have h := mul_le_mul_of_nonneg_right (by linarith : (b : ℝ) ≤ Av) (by linarith : (0 : ℝ) ≤ Q)
    linarith
  have hr2 : Av ≤ 3 / 2 * Q * Aw := by
    have h := mul_le_mul_of_nonneg_right (by linarith : (b : ℝ) ≤ Aw) (by linarith : (0 : ℝ) ≤ Q)
    linarith
  have hcore := carry_core (by linarith) (by linarith) hVv0 hVvP hVw0 hVwP hr1 hr2 he0 heF hfF
    hef hc3 hfc3 hG1 hF1 hQ1 hP1
  have hQP : Q * P = (b : ℝ) ^ (δ + (1 + δ) * α) := by
    rw [hQ, hP, ← Real.rpow_add hb0]
  calc |(Z : ℝ)| ≤ 3 * G * F * Q * P := hZabs.trans hcore
    _ = 3 * 3 ^ (l - k) * 4 ^ j.natAbs * (b : ℝ) ^ (δ + (1 + δ) * α) := by
      rw [← hQP]; ring

/-- Integers of absolute value at most `M` are at most `2M + 1` in number. -/
theorem card_le_of_abs_le (S : Finset ℤ) {M : ℝ} (hM : 0 ≤ M)
    (h : ∀ Z ∈ S, |(Z : ℝ)| ≤ M) : (S.card : ℝ) ≤ 2 * M + 1 := by
  set n : ℤ := ⌊M⌋ with hn
  have hn0 : 0 ≤ n := Int.floor_nonneg.mpr hM
  have hsub : S ⊆ Finset.Icc (-n) n := by
    intro Z hZ
    have h1 := abs_le.mp (h Z hZ)
    rw [Finset.mem_Icc]
    constructor
    · have : (-Z : ℤ) ≤ n := Int.le_floor.mpr (by push_cast; linarith)
      omega
    · exact Int.le_floor.mpr h1.2
  have hcard := Finset.card_le_card hsub
  rw [Int.card_Icc] at hcard
  have e : ((n + 1 - -n).toNat : ℤ) = 2 * n + 1 := by
    rw [Int.toNat_of_nonneg (by omega)]; ring
  have hc : (S.card : ℝ) ≤ 2 * (n : ℝ) + 1 := by
    have : (S.card : ℤ) ≤ 2 * n + 1 := by rw [← e]; exact_mod_cast hcard
    exact_mod_cast this
  have hnM : (n : ℝ) ≤ M := Int.floor_le M
  linarith

/-- **Carry count** (Lemma 5.4). The carries `Z` for which compatible pairs of good first passages
as in `carry_bound` exist are at most `6 · 3^{l-k} · 4^{|j|} · b^{δ+(1+δ)α} + 1` in number. -/
theorem carry_count {ω α δ : ℝ} {b c : ℚ} {k l Dw Dv : ℕ} {j : ℤ} (S : Finset ℤ)
    (hb : 1 ≤ (b : ℝ)) (hα : 0 ≤ α) (hδ : 0 ≤ δ) (hc : (c : ℝ) ≤ (b : ℝ) ^ (1 + δ))
    (hkl : k ≤ l)
    (hS : ∀ Z ∈ S, ∃ (p : List ℕ × List ℕ) (sw sv : ℚ), b ≤ sw ∧ sw ≤ c ∧ b ≤ sv ∧ sv ≤ c ∧
      Compatible k l Dw Dv j Z p ∧ IsFirstPassage sw p.1 ∧ IsFirstPassage sv p.2 ∧
      Good ω α sw p.1 ∧ Good ω α sv p.2) :
    (S.card : ℝ) ≤ 6 * 3 ^ (l - k) * 4 ^ j.natAbs * (b : ℝ) ^ (δ + (1 + δ) * α) + 1 := by
  have hM : 0 ≤ 3 * 3 ^ (l - k) * 4 ^ j.natAbs * (b : ℝ) ^ (δ + (1 + δ) * α) := by positivity
  have h := card_le_of_abs_le S hM fun Z hZ => by
    obtain ⟨p, sw, sv, h1, h2, h3, h4, hp, hfw, hfv, hgw, hgv⟩ := hS Z hZ
    exact carry_bound hb hα hδ hc h1 h2 h3 h4 hkl hp hfw hfv hgw hgv
  linarith

/-! ### Compared bits -/

/-- First orientation: `min(D_x, D_y - d) ≥ min(D_w, D_v) - 2|j|` with `x = X_w`, `d = e`. -/
theorem compared_bits_pos (Dw Dv : ℕ) (j : ℤ) :
    min (Dw : ℤ) ((Dv : ℤ) - ((Dv : ℤ) - Dw + 2 * j)) ≥ min (Dw : ℤ) Dv - 2 * |j| := by
  rcases abs_cases j with ⟨h, _⟩ | ⟨h, _⟩ <;> rw [h] <;> omega

/-- Second orientation: `min(D_x, D_y - d) ≥ min(D_w, D_v) - 2|j|` with `x = X_v`, `d = -e`. -/
theorem compared_bits_neg (Dw Dv : ℕ) (j : ℤ) :
    min (Dv : ℤ) ((Dw : ℤ) - (-((Dv : ℤ) - Dw + 2 * j))) ≥ min (Dw : ℤ) Dv - 2 * |j| := by
  rcases abs_cases j with ⟨h, _⟩ | ⟨h, _⟩ <;> rw [h] <;> omega

end CarryCount

end CollatzBasins
