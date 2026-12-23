import CollatzBasins.RecordMoments

/-!
# First passages over a level

Formal counterpart of the combinatorial part of the shell decomposition (4.2) in
Farrior–Sultanow, *Carry-Potential Contraction and Superpolynomial Convergence of Primitive
Fourier Energy for a Critical 3-Adic Self-Similar Measure*, proved in writing in Appendix A.7
there (Table 1, row 10).

A word `w` is a *first passage* over the level `b` if `A_w > b` while every proper prefix has
multiplier at most `b`. Formalized here, for words with exponents `aᵢ ≥ 1`:

* `first_passage_shape`: the last exponent is `1`, so `w = u ++ [1]` with `A_w = (3/2) A_u`,
  and `b < A_w ≤ 3b/2`;
* `first_passage_isRecord`: a first passage is a record, `A_w = max_{i ≤ k} A_{w.take i}`;
* `first_passage_cap`: the suffix cap `c_w = 2b / A_w` lies in `[4/3, 2)`;
* `first_passage_dyadic_unique`: a word is a first passage over at most one dyadic level
  `2^s`, so the shells of (4.2) use every word at most once;
* `shell_iff`: finite form of the shell identity. For a first passage `w` over `b` and any
  continuation `v`, all prefix multipliers of `w ++ v` are at most `2b` exactly when all
  prefix multipliers of `v` are at most `c_w`; the multiplier `A_w > b` is one of them.

Not formalized: the probabilistic statement `M_∞ = A_w M'_∞` with an independent suffix and
the resulting identity of subdensities.
-/

namespace CollatzBasins

namespace FirstPassage

open OffsetSpacing RecordMoments

/-- `w` is a first passage over `b`: `A_w > b`, and every proper prefix has `A ≤ b`. -/
def IsFirstPassage (b : ℚ) (w : List ℕ) : Prop :=
  w ≠ [] ∧ b < multiplier w ∧ ∀ i < w.length, multiplier (w.take i) ≤ b

theorem multiplier_singleton (a : ℕ) : multiplier [a] = 3 / 2 ^ a := by
  simp [multiplier]

/-- **Shape of a first passage.** The last exponent is `1` and `b < A_w ≤ 3b/2`. -/
theorem first_passage_shape {b : ℚ} {w : List ℕ} (h : IsFirstPassage b w)
    (hpos : ∀ a ∈ w, 1 ≤ a) :
    ∃ u, w = u ++ [1] ∧ multiplier u ≤ b ∧ multiplier w = 3 / 2 * multiplier u ∧
      b < multiplier w ∧ multiplier w ≤ 3 / 2 * b := by
  obtain ⟨hne, hgt, hpre⟩ := h
  obtain ⟨u, a, hw⟩ := List.eq_nil_or_concat w |>.resolve_left hne
  rw [List.concat_eq_append] at hw
  subst hw
  have hu : multiplier u ≤ b := by
    have := hpre u.length (by simp)
    rwa [List.take_left] at this
  have hu0 := multiplier_pos u
  have ha1 : 1 ≤ a := hpos a (by simp)
  have hmul : multiplier (u ++ [a]) = multiplier u * (3 / 2 ^ a) := by
    rw [multiplier_append, multiplier_singleton]
  have ha : a = 1 := by
    by_contra ha
    have ha2 : 2 ≤ a := by omega
    have h4 : (4 : ℚ) ≤ 2 ^ a := by
      calc (4 : ℚ) = 2 ^ 2 := by norm_num
        _ ≤ 2 ^ a := pow_le_pow_right₀ (by norm_num) ha2
    have h34 : 3 / (2 : ℚ) ^ a ≤ 1 := by
      rw [div_le_one (by positivity)]
      linarith
    have : multiplier (u ++ [a]) ≤ multiplier u := by
      rw [hmul]
      exact mul_le_of_le_one_right hu0.le h34
    linarith
  subst ha
  refine ⟨u, rfl, hu, ?_, hgt, ?_⟩
  · rw [hmul]; ring
  · rw [hmul]; norm_num; linarith

