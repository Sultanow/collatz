import CollatzBasins.BinaryCode
import Mathlib.NumberTheory.Padics.RingHoms
import Mathlib.Analysis.SpecialFunctions.Sqrt

/-!
# The discordance-weighted Hellinger identity

Formal counterpart of Proposition 5.2 of Farrior–Sultanow, *Carry-Potential Contraction and
Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic Self-Similar
Measure*, on the ring `ℤ_[2]` of 2-adic integers.

`T x = 3^β (x - β)/2` with `β = x mod 2` (`pbit`), `piN N x` is the product of the bit weights
`p₀ = 1/4`, `p₁ = 3/4` along the first `N` bits of the code of `x`, and `rN N x y` is the number
of unequal bits among the first `N` bits of `x` and `y`. With `λ = √3/2`:

* `hellinger_identity`: `Σ_{x mod 2^N} √(π_N(x) π_N(u x + t)) λ^{-r_N(x, u x + t)} = 1` for every
  2-adic unit `u` and every `t`;
* `hellinger_mass_le`: the Hellinger mass on `{r_N ≥ R}` is at most `λ^R`;
* `bits_eq_iff`: the first `N` bits of `x` and `x'` agree exactly when `x ≡ x' mod 2^N`; hence
  the sums do not depend on the representatives (`term_congr`);
* `sum_term_affine`: the identity for two affine images `v z + s`, `u z + t` of the same `z`.
  In this symmetric form one bit of `z` is split off at each step and no reindexing is needed.

The last section identifies this `T` with the map `step` on numerators over `3^m` used in
`CollatzBasins.BinaryCode`. It gives Lemma 5.1 for `X_w ∈ ℤ_[2]` itself: `code_X`,
`iterate_X`, `piN_X`.
-/

namespace CollatzBasins

namespace Hellinger

open Finset

/-! ### The map `T` on `ℤ_[2]` -/

theorem prime_two : Prime (2 : ℤ_[2]) := by
  have h := PadicInt.prime_p (p := 2)
  simpa using h

theorem not_two_dvd_one : ¬ (2 : ℤ_[2]) ∣ 1 := prime_two.not_dvd_one

theorem two_dvd_or (x : ℤ_[2]) : 2 ∣ x ∨ 2 ∣ x - 1 := by
  obtain ⟨n, hn, h⟩ := PadicInt.exists_mem_range x
  rw [PadicInt.maximalIdeal_eq_span_p, Ideal.mem_span_singleton] at h
  interval_cases n
  · left; simpa using h
  · right; simpa using h

open Classical in
/-- The parity `x mod 2`. -/
noncomputable def pbit (x : ℤ_[2]) : ℕ := if 2 ∣ x then 0 else 1

theorem pbit_cases (x : ℤ_[2]) : pbit x = 0 ∨ pbit x = 1 := by
  unfold pbit
  split_ifs <;> simp

theorem two_dvd_sub_pbit (x : ℤ_[2]) : 2 ∣ x - pbit x := by
  unfold pbit
  split_ifs with h
  · simpa using h
  · simpa using (two_dvd_or x).resolve_left h

/-- `(x - β)/2`. -/
noncomputable def half (x : ℤ_[2]) : ℤ_[2] := Classical.choose (two_dvd_sub_pbit x)

theorem half_spec (x : ℤ_[2]) : x = pbit x + 2 * half x := by
  have h : x - pbit x = 2 * half x := Classical.choose_spec (two_dvd_sub_pbit x)
  rw [← h]
  ring

/-- `T x = 3^β (x - β)/2`. -/
noncomputable def T (x : ℤ_[2]) : ℤ_[2] := 3 ^ pbit x * half x

theorem T_spec (x : ℤ_[2]) : 2 * T x = 3 ^ pbit x * (x - pbit x) := by
  have h := half_spec x
  rw [T]
  linear_combination (3 : ℤ_[2]) ^ pbit x * (-h)

