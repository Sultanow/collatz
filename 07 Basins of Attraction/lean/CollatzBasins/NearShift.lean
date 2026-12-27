import CollatzBasins.OverlapModel
import CollatzBasins.CarryRaw
import CollatzBasins.CarryCount

/-!
# Near shifts in the proof of Theorem 6.6

Formal counterpart of the first half of the proof of Theorem 6.6 in Farrior–Sultanow,
*Carry-Potential Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a
Critical 3-Adic Self-Similar Measure*: the overlap of first-passage cylinders at one shift
`g_{2j}`, `j ≥ 1`, and fixed lengths, bounded by the fixed-carry raw bound (Proposition 6.5) and
the carry count (Lemma 5.4).

* `compatible_of_compat_le`, `compatible_of_compat_ge`: two cylinders that meet after `g_{2j}`
  (`OverlapModel.Compat`) give a compatible pair of Section 5 with an integral carry, with the
  shorter word first; when the first-passage word of `H_b` is the longer one, the roles are
  swapped and the shift becomes `-j`;
* `sum_eq_of_first_passage`: first passages over one level with the same length have the same
  division total;
* `near_shift_core`: for fixed lengths `k, l` and a shift `j ≥ 1`, the compatible pairs of good
  first passages over levels `s` and `t` in `[b, c]` have total weight `A_w A_v 3^{-max(k,l)}` at most
  `(6·3^{|l-k|}4^j b^{δ+(1+δ)α} + 1) · 3^{-|l-k|/2} · 4^θ 2^{θ(2j+1)/K} ρ^{⌊M/K⌋}`,
  `M = min(k,l) - 2j`, given the conclusions of `raw_contract`;
* `near_shift`: the same with `θ, ρ` from the block drift of Lemma 6.2.
-/

namespace CollatzBasins

namespace NearShift

open Finset OffsetSpacing TiltedAggregation OverlapModel FixedCarry FirstPassage

/-! ### Integers and units -/

theorem three_dvd_four_pow_sub_one (n : ℕ) : 3 ∣ 4 ^ n - 1 := by
  simpa using Nat.sub_dvd_pow_sub_pow 4 1 n

theorem cN_cast (n : ℕ) : ((cN n : ℕ) : ℚ) = ((4 : ℚ) ^ n - 1) / 3 := by
  unfold cN
  rw [Nat.cast_div (three_dvd_four_pow_sub_one n) (by norm_num),
    Nat.cast_sub (Nat.one_le_pow _ _ (by norm_num))]
  push_cast
  ring

theorem isUnit_two_pow (q D : ℕ) : IsUnit ((2 : ZMod (3 ^ q)) ^ D) := by
  apply IsUnit.pow
  have h : Nat.Coprime 2 (3 ^ q) := Nat.Coprime.pow_right _ (by decide)
  simpa using (ZMod.isUnit_iff_coprime 2 (3 ^ q)).mpr h

theorem numer_cast (q : ℕ) (w : List ℕ) :
    ((numer w : ℕ) : ZMod (3 ^ q)) = cylinder q w * 2 ^ w.sum := by
  unfold cylinder
  rw [mul_assoc, ZMod.inv_mul_of_unit _ (isUnit_two_pow q w.sum), mul_one]

/-! ### The carry, first orientation -/

/-- `max(D_v, D_w - 2j)`. -/
def ePos (j : ℕ) (w v : List ℕ) : ℕ := max v.sum (w.sum - 2 * j)

/-- `2^{max(D_v, D_w - 2j)} (B_v - 4^j B_w - c_j)` as an integer. -/
def Ypos (j : ℕ) (w v : List ℕ) : ℤ :=
  2 ^ (ePos j w v - v.sum) * (numer v : ℤ) - 2 ^ (ePos j w v + 2 * j - w.sum) * (numer w : ℤ) -
    2 ^ ePos j w v * (cN j : ℤ)

