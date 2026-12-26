import CollatzBasins.BinaryCode
import Mathlib.NumberTheory.Padics.PadicVal.Basic

/-!
# The removed shift of the integer carry

Formal counterpart of the arithmetic in §5.3 and in the proof of Lemma 6.1(2),(3) of
Farrior–Sultanow, *Carry-Potential Contraction and Superpolynomial Convergence of Primitive
Fourier Energy for a Critical 3-Adic Self-Similar Measure*.

For words `w, v` of lengths `k, l`, totals `D_w, D_v`, offsets `B_w, B_v` and `j ≠ 0` the paper
puts `c_j = (4^j - 1)/3`, `L = max(D_v, D_w - 2j)`, `e = D_v - D_w + 2j` and
`Z = 2^L (B_v - 4^j B_w - c_j)/3^k`, and writes the relation between `X_w = 2^{D_w} B_w/3^{k-1}`
and `X_v = 2^{D_v} B_v/3^{l-1}` as `y = 2^d 3^{q_*} x + t_* + C_*`: for `e ≥ 0` with `x = X_w`,
`y = X_v`, `d = e` and the shift `C_* = 2^L c_j / 3^{l-1}`; for `e < 0` with the roles exchanged,
`d = -e` and `C_* = -2^L c_j / 3^{k-1}`. Formalized here:

* `relation_pos`, `relation_neg`: the two forms of the relation, as identities in `ℚ`;
* `code_length_pos`, `code_length_neg`: `D_x - (D_y - d) = ±2j`, so `|D_x - (D_y - d)| = 2|j|`;
* `padicValRat_cj`: `v₂(c_j) = min(0, 2j)`;
* `val_shift_pos`, `val_shift_neg`: `v₂(C_*) = d + m` with `m = min(D_x, D_y - d) > 0`;
* `shift_step`, `val_shift_iter`: each output bit `β'` of `y` multiplies the shift by `3^{β'}/2`
  while `(q, t)` follows the stripped transfer, so after `i` steps the shift has valuation
  `d + m - i`, which is positive for `i < d + m`; the shift does not affect those bits;
* `abs_endpoint_shift`, `endpoint_shift_pos`, `endpoint_shift_neg`: at `i = d + m` the shift
  satisfies `|C_m| ≤ 4^{|j|} - 1`, hence `|C_m| ≤ 4^{|j|} (1 + 4^{|j|})`, the hypothesis `hC` of
  `StrippedCarry.endpoint_bound`; the number `s` of ones of `y` read so far is at most the length
  of its word (`count_one_take_wordCode`).
-/

namespace CollatzBasins

namespace CarryShift

open BinaryCode


/-- `c_j = (4^j - 1)/3`. -/
noncomputable def cj (j : ℤ) : ℚ := ((4 : ℚ) ^ j - 1) / 3

theorem padicValRat_two : padicValRat 2 (2 : ℚ) = 1 := by
  simpa using padicValRat.self (p := 2) (by norm_num)

theorem padicValRat_three : padicValRat 2 (3 : ℚ) = 0 := by
  have h := padicValRat.of_nat (p := 2) (n := 3)
  have h3 : padicValNat 2 3 = 0 := padicValNat.eq_zero_of_not_dvd (by decide)
  simpa [h3] using h

/-- `4^n - 1` is odd for `n ≥ 1`, so its `2`-adic valuation vanishes. -/
theorem padicValRat_four_pow_sub_one {n : ℕ} (hn : 1 ≤ n) :
    padicValRat 2 ((4 : ℚ) ^ n - 1) = 0 := by
  have hz : ((4 : ℚ) ^ n - 1) = (((4 : ℤ) ^ n - 1 : ℤ) : ℚ) := by push_cast; ring
  rw [hz, padicValRat.of_int]
  have hodd : ¬ (2 : ℤ) ∣ 4 ^ n - 1 := by
    obtain ⟨n', rfl⟩ : ∃ n', n = n' + 1 := ⟨n - 1, by omega⟩
    rw [pow_succ]
    omega
  simp [padicValInt.eq_zero_of_not_dvd hodd]