theorem pbit_congr {x x' : ℤ_[2]} (h : 2 ∣ x - x') : pbit x = pbit x' := by
  have hiff : 2 ∣ x ↔ 2 ∣ x' := by
    constructor <;> intro h'
    · have := dvd_sub h' h
      simpa using this
    · have := dvd_add h h'
      simpa using this
  by_cases hx : 2 ∣ x
  · simp [pbit, hx, hiff.mp hx]
  · have hx' : ¬ 2 ∣ x' := fun h' => hx (hiff.mpr h')
    simp [pbit, hx, hx']

/-- Bits and `T` of `2m + e`. -/
theorem pbit_two_mul_add (m e : ℤ_[2]) : pbit (2 * m + e) = pbit e :=
  pbit_congr ⟨m, by ring⟩

theorem T_two_mul_add (m e : ℤ_[2]) : T (2 * m + e) = 3 ^ pbit e * m + T e := by
  have h1 := T_spec (2 * m + e)
  have h2 := T_spec e
  rw [pbit_two_mul_add] at h1
  apply mul_left_cancel₀ prime_two.ne_zero
  linear_combination h1 - h2

theorem not_two_dvd_three_pow_mul {v : ℤ_[2]} (hv : ¬ 2 ∣ v) (n : ℕ) : ¬ 2 ∣ 3 ^ n * v := by
  intro h
  rcases prime_two.dvd_or_dvd h with h3 | h3
  · have h4 := prime_two.dvd_of_dvd_pow h3
    have h5 : (2 : ℤ_[2]) ∣ 3 - 2 * 1 := dvd_sub h4 (dvd_mul_right 2 1)
    norm_num at h5
    exact not_two_dvd_one h5
  · exact hv h3

/-- Adding an odd number flips the parity. -/
theorem pbit_odd_add {v : ℤ_[2]} (hv : ¬ 2 ∣ v) (s : ℤ_[2]) : pbit (v + s) = 1 - pbit s := by
  have hv1 : 2 ∣ v - 1 := (two_dvd_or v).resolve_left hv
  by_cases hs : 2 ∣ s
  · have h : ¬ 2 ∣ v + s := fun h => hv (by simpa using dvd_sub h hs)
    simp [pbit, hs, h]
  · have hs1 : 2 ∣ s - 1 := (two_dvd_or s).resolve_left hs
    have h : 2 ∣ v + s := by
      have h' := dvd_add (dvd_add hv1 hs1) (dvd_refl (2 : ℤ_[2]))
      have e : v - 1 + (s - 1) + 2 = v + s := by ring
      rwa [e] at h'
    simp [pbit, hs, h]

/-! ### Congruences and bits -/

theorem T_congr {N : ℕ} {x x' : ℤ_[2]} (hb : pbit x = pbit x') :
    2 ^ (N + 1) ∣ x - x' ↔ 2 ^ N ∣ T x - T x' := by
  have h : 2 * (T x - T x') = 3 ^ pbit x * (x - x') := by
    have h1 := T_spec x
    have h2 := T_spec x'
    rw [← hb] at h2
    linear_combination h1 - h2
  constructor
  · rintro ⟨k, hk⟩
    refine ⟨3 ^ pbit x * k, mul_left_cancel₀ prime_two.ne_zero ?_⟩
    rw [h, hk]
    ring
  · rintro ⟨k, hk⟩
    have h3 : IsCoprime ((2 : ℤ_[2]) ^ (N + 1)) (3 ^ pbit x) := by
      apply IsCoprime.pow
      exact ⟨-1, 1, by ring⟩
    apply h3.dvd_of_dvd_mul_left
    rw [← h, hk]
    exact ⟨k, by ring⟩

/-- **The code modulo `2^N`.** The first `N` bits of `x` and `x'` agree exactly when
`x ≡ x' mod 2^N`. -/
theorem bits_eq_iff (N : ℕ) (x x' : ℤ_[2]) :
    (∀ i < N, pbit (T^[i] x) = pbit (T^[i] x')) ↔ 2 ^ N ∣ x - x' := by
  induction N generalizing x x' with
  | zero => simp
  | succ N ih =>
    constructor
    · intro h
      have hb : pbit x = pbit x' := h 0 (Nat.succ_pos N)
      rw [T_congr hb, ← ih]
      intro i hi
      exact h (i + 1) (by omega)
    · intro h i hi
      have hb : pbit x = pbit x' := pbit_congr ((dvd_pow_self 2 (Nat.succ_ne_zero N)).trans h)
      cases i with
      | zero => exact hb
      | succ i =>
        rw [T_congr hb, ← ih] at h
        exact h i (by omega)

/-! ### Weights, discordances and the Hellinger term -/

/-- The bit weights `p₀ = 1/4`, `p₁ = 3/4`. -/
noncomputable def bitMass (b : ℕ) : ℝ := if b = 1 then 3 / 4 else 1 / 4

theorem bitMass_pos (b : ℕ) : 0 < bitMass b := by
  unfold bitMass
  split_ifs <;> norm_num

/-- `π_N(x)`. -/
noncomputable def piN (N : ℕ) (x : ℤ_[2]) : ℝ := ∏ i ∈ range N, bitMass (pbit (T^[i] x))

/-- `r_N(x, y)`: the number of unequal bits among the first `N`. -/
noncomputable def rN (N : ℕ) (x y : ℤ_[2]) : ℕ :=
  ((range N).filter fun i => pbit (T^[i] x) ≠ pbit (T^[i] y)).card

/-- `λ = √3/2`. -/
noncomputable def lam : ℝ := Real.sqrt 3 / 2

theorem lam_pos : 0 < lam := by unfold lam; positivity

theorem lam_le_one : lam ≤ 1 := by
  unfold lam
  have h : Real.sqrt 3 ≤ 2 := by
    rw [Real.sqrt_le_left (by norm_num)]
    norm_num
  linarith

/-- `λ = 2 √(p₀ p₁)`. -/
theorem lam_eq : lam = 2 * Real.sqrt (bitMass 0 * bitMass 1) := by
  have h : bitMass 0 * bitMass 1 = 3 / 4 ^ 2 := by simp [bitMass]; norm_num
  rw [h, Real.sqrt_div (by norm_num), Real.sqrt_sq (by norm_num), lam]
  ring

theorem piN_nonneg (N : ℕ) (x : ℤ_[2]) : 0 ≤ piN N x :=
  prod_nonneg fun _ _ => (bitMass_pos _).le

theorem piN_succ (N : ℕ) (x : ℤ_[2]) : piN (N + 1) x = bitMass (pbit x) * piN N (T x) := by
  rw [piN, prod_range_succ', mul_comm]
  rfl

theorem rN_succ (N : ℕ) (x y : ℤ_[2]) :
    rN (N + 1) x y = (if pbit x ≠ pbit y then 1 else 0) + rN N (T x) (T y) := by
  simp only [rN, card_filter]
  rw [sum_range_succ', add_comm]
  rfl

/-- The summand `√(π_N(x) π_N(y)) λ^{-r_N(x,y)}`. -/
noncomputable def term (N : ℕ) (x y : ℤ_[2]) : ℝ :=
  Real.sqrt (piN N x * piN N y) * lam⁻¹ ^ rN N x y

theorem term_nonneg (N : ℕ) (x y : ℤ_[2]) : 0 ≤ term N x y :=
  mul_nonneg (Real.sqrt_nonneg _) (pow_nonneg (inv_nonneg.mpr lam_pos.le) _)

/-- The weight of one step with bits `a, b`. -/
noncomputable def stepWeight (a b : ℕ) : ℝ :=
  Real.sqrt (bitMass a * bitMass b) * lam⁻¹ ^ (if a ≠ b then 1 else 0)

theorem term_succ (N : ℕ) (x y : ℤ_[2]) :
    term (N + 1) x y = stepWeight (pbit x) (pbit y) * term N (T x) (T y) := by
  have h : bitMass (pbit x) * piN N (T x) * (bitMass (pbit y) * piN N (T y)) =
      bitMass (pbit x) * bitMass (pbit y) * (piN N (T x) * piN N (T y)) := by ring
  rw [term, piN_succ, piN_succ, rN_succ, pow_add, h,
    Real.sqrt_mul (mul_nonneg (bitMass_pos _).le (bitMass_pos _).le), stepWeight, term]
  ring

/-- The summand depends only on the classes of `x` and `y` modulo `2^N`. -/
theorem term_congr {N : ℕ} {x x' y y' : ℤ_[2]} (hx : 2 ^ N ∣ x - x') (hy : 2 ^ N ∣ y - y') :
    term N x y = term N x' y' := by
  rw [← bits_eq_iff] at hx hy
  have h1 : piN N x = piN N x' := prod_congr rfl fun i hi => by rw [hx i (mem_range.mp hi)]
  have h2 : piN N y = piN N y' := prod_congr rfl fun i hi => by rw [hy i (mem_range.mp hi)]
  have h3 : rN N x y = rN N x' y' := by
    unfold rN
    congr 1
    refine filter_congr fun i hi => ?_
    rw [hx i (mem_range.mp hi), hy i (mem_range.mp hi)]
  rw [term, term, h1, h2, h3]

theorem stepWeight_same (a : ℕ) : stepWeight a a = bitMass a := by
  simp [stepWeight, Real.sqrt_mul_self (bitMass_pos a).le]

theorem stepWeight_zero_one : stepWeight 0 1 = 1 / 2 := by
  have hl := lam_pos.ne'
  have h : Real.sqrt (bitMass 0 * bitMass 1) = lam / 2 := by rw [lam_eq]; ring
  rw [stepWeight, h]
  simp only [ne_eq, zero_ne_one, not_false_eq_true, ↓reduceIte, pow_one]
  field_simp

theorem stepWeight_one_zero : stepWeight 1 0 = 1 / 2 := by
  have h : stepWeight 1 0 = stepWeight 0 1 := by
    simp [stepWeight, mul_comm (bitMass 1)]
  rw [h, stepWeight_zero_one]

/-- The two choices of one bit have total weight one, whether the bits agree or not. -/
theorem stepWeight_sum {a b : ℕ} (ha : a = 0 ∨ a = 1) (hb : b = 0 ∨ b = 1) :
    stepWeight a b + stepWeight (1 - a) (1 - b) = 1 := by
  rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;>
    simp only [Nat.sub_zero, Nat.sub_self, stepWeight_same, stepWeight_zero_one,
      stepWeight_one_zero, bitMass] <;> norm_num

/-! ### The identity -/

theorem sum_range_double (M : ℕ) (f : ℕ → ℝ) :
    ∑ x ∈ range (2 * M), f x = ∑ z ∈ range M, (f (2 * z) + f (2 * z + 1)) := by
  induction M with
  | zero => simp
  | succ M ih =>
    rw [show 2 * (M + 1) = 2 * M + 1 + 1 by ring, sum_range_succ, sum_range_succ, ih,
      sum_range_succ]
    ring

/-- **The identity for two affine images of the same variable.** -/
theorem sum_term_affine (N : ℕ) : ∀ v u s t : ℤ_[2], ¬ 2 ∣ v → ¬ 2 ∣ u →
    ∑ z ∈ range (2 ^ N), term N (v * z + s) (u * z + t) = 1 := by
  induction N with
  | zero => intro v u s t _ _; simp [term, piN, rN]
  | succ N ih =>
    intro v u s t hv hu
    have key (c : ℤ_[2]) (z : ℕ) :
        term (N + 1) (v * (2 * z + c) + s) (u * (2 * z + c) + t) =
          stepWeight (pbit (v * c + s)) (pbit (u * c + t)) *
            term N (3 ^ pbit (v * c + s) * v * z + T (v * c + s))
              (3 ^ pbit (u * c + t) * u * z + T (u * c + t)) := by
      have e1 : v * (2 * z + c) + s = 2 * (v * z) + (v * c + s) := by ring
      have e2 : u * (2 * z + c) + t = 2 * (u * z) + (u * c + t) := by ring
      rw [e1, e2, term_succ, pbit_two_mul_add, pbit_two_mul_add, T_two_mul_add, T_two_mul_add,
        mul_assoc, mul_assoc]
    have hsum (c : ℤ_[2]) :
        ∑ z ∈ range (2 ^ N), term (N + 1) (v * (2 * z + c) + s) (u * (2 * z + c) + t) =
          stepWeight (pbit (v * c + s)) (pbit (u * c + t)) := by
      simp_rw [key c]
      rw [← mul_sum, ih _ _ _ _ (not_two_dvd_three_pow_mul hv _)
        (not_two_dvd_three_pow_mul hu _), mul_one]
    rw [pow_succ', sum_range_double, sum_add_distrib]
    have h0 := hsum 0
    have h1 := hsum 1
    simp only [add_zero, mul_zero, zero_add, mul_one] at h0 h1
    push_cast
    rw [h0, h1, pbit_odd_add hv, pbit_odd_add hu]
    exact stepWeight_sum (pbit_cases s) (pbit_cases t)

theorem not_two_dvd_of_isUnit {u : ℤ_[2]} (hu : IsUnit u) : ¬ 2 ∣ u := fun h =>
  prime_two.not_isUnit (isUnit_of_dvd_unit h hu)

/-- **Proposition 5.2 (Hellinger identity).** For a 2-adic unit `u`, `t ∈ ℤ_[2]` and `N ≥ 0`,
`Σ_{x mod 2^N} √(π_N(x) π_N(u x + t)) λ^{-r_N(x; u, t)} = 1`. -/
theorem hellinger_identity (N : ℕ) {u : ℤ_[2]} (hu : IsUnit u) (t : ℤ_[2]) :
    ∑ x ∈ range (2 ^ N), Real.sqrt (piN N x * piN N (u * x + t)) *
      lam ^ (-(rN N x (u * x + t) : ℤ)) = 1 := by
  have h := sum_term_affine N 1 u 0 t not_two_dvd_one (not_two_dvd_of_isUnit hu)
  simp only [one_mul, add_zero] at h
  rw [← h]
  refine sum_congr rfl fun x _ => ?_
  rw [term, zpow_neg, zpow_natCast, inv_pow]

/-- **Proposition 5.2, second statement.** The Hellinger mass on `{r_N ≥ R}` is at most `λ^R`. -/
theorem hellinger_mass_le (N R : ℕ) {u : ℤ_[2]} (hu : IsUnit u) (t : ℤ_[2]) :
    ∑ x ∈ range (2 ^ N) with R ≤ rN N ((x : ℕ) : ℤ_[2]) (u * x + t),
      Real.sqrt (piN N x * piN N (u * x + t)) ≤ lam ^ R := by
  have h := sum_term_affine N 1 u 0 t not_two_dvd_one (not_two_dvd_of_isUnit hu)
  simp only [one_mul, add_zero] at h
  have hpt : ∀ x ∈ (range (2 ^ N)).filter (fun x => R ≤ rN N ((x : ℕ) : ℤ_[2]) (u * x + t)),
      Real.sqrt (piN N x * piN N (u * x + t)) ≤ lam ^ R * term N x (u * x + t) := by
    intro x hx
    have hR := (mem_filter.mp hx).2
    have hl := lam_pos
    have h1 : lam ^ rN N ((x : ℕ) : ℤ_[2]) (u * x + t) ≤ lam ^ R :=
      pow_le_pow_of_le_one hl.le lam_le_one hR
    have h2 : Real.sqrt (piN N x * piN N (u * x + t)) =
        lam ^ rN N ((x : ℕ) : ℤ_[2]) (u * x + t) * term N x (u * x + t) := by
      rw [term, inv_pow]
      field_simp
    rw [h2]
    exact mul_le_mul_of_nonneg_right h1 (term_nonneg _ _ _)
  calc _ ≤ ∑ x ∈ range (2 ^ N) with R ≤ rN N ((x : ℕ) : ℤ_[2]) (u * x + t),
        lam ^ R * term N x (u * x + t) := sum_le_sum hpt
    _ ≤ ∑ x ∈ range (2 ^ N), lam ^ R * term N x (u * x + t) :=
        sum_le_sum_of_subset_of_nonneg (filter_subset _ _) fun _ _ _ =>
          mul_nonneg (pow_nonneg lam_pos.le _) (term_nonneg _ _ _)
    _ = lam ^ R := by rw [← mul_sum, h, mul_one]

/-! ### Numerators over `3^m` and Lemma 5.1 on `ℤ_[2]` -/

theorem two_dvd_intCast (N : ℤ) : (2 : ℤ_[2]) ∣ N ↔ (2 : ℤ) ∣ N := by
  have h := PadicInt.pow_p_dvd_int_iff (p := 2) 1 N
  simpa using h

/-- If `3^m x = N` with an integer `N`, the parity of `x` is that of `N`. -/
theorem pbit_of_numer {m : ℕ} {N : ℤ} {x : ℤ_[2]} (h : 3 ^ m * x = N) :
    pbit x = BinaryCode.bit N := by
  have h1 : 2 ∣ x ↔ (2 : ℤ) ∣ N := by
    rw [← two_dvd_intCast, ← h]
    refine ⟨fun hx => Dvd.dvd.mul_left hx _, fun hx => ?_⟩
    by_contra hn
    exact not_two_dvd_three_pow_mul hn m hx
  by_cases hN : N % 2 = 0
  · have h2 : 2 ∣ x := h1.mpr (Int.dvd_of_emod_eq_zero hN)
    simp [pbit, BinaryCode.bit, h2, hN]
  · have h2 : ¬ 2 ∣ x := fun hx => hN (Int.emod_eq_zero_of_dvd (h1.mp hx))
    simp [pbit, BinaryCode.bit, h2, hN]

/-- `T` acts on numerators over `3^m` by `BinaryCode.step m`. -/
theorem T_of_numer {m : ℕ} {N : ℤ} {x : ℤ_[2]} (h : 3 ^ m * x = N) :
    3 ^ m * T x = (BinaryCode.step m N : ℤ) := by
  have hb := pbit_of_numer h
  have hT := T_spec x
  rw [hb] at hT
  apply mul_left_cancel₀ prime_two.ne_zero
  by_cases hN : N % 2 = 0
  · obtain ⟨K, rfl⟩ : ∃ K, N = 2 * K := ⟨N / 2, by omega⟩
    have hs : BinaryCode.step m (2 * K) = K := by
      simp only [BinaryCode.step, hN, ↓reduceIte]
      omega
    have hb0 : BinaryCode.bit (2 * K) = 0 := by simp [BinaryCode.bit]
    rw [hb0] at hT
    rw [hs]
    push_cast at h hT ⊢
    linear_combination (3 : ℤ_[2]) ^ m * hT + h
  · have h3m := BinaryCode.odd_three_pow m
    obtain ⟨L, hL⟩ : ∃ L, N - 3 ^ m = 2 * L := ⟨(N - 3 ^ m) / 2, by omega⟩
    have hs : BinaryCode.step m N = 3 * L := by
      simp only [BinaryCode.step, hN, ↓reduceIte]
      rw [hL]
      omega
    have hb1 : BinaryCode.bit N = 1 := by simp [BinaryCode.bit, hN]
    have hL' : (N : ℤ_[2]) - 3 ^ m = 2 * L := by exact_mod_cast congrArg (Int.cast : ℤ → ℤ_[2]) hL
    rw [hb1] at hT
    rw [hs]
    push_cast at hT ⊢
    linear_combination (3 : ℤ_[2]) ^ m * hT + 3 * h + 3 * hL'

theorem iterate_of_numer {m : ℕ} {N : ℤ} {x : ℤ_[2]} (h : 3 ^ m * x = N) (i : ℕ) :
    3 ^ m * T^[i] x = ((BinaryCode.step m)^[i] N : ℤ) := by
  induction i with
  | zero => exact h
  | succ i ih =>
    rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
    exact T_of_numer ih

/-- The code of `x = N / 3^m` in `ℤ_[2]` is the code of the numerator. -/
theorem code_of_numer {m : ℕ} (L : ℕ) {N : ℤ} {x : ℤ_[2]} (h : 3 ^ m * x = N) :
    (List.range L).map (fun i => pbit (T^[i] x)) = BinaryCode.code m L N := by
  induction L generalizing N x with
  | zero => rfl
  | succ L ih =>
    rw [List.range_succ_eq_map, List.map_cons, List.map_map, BinaryCode.code]
    congr 1
    · exact pbit_of_numer h
    · rw [← ih (T_of_numer h)]
      rfl

theorem piN_of_numer {m : ℕ} (L : ℕ) {N : ℤ} {x : ℤ_[2]} (h : 3 ^ m * x = N) :
    piN L x = ((BinaryCode.weight (BinaryCode.code m L N) : ℚ) : ℝ) := by
  induction L generalizing N x with
  | zero => simp [piN, BinaryCode.code, BinaryCode.weight]
  | succ L ih =>
    have hw : BinaryCode.weight (BinaryCode.code m (L + 1) N) =
        BinaryCode.bitWeight (BinaryCode.bit N) *
          BinaryCode.weight (BinaryCode.code m L (BinaryCode.step m N)) := by
      simp [BinaryCode.code, BinaryCode.weight]
    rw [piN_succ, ih (T_of_numer h), hw, pbit_of_numer h]
    push_cast
    congr 1
    unfold bitMass BinaryCode.bitWeight
    split_ifs <;> norm_num

theorem isUnit_three : IsUnit (3 : ℤ_[2]) := by
  rw [PadicInt.isUnit_iff]
  by_contra hne
  have hlt : ‖(3 : ℤ_[2])‖ < 1 := lt_of_le_of_ne (PadicInt.norm_le_one _) hne
  rw [PadicInt.norm_lt_one_iff_dvd] at hlt
  have h := not_two_dvd_three_pow_mul not_two_dvd_one 1
  apply h
  simpa using hlt

/-- `X_w = Γ_w / 3^{k-1} ∈ ℤ_[2]`. -/
noncomputable def X (w : List ℕ) : ℤ_[2] :=
  ((isUnit_three.unit⁻¹ : ℤ_[2]ˣ) : ℤ_[2]) ^ (w.length - 1) * (OffsetSpacing.numer w : ℤ)

theorem X_spec (w : List ℕ) : 3 ^ (w.length - 1) * X w = ((OffsetSpacing.numer w : ℤ) : ℤ_[2]) := by
  have h : (3 : ℤ_[2]) * ((isUnit_three.unit⁻¹ : ℤ_[2]ˣ) : ℤ_[2]) = 1 :=
    isUnit_three.mul_val_inv
  rw [X, ← mul_assoc, ← mul_pow, h, one_pow, one_mul]

/-- **Lemma 5.1 on `ℤ_[2]`.** The first `D` bits of the code of `X_w` are
`1 0^{a_k-1} ⋯ 1 0^{a₁-1}`. -/
theorem code_X (w : List ℕ) (hw : w ≠ []) (hpos : ∀ a ∈ w, 1 ≤ a) :
    (List.range w.sum).map (fun i => pbit (T^[i] (X w))) = BinaryCode.wordCode w := by
  rw [code_of_numer _ (X_spec w), (BinaryCode.code_numer w hw hpos).1]

/-- `T^D X_w = 0`, so all later bits of the code of `X_w` vanish. -/
theorem iterate_X (w : List ℕ) (hw : w ≠ []) (hpos : ∀ a ∈ w, 1 ≤ a) :
    T^[w.sum] (X w) = 0 := by
  have h := iterate_of_numer (X_spec w) w.sum
  rw [(BinaryCode.code_numer w hw hpos).2, Int.cast_zero] at h
  exact (mul_eq_zero.mp h).resolve_left (pow_ne_zero _ isUnit_three.ne_zero)

/-- `π_D(X_w) = 3^k 4^{-D} = P_*(w)`. -/
theorem piN_X (w : List ℕ) (hw : w ≠ []) (hpos : ∀ a ∈ w, 1 ≤ a) :
    piN w.sum (X w) = 3 ^ w.length / 4 ^ w.sum := by
  rw [piN_of_numer _ (X_spec w), (BinaryCode.code_numer w hw hpos).1,
    BinaryCode.weight_wordCode w hpos]
  push_cast
  rfl

end Hellinger

end CollatzBasins