theorem Ypos_eq (j : ℕ) (w v : List ℕ) :
    (Ypos j w v : ℚ) = (2 : ℚ) ^ max (v.sum : ℤ) (w.sum - 2 * (j : ℤ)) *
      (offset v - 4 ^ (j : ℤ) * offset w - CarryShift.cj j) := by
  have hmax : max (v.sum : ℤ) (w.sum - 2 * (j : ℤ)) = ((ePos j w v : ℕ) : ℤ) := by
    unfold ePos; omega
  have h1 : ePos j w v = (ePos j w v - v.sum) + v.sum := by unfold ePos; omega
  have h2 : ePos j w v + 2 * j = (ePos j w v + 2 * j - w.sum) + w.sum := by unfold ePos; omega
  have e1 : (2 : ℚ) ^ ePos j w v = 2 ^ (ePos j w v - v.sum) * 2 ^ v.sum := by
    rw [← pow_add, ← h1]
  have e2 : (2 : ℚ) ^ ePos j w v * 4 ^ j = 2 ^ (ePos j w v + 2 * j - w.sum) * 2 ^ w.sum := by
    rw [← pow_add, ← h2, pow_add, pow_mul]
    norm_num
  rw [hmax, zpow_natCast, zpow_natCast, CarryShift.cj_natCast, offset_eq, offset_eq]
  unfold Ypos
  push_cast
  rw [cN_cast]
  have hP : (2 : ℚ) ^ v.sum ≠ 0 := by positivity
  have hQ : (2 : ℚ) ^ w.sum ≠ 0 := by positivity
  have r1 : (2 : ℚ) ^ ePos j w v * ((numer v : ℚ) / 2 ^ v.sum) =
      2 ^ (ePos j w v - v.sum) * numer v := by
    rw [e1]; field_simp
  have r2 : (2 : ℚ) ^ ePos j w v * (4 ^ j * ((numer w : ℚ) / 2 ^ w.sum)) =
      2 ^ (ePos j w v + 2 * j - w.sum) * numer w := by
    rw [← mul_assoc, e2]; field_simp
  rw [mul_sub, mul_sub, r1, r2]

/-- The shifted cylinders meet at depth `k = ℓ(w) ≤ ℓ(v)` exactly when `3^k` divides `Ypos`. -/
theorem Ypos_zmod {j : ℕ} {w v : List ℕ} (hkl : w.length ≤ v.length) (h : Compat j w v) :
    (Ypos j w v : ZMod (3 ^ w.length)) = 0 := by
  unfold Compat CompatAt at h
  rw [min_eq_left hkl] at h
  set k := w.length
  have f1 : (2 : ZMod (3 ^ k)) ^ ePos j w v =
      2 ^ (ePos j w v - v.sum) * 2 ^ v.sum := by
    rw [← pow_add]; congr 1; unfold ePos; omega
  have f2 : (2 : ZMod (3 ^ k)) ^ ePos j w v * 4 ^ j =
      2 ^ (ePos j w v + 2 * j - w.sum) * 2 ^ w.sum := by
    rw [show (4 : ZMod (3 ^ k)) = 2 ^ 2 by norm_num, ← pow_mul, ← pow_add, ← pow_add]
    congr 1; unfold ePos; omega
  have : (Ypos j w v : ZMod (3 ^ k)) = (2 : ZMod (3 ^ k)) ^ ePos j w v *
      (cylinder k v - ((4 : ZMod (3 ^ k)) ^ j * cylinder k w + (cN j : ZMod (3 ^ k)))) := by
    unfold Ypos
    push_cast
    rw [numer_cast, numer_cast]
    linear_combination (-(cylinder k v)) * f1 + cylinder k w * f2
  rw [this, h, sub_self, mul_zero]

/-- **Compatible pair, first orientation.** -/
theorem compatible_of_compat_le {j : ℕ} {w v : List ℕ} (hw : w ≠ []) (hv : v ≠ [])
    (pw : ∀ a ∈ w, 1 ≤ a) (pv : ∀ a ∈ v, 1 ≤ a) (hkl : w.length ≤ v.length) (h : Compat j w v) :
    Compatible w.length v.length w.sum v.sum j (Ypos j w v / 3 ^ w.length) (w, v) := by
  have hdvd : ((3 ^ w.length : ℕ) : ℤ) ∣ Ypos j w v :=
    (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).mp (Ypos_zmod hkl h)
  push_cast at hdvd
  refine ⟨hw, hv, pw, pv, rfl, rfl, rfl, rfl, ?_⟩
  show (2 : ℚ) ^ max (v.sum : ℤ) (w.sum - 2 * (j : ℤ)) *
      (offset v - 4 ^ (j : ℤ) * offset w - CarryShift.cj j) / 3 ^ w.length = _
  rw [Int.cast_div hdvd (by positivity), ← Ypos_eq]
  push_cast
  ring

/-! ### The carry, second orientation -/

/-- `max(D_w, D_v + 2j)`. -/
def eNeg (j : ℕ) (w v : List ℕ) : ℕ := max w.sum (v.sum + 2 * j)

/-- `2^{max(D_w, D_v + 2j)} (B_w - 4^{-j} B_v - c_{-j})` as an integer. -/
def Yneg (j : ℕ) (w v : List ℕ) : ℤ :=
  2 ^ (eNeg j w v - w.sum) * (numer w : ℤ) - 2 ^ (eNeg j w v - 2 * j - v.sum) * (numer v : ℤ) +
    2 ^ (eNeg j w v - 2 * j) * (cN j : ℤ)

