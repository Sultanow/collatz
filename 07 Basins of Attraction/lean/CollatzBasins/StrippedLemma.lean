import CollatzBasins.CarryShift
import CollatzBasins.CodeTail
import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-!
# The stripped carry lemma

Formal counterpart of Lemma 6.1 of Farrior–Sultanow, *Carry-Potential Contraction and
Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic Self-Similar
Measure*, for both orientations of the integer carry of §5.3.

`X_u = Γ_u / 3^{|u|-1}` is read through its numerators (`BinaryCode`): `iter u i` is the numerator
of `T^i X_u`. A pair of words `x = X_u`, `y = X_{u'}` satisfies
`y = 2^d 3^{q_*} x + t_* + C_*` with `q_* = |u| - |u'|`. The `d` alignment steps, which act on `y`
alone, are joint steps in which the code of `2^d x` contributes its `d` leading zeros, so a single
update rule (`run`) covers alignment and comparison; `state_align` and `state_joint` give the two
forms used in the paper.

* `one_step`: one step of `y = 3^q x + t + C` with `C` even in `ℤ[1/3]`: the bits satisfy
  `β' ≡ β + τ mod 2`, where `t = 3^{min(q,0)} τ`, and `t' ∈ 3^{min(q',0)} ℤ`;
* `run_inv`: the decomposition (6.1), the lattice and the slope `q_i` as a count of ones;
* `Stripped`: the statement of Lemma 6.1, with the relation (6.1);
* `stripped_carry_pos`, `stripped_carry_neg`: Lemma 6.1 for the two orientations, for words with
  positive exponents, `j ≠ 0` and an integral carry `Z`.

The endpoint bound is `1 + |t_m| / max(1, 3^{q_m}) ≤ 2^{2|j|+1}`, that is
`V(q_m, t_m) ≤ (2|j|+1) log 2` (`Stripped.potential_sharp`). Earlier versions of the paper had the
weaker constant `4|j|+3` (`Stripped.potential`).
-/

namespace CollatzBasins

namespace StrippedLemma

open OffsetSpacing BinaryCode CarryShift

/-! ### Even elements of `ℤ[1/3]` -/

/-- `z ∈ 2 ℤ[1/3]`. -/
def EvenThird (z : ℚ) : Prop := ∃ (n : ℤ) (s : ℕ), z = 2 * n / 3 ^ s

theorem EvenThird.add {z z' : ℚ} (h : EvenThird z) (h' : EvenThird z') : EvenThird (z + z') := by
  obtain ⟨n, s, rfl⟩ := h
  obtain ⟨n', s', rfl⟩ := h'
  refine ⟨n * 3 ^ s' + n' * 3 ^ s, s + s', ?_⟩
  push_cast
  rw [pow_add]
  field_simp

theorem EvenThird.neg {z : ℚ} (h : EvenThird z) : EvenThird (-z) := by
  obtain ⟨n, s, rfl⟩ := h
  exact ⟨-n, s, by push_cast; ring⟩

theorem EvenThird.sub {z z' : ℚ} (h : EvenThird z) (h' : EvenThird z') : EvenThird (z - z') := by
  rw [sub_eq_add_neg]
  exact h.add h'.neg

theorem EvenThird.mul_int {z : ℚ} (h : EvenThird z) (k : ℤ) : EvenThird (z * k) := by
  obtain ⟨n, s, rfl⟩ := h
  exact ⟨n * k, s, by push_cast; ring⟩

theorem EvenThird.zpow_mul {z : ℚ} (h : EvenThird z) (q : ℤ) : EvenThird (3 ^ q * z) := by
  obtain ⟨n, s, rfl⟩ := h
  obtain ⟨r, rfl | rfl⟩ := Int.eq_nat_or_neg q
  · exact ⟨3 ^ r * n, s, by rw [zpow_natCast]; push_cast; ring⟩
  · refine ⟨n, s + r, ?_⟩
    rw [zpow_neg, zpow_natCast, pow_add]
    field_simp

theorem three_pow_odd (n : ℕ) : ∃ K : ℤ, (3 : ℤ) ^ n = 2 * K + 1 :=
  Odd.pow (by decide : Odd (3 : ℤ))