theorem four_pow_sub_one_ne {n : ℕ} (hn : 1 ≤ n) : (4 : ℚ) ^ n - 1 ≠ 0 := by
  have : (4 : ℚ) ≤ 4 ^ n := by
    calc (4 : ℚ) = 4 ^ 1 := by norm_num
      _ ≤ 4 ^ n := pow_le_pow_right₀ (by norm_num) hn
  linarith

theorem cj_natCast (n : ℕ) : cj n = ((4 : ℚ) ^ n - 1) / 3 := by
  simp [cj]

theorem cj_neg_natCast (n : ℕ) : cj (-n) = -(((4 : ℚ) ^ n - 1) / (3 * 4 ^ n)) := by
  have h4 : (4 : ℚ) ^ n ≠ 0 := by positivity
  rw [cj, zpow_neg, zpow_natCast]
  field_simp
  ring

theorem cj_ne_zero {j : ℤ} (hj : j ≠ 0) : cj j ≠ 0 := by
  obtain ⟨n, rfl | rfl⟩ := Int.eq_nat_or_neg j
  · have hn : 1 ≤ n := by omega
    rw [cj_natCast]
    exact div_ne_zero (four_pow_sub_one_ne hn) (by norm_num)
  · have hn : 1 ≤ n := by omega
    rw [cj_neg_natCast, neg_ne_zero]
    exact div_ne_zero (four_pow_sub_one_ne hn) (by positivity)

/-- `v₂(c_j) = min(0, 2j)`. -/
theorem padicValRat_cj {j : ℤ} (hj : j ≠ 0) : padicValRat 2 (cj j) = min 0 (2 * j) := by
  have h4 : padicValRat 2 (4 : ℚ) = 2 := by
    rw [show (4 : ℚ) = 2 ^ 2 by norm_num, padicValRat.pow, padicValRat_two]
    norm_num
  obtain ⟨n, rfl | rfl⟩ := Int.eq_nat_or_neg j
  · have hn : 1 ≤ n := by omega
    rw [cj_natCast, padicValRat.div (four_pow_sub_one_ne hn) (by norm_num),
      padicValRat_four_pow_sub_one hn, padicValRat_three]
    omega
  · have hn : 1 ≤ n := by omega
    rw [cj_neg_natCast, padicValRat.neg, padicValRat.div (four_pow_sub_one_ne hn) (by positivity),
      padicValRat.mul (by norm_num) (by positivity), padicValRat_four_pow_sub_one hn,
      padicValRat_three, padicValRat.pow, h4]
    omega

/-! ### Code lengths and the valuation of the shift -/

/-- First orientation (`e ≥ 0`, `x = X_w`, `y = X_v`, `d = e`): `D_x - (D_y - d) = 2j`. -/
theorem code_length_pos (Dw Dv : ℕ) (j : ℤ) :
    (Dw : ℤ) - ((Dv : ℤ) - ((Dv : ℤ) - Dw + 2 * j)) = 2 * j := by ring

/-- Second orientation (`e < 0`, `x = X_v`, `y = X_w`, `d = -e`): `D_x - (D_y - d) = -2j`. -/
theorem code_length_neg (Dw Dv : ℕ) (j : ℤ) :
    (Dv : ℤ) - ((Dw : ℤ) - (-((Dv : ℤ) - Dw + 2 * j))) = -(2 * j) := by ring

/-- In both orientations `|D_x - (D_y - d)| = 2|j|`. -/
theorem abs_code_length (Dw Dv : ℕ) (j : ℤ) :
    |(Dw : ℤ) - ((Dv : ℤ) - ((Dv : ℤ) - Dw + 2 * j))| = 2 * |j| ∧
      |(Dv : ℤ) - ((Dw : ℤ) - (-((Dv : ℤ) - Dw + 2 * j)))| = 2 * |j| := by
  rw [code_length_pos, code_length_neg, abs_neg, abs_mul]
  norm_num

/-- `v₂(2^L c_j / 3^n) = L + min(0, 2j)`. -/
theorem padicValRat_shift {j : ℤ} (hj : j ≠ 0) (L n : ℤ) :
    padicValRat 2 ((2 : ℚ) ^ L * cj j / 3 ^ n) = L + min 0 (2 * j) := by
  rw [padicValRat.div (mul_ne_zero (zpow_ne_zero _ two_ne_zero) (cj_ne_zero hj))
      (zpow_ne_zero _ three_ne_zero),
    padicValRat.mul (zpow_ne_zero _ two_ne_zero) (cj_ne_zero hj), padicValRat.zpow,
    padicValRat.zpow,
    padicValRat_two, padicValRat_three, padicValRat_cj hj]
  ring