theorem Yneg_eq (j : ℕ) (w v : List ℕ) :
    (Yneg j w v : ℚ) = (2 : ℚ) ^ max (w.sum : ℤ) (v.sum - 2 * (-(j : ℤ))) *
      (offset w - 4 ^ (-(j : ℤ)) * offset v - CarryShift.cj (-(j : ℤ))) := by
  have hmax : max (w.sum : ℤ) (v.sum - 2 * (-(j : ℤ))) = ((eNeg j w v : ℕ) : ℤ) := by
    unfold eNeg; omega
  have e1 : (2 : ℚ) ^ eNeg j w v = 2 ^ (eNeg j w v - w.sum) * 2 ^ w.sum := by
    rw [← pow_add]; congr 1; unfold eNeg; omega
  have e2 : (2 : ℚ) ^ eNeg j w v = 2 ^ (eNeg j w v - 2 * j - v.sum) * 2 ^ v.sum * 4 ^ j := by
    rw [show (4 : ℚ) = 2 ^ 2 by norm_num, ← pow_mul, ← pow_add, ← pow_add]
    congr 1; unfold eNeg; omega
  have e3 : (2 : ℚ) ^ eNeg j w v = 2 ^ (eNeg j w v - 2 * j) * 4 ^ j := by
    rw [show (4 : ℚ) = 2 ^ 2 by norm_num, ← pow_mul, ← pow_add]
    congr 1; unfold eNeg; omega
  rw [hmax, zpow_natCast, zpow_neg, zpow_natCast, CarryShift.cj_neg_natCast, offset_eq, offset_eq]
  unfold Yneg
  push_cast
  rw [cN_cast]
  have hP : (2 : ℚ) ^ v.sum ≠ 0 := by positivity
  have hQ : (2 : ℚ) ^ w.sum ≠ 0 := by positivity
  have hF : (4 : ℚ) ^ j ≠ 0 := by positivity
  have r1 : (2 : ℚ) ^ eNeg j w v * ((numer w : ℚ) / 2 ^ w.sum) =
      2 ^ (eNeg j w v - w.sum) * numer w := by
    rw [e1]; field_simp
  have r2 : (2 : ℚ) ^ eNeg j w v * ((4 ^ j)⁻¹ * ((numer v : ℚ) / 2 ^ v.sum)) =
      2 ^ (eNeg j w v - 2 * j - v.sum) * numer v := by
    rw [e2]; field_simp
  have r3 : (2 : ℚ) ^ eNeg j w v * -(((4 : ℚ) ^ j - 1) / (3 * 4 ^ j)) =
      -(2 ^ (eNeg j w v - 2 * j) * ((4 ^ j - 1) / 3)) := by
    rw [e3]; field_simp
  rw [mul_sub, mul_sub, r1, r2, r3]
  ring

/-- At depth `l = ℓ(v) ≤ ℓ(w)` the shifted cylinders meet exactly when `3^l` divides `Yneg`. -/
theorem Yneg_zmod {j : ℕ} {w v : List ℕ} (hlk : v.length ≤ w.length) (h : Compat j w v) :
    (Yneg j w v : ZMod (3 ^ v.length)) = 0 := by
  unfold Compat CompatAt at h
  rw [min_eq_right hlk] at h
  set l := v.length
  have f1 : (2 : ZMod (3 ^ l)) ^ (eNeg j w v - w.sum) * 2 ^ w.sum =
      2 ^ (eNeg j w v - 2 * j) * 4 ^ j := by
    rw [show (4 : ZMod (3 ^ l)) = 2 ^ 2 by norm_num, ← pow_mul, ← pow_add, ← pow_add]
    congr 1; unfold eNeg; omega
  have f2 : (2 : ZMod (3 ^ l)) ^ (eNeg j w v - 2 * j - v.sum) * 2 ^ v.sum =
      2 ^ (eNeg j w v - 2 * j) := by
    rw [← pow_add]; congr 1; unfold eNeg; omega
  have : (Yneg j w v : ZMod (3 ^ l)) = (2 : ZMod (3 ^ l)) ^ (eNeg j w v - 2 * j) *
      ((4 : ZMod (3 ^ l)) ^ j * cylinder l w + (cN j : ZMod (3 ^ l)) - cylinder l v) := by
    unfold Yneg
    push_cast
    rw [numer_cast, numer_cast]
    linear_combination cylinder l w * f1 - cylinder l v * f2
  rw [this, h, sub_self, mul_zero]

/-- **Compatible pair, second orientation**: with the shorter word `v` first and the shift `-j`. -/
theorem compatible_of_compat_ge {j : ℕ} {w v : List ℕ} (hw : w ≠ []) (hv : v ≠ [])
    (pw : ∀ a ∈ w, 1 ≤ a) (pv : ∀ a ∈ v, 1 ≤ a) (hlk : v.length ≤ w.length) (h : Compat j w v) :
    Compatible v.length w.length v.sum w.sum (-(j : ℤ)) (Yneg j w v / 3 ^ v.length) (v, w) := by
  have hdvd : ((3 ^ v.length : ℕ) : ℤ) ∣ Yneg j w v :=
    (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).mp (Yneg_zmod hlk h)
  push_cast at hdvd
  refine ⟨hv, hw, pv, pw, rfl, rfl, rfl, rfl, ?_⟩
  show (2 : ℚ) ^ max (w.sum : ℤ) (v.sum - 2 * (-(j : ℤ))) *
      (offset w - 4 ^ (-(j : ℤ)) * offset v - CarryShift.cj (-(j : ℤ))) / 3 ^ v.length = _
  rw [Int.cast_div hdvd (by positivity), ← Yneg_eq]
  push_cast
  ring

