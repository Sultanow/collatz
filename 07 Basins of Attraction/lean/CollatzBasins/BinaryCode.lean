import CollatzBasins.OffsetSpacing
import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Data.List.TakeWhile

/-!
# The exact reverse binary coding

Formal counterpart of Lemma 5.1 of Farrior–Sultanow, *Carry-Potential Contraction and
Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic Self-Similar
Measure*.

For a word `w = (a₁, …, a_k)` of total `D` the paper puts `X_w = Γ_w / 3^{k-1} ∈ ℤ₂ˣ` and
reads the code of `X_w` under `T(x) = 3^β (x - β)/2`, `β = x mod 2`. On numbers
`x = N / 3^m` with a fixed odd denominator the map acts on the numerator,
`T(N / 3^m) = step m N / 3^m` with `step m N = N/2` for even `N` and
`step m N = 3 (N - 3^m)/2` for odd `N`, and the parity of `x` in `ℤ₂` is the parity of `N`
(`step_spec`). The code of `N / 3^m` is therefore the list of parities along the iterates of
`step m` (`code`).

Formalized here, for words with exponents `aᵢ ≥ 1`:

* `step_spec`: the identification just described, as an identity in `ℚ`;
* `code_numer`: the first `D` bits of the code of `X_w` are
  `1 0^{a_k - 1} 1 0^{a_{k-1} - 1} ⋯ 1 0^{a₁ - 1}` (`wordCode w`), and the `D`-th iterate is
  `0`, so all later bits vanish (`code_zero`);
* `weight_wordCode`: the product of the bit weights `p₁ = 3/4`, `p₀ = 1/4` along these bits is
  `3^k 4^{-D} = P_*(w)`;
* `decode_wordCode`, `wordCode_injective`, `wordCode_decode`: at fixed `D` the coding is a
  bijection between compositions of `D` and `0/1` strings of length `D` beginning with `1`.
-/

namespace CollatzBasins

namespace BinaryCode

open OffsetSpacing

/-! ### The reverse map on numerators -/

/-- The parity bit of an integer. -/
def bit (N : ℤ) : ℕ := if N % 2 = 0 then 0 else 1

/-- The map `T` on numerators over the fixed denominator `3^m`. -/
def step (m : ℕ) (N : ℤ) : ℤ := if N % 2 = 0 then N / 2 else 3 * (N - 3 ^ m) / 2

theorem odd_three_pow (m : ℕ) : (3 : ℤ) ^ m % 2 = 1 := by
  have : Odd ((3 : ℤ) ^ m) := Odd.pow (by decide)
  exact Int.odd_iff.mp this

/-- **The map `T` on `x = N / 3^m`.** With `β = bit N`, `x - β ∈ 2 ℤ₍₂₎` (so `β` is the parity
of `x` in `ℤ₂`) and `T(x) = 3^β (x - β)/2 = step m N / 3^m`. -/
theorem step_spec (m : ℕ) (N : ℤ) :
    (∃ K : ℤ, (N : ℚ) / 3 ^ m - bit N = 2 * K / 3 ^ m) ∧
      ((step m N : ℤ) : ℚ) / 3 ^ m = 3 ^ bit N * ((N : ℚ) / 3 ^ m - bit N) / 2 := by
  have h3 : (3 : ℚ) ^ m ≠ 0 := by positivity
  by_cases hN : N % 2 = 0
  · obtain ⟨K, rfl⟩ : ∃ K, N = 2 * K := ⟨N / 2, by omega⟩
    have hK : 2 * K / 2 = K := by omega
    simp only [bit, step, hN, ↓reduceIte, hK, Nat.cast_zero, pow_zero, sub_zero, one_mul]
    refine ⟨⟨K, by push_cast; ring⟩, ?_⟩
    push_cast
    ring
  · have h3m := odd_three_pow m
    obtain ⟨L, hL⟩ : ∃ L, N - 3 ^ m = 2 * L := ⟨(N - 3 ^ m) / 2, by omega⟩
    have hs : 3 * (N - 3 ^ m) / 2 = 3 * L := by rw [hL]; omega
    simp only [bit, step, hN, ↓reduceIte, hs]
    have hLq : (N : ℚ) - 3 ^ m = 2 * L := by exact_mod_cast hL
    refine ⟨⟨L, ?_⟩, ?_⟩
    · push_cast
      field_simp
      linarith
    · push_cast
      field_simp
      linarith

