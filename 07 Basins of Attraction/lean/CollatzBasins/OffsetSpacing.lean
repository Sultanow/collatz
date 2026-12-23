import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Offset spacing of Syracuse words

Formal counterpart of input (1) of Lemma 2.1 in Farrior–Sultanow, *Carry-Potential
Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a Critical
3-Adic Self-Similar Measure*, imported there from the companion preprint (Lemma 4.1):
at fixed length, division total and cylinder, the normalized offsets of distinct words
differ by at least two.

A word `w = (a₁, …, a_k)` has exponents `aᵢ ≥ 1`, length `k` and division total
`D = a₁ + ⋯ + a_k`. Its multiplier is `A_w = 3^k 2^{-D}` and its offset is
`B_w = Σᵢ 3^{i-1} 2^{-(a₁+⋯+aᵢ)}`. Both are defined here through the self-similarity
`S = B_w + A_w S'`, that is `B_{a::w} = (1 + 3 B_w) / 2^a` and `A_{a::w} = 3 A_w / 2^a`.
The normalized offset is `V_w = B_w / A_w`.

The cylinder of `w` in `ℤ₃` is `B_w + 3^k ℤ₃`. Offsets are dyadic rationals and `2` is a
unit in `ℤ₃`, so two words of length `k` have the same cylinder exactly when
`B_w - B_v = 3^k m / 2^e` for some integers `m` and `e ≥ 0`. This is the hypothesis
`hcyl` of `offset_spacing`.

Formalized here:
* `numer_snoc`, `numer_odd`, `numer_injective`: the integer numerator
  `Γ_w = 2^D B_w` satisfies `Γ_{w ++ [a]} = 2^a Γ_w + 3^{len w}`, is odd for nonempty
  words, and determines a word of given length and division total;
* `offset_eq`, `multiplier_eq`, `normOffset_eq`: `B_w = Γ_w / 2^D`, `A_w = 3^k / 2^D`
  and `V_w = Γ_w / 3^k`;
* `offset_spacing`: the spacing statement itself.
-/

namespace CollatzBasins

namespace OffsetSpacing

/-- The integer numerator `Γ_w = 2^{D_w} B_w`. -/
def numer : List ℕ → ℕ
  | [] => 0
  | _ :: w => 2 ^ w.sum + 3 * numer w

/-- The offset `B_w`, defined by the self-similarity `S = B_w + A_w S'`. -/
def offset : List ℕ → ℚ
  | [] => 0
  | a :: w => (1 + 3 * offset w) / 2 ^ a

/-- The multiplier `A_w = 3^k 2^{-D_w}`. -/
def multiplier : List ℕ → ℚ
  | [] => 1
  | a :: w => 3 * multiplier w / 2 ^ a

/-- The normalized offset `V_w = B_w / A_w`. -/
def normOffset (w : List ℕ) : ℚ := offset w / multiplier w

/-- Appending a last exponent: `Γ_{w ++ [a]} = 2^a Γ_w + 3^{len w}`. -/
theorem numer_snoc (w : List ℕ) (a : ℕ) :
    numer (w ++ [a]) = 2 ^ a * numer w + 3 ^ w.length := by
  induction w with
  | nil => simp [numer]
  | cons b w ih =>
    show 2 ^ (w ++ [a]).sum + 3 * numer (w ++ [a]) =
      2 ^ a * (2 ^ w.sum + 3 * numer w) + 3 ^ (w.length + 1)
    rw [ih, List.sum_append, List.sum_singleton]
    ring

/-- The numerator of a nonempty word is odd. -/
theorem numer_odd : ∀ w : List ℕ, w ≠ [] → (∀ a ∈ w, 1 ≤ a) → numer w % 2 = 1
  | [], h, _ => absurd rfl h
  | [_], _, _ => by simp [numer]
  | _ :: b :: w, _, hpos => by
    have ih := numer_odd (b :: w) (List.cons_ne_nil _ _)
      (fun x hx => hpos x (List.mem_cons_of_mem _ hx))
    have hb : 1 ≤ b := hpos b (by simp)
    have hs : (b :: w).sum ≠ 0 := by rw [List.sum_cons]; omega
    have h2 : 2 ∣ 2 ^ (b :: w).sum := dvd_pow_self 2 hs
    show (2 ^ (b :: w).sum + 3 * numer (b :: w)) % 2 = 1
    omega

