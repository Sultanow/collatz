import CollatzBasins.BinaryCode
import Mathlib.Basic.Real.Basic

/-!
# Iterates with a short code tail

Formal counterpart of the size bound in the proof of Lemma 6.1(3) of Farrior–Sultanow,
*Carry-Potential Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a
Critical 3-Adic Self-Similar Measure*: at the endpoint the unfinished code has at most `2|j|`
bits, so both iterates lie in `[0, 4^{|j|}]`, as one sees by reconstructing them from `0`
through the inverse branches `x = 2y` and `x = 2y/3 + 1` of `T`.

With the numerator form of `CollatzBasins.BinaryCode` (`x = N / 3^m`, `T` acting by
`step m`), a code that ends within `L` bits means `(step m)^[L] N = 0`; all later bits then
vanish (`BinaryCode.code_zero`). Formalized here:

* `iterate_bound`: `(step m)^[L] N = 0` implies `0 ≤ N ≤ (2^L - 1) 3^m`;
* `iterate_mem_Icc`: the same for `x = N / 3^m`, that is `0 ≤ x ≤ 2^L - 1`;
* `abs_le_four_pow`, `abs_le_four_pow_real`: with `L = 2j`, `|x| ≤ 4^j` in `ℚ` and in `ℝ`;
  the real form is the size hypothesis `hx`, `hy` on the iterates in
  `StrippedCarry.endpoint_bound`.
-/

namespace CollatzBasins

namespace CodeTail

open BinaryCode

/-- A code ending within `L` bits bounds the numerator: `0 ≤ N ≤ (2^L - 1) 3^m`. -/
theorem iterate_bound (m L : ℕ) (N : ℤ) (h : (step m)^[L] N = 0) :
    0 ≤ N ∧ N ≤ (2 ^ L - 1) * 3 ^ m := by
  induction L generalizing N with
  | zero =>
    rw [Function.iterate_zero_apply] at h
    subst h
    simp
  | succ L ih =>
    rw [Function.iterate_succ_apply] at h
    obtain ⟨h0, h1⟩ := ih (step m N) h
    have hP : (1 : ℤ) ≤ 2 ^ L := one_le_pow₀ (by norm_num)
    have hM : (0 : ℤ) < 3 ^ m := by positivity
    by_cases hN : N % 2 = 0
    · have hs : step m N = N / 2 := by simp [step, hN]
      rw [hs] at h0 h1
      have hN2 : N = 2 * (N / 2) := by omega
      refine ⟨by omega, ?_⟩
      rw [hN2, pow_succ]
      nlinarith
    · have h3m := odd_three_pow m
      obtain ⟨K, hK⟩ : ∃ K, N - 3 ^ m = 2 * K := ⟨(N - 3 ^ m) / 2, by omega⟩
      have hs : step m N = 3 * K := by
        simp only [step, hN, ↓reduceIte]
        rw [hK]
        omega
      rw [hs] at h0 h1
      have hN' : N = 2 * K + 3 ^ m := by linarith
      refine ⟨by nlinarith, ?_⟩
      rw [hN', pow_succ]
      nlinarith

/-- A code ending within `L` bits places `x = N / 3^m` in `[0, 2^L - 1]`. -/
theorem iterate_mem_Icc (m L : ℕ) (N : ℤ) (h : (step m)^[L] N = 0) :
    0 ≤ (N : ℚ) / 3 ^ m ∧ (N : ℚ) / 3 ^ m ≤ 2 ^ L - 1 := by
  obtain ⟨h0, h1⟩ := iterate_bound m L N h
  have hM : (0 : ℚ) < 3 ^ m := by positivity
  refine ⟨div_nonneg (by exact_mod_cast h0) hM.le, ?_⟩
  rw [div_le_iff₀ hM]
  exact_mod_cast h1

/-- With at most `2j` remaining bits, `|x| ≤ 4^j`. -/
theorem abs_le_four_pow (m j : ℕ) (N : ℤ) (h : (step m)^[2 * j] N = 0) :
    |(N : ℚ) / 3 ^ m| ≤ 4 ^ j := by
  obtain ⟨h0, h1⟩ := iterate_mem_Icc m (2 * j) N h
  rw [abs_of_nonneg h0]
  have : (2 : ℚ) ^ (2 * j) = 4 ^ j := by rw [pow_mul]; norm_num
  linarith

/-- The real form of `abs_le_four_pow`, as used by `StrippedCarry.endpoint_bound`. -/
theorem abs_le_four_pow_real (m j : ℕ) (N : ℤ) (h : (step m)^[2 * j] N = 0) :
    |(N : ℝ) / 3 ^ m| ≤ 4 ^ j := by
  obtain ⟨h0, h1⟩ := iterate_bound m (2 * j) N h
  have hM : (0 : ℝ) < 3 ^ m := by positivity
  have h0' : (0 : ℝ) ≤ N := by exact_mod_cast h0
  have h1' : (N : ℝ) ≤ (2 ^ (2 * j) - 1) * 3 ^ m := by exact_mod_cast h1
  rw [abs_of_nonneg (div_nonneg h0' hM.le), div_le_iff₀ hM]
  have : (2 : ℝ) ^ (2 * j) = 4 ^ j := by rw [pow_mul]; norm_num
  rw [this] at h1'
  nlinarith

end CodeTail

end CollatzBasins