/-! ### First passages over one level -/

/-- First passages over one level with the same length have the same division total: both
multipliers `3^k 2^{-D}` lie in `(s, 3s/2]`, an interval shorter than a factor `2`. -/
theorem sum_eq_of_first_passage {s : ℚ} {w v : List ℕ} (hw : IsFirstPassage s w)
    (hv : IsFirstPassage s v) (pw : ∀ a ∈ w, 1 ≤ a) (pv : ∀ a ∈ v, 1 ≤ a)
    (hl : w.length = v.length) : w.sum = v.sum := by
  obtain ⟨_, _, _, _, hw1, hw2⟩ := first_passage_shape hw pw
  obtain ⟨_, _, _, _, hv1, hv2⟩ := first_passage_shape hv pv
  have key : ∀ {D E : ℕ}, D < E → 2 * ((3 : ℚ) ^ w.length / 2 ^ E) ≤ 3 ^ w.length / 2 ^ D := by
    intro D E h
    have hE : (2 : ℚ) ^ E = 2 * 2 ^ (E - 1) := by
      rw [← pow_succ']; congr 1; omega
    rw [hE, show 2 * ((3 : ℚ) ^ w.length / (2 * 2 ^ (E - 1))) = 3 ^ w.length / 2 ^ (E - 1) by
      field_simp]
    exact div_le_div_of_nonneg_left (by positivity) (by positivity)
      (pow_le_pow_right₀ (by norm_num) (by omega))
  rw [multiplier_eq] at hw1 hw2 hv1 hv2
  rw [← hl] at hv1 hv2
  have hs : 0 < s := by
    have : 0 < (3 : ℚ) ^ w.length / 2 ^ w.sum := by positivity
    linarith
  rcases lt_trichotomy w.sum v.sum with h | h | h
  · have := key h; linarith
  · exact h
  · have := key h; linarith

/-! ### One class of carries -/

/-- **One carry class.** Proposition 6.5 where `min(D_x, D_y - d) ≥ 0`, else Proposition 5.3,
with `ρ^{⌊m/K⌋}` replaced by `ρ^{⌊(min(k,l) - 2|j|)/K⌋}`. -/
theorem class_bound (S : Finset (List ℕ × List ℕ)) {k l Dw Dv : ℕ} {j Z : ℤ} (hj : j ≠ 0)
    (hk : k ≤ Dw) (hl : l ≤ Dv) (hS : ∀ p ∈ S, Compatible k l Dw Dv j Z p)
    (K : ℕ) (hK : 1 ≤ K) {θ ρ : ℝ} (hθ : 0 ≤ θ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ ≤ 1)
    (hblock : ∀ s, MassPotential.it (RawContraction.Ek + RawContraction.lam • RawContraction.Dk) K
      (RawContraction.g K θ) s ≤ ρ * RawContraction.g K θ s)
    (hstep : ∀ r s, MassPotential.it (RawContraction.Ek + RawContraction.lam • RawContraction.Dk) r
      (RawContraction.g K θ) s ≤ (4 : ℝ) ^ (θ * r / K) * RawContraction.g K θ s) :
    ∑ _p ∈ S, (3 : ℝ) ^ k / 2 ^ Dw * (3 ^ l / 2 ^ Dv) / 3 ^ l ≤
      Real.sqrt (3 ^ k / 3 ^ l) * ((4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * j.natAbs + 1) / K) *
        ρ ^ ((min k l - 2 * j.natAbs) / K)) := by
  have hF1 : 1 ≤ (4 : ℝ) ^ θ := Real.one_le_rpow (by norm_num) hθ
  have hF2 : 1 ≤ (2 : ℝ) ^ (θ * (2 * j.natAbs + 1) / K) :=
    Real.one_le_rpow (by norm_num) (by positivity)
  have hsq : 0 ≤ Real.sqrt ((3 : ℝ) ^ k / 3 ^ l) := Real.sqrt_nonneg _
  have hmono : ∀ m : ℕ, min k l - 2 * j.natAbs ≤ m →
      ρ ^ (m / K) ≤ ρ ^ ((min k l - 2 * j.natAbs) / K) := fun m hm =>
    pow_le_pow_of_le_one hρ0 hρ1 (Nat.div_le_div_right hm)
  have hfix : min k l - 2 * j.natAbs = 0 →
      ∑ _p ∈ S, (3 : ℝ) ^ k / 2 ^ Dw * (3 ^ l / 2 ^ Dv) / 3 ^ l ≤
        Real.sqrt (3 ^ k / 3 ^ l) * ((4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * j.natAbs + 1) / K) *
          ρ ^ ((min k l - 2 * j.natAbs) / K)) := by
    intro hz
    rw [hz, Nat.zero_div, pow_zero, mul_one]
    exact (fixed_carry_total S hS).trans
      (le_mul_of_one_le_right hsq (one_le_mul_of_one_le_of_one_le hF1 hF2))
  have hab := Int.abs_eq_natAbs j
  rcases le_or_gt 0 ((Dv : ℤ) - Dw + 2 * j) with he | he
  · obtain ⟨d, hd⟩ := Int.eq_ofNat_of_zero_le he
    have hcb := CarryCount.compared_bits_pos Dw Dv j
    rw [hd, hab] at hcb
    rcases le_or_gt 0 (min (Dw : ℤ) (Dv - d)) with hm0 | hm0
    · obtain ⟨m, hm⟩ := Int.eq_ofNat_of_zero_le hm0
      refine (CarryRaw.carry_raw_pos S hj hd.symm hm.symm hS K hK hθ hblock hstep).trans
        (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left (hmono m ?_) (by positivity)) hsq)
      omega
    · exact hfix (by omega)
  · obtain ⟨d, hd⟩ := Int.eq_ofNat_of_zero_le (show 0 ≤ -((Dv : ℤ) - Dw + 2 * j) by omega)
    have hcb := CarryCount.compared_bits_neg Dw Dv j
    rw [hd, hab] at hcb
    rcases le_or_gt 0 (min (Dv : ℤ) (Dw - d)) with hm0 | hm0
    · obtain ⟨m, hm⟩ := Int.eq_ofNat_of_zero_le hm0
      refine (CarryRaw.carry_raw_neg S hj he hd.symm hm.symm hS K hK hθ hblock hstep).trans
        (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left (hmono m ?_) (by positivity)) hsq)
      omega
    · exact hfix (by omega)