/-- First orientation: `v₂(C_*) = d + m` with `C_* = 2^L c_j / 3^{l-1}` and
`m = min(D_w, D_w - 2j)`, the number of compared bits when it is positive. -/
theorem val_shift_pos (Dw Dv l : ℕ) {j : ℤ} (hj : j ≠ 0) (he : 0 ≤ (Dv : ℤ) - Dw + 2 * j) :
    padicValRat 2 ((2 : ℚ) ^ max (Dv : ℤ) (Dw - 2 * j) * cj j / 3 ^ ((l : ℤ) - 1)) =
      ((Dv : ℤ) - Dw + 2 * j) + min (Dw : ℤ) (Dw - 2 * j) := by
  rw [padicValRat_shift hj]
  omega

/-- Second orientation: `v₂(C_*) = d + m` with `C_* = -2^L c_j / 3^{k-1}`, `d = -e` and
`m = min(D_v, D_v + 2j)`, the number of compared bits when it is positive. -/
theorem val_shift_neg (Dw Dv k : ℕ) {j : ℤ} (hj : j ≠ 0) (he : (Dv : ℤ) - Dw + 2 * j < 0) :
    padicValRat 2 (-((2 : ℚ) ^ max (Dv : ℤ) (Dw - 2 * j) * cj j / 3 ^ ((k : ℤ) - 1))) =
      -((Dv : ℤ) - Dw + 2 * j) + min (Dv : ℤ) (Dv + 2 * j) := by
  rw [padicValRat.neg, padicValRat_shift hj]
  omega

/-! ### The shift along the joint steps -/

/-- `T` with the bit `a`: `x ↦ 3^a (x - a)/2`. -/
noncomputable def bitStep (x : ℚ) (a : ℕ) : ℚ := 3 ^ a * (x - a) / 2

/-- The stripped translation update. -/
noncomputable def tNext (q : ℤ) (t : ℚ) (a b : ℕ) : ℚ :=
  (3 ^ (q + b) * a + 3 ^ b * t - 3 ^ b * b) / 2

/-- **One joint step.** If `y = 3^q x + t + C` and the bits `a` of `x` and `b` of `y` are read,
then `T(y) = 3^{q + b - a} T(x) + t' + 3^b C / 2` with the stripped update `t'`: the shift is
multiplied by `3^b / 2`. -/
theorem shift_step (q : ℤ) (x t C : ℚ) (a b : ℕ) :
    bitStep (3 ^ q * x + t + C) b =
      3 ^ (q + b - a) * bitStep x a + tNext q t a b + 3 ^ b * C / 2 := by
  have h3 : (3 : ℚ) ≠ 0 := by norm_num
  have e1 : (3 : ℚ) ^ (q + b - a) = 3 ^ q * 3 ^ b / 3 ^ a := by
    rw [zpow_sub₀ h3, zpow_add₀ h3, zpow_natCast, zpow_natCast]
  have e2 : (3 : ℚ) ^ (q + b) = 3 ^ q * 3 ^ b := by
    rw [zpow_add₀ h3, zpow_natCast]
  have ha : (3 : ℚ) ^ a ≠ 0 := by positivity
  simp only [bitStep, tNext, e1, e2]
  field_simp
  ring

/-- After `i` output bits containing `s` ones the shift has valuation `v₂(C) - i`. -/
theorem val_shift_iter {C : ℚ} (hC : C ≠ 0) (s : ℕ) (i : ℤ) :
    padicValRat 2 (C * 3 ^ s / 2 ^ i) = padicValRat 2 C - i := by
  rw [padicValRat.div (mul_ne_zero hC (by positivity)) (zpow_ne_zero _ two_ne_zero),
    padicValRat.mul hC (by positivity), padicValRat.pow, padicValRat_three, padicValRat.zpow,
    padicValRat_two]
  ring

/-! ### The shift at the endpoint -/