/-- `2^a x = 2^b y` with `x, y` odd forces `a = b` and `x = y`. -/
theorem two_pow_mul_odd_inj {a b x y : ℕ} (hx : x % 2 = 1) (hy : y % 2 = 1)
    (h : 2 ^ a * x = 2 ^ b * y) : a = b ∧ x = y := by
  rcases lt_trichotomy a b with hab | rfl | hab
  · exfalso
    obtain ⟨c, rfl⟩ := Nat.exists_eq_add_of_lt hab
    have h' : 2 ^ a * x = 2 ^ a * (2 * (2 ^ c * y)) := by rw [h]; ring
    have := Nat.eq_of_mul_eq_mul_left (by positivity) h'
    omega
  · exact ⟨rfl, Nat.eq_of_mul_eq_mul_left (by positivity) h⟩
  · exfalso
    obtain ⟨c, rfl⟩ := Nat.exists_eq_add_of_lt hab
    have h' : 2 ^ b * y = 2 ^ b * (2 * (2 ^ c * x)) := by rw [← h]; ring
    have := Nat.eq_of_mul_eq_mul_left (by positivity) h'
    omega

/-- Words of the same length and division total with the same numerator are equal. -/
theorem numer_injective : ∀ (n : ℕ) (w v : List ℕ), w.length = n → v.length = n →
    (∀ a ∈ w, 1 ≤ a) → (∀ a ∈ v, 1 ≤ a) → w.sum = v.sum → numer w = numer v → w = v
  | 0, w, v, hw, hv, _, _, _, _ => by
    rw [List.eq_nil_of_length_eq_zero hw, List.eq_nil_of_length_eq_zero hv]
  | n + 1, w, v, hw, hv, pw, pv, hs, hG => by
    have hw0 : w ≠ [] := List.ne_nil_of_length_pos (by omega)
    have hv0 : v ≠ [] := List.ne_nil_of_length_pos (by omega)
    obtain ⟨W, a, rfl⟩ : ∃ W a, w = W ++ [a] :=
      ⟨_, _, (List.dropLast_append_getLast hw0).symm⟩
    obtain ⟨V, b, rfl⟩ : ∃ V b, v = V ++ [b] :=
      ⟨_, _, (List.dropLast_append_getLast hv0).symm⟩
    rw [List.length_append, List.length_singleton] at hw hv
    rw [List.sum_append, List.sum_append, List.sum_singleton, List.sum_singleton] at hs
    rw [numer_snoc, numer_snoc, show W.length = n by omega, show V.length = n by omega] at hG
    have hG' : 2 ^ a * numer W = 2 ^ b * numer V := Nat.add_right_cancel hG
    have pW : ∀ x ∈ W, 1 ≤ x := fun x hx => pw x (List.mem_append_left _ hx)
    have pV : ∀ x ∈ V, 1 ≤ x := fun x hx => pv x (List.mem_append_left _ hx)
    rcases Nat.eq_zero_or_pos n with hn | hn
    · subst hn
      have hW : W = [] := List.eq_nil_of_length_eq_zero (by omega)
      have hV : V = [] := List.eq_nil_of_length_eq_zero (by omega)
      subst hW
      subst hV
      simp only [List.sum_nil, Nat.zero_add] at hs
      rw [hs]
    · have oW := numer_odd W (List.ne_nil_of_length_pos (by omega)) pW
      have oV := numer_odd V (List.ne_nil_of_length_pos (by omega)) pV
      obtain ⟨rfl, hGWV⟩ := two_pow_mul_odd_inj oW oV hG'
      have hsum : W.sum = V.sum := by omega
      rw [numer_injective n W V (by omega) (by omega) pW pV hsum hGWV]

/-- `B_w = Γ_w / 2^D`. -/
theorem offset_eq (w : List ℕ) : offset w = (numer w : ℚ) / 2 ^ w.sum := by
  induction w with
  | nil => simp [offset, numer]
  | cons a w ih =>
    simp only [offset, numer, ih, List.sum_cons, pow_add]
    push_cast
    field_simp

/-- `A_w = 3^k / 2^D`. -/
theorem multiplier_eq (w : List ℕ) : multiplier w = (3 : ℚ) ^ w.length / 2 ^ w.sum := by
  induction w with
  | nil => simp [multiplier]
  | cons a w ih =>
    simp only [multiplier, ih, List.sum_cons, List.length_cons, pow_add, pow_succ]
    field_simp

/-- `V_w = Γ_w / 3^k`. -/
theorem normOffset_eq (w : List ℕ) : normOffset w = (numer w : ℚ) / 3 ^ w.length := by
  rw [normOffset, offset_eq, multiplier_eq]
  field_simp

/-- `3^k ∣ N 2^e` implies `3^k ∣ N`. -/
theorem dvd_of_dvd_mul_two_pow {k : ℕ} : ∀ {e : ℕ} {N : ℤ},
    (3 : ℤ) ^ k ∣ N * 2 ^ e → (3 : ℤ) ^ k ∣ N
  | 0, N, h => by simpa using h
  | e + 1, N, h => by
    have h2 : (3 : ℤ) ^ k ∣ (2 * N) * 2 ^ e := by
      rwa [show 2 * N * 2 ^ e = N * 2 ^ (e + 1) by ring]
    obtain ⟨c, hc⟩ := dvd_of_dvd_mul_two_pow h2
    have hodd : Odd ((3 : ℤ) ^ k) := Odd.pow ⟨1, by norm_num⟩
    have hc_even : Even c := by
      have : Even ((3 : ℤ) ^ k * c) := by rw [← hc]; exact even_two_mul N
      rcases Int.even_mul.mp this with h3 | h3
      · exact absurd h3 (Int.not_even_iff_odd.mpr hodd)
      · exact h3
    obtain ⟨d, rfl⟩ := hc_even
    refine ⟨d, Int.eq_of_mul_eq_mul_left (by norm_num : (2 : ℤ) ≠ 0) ?_⟩
    rw [hc]
    ring