theorem evenThird_zpow_sub_one (q : ℤ) : EvenThird ((3 : ℚ) ^ q - 1) := by
  obtain ⟨r, rfl | rfl⟩ := Int.eq_nat_or_neg q
  · obtain ⟨K, hK⟩ := three_pow_odd r
    have hK' : (3 : ℚ) ^ r = 2 * K + 1 := by exact_mod_cast hK
    exact ⟨K, 0, by rw [zpow_natCast, hK']; ring⟩
  · obtain ⟨K, hK⟩ := three_pow_odd r
    have hK' : (3 : ℚ) ^ r = 2 * K + 1 := by exact_mod_cast hK
    refine ⟨-K, r, ?_⟩
    have h3 : (3 : ℚ) ^ r ≠ 0 := by positivity
    rw [zpow_neg, zpow_natCast]
    field_simp
    push_cast
    linarith

/-- An integer in `2 ℤ[1/3]` is even. -/
theorem EvenThird.even {N : ℤ} (h : EvenThird (N : ℚ)) : Even N := by
  obtain ⟨n, s, hn⟩ := h
  have h3 : (3 : ℚ) ^ s ≠ 0 := by positivity
  rw [eq_div_iff h3] at hn
  have hz : N * 3 ^ s = 2 * n := by exact_mod_cast hn
  obtain ⟨K, hK⟩ := three_pow_odd s
  rw [hK] at hz
  exact ⟨n - N * K, by linarith⟩

/-! ### One step of the stripped transfer -/

theorem bit_le_one (N : ℤ) : bit N ≤ 1 := by
  unfold bit
  split_ifs <;> omega

theorem zpow_factor {n μ : ℤ} (h : μ ≤ n) :
    (3 : ℚ) ^ n = 3 ^ μ * (((3 : ℤ) ^ (n - μ).toNat : ℤ) : ℚ) := by
  have hn : ((n - μ).toNat : ℤ) = n - μ := Int.toNat_of_nonneg (by omega)
  push_cast
  rw [← zpow_natCast, hn, ← zpow_add₀ (by norm_num : (3 : ℚ) ≠ 0)]
  congr 1
  ring

/-- **One step.** Let `y = 3^q x + t + C` with `t = 3^{min(q,0)} τ`, let `a, b` be the parities
of `x, y` and let `C ∈ 2 ℤ[1/3]`. Then `b ≡ a + τ mod 2`, so the bits are those of the stripped
relation `y ≡ x + t`, and the stripped translation stays in `3^{min(q',0)} ℤ`. -/
theorem one_step {q : ℤ} {x y t C : ℚ} {τ : ℤ} {a b : ℕ} (hrel : y = 3 ^ q * x + t + C)
    (ht : t = 3 ^ min q 0 * τ) (hC : EvenThird C) (hx : EvenThird (x - a))
    (hy : EvenThird (y - b)) :
    Even ((a : ℤ) + τ - b) ∧ ∃ τ' : ℤ, tNext q t a b = 3 ^ min (q + b - a) 0 * τ' := by
  have hqx : EvenThird (((3 : ℚ) ^ q - 1) * x) := by
    have h1 := (evenThird_zpow_sub_one q).mul_int a
    have h2 := (hx.zpow_mul q).sub hx
    have h3 := h1.add h2
    convert h3 using 1
    push_cast
    ring
  have hτ := (evenThird_zpow_sub_one (min q 0)).mul_int τ
  have hpar : Even ((a : ℤ) + τ - b) := by
    apply EvenThird.even
    have h := (((hy.sub hx).sub hqx).sub hτ).sub hC
    convert h using 1
    push_cast
    rw [hrel, ht]
    ring
  refine ⟨hpar, ?_⟩
  set μ := min (q + b - a) 0 with hμ
  have e1 := zpow_factor (n := q + b) (μ := μ) (by omega)
  have e2 := zpow_factor (n := b + min q 0) (μ := μ) (by omega)
  have e3 := zpow_factor (n := b) (μ := μ) (by omega)
  obtain ⟨K₁, h₁⟩ := three_pow_odd (q + b - μ).toNat
  obtain ⟨K₂, h₂⟩ := three_pow_odd (b + min q 0 - μ).toNat
  obtain ⟨K₃, h₃⟩ := three_pow_odd ((b : ℤ) - μ).toNat
  rw [h₁] at e1
  rw [h₂] at e2
  rw [h₃] at e3
  obtain ⟨r, hr⟩ := hpar
  have hr' : (a : ℚ) + τ - b = r + r := by exact_mod_cast hr
  refine ⟨K₁ * a + K₂ * τ - K₃ * b + r, ?_⟩
  have e2' : (3 : ℚ) ^ b * t = 3 ^ ((b : ℤ) + min q 0) * τ := by
    rw [ht, zpow_add₀ (by norm_num : (3 : ℚ) ≠ 0), zpow_natCast]
    ring
  rw [zpow_natCast] at e3
  rw [tNext, e2', e1, e2, e3]
  push_cast
  linear_combination (3 : ℚ) ^ μ / 2 * hr'

/-! ### The run of the stripped transfer along two codes -/

/-- The states `(q_i, t_i)` of the stripped transfer along the codes of `M / 3^a` and
`N / 3^{a'}`. -/
noncomputable def run (a a' : ℕ) (M N : ℤ) (s₀ : ℤ × ℚ) : ℕ → ℤ × ℚ
  | 0 => s₀
  | i + 1 =>
    ((run a a' M N s₀ i).1 + bit ((step a')^[i] N) - bit ((step a)^[i] M),
      tNext (run a a' M N s₀ i).1 (run a a' M N s₀ i).2 (bit ((step a)^[i] M))
        (bit ((step a')^[i] N)))

/-- The number of ones among the first `i` bits. -/
def ones (a : ℕ) (N : ℤ) (i : ℕ) : ℕ := (code a i N).count 1

theorem ones_succ (a : ℕ) (N : ℤ) (i : ℕ) :
    ones a N (i + 1) = ones a N i + bit ((step a)^[i] N) := by
  rw [ones, code_add, List.count_append, ← ones]
  congr 1
  simp only [code]
  have h := bit_le_one ((step a)^[i] N)
  interval_cases h' : bit ((step a)^[i] N) <;> simp

theorem ones_add (a : ℕ) (N : ℤ) (i j : ℕ) :
    ones a N (i + j) = ones a N i + ones a ((step a)^[i] N) j := by
  simp only [ones, code_add, List.count_append]

theorem evenThird_step (a : ℕ) (N : ℤ) : EvenThird ((N : ℚ) / 3 ^ a - bit N) := by
  obtain ⟨⟨K, hK⟩, -⟩ := step_spec a N
  exact ⟨K, a, hK⟩

theorem step_eq_bitStep (a : ℕ) (N : ℤ) :
    ((step a N : ℤ) : ℚ) / 3 ^ a = CarryShift.bitStep ((N : ℚ) / 3 ^ a) (bit N) :=
  (step_spec a N).2

theorem evenThird_shift {c : ℤ} {l r s : ℕ} (hr : 1 ≤ r) :
    EvenThird ((2 : ℚ) ^ r * c / 3 ^ l * 3 ^ s) := by
  obtain ⟨r', rfl⟩ : ∃ r', r = r' + 1 := ⟨r - 1, by omega⟩
  exact ⟨2 ^ r' * c * 3 ^ s, l, by push_cast; ring⟩

/-- **The decomposition (6.1) along the run.** If `y = 3^{q₀} x + t₀ + 2^n c / 3^l`, then for
`i ≤ n` the slope is `q₀` plus the ones read from `y` minus those read from `x`, the iterates
satisfy `y_i = 3^{q_i} x_i + t_i + C_i` with `C_i = 2^{n-i} c 3^{s_i} / 3^l`, where `s_i` counts
the ones read from `y`, and `t_i ∈ 3^{min(q_i,0)} ℤ`. -/
theorem run_inv {a a' n l : ℕ} {M N c : ℤ} {q₀ : ℤ} {t₀ : ℚ}
    (hrel : (N : ℚ) / 3 ^ a' = 3 ^ q₀ * ((M : ℚ) / 3 ^ a) + t₀ + 2 ^ n * c / 3 ^ l)
    (ht₀ : ∃ τ : ℤ, t₀ = 3 ^ min q₀ 0 * τ) :
    ∀ i ≤ n, (run a a' M N (q₀, t₀) i).1 = q₀ + ones a' N i - ones a M i ∧
      (((step a')^[i] N : ℤ) : ℚ) / 3 ^ a' =
        3 ^ (run a a' M N (q₀, t₀) i).1 * ((((step a)^[i] M : ℤ) : ℚ) / 3 ^ a) +
          (run a a' M N (q₀, t₀) i).2 + 2 ^ (n - i) * c / 3 ^ l * 3 ^ ones a' N i ∧
      ∃ τ : ℤ, (run a a' M N (q₀, t₀) i).2 = 3 ^ min (run a a' M N (q₀, t₀) i).1 0 * τ := by
  intro i
  induction i with
  | zero =>
    intro _
    refine ⟨by simp [run, ones, code], ?_, ht₀⟩
    simpa [run, ones, code] using hrel
  | succ i ih =>
    intro hi
    obtain ⟨h1, h2, τ, h3⟩ := ih (by omega)
    set s := run a a' M N (q₀, t₀) i with hs
    set M' := (step a)^[i] M with hM'
    set N' := (step a')^[i] N with hN'
    have hstep := one_step h2 h3 (evenThird_shift (by omega)) (evenThird_step a M')
      (evenThird_step a' N')
    have hrun : run a a' M N (q₀, t₀) (i + 1) =
        (s.1 + bit N' - bit M', tNext s.1 s.2 (bit M') (bit N')) := rfl
    rw [hrun, Function.iterate_succ_apply', Function.iterate_succ_apply', ← hM', ← hN',
      ones_succ, ones_succ, ← hM', ← hN']
    refine ⟨?_, ?_, hstep.2⟩
    · simp only
      rw [h1]
      push_cast
      ring
    · simp only
      rw [step_eq_bitStep, step_eq_bitStep, h2, shift_step]
      congr 1
      rw [show n - i = (n - (i + 1)) + 1 by omega, pow_succ, pow_add]
      ring

/-- The parity decision of the run: before the endpoint the bits of `x_i` and `y_i` differ
exactly when the integer `τ` with `t_i = 3^{min(q_i,0)} τ` is odd. -/
theorem run_parity {a a' n l : ℕ} {M N c : ℤ} {q₀ : ℤ} {t₀ : ℚ}
    (hrel : (N : ℚ) / 3 ^ a' = 3 ^ q₀ * ((M : ℚ) / 3 ^ a) + t₀ + 2 ^ n * c / 3 ^ l)
    (ht₀ : ∃ τ : ℤ, t₀ = 3 ^ min q₀ 0 * τ) {i : ℕ} (hi : i < n) {τ : ℤ}
    (hτ : (run a a' M N (q₀, t₀) i).2 = 3 ^ min (run a a' M N (q₀, t₀) i).1 0 * τ) :
    bit ((step a)^[i] M) ≠ bit ((step a')^[i] N) ↔ Odd τ := by
  obtain ⟨-, h2, -⟩ := run_inv hrel ht₀ i hi.le
  obtain ⟨⟨r, hr⟩, -⟩ := one_step h2 hτ (evenThird_shift (by omega)) (evenThird_step a _)
    (evenThird_step a' _)
  have hb := bit_le_one ((step a)^[i] M)
  have hb' := bit_le_one ((step a')^[i] N)
  rw [Int.odd_iff]
  omega

/-- The state `(0, 0)` is absorbing up to the endpoint. -/
theorem run_absorbing {a a' n l : ℕ} {M N c : ℤ} {q₀ : ℤ} {t₀ : ℚ}
    (hrel : (N : ℚ) / 3 ^ a' = 3 ^ q₀ * ((M : ℚ) / 3 ^ a) + t₀ + 2 ^ n * c / 3 ^ l)
    (ht₀ : ∃ τ : ℤ, t₀ = 3 ^ min q₀ 0 * τ) {i : ℕ}
    (h0 : run a a' M N (q₀, t₀) i = (0, 0)) :
    ∀ k, i + k ≤ n → run a a' M N (q₀, t₀) (i + k) = (0, 0) := by
  intro k
  induction k with
  | zero => intro _; exact h0
  | succ k ih =>
    intro hk
    have hz := ih (by omega)
    have hbits : bit ((step a)^[i + k] M) = bit ((step a')^[i + k] N) := by
      by_contra hne
      have := (run_parity hrel ht₀ (i := i + k) (by omega) (τ := 0) (by rw [hz]; simp)).mp hne
      exact absurd this (by decide)
    rw [← add_assoc, run, hz, hbits]
    refine Prod.ext (by simp) ?_
    simp [tNext]

/-- If the rest of a code has no ones and ends in `0`, the number itself is `0`. -/
theorem eq_zero_of_no_ones (a L : ℕ) (N : ℤ) (h1 : ones a N L = 0) (h0 : (step a)^[L] N = 0) :
    N = 0 := by
  induction L generalizing N with
  | zero => simpa using h0
  | succ L ih =>
    rw [Nat.add_comm, ones_add] at h1
    have hb : bit N = 0 := by
      have h := ones_succ a N 0
      simp only [Function.iterate_zero_apply, Nat.zero_add] at h
      have h00 : ones a N 0 = 0 := by simp [ones, code]
      omega
    rw [Function.iterate_succ_apply] at h0
    have hs : step a N = 0 := ih _ (by simpa using (by omega : ones a ((step a)^[1] N) L = 0)) h0
    have he : N % 2 = 0 := by
      by_contra hne
      simp [bit, hne] at hb
    simp only [step, he, ↓reduceIte] at hs
    omega

/-! ### Lemma 6.1 -/

/-- The numerator of `T^i X_u` over `3^{|u|-1}`. -/
def iter (u : List ℕ) (i : ℕ) : ℤ := (step (u.length - 1))^[i] (numer u : ℤ)

/-- The state of the stripped transfer for `x = X_u`, `y = X_{u'}` after `i` output bits, started
at slope `q_* = |u| - |u'|` and translation `t_*`; the first `d` steps are the alignment. -/
noncomputable def state (u u' : List ℕ) (d : ℕ) (t₀ : ℚ) (i : ℕ) : ℤ × ℚ :=
  run (u.length - 1) (u'.length - 1) (2 ^ d * (numer u : ℤ)) (numer u' : ℤ)
    ((u.length : ℤ) - u'.length, t₀) i

theorem iterate_shifted (a d i : ℕ) (N : ℤ) : (step a)^[d + i] (2 ^ d * N) = (step a)^[i] N := by
  rw [add_comm, Function.iterate_add_apply, (code_two_pow a d N).2]

/-- During the alignment only `y` moves: `q ↦ q + β'`, `t ↦ 3^{β'} (t - β') / 2`. -/
theorem state_align (u u' : List ℕ) (d : ℕ) (t₀ : ℚ) {i : ℕ} (hi : i < d) :
    state u u' d t₀ (i + 1) =
      ((state u u' d t₀ i).1 + bit (iter u' i),
        3 ^ bit (iter u' i) * ((state u u' d t₀ i).2 - bit (iter u' i)) / 2) := by
  have h0 : bit ((step (u.length - 1))^[i] (2 ^ d * (numer u : ℤ))) = 0 := by
    obtain ⟨r, rfl⟩ : ∃ r, d = i + (r + 1) := ⟨d - i - 1, by omega⟩
    have h2 : (2 : ℤ) ^ (i + (r + 1)) * (numer u : ℤ) = 2 ^ i * (2 * (2 ^ r * numer u)) := by ring
    rw [h2, (code_two_pow _ i _).2]
    simp [bit]
  rw [state, run, h0]
  refine Prod.ext (by simp [state, iter]) ?_
  simp only [tNext, state, iter, Nat.cast_zero, mul_zero, zero_add]
  ring

/-- After the alignment the update is (6.2): `q ↦ q + β' - β` and
`t ↦ (3^{q+β'} β + 3^{β'} t - 3^{β'} β') / 2`. -/
theorem state_joint (u u' : List ℕ) (d : ℕ) (t₀ : ℚ) (i : ℕ) :
    state u u' d t₀ (d + i + 1) =
      ((state u u' d t₀ (d + i)).1 + bit (iter u' (d + i)) - bit (iter u i),
        tNext (state u u' d t₀ (d + i)).1 (state u u' d t₀ (d + i)).2 (bit (iter u i))
          (bit (iter u' (d + i)))) := by
  rw [state, run, iterate_shifted]
  rfl

/-- **Lemma 6.1**, for `x = X_u` and `y = X_{u'}` with `d` alignment steps, `m` joint steps and
`J = |j|`. -/
structure Stripped (u u' : List ℕ) (d m J : ℕ) (t₀ : ℚ) : Prop where
  /-- The decomposition (6.1), with a shift `C_i = 2^{m-i} C_i'`, `C_i'` a nonzero integer over a
  power of `3`. -/
  relation : ∃ c : ℤ, c ≠ 0 ∧ ∀ i ≤ m,
    ((iter u' (d + i) : ℤ) : ℚ) / 3 ^ (u'.length - 1) =
      3 ^ (state u u' d t₀ (d + i)).1 * (((iter u i : ℤ) : ℚ) / 3 ^ (u.length - 1)) +
        (state u u' d t₀ (d + i)).2 +
        2 ^ (m - i) * c / 3 ^ u'.length * 3 ^ ones (u'.length - 1) (numer u') (d + i)
  /-- (1), lattice: `t_i ∈ 3^{min(q_i,0)} ℤ`. -/
  lattice : ∀ i ≤ m, ∃ τ : ℤ,
    (state u u' d t₀ (d + i)).2 = 3 ^ min (state u u' d t₀ (d + i)).1 0 * τ
  /-- (1), the absorbing state is never reached. -/
  ne_zero : ∀ i ≤ m, state u u' d t₀ (d + i) ≠ (0, 0)
  /-- (2): for `i < m` the bits differ exactly when the stripped translation is odd. -/
  parity : ∀ i < m, ∀ τ : ℤ,
    (state u u' d t₀ (d + i)).2 = 3 ^ min (state u u' d t₀ (d + i)).1 0 * τ →
      (bit (iter u i) ≠ bit (iter u' (d + i)) ↔ Odd τ)
  /-- (3): `1 + |t_m| / max(1, 3^{q_m}) ≤ 2^{2|j|+1}`. -/
  endpoint : 1 + |(state u u' d t₀ (d + m)).2| / max 1 (3 ^ (state u u' d t₀ (d + m)).1) ≤
    2 ^ (2 * J + 1)

/-- The endpoint estimate: one of the two iterates vanishes and the other is at most
`4^J - 1`, as is the shift. -/
theorem endpoint_sharp {q : ℤ} {x y t C : ℚ} {J : ℕ} (hrel : y = 3 ^ q * x + t + C)
    (hx0 : 0 ≤ x) (hx : x ≤ 2 ^ (2 * J) - 1) (hy0 : 0 ≤ y) (hy : y ≤ 2 ^ (2 * J) - 1)
    (hC : |C| ≤ 2 ^ (2 * J) - 1) (hxy : x = 0 ∨ y = 0) :
    1 + |t| / max 1 (3 ^ q) ≤ 2 ^ (2 * J + 1) := by
  set R : ℚ := 2 ^ (2 * J) - 1 with hR
  set P : ℚ := max 1 (3 ^ q) with hP
  have hP1 : 1 ≤ P := le_max_left _ _
  have hPq : (3 : ℚ) ^ q ≤ P := le_max_right _ _
  have hq0 : (0 : ℚ) < 3 ^ q := zpow_pos (by norm_num) q
  have hR0 : 0 ≤ R := le_trans (abs_nonneg _) hC
  have hC1 := (abs_le.mp hC).1
  have hC2 := (abs_le.mp hC).2
  have hRP : R ≤ R * P := le_mul_of_one_le_right hR0 hP1
  have hqx : 3 ^ q * x ≤ R * P := by
    calc (3 : ℚ) ^ q * x ≤ P * R := mul_le_mul hPq hx hx0 (by linarith)
      _ = R * P := mul_comm _ _
  have hqx0 : 0 ≤ 3 ^ q * x := mul_nonneg hq0.le hx0
  have ht : |t| ≤ 2 * R * P := by
    have htt : t = y - 3 ^ q * x - C := by linarith
    rw [abs_le]
    rcases hxy with h | h
    · rw [h, mul_zero] at htt
      constructor <;> linarith
    · rw [h] at htt
      constructor <;> linarith
  have hdiv : |t| / P ≤ 2 * R := by
    rw [div_le_iff₀ (by linarith)]
    exact ht
  have hpow : (2 : ℚ) ^ (2 * J + 1) = 2 * R + 2 := by rw [hR, pow_succ]; ring
  linarith

/-- The common proof of the two orientations. -/
theorem stripped_core {u u' : List ℕ} (hu : u ≠ []) (hu' : u' ≠ []) (pu : ∀ a ∈ u, 1 ≤ a)
    (pu' : ∀ a ∈ u', 1 ≤ a) {d m J : ℕ} {t₀ : ℚ} {c : ℤ} (hc : c ≠ 0)
    (hcJ : |(c : ℚ)| ≤ 2 ^ (2 * J) - 1)
    (ht₀ : ∃ τ : ℤ, t₀ = 3 ^ min ((u.length : ℤ) - u'.length) 0 * τ)
    (hrel : (numer u' : ℚ) / 3 ^ (u'.length - 1) =
      2 ^ d * 3 ^ ((u.length : ℤ) - u'.length) * ((numer u : ℚ) / 3 ^ (u.length - 1)) + t₀ +
        2 ^ (d + m) * c / 3 ^ u'.length)
    (hm : m ≤ u.sum) (hm' : d + m ≤ u'.sum) (hend : m = u.sum ∨ d + m = u'.sum)
    (hJ : u.sum ≤ m + 2 * J) (hJ' : u'.sum ≤ d + m + 2 * J) :
    Stripped u u' d m J t₀ := by
  -- the relation in numerators over `2^d x`
  have hrel' : (((numer u' : ℤ)) : ℚ) / 3 ^ (u'.length - 1) =
      3 ^ ((u.length : ℤ) - u'.length) *
        (((2 ^ d * (numer u : ℤ) : ℤ) : ℚ) / 3 ^ (u.length - 1)) + t₀ +
        2 ^ (d + m) * c / 3 ^ u'.length := by
    push_cast
    rw [hrel]
    ring
  obtain ⟨hcodex, hzx⟩ := code_numer u hu pu
  obtain ⟨hcodey, hzy⟩ := code_numer u' hu' pu'
  have hinv := run_inv hrel' ht₀
  have hx (i : ℕ) : (step (u.length - 1))^[d + i] (2 ^ d * (numer u : ℤ)) = iter u i :=
    iterate_shifted _ d i _
  -- counts of ones
  have honesx : ones (u.length - 1) (2 ^ d * (numer u : ℤ)) (d + m) +
      ones (u.length - 1) (iter u m) (u.sum - m) = u.length := by
    rw [← hx m, ← ones_add, show d + m + (u.sum - m) = d + u.sum by omega, ones_add,
      (code_two_pow _ d _).2]
    simp only [ones, (code_two_pow (u.length - 1) d (numer u : ℤ)).1, hcodex, count_one_wordCode]
    simp [List.count_replicate]
  have honesy : ones (u'.length - 1) (numer u' : ℤ) (d + m) +
      ones (u'.length - 1) (iter u' (d + m)) (u'.sum - (d + m)) = u'.length := by
    rw [iter, ← ones_add, show d + m + (u'.sum - (d + m)) = u'.sum by omega]
    simp only [ones, hcodey, count_one_wordCode]
  have hzx' : (step (u.length - 1))^[u.sum - m] (iter u m) = 0 := by
    rw [iter, ← Function.iterate_add_apply, show u.sum - m + m = u.sum by omega, hzx]
  have hzy' : (step (u'.length - 1))^[u'.sum - (d + m)] (iter u' (d + m)) = 0 := by
    rw [iter, ← Function.iterate_add_apply,
      show u'.sum - (d + m) + (d + m) = u'.sum by omega, hzy]
  obtain ⟨hq, hy, -⟩ := hinv (d + m) le_rfl
  rw [hx m, Nat.sub_self, pow_zero, one_mul] at hy
  -- one of the two iterates vanishes at the endpoint
  have hxy : iter u m = 0 ∨ iter u' (d + m) = 0 := by
    rcases hend with h | h
    · left; rw [h, Nat.sub_self] at hzx'; rw [h]; simpa using hzx'
    · right; rw [h, Nat.sub_self] at hzy'; rw [h]; simpa using hzy'
  -- the shift at the endpoint does not vanish
  have hC0 : (c : ℚ) / 3 ^ u'.length * 3 ^ ones (u'.length - 1) (numer u' : ℤ) (d + m) ≠ 0 := by
    have : (c : ℚ) ≠ 0 := by exact_mod_cast hc
    positivity
  have hend0 : state u u' d t₀ (d + m) ≠ (0, 0) := by
    intro h0
    rw [state] at h0
    rw [h0] at hq hy
    simp only at hq hy
    have hsum : ones (u.length - 1) (iter u m) (u.sum - m) =
        ones (u'.length - 1) (iter u' (d + m)) (u'.sum - (d + m)) := by omega
    have hone : ones (u.length - 1) (iter u m) (u.sum - m) = 0 := by
      rcases hend with h | h
      · rw [h, Nat.sub_self]; simp [ones, code]
      · rw [hsum, h, Nat.sub_self]; simp [ones, code]
    have hx0 := eq_zero_of_no_ones _ _ _ hone hzx'
    have hy0 := eq_zero_of_no_ones _ _ _ (hsum ▸ hone) hzy'
    rw [iter] at hy0
    rw [hx0, hy0] at hy
    apply hC0
    simpa using hy.symm
  refine ⟨⟨c, hc, ?_⟩, ?_, ?_, ?_, ?_⟩
  · intro i hi
    obtain ⟨-, h2, -⟩ := hinv (d + i) (by omega)
    rw [hx i, show d + m - (d + i) = m - i by omega] at h2
    exact h2
  · intro i hi
    exact (hinv (d + i) (by omega)).2.2
  · intro i hi h0
    apply hend0
    have := run_absorbing hrel' ht₀ h0 (m - i) (by omega)
    rwa [show d + i + (m - i) = d + m by omega] at this
  · intro i hi τ hτ
    have := run_parity hrel' ht₀ (i := d + i) (by omega) hτ
    rwa [hx i] at this
  · have hzx2 : (step (u.length - 1))^[2 * J] (iter u m) = 0 := by
      rw [show 2 * J = (2 * J - (u.sum - m)) + (u.sum - m) by omega, Function.iterate_add_apply,
        hzx', iterate_step_zero]
    have hzy2 : (step (u'.length - 1))^[2 * J] (iter u' (d + m)) = 0 := by
      rw [show 2 * J = (2 * J - (u'.sum - (d + m))) + (u'.sum - (d + m)) by omega,
        Function.iterate_add_apply, hzy', iterate_step_zero]
    obtain ⟨hx0, hx1⟩ := CodeTail.iterate_mem_Icc _ _ _ hzx2
    obtain ⟨hy0, hy1⟩ := CodeTail.iterate_mem_Icc _ _ _ hzy2
    refine endpoint_sharp hy hx0 hx1 hy0 hy1 ?_ ?_
    · have hs : ones (u'.length - 1) (numer u' : ℤ) (d + m) ≤ u'.length := by omega
      have h3 : (3 : ℚ) ^ ones (u'.length - 1) (numer u' : ℤ) (d + m) ≤ 3 ^ u'.length :=
        pow_le_pow_right₀ (by norm_num) hs
      have h3pos : (0 : ℚ) < 3 ^ u'.length := by positivity
      rw [abs_mul, abs_div, abs_of_pos h3pos, abs_of_pos (by positivity :
        (0 : ℚ) < 3 ^ ones (u'.length - 1) (numer u' : ℤ) (d + m)), div_mul_eq_mul_div,
        div_le_iff₀ h3pos]
      exact mul_le_mul hcJ h3 (by positivity) (le_trans (abs_nonneg _) hcJ)
    · rcases hxy with h | h
      · left; rw [h]; simp
      · right
        rw [iter] at h
        rw [h]
        simp

/-! ### The two orientations of the integer carry -/

/-- `2^L c_j / 3^{n-1} = 2^{L - 2 max(0,-j)} c / 3^n` with an integer `c = ±(4^{|j|} - 1) ≠ 0`. -/
theorem shift_form {j : ℤ} (hj : j ≠ 0) : ∃ c : ℤ, c ≠ 0 ∧
    |(c : ℚ)| ≤ 2 ^ (2 * j.natAbs) - 1 ∧ ∀ (L : ℤ) (r n : ℕ), L = r + 2 * max 0 (-j) →
      (2 : ℚ) ^ L * cj j / 3 ^ ((n : ℤ) - 1) = 2 ^ r * c / 3 ^ n := by
  have h3 : (3 : ℚ) ≠ 0 := by norm_num
  have h2 : (2 : ℚ) ≠ 0 := by norm_num
  have hn1 (n : ℕ) : (3 : ℚ) ^ ((n : ℤ) - 1) = 3 ^ n / 3 := by
    rw [zpow_sub₀ h3, zpow_natCast, zpow_one]
  obtain ⟨n, rfl | rfl⟩ := Int.eq_nat_or_neg j
  · have hn : 1 ≤ n := by omega
    have h4 := four_pow_sub_one_ne hn
    have h1 : (1 : ℚ) ≤ 4 ^ n := one_le_pow₀ (by norm_num)
    have hcast : (((4 : ℤ) ^ n - 1 : ℤ) : ℚ) = 4 ^ n - 1 := by push_cast; ring
    refine ⟨4 ^ n - 1, fun h => h4 (by rw [← hcast, h]; simp), ?_, ?_⟩
    · rw [hcast, abs_of_nonneg (by linarith), Int.natAbs_natCast, pow_mul]
      norm_num
    · intro L r k hL
      have hL' : L = r := by omega
      rw [hL', zpow_natCast, cj_natCast, hn1, hcast]
      field_simp
  · have hn : 1 ≤ n := by omega
    have h4 := four_pow_sub_one_ne hn
    have h1 : (1 : ℚ) ≤ 4 ^ n := one_le_pow₀ (by norm_num)
    have hcast : ((-((4 : ℤ) ^ n - 1) : ℤ) : ℚ) = -(4 ^ n - 1) := by push_cast; ring
    refine ⟨-(4 ^ n - 1), fun h => h4 (by
      have := congrArg (Int.cast : ℤ → ℚ) h
      rw [hcast] at this
      push_cast at this
      linarith), ?_, ?_⟩
    · rw [hcast, abs_neg, abs_of_nonneg (by linarith), Int.natAbs_neg, Int.natAbs_natCast,
        pow_mul]
      norm_num
    · intro L r k hL
      have hL' : L = ((r + 2 * n : ℕ) : ℤ) := by push_cast; omega
      have h22 : (2 : ℚ) ^ (r + 2 * n) = 2 ^ r * 4 ^ n := by
        rw [pow_add, pow_mul]
        norm_num
      have h40 : (4 : ℚ) ^ n ≠ 0 := by positivity
      rw [hL', zpow_natCast, h22, cj_neg_natCast, hn1, hcast]
      field_simp

theorem zpow_length {u : List ℕ} (hu : u ≠ []) :
    (3 : ℚ) ^ ((u.length : ℤ) - 1) = 3 ^ (u.length - 1) := by
  have := List.length_pos_of_ne_nil hu
  rw [← zpow_natCast]
  congr 1
  omega

theorem two_pow_mul_offset (u : List ℕ) : (2 : ℚ) ^ u.sum * offset u = numer u := by
  rw [offset_eq]
  field_simp

/-- **Lemma 6.1, first orientation** (`e = D_v - D_w + 2j ≥ 0`, `x = X_w`, `y = X_v`, `d = e`,
`t_* = Z 3^{k-l+1}`): `m = min(D_x, D_y - d)` joint steps. -/
theorem stripped_carry_pos {w v : List ℕ} (hw : w ≠ []) (hv : v ≠ []) (pw : ∀ a ∈ w, 1 ≤ a)
    (pv : ∀ a ∈ v, 1 ≤ a) {j : ℤ} (hj : j ≠ 0) {d m : ℕ}
    (hd : (d : ℤ) = (v.sum : ℤ) - w.sum + 2 * j) (hm : (m : ℤ) = min (w.sum : ℤ) (v.sum - d))
    {Z : ℤ} (hZ : (2 : ℚ) ^ max (v.sum : ℤ) (w.sum - 2 * j) *
      (offset v - 4 ^ j * offset w - cj j) / 3 ^ w.length = Z) :
    Stripped w v d m j.natAbs (Z * 3 ^ ((w.length : ℤ) - v.length + 1)) := by
  obtain ⟨c, hc, hcJ, hform⟩ := shift_form hj
  refine stripped_core hw hv pw pv hc hcJ ?_ ?_ (by omega) (by omega) (by omega) (by omega)
    (by omega)
  · rcases le_total ((w.length : ℤ) - v.length) 0 with h | h
    · refine ⟨3 * Z, ?_⟩
      rw [min_eq_left h, zpow_add₀ (by norm_num : (3 : ℚ) ≠ 0), zpow_one]
      push_cast
      ring
    · refine ⟨Z * 3 ^ ((w.length : ℤ) - v.length + 1).toNat, ?_⟩
      have hn : (((w.length : ℤ) - v.length + 1).toNat : ℤ) = (w.length : ℤ) - v.length + 1 :=
        Int.toNat_of_nonneg (by omega)
      rw [min_eq_right h, zpow_zero, one_mul]
      push_cast
      rw [← zpow_natCast, hn]
  · have hr := relation_pos (offset w) (offset v) w.sum v.sum w.length v.length j (by omega)
    rw [hZ, hform _ (d + m) v.length (by omega), two_pow_mul_offset,
      two_pow_mul_offset, zpow_length hw, zpow_length hv, ← hd, zpow_natCast] at hr
    exact hr

/-- **Lemma 6.1, second orientation** (`e = D_v - D_w + 2j < 0`, `x = X_v`, `y = X_w`, `d = -e`,
`t_* = -3Z`): `m = min(D_x, D_y - d)` joint steps. -/
theorem stripped_carry_neg {w v : List ℕ} (hw : w ≠ []) (hv : v ≠ []) (pw : ∀ a ∈ w, 1 ≤ a)
    (pv : ∀ a ∈ v, 1 ≤ a) {j : ℤ} (hj : j ≠ 0) {d m : ℕ}
    (he : (v.sum : ℤ) - w.sum + 2 * j < 0) (hd : (d : ℤ) = -((v.sum : ℤ) - w.sum + 2 * j))
    (hm : (m : ℤ) = min (v.sum : ℤ) (w.sum - d))
    {Z : ℤ} (hZ : (2 : ℚ) ^ max (v.sum : ℤ) (w.sum - 2 * j) *
      (offset v - 4 ^ j * offset w - cj j) / 3 ^ w.length = Z) :
    Stripped v w d m j.natAbs (-(3 * Z)) := by
  obtain ⟨c, hc, hcJ, hform⟩ := shift_form hj
  refine stripped_core hv hw pv pw (c := -c) (neg_ne_zero.mpr hc) (by push_cast; rwa [abs_neg])
    ?_ ?_ (by omega) (by omega) (by omega) (by omega) (by omega)
  · refine ⟨-(3 * Z) * 3 ^ (-min ((v.length : ℤ) - w.length) 0).toNat, ?_⟩
    have hn : ((-min ((v.length : ℤ) - w.length) 0).toNat : ℤ) =
        -min ((v.length : ℤ) - w.length) 0 := Int.toNat_of_nonneg (by omega)
    have h3 : (3 : ℚ) ^ min ((v.length : ℤ) - w.length) 0 ≠ 0 := zpow_ne_zero _ (by norm_num)
    push_cast
    rw [← zpow_natCast, hn, zpow_neg]
    field_simp
  · have hr := relation_neg (offset w) (offset v) w.sum v.sum w.length v.length j he
    rw [hZ, hform _ (d + m) w.length (by omega), two_pow_mul_offset,
      two_pow_mul_offset, zpow_length hw, zpow_length hv, ← hd, zpow_natCast] at hr
    rw [hr]
    push_cast
    ring

/-! ### The carry potential -/

/-- **Lemma 6.1(3)** in terms of `V(q,t) = log(1 + |t| / max(1, 3^q))`:
`V(q_m, t_m) ≤ (2|j| + 1) log 2`. -/
theorem Stripped.potential_sharp {u u' : List ℕ} {d m J : ℕ} {t₀ : ℚ}
    (h : Stripped u u' d m J t₀) :
    Real.log (1 + |((state u u' d t₀ (d + m)).2 : ℝ)| /
      max 1 ((3 : ℝ) ^ (state u u' d t₀ (d + m)).1)) ≤ (2 * J + 1) * Real.log 2 := by
  have h1 : 1 + |((state u u' d t₀ (d + m)).2 : ℝ)| /
      max 1 ((3 : ℝ) ^ (state u u' d t₀ (d + m)).1) ≤ 2 ^ (2 * J + 1) := by
    have h2 := (Rat.cast_le (K := ℝ)).mpr h.endpoint
    push_cast [Rat.cast_max, Rat.cast_abs] at h2
    exact h2
  have h0 : 0 < 1 + |((state u u' d t₀ (d + m)).2 : ℝ)| /
      max 1 ((3 : ℝ) ^ (state u u' d t₀ (d + m)).1) := by positivity
  calc _ ≤ Real.log (2 ^ (2 * J + 1)) := Real.log_le_log h0 h1
    _ = (2 * J + 1) * Real.log 2 := by rw [Real.log_pow]; push_cast; ring

/-- The weaker bound of earlier versions of the paper: `V(q_m, t_m) ≤ (4|j| + 3) log 2`. -/
theorem Stripped.potential {u u' : List ℕ} {d m J : ℕ} {t₀ : ℚ} (h : Stripped u u' d m J t₀) :
    Real.log (1 + |((state u u' d t₀ (d + m)).2 : ℝ)| /
      max 1 ((3 : ℝ) ^ (state u u' d t₀ (d + m)).1)) ≤ (4 * J + 3) * Real.log 2 := by
  refine h.potential_sharp.trans ?_
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hJ : (0 : ℝ) ≤ J := Nat.cast_nonneg J
  exact mul_le_mul_of_nonneg_right (by linarith) hl.le

end StrippedLemma

end CollatzBasins