/-- `|c_j| · 4^{max(0, -j)} = (4^{|j|} - 1)/3`. -/
theorem abs_cj_mul (j : ℤ) : |cj j| * 4 ^ max 0 (-j) = (4 ^ |j| - 1) / 3 := by
  obtain ⟨n, rfl | rfl⟩ := Int.eq_nat_or_neg j
  · have h0 : max 0 (-(n : ℤ)) = 0 := by omega
    have hn : |(n : ℤ)| = n := abs_of_nonneg (by omega)
    have h1 : (1 : ℚ) ≤ 4 ^ n := one_le_pow₀ (by norm_num)
    rw [h0, hn, zpow_zero, mul_one, cj_natCast, zpow_natCast,
      abs_of_nonneg (by linarith : (0 : ℚ) ≤ ((4 : ℚ) ^ n - 1) / 3)]
  · have h0 : max 0 (-(-(n : ℤ))) = n := by omega
    have hn : |(-(n : ℤ))| = n := by rw [abs_neg]; exact abs_of_nonneg (by omega)
    have h1 : (1 : ℚ) ≤ 4 ^ n := one_le_pow₀ (by norm_num)
    have h4 : (4 : ℚ) ^ n ≠ 0 := by positivity
    have hnn : (0 : ℚ) ≤ ((4 : ℚ) ^ n - 1) / (3 * 4 ^ n) :=
      div_nonneg (by linarith) (by positivity)
    rw [h0, hn, zpow_natCast, cj_neg_natCast, abs_neg, abs_of_nonneg hnn]
    field_simp

/-- **Endpoint shift.** If the exponents satisfy `L - d - m = 2 max(0, -j)` and the `s` ones read
from `y` are at most the length `n` of its word, then
`|2^L c_j / 3^{n-1} · 3^s / 2^{d+m}| ≤ 4^{|j|} - 1`. -/
theorem abs_endpoint_shift (j L dm : ℤ) (n s : ℕ) (hs : s ≤ n)
    (hL : L - dm = 2 * max 0 (-j)) :
    |(2 : ℚ) ^ L * cj j / 3 ^ ((n : ℤ) - 1) * 3 ^ s / 2 ^ dm| ≤ 4 ^ |j| - 1 := by
  have h2 : (2 : ℚ) ≠ 0 := by norm_num
  have h3 : (3 : ℚ) ≠ 0 := by norm_num
  have hpow : (2 : ℚ) ^ L / 2 ^ dm = 4 ^ max 0 (-j) := by
    rw [← zpow_sub₀ h2, hL, zpow_mul]
    norm_num
  have h3pow : (3 : ℚ) ^ s / 3 ^ ((n : ℤ) - 1) = 3 ^ ((s : ℤ) - n + 1) := by
    rw [← zpow_natCast, ← zpow_sub₀ h3]
    congr 1
    ring
  have hrew : (2 : ℚ) ^ L * cj j / 3 ^ ((n : ℤ) - 1) * 3 ^ s / 2 ^ dm =
      3 ^ ((s : ℤ) - n + 1) * (cj j * 4 ^ max 0 (-j)) := by
    rw [← hpow, ← h3pow]
    field_simp
  have hle : (3 : ℚ) ^ ((s : ℤ) - n + 1) ≤ 3 := by
    calc (3 : ℚ) ^ ((s : ℤ) - n + 1) ≤ 3 ^ (1 : ℤ) :=
          zpow_le_zpow_right₀ (by norm_num) (by omega)
      _ = 3 := zpow_one 3
  have hj1 : (1 : ℚ) ≤ 4 ^ |j| := one_le_zpow₀ (by norm_num) (abs_nonneg j)
  rw [hrew, abs_mul, abs_mul, abs_of_pos (zpow_pos (by norm_num : (0 : ℚ) < 3) _),
    abs_of_pos (zpow_pos (by norm_num : (0 : ℚ) < 4) _), abs_cj_mul]
  have : (0 : ℚ) ≤ (4 ^ |j| - 1) / 3 := by linarith
  calc (3 : ℚ) ^ ((s : ℤ) - n + 1) * ((4 ^ |j| - 1) / 3) ≤ 3 * ((4 ^ |j| - 1) / 3) := by gcongr
    _ = 4 ^ |j| - 1 := by ring