/-- The first `L` bits of the code of `N / 3^m`. -/
def code (m : ℕ) : ℕ → ℤ → List ℕ
  | 0, _ => []
  | L + 1, N => bit N :: code m L (step m N)

theorem code_add (m L₁ L₂ : ℕ) (N : ℤ) :
    code m (L₁ + L₂) N = code m L₁ N ++ code m L₂ ((step m)^[L₁] N) := by
  induction L₁ generalizing N with
  | zero => simp [code]
  | succ L ih =>
    rw [show L + 1 + L₂ = (L + L₂) + 1 by omega, code, code, ih, Function.iterate_succ_apply]
    rfl

theorem length_code (m L : ℕ) (N : ℤ) : (code m L N).length = L := by
  induction L generalizing N with
  | zero => rfl
  | succ L ih => simp [code, ih]

/-- Once the iterate is `0`, all further bits vanish. -/
theorem code_zero (m L : ℕ) : code m L 0 = List.replicate L 0 := by
  induction L with
  | zero => rfl
  | succ L ih =>
    have h0 : step m 0 = 0 := by simp [step]
    simp [code, ih, h0, bit, List.replicate_succ]

theorem iterate_step_zero (m L : ℕ) : (step m)^[L] 0 = 0 := by
  have h0 : step m 0 = 0 := by simp [step]
  exact Function.iterate_fixed h0 L

/-- `t` halvings: the code of `2^t c / 3^m` begins with `t` zeros. -/
theorem code_two_pow (m t : ℕ) (c : ℤ) :
    code m t (2 ^ t * c) = List.replicate t 0 ∧ (step m)^[t] (2 ^ t * c) = c := by
  induction t generalizing c with
  | zero => simp [code]
  | succ t ih =>
    have h2 : (2 : ℤ) ^ (t + 1) * c = 2 * (2 ^ t * c) := by ring
    have heven : (2 ^ (t + 1) * c) % 2 = 0 := by
      rw [h2]
      exact Int.mul_emod_right 2 _
    have hs : step m (2 ^ (t + 1) * c) = 2 ^ t * c := by
      simp only [step, heven, ↓reduceIte]
      rw [h2]
      exact Int.mul_ediv_cancel_left _ (by norm_num)
    refine ⟨?_, ?_⟩
    · rw [code, hs, (ih c).1]
      simp [bit, heven, List.replicate_succ]
    · rw [Function.iterate_succ_apply, hs, (ih c).2]

/-! ### The code of a word -/

/-- The block `1 0^{a-1}` of one exponent. -/
def block (a : ℕ) : List ℕ := 1 :: List.replicate (a - 1) 0

/-- The code `1 0^{a_k-1} ⋯ 1 0^{a₁-1}` of a word, read from its last exponent backwards. -/
def wordCode (w : List ℕ) : List ℕ := (w.reverse.map block).flatten

theorem wordCode_snoc (w : List ℕ) (a : ℕ) : wordCode (w ++ [a]) = block a ++ wordCode w := by
  simp [wordCode]

theorem length_block {a : ℕ} (ha : 1 ≤ a) : (block a).length = a := by
  simp [block]; omega

