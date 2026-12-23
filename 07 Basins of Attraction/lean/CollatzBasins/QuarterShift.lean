import CollatzBasins.PositiveEnergy
import Mathlib.RingTheory.ZMod.UnitsCyclic

/-!
# The quarter shift and the residue class of zero

Finite-level ingredients of the uniform overlap (Theorem 2.2(1) of Farrior–Sultanow,
*Carry-Potential Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a
Critical 3-Adic Self-Similar Measure*, proved in writing in Appendix A.5 there).

The written proof derives from the self-similarity `S = 2^{-a}(1 + 3S')` the inequality
`f(x/4) ≥ f(x)/4`, uses that the powers of `4` are dense in `1 + 3ℤ₃`, and uses that
`S` is never divisible by `3`. At every finite level these read, with
`law n x = P(S ≡ x mod 3^n)` from `CollatzBasins.PositiveEnergy`:

* `quarter_shift`: `4⁻¹ · law n x ≤ law n (x/4)` for every `n` and every residue `x`;
* `quarter_shift_pow`: `4⁻ʲ · law n x ≤ law n (x/4ʲ)`;
* `law_eq_zero_of_three_dvd`: `law (n+1) x = 0` when `x ≡ 0 mod 3`;
* `orderOf_four`: the order of `4` modulo `3^(n+1)` is `3^n` (from Mathlib).

The proof of `quarter_shift` keeps, at the point `x/4`, only the first exponents `a + 2` and
uses `2^{-(a+2)}(1 + 3S') = 4⁻¹ · 2^{-a}(1 + 3S')` and `P(a + 2) ≥ P(a)/4`.

Not formalized: the passage to the density `f` and the ergodicity argument of Appendix A.5.
-/

namespace CollatzBasins

namespace QuarterShift

open PositiveEnergy
open scoped ENNReal

/-- `4⁻¹` as a unit modulo `3^m`. -/
def quarter (m : ℕ) : (ZMod (3 ^ m))ˣ := (two m ^ 2)⁻¹