/-- First orientation at the endpoint `i = d + m`: `|C_m| ≤ 4^{|j|} - 1`, where `s ≤ l` ones of
`y = X_v` have been read. -/
theorem endpoint_shift_pos (Dw Dv l s : ℕ) (j : ℤ) (hs : s ≤ l)
    (he : 0 ≤ (Dv : ℤ) - Dw + 2 * j) :
    |(2 : ℚ) ^ max (Dv : ℤ) (Dw - 2 * j) * cj j / 3 ^ ((l : ℤ) - 1) * 3 ^ s /
        2 ^ (((Dv : ℤ) - Dw + 2 * j) + min (Dw : ℤ) (Dw - 2 * j))| ≤ 4 ^ |j| - 1 :=
  abs_endpoint_shift j _ _ l s hs (by omega)

/-- Second orientation at the endpoint: `|C_m| ≤ 4^{|j|} - 1`, where `s ≤ k` ones of `y = X_w`
have been read. -/
theorem endpoint_shift_neg (Dw Dv k s : ℕ) (j : ℤ) (hs : s ≤ k)
    (he : (Dv : ℤ) - Dw + 2 * j < 0) :
    |-((2 : ℚ) ^ max (Dv : ℤ) (Dw - 2 * j) * cj j / 3 ^ ((k : ℤ) - 1)) * 3 ^ s /
        2 ^ (-((Dv : ℤ) - Dw + 2 * j) + min (Dv : ℤ) (Dv + 2 * j))| ≤ 4 ^ |j| - 1 := by
  rw [neg_mul, neg_div, abs_neg]
  exact abs_endpoint_shift j _ _ k s hs (by omega)

/-- The weaker bound that `StrippedCarry.endpoint_bound` takes as hypothesis:
`|C_m| ≤ 4^{|j|} (1 + 4^{|j|})`. -/
theorem le_paper_bound {C : ℚ} {j : ℤ} (h : |C| ≤ 4 ^ |j| - 1) :
    |C| ≤ 4 ^ |j| * (1 + 4 ^ |j|) := by
  have hj1 : (1 : ℚ) ≤ 4 ^ |j| := one_le_zpow₀ (by norm_num) (abs_nonneg j)
  nlinarith

/-- The ones read from the code of `X_w` are at most the length of `w`. -/
theorem count_one_wordCode (w : List ℕ) : (wordCode w).count 1 = w.length := by
  induction w using List.reverseRecOn with
  | nil => simp [wordCode]
  | append_singleton u a ih =>
    rw [wordCode_snoc, List.count_append, ih, block, List.count_cons_self,
      List.count_replicate]
    simp
    omega

theorem count_one_take_wordCode (w : List ℕ) (i : ℕ) :
    ((wordCode w).take i).count 1 ≤ w.length := by
  rw [← count_one_wordCode w]
  exact (List.take_sublist _ _).count_le _

/-! ### The relation between the two numerators -/

