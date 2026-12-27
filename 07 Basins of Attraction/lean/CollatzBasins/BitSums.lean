import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# Sums over equal-bit strings (Lemma 6.2, block L1)

Finite-sum counterpart of the probabilistic objects in the proof of Lemma 6.2 (block drift) in
Farrior–Sultanow, *Carry-Potential Contraction and Superpolynomial Convergence of Primitive Fourier
Energy for a Critical 3-Adic Self-Similar Measure*. Bits are read front to back with weights
`P(0) = 1/4`, `P(1) = 3/4`, slopes `c_0 = 1/2`, `c_1 = 3/2`, the product `P_K = ∏ c_{β_i}` and
`Y_K = Σ β_i / P_{i-1}`, so that `Y(β :: l) = β + Y(l)/c_β`. No measure theory is used: the
expectation over `K` bits is the finite weighted sum `bitE K`.

* `bitE`: the expectation over `K` bits; linearity, monotonicity, constants;
* `bitE_inv_sqrt_P`: `E (P_K)^{-1/2} = ρ^K` with `ρ = (1/4)√2 + (3/4)√(2/3) ≤ 0.97` (`rho_le`);
* `chernoff`: `P(P_K < x) ≤ √x ρ^K`;
* `moment_le`: `E √(Y_K) ≤ 25`, and `tail_le`: `P(Y_K ≥ R) ≤ 25/√R`;
* `smallBall`: the small-ball mass `P(|Y_K - s| ≤ d)`, with the first-bit identity
  `smallBall_succ`
  `P(|Y_{K+1} - s| ≤ d) = (1/4) P(|Y_K - s/2| ≤ d/2) + (3/4) P(|Y_K - 3(s-1)/2| ≤ 3d/2)`,
  `smallBall_neg` (no mass left of `0`) and `smallBall_tail`.
-/

namespace CollatzBasins

namespace BitSums

/-! ### Bits, slopes and the expectation -/

/-- The slope `c_β`: `c_0 = 1/2`, `c_1 = 3/2`. -/
noncomputable def cB (β : Bool) : ℝ := if β then 3 / 2 else 1 / 2

/-- The bit `β` as `0` or `1`. -/
def bv (β : Bool) : ℝ := if β then 1 else 0

/-- The expectation over `K` bits with `P(0) = 1/4`, `P(1) = 3/4`, first bit first. -/
noncomputable def bitE : ℕ → (List Bool → ℝ) → ℝ
  | 0, f => f []
  | K + 1, f => 1 / 4 * bitE K (fun l => f (false :: l)) + 3 / 4 * bitE K (fun l => f (true :: l))

/-- `P_K = ∏ c_{β_i}`. -/
noncomputable def Pb : List Bool → ℝ
  | [] => 1
  | β :: l => cB β * Pb l

/-- `Y_K = Σ β_i / P_{i-1}`, read from the front: `Y(β :: l) = β + Y(l)/c_β`. -/
noncomputable def Yb : List Bool → ℝ
  | [] => 0
  | β :: l => bv β + Yb l / cB β

theorem cB_pos (β : Bool) : 0 < cB β := by unfold cB; split_ifs <;> norm_num

theorem bv_nonneg (β : Bool) : 0 ≤ bv β := by unfold bv; split_ifs <;> norm_num

theorem Pb_pos : ∀ l : List Bool, 0 < Pb l
  | [] => by simp [Pb]
  | β :: l => by simp only [Pb]; exact mul_pos (cB_pos β) (Pb_pos l)

theorem Yb_nonneg : ∀ l : List Bool, 0 ≤ Yb l
  | [] => by simp [Yb]
  | β :: l => by
    simp only [Yb]
    exact add_nonneg (bv_nonneg β) (div_nonneg (Yb_nonneg l) (cB_pos β).le)