/-! ### Fixed lengths and one shift -/

/-- The overlap at the shift `g_{2j}` between the words of length `k` of `W` and those of length
`l` of `W'`: the sum of `A_w A_v 3^{-max(k,l)}` over the compatible pairs. -/
noncomputable def overlapKL (j k l : ℕ) (W W' : Finset (List ℕ)) : ℝ :=
  ∑ w ∈ W with w.length = k, ∑ v ∈ W' with v.length = l,
    if Compat j w v then (multiplier w : ℝ) * multiplier v / 3 ^ max k l else 0

/-- The bound `(6·3^{|l-k|}4^j b^{δ+(1+δ)α} + 1) · 3^{-|l-k|/2} · 4^θ 2^{θ(2j+1)/K} ρ^{⌊M/K⌋}`,
`M = min(k,l) - 2j`. -/
noncomputable def nearBound (K : ℕ) (θ ρ α δ b : ℝ) (j k l : ℕ) : ℝ :=
  (6 * 3 ^ (max k l - min k l) * 4 ^ j * b ^ (δ + (1 + δ) * α) + 1) *
    (Real.sqrt (3 ^ min k l / 3 ^ max k l) *
      ((4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * j + 1) / K) * ρ ^ ((min k l - 2 * j) / K)))

theorem nearBound_nonneg (K : ℕ) {θ ρ α δ b : ℝ} (hρ : 0 ≤ ρ) (hb : 0 ≤ b) (j k l : ℕ) :
    0 ≤ nearBound K θ ρ α δ b j k l := by
  unfold nearBound
  have : 0 ≤ b ^ (δ + (1 + δ) * α) := Real.rpow_nonneg hb _
  positivity