theorem geom_add_two (a : ℕ) : 4⁻¹ * geom a ≤ geom (a + 2) := by
  rcases Nat.eq_zero_or_pos a with rfl | ha
  · simp [geom]
  · have h1 : geom a = 2⁻¹ ^ a := by simp [geom, ha.ne']
    have h2 : geom (a + 2) = 2⁻¹ ^ (a + 2) := by simp [geom]
    rw [h1, h2, pow_add, half_sq, mul_comm]

/-- `2^{-(a+2)} (1 + 3S') = 4⁻¹ · 2^{-a} (1 + 3S')`. -/
theorem S_cons_add_two (n a : ℕ) (u : Words n) :
    S (n + 1) (consEquiv n (a + 2, u)) =
      (quarter (n + 1) : ZMod (3 ^ (n + 1))) * S (n + 1) (consEquiv n (a, u)) := by
  rw [S_cons, S_cons, quarter, pow_add (two (n + 1)) a 2, mul_inv_rev, Units.val_mul, mul_assoc]

/-- The law modulo `3^(n+1)` as a sum over the first exponent and the remaining word. -/
theorem law_succ (n : ℕ) (y : ZMod (3 ^ (n + 1))) :
    law (n + 1) y = ∑' p : ℕ × Words n,
      if S (n + 1) (consEquiv n p) = y then geom p.1 * wt p.2.1 else 0 := by
  rw [law, ← (consEquiv n).tsum_eq]
  refine tsum_congr fun p => ?_
  rcases p with ⟨a, u⟩
  have hw : wt (consEquiv n (a, u)).1 = geom a * wt u.1 := wt_cons a u.1
  rw [hw]

/-- The quarter shift: `P(S ≡ x/4) ≥ P(S ≡ x)/4` modulo `3^n`. -/
theorem quarter_shift (n : ℕ) (x : ZMod (3 ^ n)) :
    4⁻¹ * law n x ≤ law n ((quarter n : ZMod (3 ^ n)) * x) := by
  cases n with
  | zero =>
    have : Subsingleton (ZMod (3 ^ 0)) := by rw [pow_zero]; infer_instance
    have hx : (quarter 0 : ZMod (3 ^ 0)) * x = x := Subsingleton.elim _ _
    rw [hx]
    calc 4⁻¹ * law 0 x ≤ 1 * law 0 x := by gcongr; norm_num
      _ = law 0 x := one_mul _
  | succ n =>
    rw [law_succ, law_succ, ← ENNReal.tsum_mul_left]
    let e : ℕ × Words n → ℕ × Words n := fun p => (p.1 + 2, p.2)
    have he : Function.Injective e := by
      rintro ⟨a, u⟩ ⟨b, v⟩ h
      simp only [e, Prod.mk.injEq] at h
      obtain ⟨h1, h2⟩ := h
      rw [show a = b by omega, h2]
    refine le_trans ?_ (ENNReal.tsum_comp_le_tsum_of_injective he _)
    refine ENNReal.tsum_le_tsum fun p => ?_
    rcases p with ⟨a, u⟩
    simp only [e]
    rw [S_cons_add_two]
    by_cases h : S (n + 1) (consEquiv n (a, u)) = x
    · simp only [h, ↓reduceIte]
      rw [← mul_assoc]
      gcongr
      exact geom_add_two a
    · simp only [h, ↓reduceIte, mul_zero]
      positivity

/-- Iterated quarter shift: `P(S ≡ x/4ʲ) ≥ 4⁻ʲ P(S ≡ x)` modulo `3^n`. -/
theorem quarter_shift_pow (n j : ℕ) (x : ZMod (3 ^ n)) :
    4⁻¹ ^ j * law n x ≤ law n (((quarter n ^ j : (ZMod (3 ^ n))ˣ) : ZMod (3 ^ n)) * x) := by
  induction j with
  | zero => simp
  | succ j ih =>
    calc 4⁻¹ ^ (j + 1) * law n x = 4⁻¹ * (4⁻¹ ^ j * law n x) := by ring
      _ ≤ 4⁻¹ * law n (((quarter n ^ j : (ZMod (3 ^ n))ˣ) : ZMod (3 ^ n)) * x) := by gcongr
      _ ≤ law n ((quarter n : ZMod (3 ^ n)) *
            (((quarter n ^ j : (ZMod (3 ^ n))ˣ) : ZMod (3 ^ n)) * x)) := quarter_shift n _
      _ = law n (((quarter n ^ (j + 1) : (ZMod (3 ^ n))ˣ) : ZMod (3 ^ n)) * x) := by
        rw [pow_succ', Units.val_mul, mul_assoc]

/-- Reduction modulo `3`. -/
abbrev mod3 (n : ℕ) : ZMod (3 ^ (n + 1)) →+* ZMod 3 :=
  ZMod.castHom (dvd_pow_self 3 (Nat.succ_ne_zero n)) (ZMod 3)

/-- `S` is never divisible by `3`: the residue class of zero has probability zero. -/
theorem law_eq_zero_of_three_dvd (n : ℕ) (x : ZMod (3 ^ (n + 1))) (hx : mod3 n x = 0) :
    law (n + 1) x = 0 := by
  rw [law_succ]
  refine ENNReal.tsum_eq_zero.mpr fun p => ?_
  rcases p with ⟨a, u⟩
  rw [ite_eq_right_iff]
  intro h
  exfalso
  rw [S_cons] at h
  have h2 : (1 + 3 * res (n + 1) u.1 : ZMod (3 ^ (n + 1))) = 2 ^ a * x := by
    rw [← h, ← mul_assoc, two_pow_mul_inv, one_mul]
  have h3 := congrArg (mod3 n) h2
  simp only [map_mul, map_add, map_one, map_pow, map_ofNat, hx, mul_zero] at h3
  have h30 : (3 : ZMod 3) = 0 := by decide
  rw [h30, zero_mul, add_zero] at h3
  exact absurd h3 (by decide)

/-- The order of `4 = 1 + 3` modulo `3^(n+1)` is `3^n`, so the powers of `4` exhaust the
residues `≡ 1 mod 3`. -/
theorem orderOf_four (n : ℕ) : orderOf (4 : ZMod (3 ^ (n + 1))) = 3 ^ n := by
  have h := ZMod.orderOf_one_add_prime Nat.prime_three (by norm_num) n
  norm_num at h
  exact h

end QuarterShift

end CollatzBasins