/-- **Exact reverse binary coding** (generalized). For a nonempty word `w` of length `k` and
every `j`, the first `D_w` bits of the code of `3^j Γ_w / 3^{k-1+j}` are `wordCode w`, and the
`D_w`-th iterate is `0`. -/
theorem code_numer_aux (w : List ℕ) (hw : w ≠ []) (hpos : ∀ a ∈ w, 1 ≤ a) (j : ℕ) :
    code (w.length - 1 + j) w.sum (3 ^ j * (numer w : ℤ)) = wordCode w ∧
      (step (w.length - 1 + j))^[w.sum] (3 ^ j * (numer w : ℤ)) = 0 := by
  induction w using List.reverseRecOn generalizing j with
  | nil => exact absurd rfl hw
  | append_singleton u a ih =>
    have ha : 1 ≤ a := hpos a (by simp)
    obtain ⟨a', rfl⟩ : ∃ a', a = a' + 1 := ⟨a - 1, by omega⟩
    have hlen : (u ++ [a' + 1]).length - 1 + j = u.length + j := by simp
    rw [hlen, numer_snoc, List.sum_append, List.sum_singleton, add_comm u.sum, wordCode_snoc]
    set m := u.length + j with hm
    set N0 : ℤ := 3 ^ j * ((2 ^ (a' + 1) * numer u + 3 ^ u.length : ℕ) : ℤ) with hN0
    have hN0' : N0 = 2 * (3 ^ j * 2 ^ a' * numer u) + 3 ^ m := by
      rw [hN0, hm]; push_cast; ring
    -- the first bit is `1`
    have hodd : N0 % 2 = 1 := by
      have h3 := odd_three_pow m
      rw [hN0']
      omega
    have hstep : step m N0 = 2 ^ a' * (3 ^ (j + 1) * (numer u : ℤ)) := by
      simp only [step, hodd, one_ne_zero, ↓reduceIte]
      have : 3 * (N0 - 3 ^ m) = 2 * (2 ^ a' * (3 ^ (j + 1) * numer u)) := by
        rw [hN0']; ring
      rw [this]
      exact Int.mul_ediv_cancel_left _ (by norm_num)
    obtain ⟨h1, h2⟩ := code_two_pow m a' (3 ^ (j + 1) * (numer u : ℤ))
    have hb1 : code m (a' + 1) N0 = block (a' + 1) := by
      rw [code, hstep, h1]
      simp [block, bit, hodd]
    have hb2 : (step m)^[a' + 1] N0 = 3 ^ (j + 1) * (numer u : ℤ) := by
      rw [Function.iterate_succ_apply, hstep, h2]
    have hrest : code m u.sum (3 ^ (j + 1) * (numer u : ℤ)) = wordCode u ∧
        (step m)^[u.sum] (3 ^ (j + 1) * (numer u : ℤ)) = 0 := by
      by_cases hu : u = []
      · subst hu
        simp [numer, code, wordCode]
      · have hpu : ∀ x ∈ u, 1 ≤ x := fun x hx => hpos x (List.mem_append_left _ hx)
        obtain ⟨ih1, ih2⟩ := ih hu hpu (j + 1)
        have hm' : u.length - 1 + (j + 1) = m := by
          have := List.length_pos_of_ne_nil hu
          omega
        rw [hm'] at ih1 ih2
        exact ⟨ih1, ih2⟩
    refine ⟨?_, ?_⟩
    · rw [code_add, hb1, hb2, hrest.1]
    · rw [add_comm, Function.iterate_add_apply, hb2, hrest.2]

/-- **Lemma 5.1.** The first `D` bits of the code of `X_w = Γ_w / 3^{k-1}` are
`1 0^{a_k-1} ⋯ 1 0^{a₁-1}`, and the `D`-th iterate is `0`. -/
theorem code_numer (w : List ℕ) (hw : w ≠ []) (hpos : ∀ a ∈ w, 1 ≤ a) :
    code (w.length - 1) w.sum (numer w : ℤ) = wordCode w ∧
      (step (w.length - 1))^[w.sum] (numer w : ℤ) = 0 := by
  simpa using code_numer_aux w hw hpos 0

/-! ### Weights -/

/-- The bit weights `p₀ = 1/4`, `p₁ = 3/4`. -/
def bitWeight (b : ℕ) : ℚ := if b = 1 then 3 / 4 else 1 / 4

/-- `π` of a bit string. -/
def weight (s : List ℕ) : ℚ := (s.map bitWeight).prod

theorem weight_append (s t : List ℕ) : weight (s ++ t) = weight s * weight t := by
  simp [weight]

theorem weight_block {a : ℕ} (ha : 1 ≤ a) : weight (block a) = 3 / 4 ^ a := by
  obtain ⟨a', rfl⟩ : ∃ a', a = a' + 1 := ⟨a - 1, by omega⟩
  simp only [block, weight, List.map_cons, List.prod_cons, List.map_replicate,
    List.prod_replicate, Nat.add_sub_cancel]
  simp only [bitWeight, ↓reduceIte, show (0 : ℕ) ≠ 1 by omega]
  rw [pow_succ, one_div_pow]
  field_simp

/-- `π_D(X_w) = 3^k 4^{-D} = P_*(w)`. -/
theorem weight_wordCode (w : List ℕ) (hpos : ∀ a ∈ w, 1 ≤ a) :
    weight (wordCode w) = 3 ^ w.length / 4 ^ w.sum := by
  induction w using List.reverseRecOn with
  | nil => simp [wordCode, weight]
  | append_singleton u a ih =>
    have ha : 1 ≤ a := hpos a (by simp)
    rw [wordCode_snoc, weight_append, weight_block ha,
      ih fun x hx => hpos x (List.mem_append_left _ hx)]
    simp only [List.length_append, List.length_singleton, List.sum_append, List.sum_singleton]
    rw [pow_succ, pow_add]
    ring

/-! ### The coding is a bijection -/

/-- Reading a `0/1` string back into exponents: each `1` opens a block, whose length is one
plus the number of following zeros. -/
def decode : List ℕ → List ℕ
  | [] => []
  | _ :: s => (1 + (s.takeWhile (· = 0)).length) :: decode (s.dropWhile (· = 0))
termination_by s => s.length
decreasing_by
  simp only [List.length_cons]
  have := List.length_dropWhile_le (fun x => decide (x = 0)) s
  omega

theorem takeWhile_block_append (a : ℕ) (s : List ℕ) (hs : ∀ b ∈ s.head?, b ≠ 0) :
    (List.replicate a 0 ++ s).takeWhile (· = 0) = List.replicate a 0 ∧
      (List.replicate a 0 ++ s).dropWhile (· = 0) = s := by
  induction a with
  | zero =>
    cases s with
    | nil => simp
    | cons b s =>
      have hb : b ≠ 0 := hs b (by simp)
      simp [hb]
  | succ a ih =>
    simp only [List.replicate_succ, List.cons_append, List.takeWhile_cons, List.dropWhile_cons,
      decide_true, ↓reduceIte, ih.1, ih.2, and_self]

/-- Codes of positive words begin with `1`. -/
theorem head_flatten_block (u : List ℕ) : ∀ b ∈ ((u.map block).flatten).head?, b ≠ 0 := by
  cases u with
  | nil => simp
  | cons a u => simp [block]

theorem decode_flatten_block (u : List ℕ) (hpos : ∀ a ∈ u, 1 ≤ a) :
    decode ((u.map block).flatten) = u := by
  induction u with
  | nil => simp [decode]
  | cons a u ih =>
    have ha : 1 ≤ a := hpos a (by simp)
    have hu : ∀ x ∈ u, 1 ≤ x := fun x hx => hpos x (List.mem_cons_of_mem a hx)
    obtain ⟨h1, h2⟩ := takeWhile_block_append (a - 1) ((u.map block).flatten)
      (head_flatten_block u)
    simp only [List.map_cons, List.flatten_cons, block, List.cons_append]
    rw [decode, h1, h2, ih hu, List.length_replicate]
    congr 1
    omega

/-- Decoding inverts the code: `decode (wordCode w) = w.reverse`. -/
theorem decode_wordCode (w : List ℕ) (hpos : ∀ a ∈ w, 1 ≤ a) :
    decode (wordCode w) = w.reverse :=
  decode_flatten_block w.reverse fun a ha => hpos a (List.mem_reverse.mp ha)

/-- The coding is injective on words with positive exponents. -/
theorem wordCode_injective {w v : List ℕ} (hw : ∀ a ∈ w, 1 ≤ a) (hv : ∀ a ∈ v, 1 ≤ a)
    (h : wordCode w = wordCode v) : w = v := by
  have := congrArg decode h
  rw [decode_wordCode w hw, decode_wordCode v hv] at this
  exact List.reverse_injective this

/-- Every `0/1` string beginning with `1` is a code: it decodes to positive exponents summing
to its length, whose blocks give the string back. -/
theorem flatten_decode (n : ℕ) : ∀ s : List ℕ, s.length ≤ n → (∀ b ∈ s, b ≤ 1) →
    (∀ b ∈ s.head?, b = 1) →
    ((decode s).map block).flatten = s ∧ (∀ a ∈ decode s, 1 ≤ a) ∧ (decode s).sum = s.length := by
  induction n with
  | zero =>
    intro s hs _ _
    rw [List.eq_nil_of_length_eq_zero (Nat.le_zero.mp hs)]
    simp [decode]
  | succ n ih =>
    intro s hs hbit hhead
    cases s with
    | nil => simp [decode]
    | cons b s =>
      have hb : b = 1 := hhead b (by simp)
      subst hb
      set z := s.takeWhile (fun x => decide (x = 0)) with hz
      set r := s.dropWhile (fun x => decide (x = 0)) with hr
      have hsplit : z ++ r = s := List.takeWhile_append_dropWhile
      have hz0 : z = List.replicate z.length 0 := by
        apply List.eq_replicate_iff.mpr
        refine ⟨rfl, fun x hx => ?_⟩
        have := List.mem_takeWhile_imp hx
        simpa using this
      have hrbit : ∀ x ∈ r, x ≤ 1 := fun x hx =>
        hbit x (List.mem_cons_of_mem _ ((List.dropWhile_sublist _).subset hx))
      have hrhead : ∀ x ∈ r.head?, x = 1 := by
        intro x hx
        have hx2 : (s.dropWhile (fun x => decide (x = 0))).head? = some x := by
          rw [← hr]; exact hx
        have h0 := List.head?_dropWhile_not (fun x => decide (x = 0)) s
        rw [hx2] at h0
        have hx' : x ∈ r := List.mem_of_mem_head? hx
        have hne : x ≠ 0 := by simpa using h0
        have := hrbit x hx'
        omega
      have hrlen : r.length ≤ n := by
        have := List.length_dropWhile_le (fun x => decide (x = 0)) s
        rw [← hr] at this
        simp only [List.length_cons] at hs
        omega
      obtain ⟨ih1, ih2, ih3⟩ := ih r hrlen hrbit hrhead
      rw [decode, ← hz, ← hr]
      refine ⟨?_, ?_, ?_⟩
      · simp only [List.map_cons, List.flatten_cons, ih1, block,
          show 1 + z.length - 1 = z.length by omega, List.cons_append]
        rw [← hz0, hsplit]
      · intro a ha
        rcases List.mem_cons.mp ha with rfl | ha
        · omega
        · exact ih2 a ha
      · rw [List.sum_cons, ih3, List.length_cons, ← hsplit, List.length_append]
        omega

/-- At fixed `D` every `0/1` string of length `D` beginning with `1` is the code of exactly one
composition of `D`. -/
theorem wordCode_decode (s : List ℕ) (hbit : ∀ b ∈ s, b ≤ 1) (hhead : ∀ b ∈ s.head?, b = 1) :
    wordCode (decode s).reverse = s ∧ (∀ a ∈ (decode s).reverse, 1 ≤ a) ∧
      (decode s).reverse.sum = s.length := by
  obtain ⟨h1, h2, h3⟩ := flatten_decode s.length s le_rfl hbit hhead
  refine ⟨?_, fun a ha => h2 a (List.mem_reverse.mp ha), by rw [List.sum_reverse, h3]⟩
  rw [wordCode, List.reverse_reverse, h1]

end BinaryCode

end CollatzBasins