theorem bitE_const : ∀ (K : ℕ) (c : ℝ), bitE K (fun _ => c) = c
  | 0, c => rfl
  | K + 1, c => by simp only [bitE, bitE_const K c]; ring

theorem bitE_add : ∀ (K : ℕ) (f g : List Bool → ℝ),
    bitE K (fun l => f l + g l) = bitE K f + bitE K g
  | 0, f, g => rfl
  | K + 1, f, g => by
    simp only [bitE]
    rw [bitE_add K (fun l => f (false :: l)) (fun l => g (false :: l)),
      bitE_add K (fun l => f (true :: l)) (fun l => g (true :: l))]
    ring

theorem bitE_smul : ∀ (K : ℕ) (c : ℝ) (f : List Bool → ℝ),
    bitE K (fun l => c * f l) = c * bitE K f
  | 0, c, f => rfl
  | K + 1, c, f => by
    simp only [bitE]
    rw [bitE_smul K c (fun l => f (false :: l)), bitE_smul K c (fun l => f (true :: l))]
    ring

theorem bitE_mono : ∀ (K : ℕ) {f g : List Bool → ℝ}, (∀ l, f l ≤ g l) → bitE K f ≤ bitE K g
  | 0, f, g, h => h []
  | K + 1, f, g, h => by
    simp only [bitE]
    have h0 := bitE_mono K (f := fun l => f (false :: l)) (g := fun l => g (false :: l))
      (fun l => h _)
    have h1 := bitE_mono K (f := fun l => f (true :: l)) (g := fun l => g (true :: l))
      (fun l => h _)
    linarith

theorem bitE_nonneg (K : ℕ) {f : List Bool → ℝ} (h : ∀ l, 0 ≤ f l) : 0 ≤ bitE K f := by
  have := bitE_mono K (f := fun _ => 0) (g := f) h
  rwa [bitE_const] at this

theorem bitE_le_one (K : ℕ) {f : List Bool → ℝ} (h : ∀ l, f l ≤ 1) : bitE K f ≤ 1 := by
  have := bitE_mono K (f := f) (g := fun _ => 1) h
  rwa [bitE_const] at this

/-! ### Large deviations of the product -/

/-- `ρ = (1/4) c_0^{-1/2} + (3/4) c_1^{-1/2} = (1/4)√2 + (3/4)√(2/3)`. -/
noncomputable def rho : ℝ := 1 / 4 * (Real.sqrt (1 / 2))⁻¹ + 3 / 4 * (Real.sqrt (3 / 2))⁻¹

theorem rho_pos : 0 < rho := by unfold rho; positivity

theorem rho_le : rho ≤ 97 / 100 := by
  unfold rho
  have h1 : (Real.sqrt (1 / 2))⁻¹ ≤ 14143 / 10000 := by
    rw [inv_le_comm₀ (Real.sqrt_pos.mpr (by norm_num)) (by norm_num)]
    rw [Real.le_sqrt (by norm_num) (by norm_num)]
    norm_num
  have h2 : (Real.sqrt (3 / 2))⁻¹ ≤ 8165 / 10000 := by
    rw [inv_le_comm₀ (Real.sqrt_pos.mpr (by norm_num)) (by norm_num)]
    rw [Real.le_sqrt (by norm_num) (by norm_num)]
    norm_num
  linarith

theorem bitE_inv_sqrt_P : ∀ K : ℕ, bitE K (fun l => (Real.sqrt (Pb l))⁻¹) = rho ^ K
  | 0 => by simp [bitE, Pb]
  | K + 1 => by
    simp only [bitE, Pb, cB, Bool.false_eq_true, ↓reduceIte]
    have e : ∀ (c : ℝ), 0 ≤ c → ∀ l, (Real.sqrt (c * Pb l))⁻¹ =
        (Real.sqrt c)⁻¹ * (Real.sqrt (Pb l))⁻¹ := fun c hc l => by
      rw [Real.sqrt_mul hc, mul_inv]
    simp only [e (1 / 2) (by norm_num), e (3 / 2) (by norm_num)]
    rw [bitE_smul, bitE_smul, bitE_inv_sqrt_P K, pow_succ, rho]
    ring