/-- **Near shift at fixed lengths.** Let `W` consist of good first passages over `s` and `W'` of
good first passages over `t`, with `s, t ∈ [b, c]`, `c ≤ b^{1+δ}`, all with positive exponents. For `j ≥ 1` and
lengths `k, l`, the overlap is at most `nearBound`, given the conclusions of `raw_contract`.
Pairs are grouped by their carry; each class is bounded by Proposition 6.5 (`class_bound`) and the
number of classes by Lemma 5.4 (`CarryCount.carry_count`). -/
theorem near_shift_core {ω α δ : ℝ} {b c s t : ℚ} (hb : 1 ≤ (b : ℝ)) (hbs : b ≤ s) (hsc : s ≤ c)
    (hbt : b ≤ t) (htc : t ≤ c) (hα : 0 ≤ α)
    (hδ : 0 ≤ δ) (hc : (c : ℝ) ≤ (b : ℝ) ^ (1 + δ)) (W W' : Finset (List ℕ))
    (hW : ∀ w ∈ W, (∀ a ∈ w, 1 ≤ a) ∧ IsFirstPassage s w ∧ CarryCount.Good ω α s w)
    (hW' : ∀ v ∈ W', (∀ a ∈ v, 1 ≤ a) ∧ IsFirstPassage t v ∧ CarryCount.Good ω α t v)
    {j : ℕ} (hj : 1 ≤ j) (k l K : ℕ) (hK : 1 ≤ K) {θ ρ : ℝ} (hθ : 0 ≤ θ) (hρ0 : 0 ≤ ρ)
    (hρ1 : ρ ≤ 1)
    (hblock : ∀ s, MassPotential.it (RawContraction.Ek + RawContraction.lam • RawContraction.Dk) K
      (RawContraction.g K θ) s ≤ ρ * RawContraction.g K θ s)
    (hstep : ∀ r s, MassPotential.it (RawContraction.Ek + RawContraction.lam • RawContraction.Dk) r
      (RawContraction.g K θ) s ≤ (4 : ℝ) ^ (θ * r / K) * RawContraction.g K θ s) :
    overlapKL j k l W W' ≤ nearBound K θ ρ α δ b j k l := by
  classical
  have hB0 := nearBound_nonneg K (θ := θ) (α := α) (δ := δ) (b := (b : ℝ)) hρ0 (by linarith) j k l
  set Wk := W.filter (fun w => w.length = k) with hWk
  set Wl := W'.filter (fun v => v.length = l) with hWl
  set P := (Wk ×ˢ Wl).filter (fun p => Compat j p.1 p.2) with hP
  have hov : overlapKL j k l W W' =
      ∑ p ∈ P, (multiplier p.1 : ℝ) * multiplier p.2 / 3 ^ max k l := by
    rw [hP, sum_filter, sum_product]
    rfl
  rcases Wk.eq_empty_or_nonempty with hk0 | ⟨w₀, hw₀⟩
  · rw [hov, hP, hk0, empty_product, filter_empty, sum_empty]; exact hB0
  rcases Wl.eq_empty_or_nonempty with hl0 | ⟨v₀, hv₀⟩
  · rw [hov, hP, hl0, product_empty, filter_empty, sum_empty]; exact hB0
  obtain ⟨hw₀W, hw₀k⟩ := mem_filter.mp hw₀
  obtain ⟨hv₀W, hv₀l⟩ := mem_filter.mp hv₀
  obtain ⟨pw₀, fw₀, -⟩ := hW w₀ hw₀W
  obtain ⟨pv₀, fv₀, -⟩ := hW' v₀ hv₀W
  have hDw : ∀ w ∈ Wk, w.sum = w₀.sum := fun w hw => by
    obtain ⟨hwW, hwk⟩ := mem_filter.mp hw
    obtain ⟨pw, fw, -⟩ := hW w hwW
    exact sum_eq_of_first_passage fw fw₀ pw pw₀ (by rw [hwk, hw₀k])
  have hDv : ∀ v ∈ Wl, v.sum = v₀.sum := fun v hv => by
    obtain ⟨hvW, hvl⟩ := mem_filter.mp hv
    obtain ⟨pv, fv, -⟩ := hW' v hvW
    exact sum_eq_of_first_passage fv fv₀ pv pv₀ (by rw [hvl, hv₀l])
  have hk : k ≤ w₀.sum := hw₀k ▸ List.length_le_sum_of_one_le w₀ pw₀
  have hl : l ≤ v₀.sum := hv₀l ▸ List.length_le_sum_of_one_le v₀ pv₀
  -- the facts on one pair
  have hpair : ∀ p ∈ P, Compat j p.1 p.2 ∧ p.1.length = k ∧ p.2.length = l ∧
      p.1.sum = w₀.sum ∧ p.2.sum = v₀.sum ∧ p.1 ≠ [] ∧ p.2 ≠ [] ∧
      (∀ a ∈ p.1, 1 ≤ a) ∧ (∀ a ∈ p.2, 1 ≤ a) ∧ IsFirstPassage s p.1 ∧ IsFirstPassage t p.2 ∧
      CarryCount.Good ω α s p.1 ∧ CarryCount.Good ω α t p.2 := by
    intro p hp
    obtain ⟨hpm, hC⟩ := mem_filter.mp hp
    obtain ⟨h1, h2⟩ := mem_product.mp hpm
    obtain ⟨pw, fw, gw⟩ := hW _ (mem_filter.mp h1).1
    obtain ⟨pv, fv, gv⟩ := hW' _ (mem_filter.mp h2).1
    exact ⟨hC, (mem_filter.mp h1).2, (mem_filter.mp h2).2, hDw _ h1, hDv _ h2, fw.1, fv.1, pw, pv,
      fw, fv, gw, gv⟩
  have hj0 : (j : ℤ) ≠ 0 := by exact_mod_cast (show j ≠ 0 by omega)
  rcases le_or_gt k l with hkl | hlk
  · -- the word of `H_b` is the shorter one
    have hmax : max k l = l := max_eq_right hkl
    have hmin : min k l = k := min_eq_left hkl
    set C : ℝ := (3 : ℝ) ^ k / 2 ^ w₀.sum * (3 ^ l / 2 ^ v₀.sum) / 3 ^ l with hC
    have hwt : ∀ p ∈ P, (multiplier p.1 : ℝ) * multiplier p.2 / 3 ^ max k l = C := by
      intro p hp
      obtain ⟨-, h1, h2, h3, h4, -⟩ := hpair p hp
      rw [multiplier_eq, multiplier_eq, h1, h2, h3, h4, hmax]
      push_cast
      rfl
    set Zf : List ℕ × List ℕ → ℤ := fun p => Ypos j p.1 p.2 / 3 ^ k with hZf
    have hcomp : ∀ p ∈ P, Compatible k l w₀.sum v₀.sum j (Zf p) p := by
      intro p hp
      obtain ⟨hC', h1, h2, h3, h4, n1, n2, pw, pv, -⟩ := hpair p hp
      have := compatible_of_compat_le n1 n2 pw pv (by rw [h1, h2]; exact hkl) hC'
      rw [h1, h2, h3, h4] at this
      exact this
    rw [hov, sum_congr rfl hwt,
      ← sum_fiberwise_of_maps_to (fun p hp => mem_image_of_mem Zf hp)]
    have hcls : ∀ Z ∈ P.image Zf, ∑ _p ∈ P with Zf _p = Z, C ≤
        Real.sqrt (3 ^ k / 3 ^ l) * ((4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * j + 1) / K) *
          ρ ^ ((min k l - 2 * j) / K)) := by
      intro Z _
      have h := class_bound (P.filter (fun p => Zf p = Z)) hj0 hk hl
        (fun p hp => (mem_filter.mp hp).2 ▸ hcomp p (mem_filter.mp hp).1) K hK hθ hρ0 hρ1
        hblock hstep
      rwa [Int.natAbs_natCast] at h
    have hcount := CarryCount.carry_count (ω := ω) (P.image Zf) hb hα hδ hc hkl
      (Dw := w₀.sum) (Dv := v₀.sum) (j := (j : ℤ)) fun Z hZ => by
        obtain ⟨p, hp, rfl⟩ := mem_image.mp hZ
        obtain ⟨-, -, -, -, -, -, -, -, -, fw, fv, gw, gv⟩ := hpair p hp
        exact ⟨p, s, t, hbs, hsc, hbt, htc, hcomp p hp, fw, fv, gw, gv⟩
    rw [Int.natAbs_natCast] at hcount
    calc _ ≤ ∑ _Z ∈ P.image Zf, Real.sqrt (3 ^ k / 3 ^ l) * ((4 : ℝ) ^ θ *
          (2 : ℝ) ^ (θ * (2 * j + 1) / K) * ρ ^ ((min k l - 2 * j) / K)) := sum_le_sum hcls
      _ = ((P.image Zf).card : ℝ) * (Real.sqrt (3 ^ k / 3 ^ l) * ((4 : ℝ) ^ θ *
          (2 : ℝ) ^ (θ * (2 * j + 1) / K) * ρ ^ ((min k l - 2 * j) / K))) := by
          rw [sum_const, nsmul_eq_mul]
      _ ≤ _ := by
          unfold nearBound
          rw [hmax, hmin]
          exact mul_le_mul_of_nonneg_right hcount (by positivity)
  · -- the word of `H_b` is the longer one: swap the roles, shift `-j`
    have hmax : max k l = k := max_eq_left hlk.le
    have hmin : min k l = l := min_eq_right hlk.le
    set C : ℝ := (3 : ℝ) ^ l / 2 ^ v₀.sum * (3 ^ k / 2 ^ w₀.sum) / 3 ^ k with hC
    have hwt : ∀ p ∈ P, (multiplier p.1 : ℝ) * multiplier p.2 / 3 ^ max k l = C := by
      intro p hp
      obtain ⟨-, h1, h2, h3, h4, -⟩ := hpair p hp
      rw [multiplier_eq, multiplier_eq, h1, h2, h3, h4, hmax]
      push_cast
      ring
    set Zf : List ℕ × List ℕ → ℤ := fun p => Yneg j p.1 p.2 / 3 ^ l with hZf
    have hcomp : ∀ p ∈ P, Compatible l k v₀.sum w₀.sum (-(j : ℤ)) (Zf p) p.swap := by
      intro p hp
      obtain ⟨hC', h1, h2, h3, h4, n1, n2, pw, pv, -⟩ := hpair p hp
      have := compatible_of_compat_ge n1 n2 pw pv (by rw [h1, h2]; exact hlk.le) hC'
      rw [h1, h2, h3, h4] at this
      exact this
    rw [hov, sum_congr rfl hwt,
      ← sum_fiberwise_of_maps_to (fun p hp => mem_image_of_mem Zf hp)]
    have hj1 : (-(j : ℤ)) ≠ 0 := neg_ne_zero.mpr hj0
    have hcls : ∀ Z ∈ P.image Zf, ∑ _p ∈ P with Zf _p = Z, C ≤
        Real.sqrt (3 ^ l / 3 ^ k) * ((4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * j + 1) / K) *
          ρ ^ ((min k l - 2 * j) / K)) := by
      intro Z _
      have h := class_bound ((P.filter (fun p => Zf p = Z)).image Prod.swap) hj1 hl hk
        (fun q hq => by
          obtain ⟨p, hp, rfl⟩ := mem_image.mp hq
          exact (mem_filter.mp hp).2 ▸ hcomp p (mem_filter.mp hp).1) K hK hθ hρ0 hρ1
        hblock hstep
      rw [sum_image (fun x _ y _ h => Prod.swap_injective h), Int.natAbs_neg, Int.natAbs_natCast,
        min_comm] at h
      exact h
    have hcount := CarryCount.carry_count (ω := ω) (P.image Zf) hb hα hδ hc hlk.le
      (Dw := v₀.sum) (Dv := w₀.sum) (j := -(j : ℤ)) fun Z hZ => by
        obtain ⟨p, hp, rfl⟩ := mem_image.mp hZ
        obtain ⟨-, -, -, -, -, -, -, -, -, fw, fv, gw, gv⟩ := hpair p hp
        exact ⟨p.swap, t, s, hbt, htc, hbs, hsc, hcomp p hp, fv, fw, gv, gw⟩
    rw [Int.natAbs_neg, Int.natAbs_natCast] at hcount
    calc _ ≤ ∑ _Z ∈ P.image Zf, Real.sqrt (3 ^ l / 3 ^ k) * ((4 : ℝ) ^ θ *
          (2 : ℝ) ^ (θ * (2 * j + 1) / K) * ρ ^ ((min k l - 2 * j) / K)) := sum_le_sum hcls
      _ = ((P.image Zf).card : ℝ) * (Real.sqrt (3 ^ l / 3 ^ k) * ((4 : ℝ) ^ θ *
          (2 : ℝ) ^ (θ * (2 * j + 1) / K) * ρ ^ ((min k l - 2 * j) / K))) := by
          rw [sum_const, nsmul_eq_mul]
      _ ≤ _ := by
          unfold nearBound
          rw [hmax, hmin]
          exact mul_le_mul_of_nonneg_right hcount (by positivity)