/-- An even nonzero multiple of `3^k` has absolute value at least `2 · 3^k`. -/
theorem int_spacing {N : ℤ} {k : ℕ} (h3 : (3 : ℤ) ^ k ∣ N) (h2 : (2 : ℤ) ∣ N)
    (h0 : N ≠ 0) : 2 * (3 : ℤ) ^ k ≤ |N| := by
  obtain ⟨m, rfl⟩ := h3
  have hodd : Odd ((3 : ℤ) ^ k) := Odd.pow ⟨1, by norm_num⟩
  have hm : Even m := by
    rcases Int.even_mul.mp (even_iff_two_dvd.mpr h2) with h | h
    · exact absurd h (Int.not_even_iff_odd.mpr hodd)
    · exact h
  have hm0 : m ≠ 0 := by
    rintro rfl
    exact h0 (by ring)
  have hm2 : 2 ≤ |m| := by
    obtain ⟨r, rfl⟩ := hm
    have hr : r ≠ 0 := by
      rintro rfl
      exact hm0 (by ring)
    have h1 : 1 ≤ |r| := Int.one_le_abs hr
    rw [show r + r = 2 * r by ring, abs_mul, abs_two]
    linarith
  have hpos : (0 : ℤ) < 3 ^ k := by positivity
  rw [abs_mul, abs_of_pos hpos]
  nlinarith

/-- **Offset spacing.** Distinct words of the same length and division total whose
cylinders in `ℤ₃` coincide have normalized offsets at distance at least two. -/
theorem offset_spacing {w v : List ℕ} (pw : ∀ a ∈ w, 1 ≤ a) (pv : ∀ a ∈ v, 1 ≤ a)
    (hlen : w.length = v.length) (hsum : w.sum = v.sum)
    (hcyl : ∃ (m : ℤ) (e : ℕ), offset w - offset v = (3 : ℚ) ^ w.length * m / 2 ^ e)
    (hne : w ≠ v) : 2 ≤ |normOffset w - normOffset v| := by
  obtain ⟨m, e, he⟩ := hcyl
  have hw0 : w ≠ [] := by
    rintro rfl
    exact hne (List.eq_nil_of_length_eq_zero hlen.symm).symm
  have hv0 : v ≠ [] := by
    rintro rfl
    exact hw0 (List.eq_nil_of_length_eq_zero hlen)
  -- the numerator difference is divisible by `3^k`
  have hq : ((((numer w : ℤ) - numer v) * 2 ^ e : ℤ) : ℚ) =
      (((3 : ℤ) ^ w.length * (m * 2 ^ w.sum) : ℤ) : ℚ) := by
    rw [offset_eq, offset_eq, ← hsum, div_sub_div_same,
      div_eq_div_iff (by positivity) (by positivity)] at he
    push_cast
    linear_combination he
  have hz : ((numer w : ℤ) - numer v) * 2 ^ e = (3 : ℤ) ^ w.length * (m * 2 ^ w.sum) :=
    Int.cast_injective hq
  have h3 : (3 : ℤ) ^ w.length ∣ (numer w : ℤ) - numer v :=
    dvd_of_dvd_mul_two_pow ⟨m * 2 ^ w.sum, hz⟩
  -- the difference is even, as both numerators are odd
  have ow := numer_odd w hw0 pw
  have ov := numer_odd v hv0 pv
  have h2 : (2 : ℤ) ∣ (numer w : ℤ) - numer v := by omega
  -- and nonzero, by injectivity of the numerator
  have h0 : (numer w : ℤ) - numer v ≠ 0 := by
    intro h
    apply hne
    exact numer_injective w.length w v rfl hlen.symm pw pv hsum (by omega)
  have hsp := int_spacing h3 h2 h0
  rw [normOffset_eq, normOffset_eq, ← hlen, ← sub_div, abs_div,
    abs_of_pos (by positivity : (0 : ℚ) < 3 ^ w.length), le_div_iff₀ (by positivity)]
  have hcast : ((2 * (3 : ℤ) ^ w.length : ℤ) : ℚ) ≤ ((|(numer w : ℤ) - numer v| : ℤ) : ℚ) := by
    exact_mod_cast hsp
  push_cast at hcast
  linarith

end OffsetSpacing

end CollatzBasins