/-- **Chernoff bound.** `P(P_K < x) ≤ √x ρ^K`. -/
theorem chernoff (K : ℕ) (x : ℝ) :
    bitE K (fun l => if Pb l < x then 1 else 0) ≤ Real.sqrt x * rho ^ K := by
  rw [← bitE_inv_sqrt_P K, ← bitE_smul]
  apply bitE_mono
  intro l
  have hP := Pb_pos l
  have hsP : 0 < Real.sqrt (Pb l) := Real.sqrt_pos.mpr hP
  split_ifs with h
  · rw [← div_eq_mul_inv, le_div_iff₀ hsP, one_mul]
    exact Real.sqrt_le_sqrt h.le
  · positivity

/-! ### Moments and tails of `Y` -/

theorem sqrt_add_le {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) :
    Real.sqrt (a + b) ≤ Real.sqrt a + Real.sqrt b := by
  rw [Real.sqrt_le_left (by positivity)]
  have := Real.sq_sqrt ha
  have := Real.sq_sqrt hb
  have : 0 ≤ Real.sqrt a * Real.sqrt b := by positivity
  nlinarith

theorem moment_step (K : ℕ) :
    bitE (K + 1) (fun l => Real.sqrt (Yb l)) ≤
      3 / 4 + rho * bitE K (fun l => Real.sqrt (Yb l)) := by
  simp only [bitE, Yb, bv, cB, Bool.false_eq_true, ↓reduceIte, zero_add]
  have e0 : ∀ l, Real.sqrt (Yb l / (1 / 2)) = (Real.sqrt (1 / 2))⁻¹ * Real.sqrt (Yb l) :=
      fun l => by
    rw [Real.sqrt_div' _ (by norm_num), div_eq_inv_mul]
  have e1 : ∀ l, Real.sqrt (1 + Yb l / (3 / 2)) ≤
      1 + (Real.sqrt (3 / 2))⁻¹ * Real.sqrt (Yb l) := fun l => by
    have h := sqrt_add_le (a := 1) (b := Yb l / (3 / 2)) (by norm_num)
      (div_nonneg (Yb_nonneg l) (by norm_num))
    rw [Real.sqrt_one] at h
    calc Real.sqrt (1 + Yb l / (3 / 2)) ≤ 1 + Real.sqrt (Yb l / (3 / 2)) := h
      _ = 1 + (Real.sqrt (3 / 2))⁻¹ * Real.sqrt (Yb l) := by
          rw [Real.sqrt_div' _ (by norm_num)]; ring
  simp only [e0]
  have h1 := bitE_mono K (f := fun l => Real.sqrt (1 + Yb l / (3 / 2)))
    (g := fun l => 1 + (Real.sqrt (3 / 2))⁻¹ * Real.sqrt (Yb l)) e1
  rw [bitE_add, bitE_const, bitE_smul] at h1
  rw [bitE_smul, rho]
  nlinarith

/-- **Moment bound.** `E √(Y_K) ≤ 25`. -/
theorem moment_le : ∀ K : ℕ, bitE K (fun l => Real.sqrt (Yb l)) ≤ 25
  | 0 => by simp [bitE, Yb]
  | K + 1 => by
    have h := moment_step K
    have hK := moment_le K
    have hr := rho_le
    have hr0 := rho_pos
    nlinarith

/-- **Tail bound.** `P(Y_K ≥ R) ≤ 25/√R`. -/
theorem tail_le (K : ℕ) {R : ℝ} (hR : 0 < R) :
    bitE K (fun l => if R ≤ Yb l then 1 else 0) ≤ 25 / Real.sqrt R := by
  have hsR : 0 < Real.sqrt R := Real.sqrt_pos.mpr hR
  calc bitE K (fun l => if R ≤ Yb l then 1 else 0) ≤
        bitE K (fun l => (Real.sqrt R)⁻¹ * Real.sqrt (Yb l)) := by
        apply bitE_mono
        intro l
        split_ifs with h
        · rw [← div_eq_inv_mul, le_div_iff₀ hsR, one_mul]
          exact Real.sqrt_le_sqrt h
        · positivity
    _ = (Real.sqrt R)⁻¹ * bitE K (fun l => Real.sqrt (Yb l)) := bitE_smul _ _ _
    _ ≤ (Real.sqrt R)⁻¹ * 25 := mul_le_mul_of_nonneg_left (moment_le K) (by positivity)
    _ = 25 / Real.sqrt R := by ring

/-! ### Small balls -/

/-- The small-ball mass `P(|Y_K - s| ≤ d)`. -/
noncomputable def smallBall (K : ℕ) (s d : ℝ) : ℝ :=
  bitE K (fun l => if |Yb l - s| ≤ d then 1 else 0)

theorem smallBall_nonneg (K : ℕ) (s d : ℝ) : 0 ≤ smallBall K s d :=
  bitE_nonneg K fun l => by split_ifs <;> norm_num

theorem smallBall_le_one (K : ℕ) (s d : ℝ) : smallBall K s d ≤ 1 :=
  bitE_le_one K fun l => by split_ifs <;> norm_num

theorem smallBall_mono (K : ℕ) (s : ℝ) {d d' : ℝ} (h : d ≤ d') :
    smallBall K s d ≤ smallBall K s d' :=
  bitE_mono K fun l => by
    split_ifs with h1 h2 <;> first | (exfalso; linarith) | norm_num

/-- **First-bit identity.** -/
theorem smallBall_succ (K : ℕ) (s d : ℝ) :
    smallBall (K + 1) s d =
      1 / 4 * smallBall K (s / 2) (d / 2) + 3 / 4 * smallBall K (3 * (s - 1) / 2) (3 * d / 2) := by
  unfold smallBall
  simp only [bitE, Yb, bv, cB, Bool.false_eq_true, ↓reduceIte, zero_add]
  congr 2
  · congr 1
    funext l
    refine if_congr ?_ rfl rfl
    have e : Yb l / (1 / 2) - s = 2 * (Yb l - s / 2) := by ring
    rw [e, abs_mul, abs_two]
    constructor <;> intro h <;> linarith
  · congr 1
    funext l
    refine if_congr ?_ rfl rfl
    have e : 1 + Yb l / (3 / 2) - s = 2 / 3 * (Yb l - 3 * (s - 1) / 2) := by ring
    rw [e, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2 / 3)]
    constructor <;> intro h <;> linarith

/-- No mass to the left of `0`. -/
theorem smallBall_neg (K : ℕ) {s d : ℝ} (h : s + d < 0) : smallBall K s d = 0 := by
  unfold smallBall
  have : (fun l => if |Yb l - s| ≤ d then (1 : ℝ) else 0) = fun _ => 0 := by
    funext l
    have hY := Yb_nonneg l
    simp only [ite_eq_right_iff, one_ne_zero, imp_false]
    intro hle
    have := (abs_le.mp hle).2
    linarith
  rw [this, bitE_const]

/-- Tail of the small-ball mass. -/
theorem smallBall_tail (K : ℕ) {s d R : ℝ} (hR : 0 < R) (h : R ≤ s - d) :
    smallBall K s d ≤ 25 / Real.sqrt R := by
  refine le_trans (bitE_mono K fun l => ?_) (tail_le K hR)
  split_ifs with h1 h2
  · norm_num
  · exfalso
    have := (abs_le.mp h1).1
    exact h2 (by linarith)
  · norm_num
  · norm_num

end BitSums

end CollatzBasins