/-- **Near shift at fixed lengths, from the block drift.** With `θ, ρ` from Lemma 6.2 via
`raw_contract` (`0 < θ < 1`, `0 ≤ ρ < 1`), the bound of `near_shift_core` holds for all
families of good first passages, all shifts `j ≥ 1` and all lengths. -/
theorem near_shift (K : ℕ) (hK : 1 ≤ K) {γ : ℝ} (hγ0 : 0 < γ) (hγ1 : γ < 1)
    (hdrift : ∀ s, s ≠ (0, 0) →
      MassPotential.it RawContraction.Ek K (RawContraction.F K) s ≤ γ * RawContraction.F K s) :
    ∃ θ ρ : ℝ, 0 < θ ∧ θ < 1 ∧ 0 ≤ ρ ∧ ρ < 1 ∧
      ∀ (ω α δ : ℝ) (b c s t : ℚ), 1 ≤ (b : ℝ) → b ≤ s → s ≤ c → b ≤ t → t ≤ c → 0 ≤ α →
        0 ≤ δ → (c : ℝ) ≤ (b : ℝ) ^ (1 + δ) → ∀ W W' : Finset (List ℕ),
        (∀ w ∈ W, (∀ a ∈ w, 1 ≤ a) ∧ IsFirstPassage s w ∧ CarryCount.Good ω α s w) →
        (∀ v ∈ W', (∀ a ∈ v, 1 ≤ a) ∧ IsFirstPassage t v ∧ CarryCount.Good ω α t v) →
        ∀ j : ℕ, 1 ≤ j → ∀ k l : ℕ, overlapKL j k l W W' ≤ nearBound K θ ρ α δ b j k l := by
  obtain ⟨θ, ρ, hθ0, hθ1, hρ, hblock, hstep⟩ := RawContraction.raw_contract K hK hγ0 hγ1 hdrift
  have hρ0 : 0 ≤ ρ := by
    have h1 := hblock (0, 0)
    have h2 : 0 ≤ MassPotential.it (RawContraction.Ek + RawContraction.lam • RawContraction.Dk) K
        (RawContraction.g K θ) (0, 0) :=
      MassPotential.it_nonneg RawContraction.T_nonneg (fun y => (Real.exp_pos _).le) K (0, 0)
    have h3 : 0 < RawContraction.g K θ (0, 0) := Real.exp_pos _
    by_contra h
    push Not at h
    nlinarith
  exact ⟨θ, ρ, hθ0, hθ1, hρ0, hρ, fun ω α δ b c s t hb hbs hsc hbt htc hα hδ hc W W' hW hW' j hj
    k l => near_shift_core hb hbs hsc hbt htc hα hδ hc W W' hW hW' hj k l K hK hθ0.le hρ0 hρ.le
      hblock hstep⟩

end NearShift

end CollatzBasins