/-- A first passage is a record. -/
theorem first_passage_isRecord {b : ℚ} {w : List ℕ} (h : IsFirstPassage b w) : IsRecord w := by
  intro i hi
  rcases Nat.lt_or_ge i w.length with hlt | hge
  · exact le_trans (h.2.2 i hlt) h.2.1.le
  · rw [show i = w.length by omega, List.take_length]

/-- The suffix cap `c_w = 2b / A_w` lies in `[4/3, 2)`. -/
theorem first_passage_cap {b : ℚ} {w : List ℕ} (h : IsFirstPassage b w)
    (hpos : ∀ a ∈ w, 1 ≤ a) :
    4 / 3 ≤ 2 * b / multiplier w ∧ 2 * b / multiplier w < 2 := by
  obtain ⟨u, -, -, -, hgt, hle⟩ := first_passage_shape h hpos
  have hA := multiplier_pos w
  constructor
  · rw [le_div_iff₀ hA]; linarith
  · rw [div_lt_iff₀ hA]; linarith

/-- A word is a first passage over at most one dyadic level. -/
theorem first_passage_dyadic_unique {s t : ℕ} {w : List ℕ}
    (hs : IsFirstPassage (2 ^ s) w) (ht : IsFirstPassage (2 ^ t) w)
    (hpos : ∀ a ∈ w, 1 ≤ a) : s = t := by
  have key : ∀ {s t : ℕ}, IsFirstPassage (2 ^ s) w → IsFirstPassage (2 ^ t) w → s ≤ t := by
    intro s t hs ht
    by_contra hst
    have hts : t + 1 ≤ s := by omega
    obtain ⟨-, -, -, -, -, hle⟩ := first_passage_shape ht hpos
    have h2 : (2 : ℚ) ^ (t + 1) ≤ 2 ^ s := pow_le_pow_right₀ (by norm_num) hts
    have hgt := hs.2.1
    rw [pow_succ] at h2
    have : (0 : ℚ) < 2 ^ t := by positivity
    linarith
  exact le_antisymm (key hs ht) (key ht hs)

/-- **Shell identity at finite horizon.** For a first passage `w` over `b` and any
continuation `v`, every prefix multiplier of `w ++ v` is at most `2b` exactly when every
prefix multiplier of `v` is at most `c_w = 2b / A_w`. -/
theorem shell_iff {b : ℚ} {w : List ℕ} (h : IsFirstPassage b w) (hpos : ∀ a ∈ w, 1 ≤ a)
    (v : List ℕ) :
    (∀ i ≤ (w ++ v).length, multiplier ((w ++ v).take i) ≤ 2 * b) ↔
      ∀ j ≤ v.length, multiplier (v.take j) ≤ 2 * b / multiplier w := by
  obtain ⟨u, -, -, -, hgt, hle⟩ := first_passage_shape h hpos
  have hA := multiplier_pos w
  have hw2 : multiplier w ≤ 2 * b := by linarith
  have hsplit : ∀ j, multiplier ((w ++ v).take (w.length + j)) =
      multiplier w * multiplier (v.take j) := by
    intro j
    rw [List.take_append, List.take_of_length_le (by omega), Nat.add_sub_cancel_left,
      multiplier_append]
  constructor
  · intro hall j hj
    have := hall (w.length + j) (by rw [List.length_append]; omega)
    rw [hsplit, mul_comm] at this
    rw [le_div_iff₀ hA]
    exact this
  · intro hv i hi
    rcases Nat.lt_or_ge i w.length with hlt | hge
    · rw [List.take_append_of_le_length hlt.le]
      exact le_trans (h.2.2 i hlt) (by linarith)
    · obtain ⟨j, rfl⟩ : ∃ j, i = w.length + j := ⟨i - w.length, by omega⟩
      rw [hsplit, mul_comm, ← le_div_iff₀ hA]
      exact hv j (by rw [List.length_append] at hi; omega)

end FirstPassage

end CollatzBasins