/-- First orientation (`e ≥ 0`): `X_v = 2^e 3^{k-l} X_w + Z 3^{k-l+1} + 2^L c_j / 3^{l-1}`. -/
theorem relation_pos (Bw Bv : ℚ) (Dw Dv k l : ℕ) (j : ℤ) (he : 0 ≤ (Dv : ℤ) - Dw + 2 * j) :
    (2 : ℚ) ^ Dv * Bv / 3 ^ ((l : ℤ) - 1) =
      2 ^ ((Dv : ℤ) - Dw + 2 * j) * 3 ^ ((k : ℤ) - l) * (2 ^ Dw * Bw / 3 ^ ((k : ℤ) - 1)) +
        2 ^ max (Dv : ℤ) (Dw - 2 * j) * (Bv - 4 ^ j * Bw - cj j) / 3 ^ k *
          3 ^ ((k : ℤ) - l + 1) +
        2 ^ max (Dv : ℤ) (Dw - 2 * j) * cj j / 3 ^ ((l : ℤ) - 1) := by
  have h2 : (2 : ℚ) ≠ 0 := by norm_num
  have h3 : (3 : ℚ) ≠ 0 := by norm_num
  have hL : max (Dv : ℤ) (Dw - 2 * j) = Dv := by omega
  have h4 : (4 : ℚ) ^ j = 2 ^ (2 * j) := by rw [zpow_mul]; norm_num
  have he' : (2 : ℚ) ^ ((Dv : ℤ) - Dw + 2 * j) = 2 ^ Dv * 2 ^ (2 * j) / 2 ^ Dw := by
    rw [zpow_add₀ h2, zpow_sub₀ h2, zpow_natCast, zpow_natCast]
    ring
  have hk : (3 : ℚ) ^ ((k : ℤ) - l) = 3 ^ k / 3 ^ l := by
    rw [zpow_sub₀ h3, zpow_natCast, zpow_natCast]
  have hk1 : (3 : ℚ) ^ ((k : ℤ) - 1) = 3 ^ k / 3 := by
    rw [zpow_sub₀ h3, zpow_natCast, zpow_one]
  have hl1 : (3 : ℚ) ^ ((l : ℤ) - 1) = 3 ^ l / 3 := by
    rw [zpow_sub₀ h3, zpow_natCast, zpow_one]
  have hkl : (3 : ℚ) ^ ((k : ℤ) - l + 1) = 3 ^ k * 3 / 3 ^ l := by
    rw [zpow_add₀ h3, zpow_sub₀ h3, zpow_natCast, zpow_natCast, zpow_one]
    ring
  rw [hL, zpow_natCast, h4, he', hk, hk1, hl1, hkl, cj]
  have : (2 : ℚ) ^ (2 * j) ≠ 0 := zpow_ne_zero _ two_ne_zero
  field_simp
  ring

/-- Second orientation (`e < 0`): `X_w = 2^{-e} 3^{l-k} X_v - 3Z - 2^L c_j / 3^{k-1}`. -/
theorem relation_neg (Bw Bv : ℚ) (Dw Dv k l : ℕ) (j : ℤ) (he : (Dv : ℤ) - Dw + 2 * j < 0) :
    (2 : ℚ) ^ Dw * Bw / 3 ^ ((k : ℤ) - 1) =
      2 ^ (-((Dv : ℤ) - Dw + 2 * j)) * 3 ^ ((l : ℤ) - k) * (2 ^ Dv * Bv / 3 ^ ((l : ℤ) - 1)) +
        -(3 * (2 ^ max (Dv : ℤ) (Dw - 2 * j) * (Bv - 4 ^ j * Bw - cj j) / 3 ^ k)) +
        -(2 ^ max (Dv : ℤ) (Dw - 2 * j) * cj j / 3 ^ ((k : ℤ) - 1)) := by
  have h2 : (2 : ℚ) ≠ 0 := by norm_num
  have h3 : (3 : ℚ) ≠ 0 := by norm_num
  have hL : max (Dv : ℤ) (Dw - 2 * j) = Dw - 2 * j := by omega
  have h4 : (4 : ℚ) ^ j = 2 ^ (2 * j) := by rw [zpow_mul]; norm_num
  have hL' : (2 : ℚ) ^ ((Dw : ℤ) - 2 * j) = 2 ^ Dw / 2 ^ (2 * j) := by
    rw [zpow_sub₀ h2, zpow_natCast]
  have he' : (2 : ℚ) ^ (-((Dv : ℤ) - Dw + 2 * j)) = 2 ^ Dw / (2 ^ Dv * 2 ^ (2 * j)) := by
    rw [show -((Dv : ℤ) - Dw + 2 * j) = (Dw : ℤ) - (Dv + 2 * j) by ring, zpow_sub₀ h2,
      zpow_add₀ h2, zpow_natCast, zpow_natCast]
  have hlk : (3 : ℚ) ^ ((l : ℤ) - k) = 3 ^ l / 3 ^ k := by
    rw [zpow_sub₀ h3, zpow_natCast, zpow_natCast]
  have hk1 : (3 : ℚ) ^ ((k : ℤ) - 1) = 3 ^ k / 3 := by
    rw [zpow_sub₀ h3, zpow_natCast, zpow_one]
  have hl1 : (3 : ℚ) ^ ((l : ℤ) - 1) = 3 ^ l / 3 := by
    rw [zpow_sub₀ h3, zpow_natCast, zpow_one]
  rw [hL, h4, hL', he', hlk, hk1, hl1, cj]
  have : (2 : ℚ) ^ (2 * j) ≠ 0 := zpow_ne_zero _ two_ne_zero
  field_simp
  ring

end CarryShift

end CollatzBasins
