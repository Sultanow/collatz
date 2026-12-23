import CollatzBasins.TiltedAggregation
import CollatzBasins.PositiveEnergy

/-!
# The finite-level cap bound

Formal counterpart of the first paragraph of Appendix A.6 of Farrior–Sultanow,
*Carry-Potential Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a
Critical 3-Adic Self-Similar Measure*: the deterministic bound
`‖P_n σ_b‖_∞ ≤ (7n + 1) b (1 + n/6) + 1` behind the cap norms of Lemma 2.3 (Table 1, row 9).

A word `w` of length `n` *survives* at level `b` if all its prefix multipliers
`A_{w.take i}`, `0 ≤ i ≤ n`, are at most `b`. On a cylinder `C` of depth `n` the
conditional expectation `P_n σ_b` is at most `Σ A_w` over the surviving words `w` with
`I_w = C`. `cap_sup_bound` bounds this sum, for every finite family of such words, by
`(7n + 1) b (1 + n/6) + 1`.

Formalized here:
* `offset_eq_sum`: `B_w = (1/3) Σ_{1≤i≤n} A_{w.take i}`;
* `offset_le_of_survives`: a surviving word has `B_w ≤ n b / 3`;
* `card_mul_le`: `N` words of the same length, total and cylinder with offsets at most `β`
  satisfy `N · A ≤ A + β/2`, from the offset spacing of `CollatzBasins.OffsetSpacing`;
* `cap_multiplicity`: the surviving words of one total in one cylinder carry
  `Σ A_w ≤ b (1 + n/6)`;
* `sum_three_quarters_le`, `chernoff_tail`: words with total `D > 8n` carry
  `Σ A_w ≤ 3^n · 3^n (2/3)^{8n} ≤ 1`, by Chernoff's bound with `E (3/2)^a = 3`;
* `cap_sup_bound`: the bound itself.

Not formalized: the identification of `P_n σ_b` with these sums, and the second half of
Appendix A.6 (the `L¹` and `L^r` estimates, which use Tao's mixing estimate).
-/

namespace CollatzBasins

namespace CapBound

open OffsetSpacing TiltedAggregation Finset
open scoped ENNReal

/-! ### Offsets of surviving words -/

/-- `B_w = (1/3) Σ_{1≤i≤n} A_{w.take i}`. -/
theorem offset_eq_sum (w : List ℕ) :
    offset w = 1 / 3 * ∑ i ∈ range w.length, multiplier (w.take (i + 1)) := by
  induction w with
  | nil => simp [offset]
  | cons a w ih =>
    rw [List.length_cons, sum_range_succ']
    simp only [List.take_succ_cons, List.take_zero, multiplier]
    rw [offset, ih, ← sum_div, ← mul_sum]
    field_simp
    ring

/-- A word whose prefix multipliers are at most `b` has offset at most `n b / 3`. -/
theorem offset_le_of_survives (w : List ℕ) (b : ℝ)
    (h : ∀ i ≤ w.length, (multiplier (w.take i) : ℝ) ≤ b) :
    (offset w : ℝ) ≤ w.length * b / 3 := by
  have he : (offset w : ℝ) = 1 / 3 * ∑ i ∈ range w.length, (multiplier (w.take (i + 1)) : ℝ) := by
    rw [offset_eq_sum]; push_cast; rfl
  have hs : ∑ i ∈ range w.length, (multiplier (w.take (i + 1)) : ℝ) ≤
      ∑ _i ∈ range w.length, b :=
    sum_le_sum fun i hi => h (i + 1) (by rw [mem_range] at hi; omega)
  rw [sum_const, card_range, nsmul_eq_mul] at hs
  rw [he]
  linarith

/-! ### Multiplicities inside one cylinder -/

/-- `N` words of length `k`, total `D` and one cylinder, with offsets at most `β`, satisfy
`N · A ≤ A + β/2` for `A = 3^k 2^{-D}`: their normalized offsets lie in `[0, β/A]` and are
at distance at least two. -/
theorem card_mul_le (k D : ℕ) (r : ZMod (3 ^ k)) (β : ℝ) (hβ : 0 ≤ β) (W : Finset (List ℕ))
    (hlen : ∀ w ∈ W, w.length = k) (hpos : ∀ w ∈ W, ∀ a ∈ w, 1 ≤ a)
    (hsum : ∀ w ∈ W, w.sum = D) (hcyl : ∀ w ∈ W, cylinder k w = r)
    (hoff : ∀ w ∈ W, (offset w : ℝ) ≤ β) :
    (W.card : ℝ) * ((3 : ℝ) ^ k / 2 ^ D) ≤ (3 : ℝ) ^ k / 2 ^ D + β / 2 := by
  set A : ℝ := (3 : ℝ) ^ k / 2 ^ D with hA
  have hA0 : 0 < A := by positivity
  have hmult : ∀ w ∈ W, (multiplier w : ℝ) = A := by
    intro w hw
    rw [multiplier_eq, hlen w hw, hsum w hw]
    push_cast
    rfl
  have hsep : ∀ w ∈ W, ∀ v ∈ W, w ≠ v → 2 ≤ |(normOffset w : ℝ) - normOffset v| :=
    fun w hw v hv hne => spacing_of_cylinder_eq (hpos w hw) (hpos v hv) (hlen w hw) (hlen v hv)
      ((hsum w hw).trans (hsum v hv).symm) ((hcyl w hw).trans (hcyl v hv).symm) hne
  set s := W.image (fun w => (normOffset w : ℝ)) with hs
  have hinj : Set.InjOn (fun w => (normOffset w : ℝ)) W := by
    intro w hw v hv h
    by_contra hne
    have h2 := hsep w hw v hv hne
    simp only at h
    rw [h, sub_self, abs_zero] at h2
    norm_num at h2
  have hcard : s.card = W.card := card_image_of_injOn hinj
  have hnn : ∀ x ∈ s, 0 ≤ x := by
    intro x hx
    obtain ⟨w, -, rfl⟩ := mem_image.1 hx
    exact_mod_cast normOffset_nonneg w
  have hsep' : ∀ x ∈ s, ∀ y ∈ s, x ≠ y → 2 ≤ |x - y| := by
    intro x hx y hy hxy
    obtain ⟨w, hw, rfl⟩ := mem_image.1 hx
    obtain ⟨v, hv, rfl⟩ := mem_image.1 hy
    exact hsep w hw v hv fun h => hxy (by rw [h])
  have hle : ∀ x ∈ s, x + 2 ≤ β / A + 2 := by
    intro x hx
    obtain ⟨w, hw, rfl⟩ := mem_image.1 hx
    have hv : (normOffset w : ℝ) = (offset w : ℝ) / A := by
      rw [← hmult w hw, normOffset]
      push_cast
      rfl
    rw [hv]
    have := div_le_div_of_nonneg_right (hoff w hw) hA0.le
    linarith
  have h2 := (spaced_sum_aux s hnn hsep').2 (β / A + 2) (by positivity) hle
  rw [hcard] at h2
  have h3 := mul_le_mul_of_nonneg_right h2 hA0.le
  rw [add_mul, div_mul_cancel₀ _ hA0.ne'] at h3
  linarith

/-- The surviving words of one total in one cylinder carry at most `b (1 + n/6)`. -/
theorem cap_multiplicity (n D : ℕ) (r : ZMod (3 ^ n)) (b : ℝ) (hb : 0 ≤ b)
    (W : Finset (List ℕ)) (hlen : ∀ w ∈ W, w.length = n) (hpos : ∀ w ∈ W, ∀ a ∈ w, 1 ≤ a)
    (hsum : ∀ w ∈ W, w.sum = D) (hcyl : ∀ w ∈ W, cylinder n w = r)
    (hsurv : ∀ w ∈ W, ∀ i ≤ n, (multiplier (w.take i) : ℝ) ≤ b) :
    ∑ w ∈ W, (multiplier w : ℝ) ≤ b * (1 + n / 6) := by
  rcases W.eq_empty_or_nonempty with rfl | ⟨w₀, hw₀⟩
  · simp only [sum_empty]
    positivity
  have hmult : ∀ w ∈ W, (multiplier w : ℝ) = (3 : ℝ) ^ n / 2 ^ D := by
    intro w hw
    rw [multiplier_eq, hlen w hw, hsum w hw]
    push_cast
    rfl
  have hoff : ∀ w ∈ W, (offset w : ℝ) ≤ n * b / 3 := by
    intro w hw
    have := offset_le_of_survives w b (by rw [hlen w hw]; exact hsurv w hw)
    rwa [hlen w hw] at this
  have hc := card_mul_le n D r (n * b / 3) (by positivity) W hlen hpos hsum hcyl hoff
  have hAb : (3 : ℝ) ^ n / 2 ^ D ≤ b := by
    rw [← hmult w₀ hw₀]
    have := hsurv w₀ hw₀ n le_rfl
    rwa [← hlen w₀ hw₀, List.take_length] at this
  rw [sum_congr rfl hmult, sum_const, nsmul_eq_mul]
  linarith

/-! ### Large totals: Chernoff's bound -/

/-- The weights `(3/4)^a`, `a ≥ 1`, of the Chernoff bound. -/
noncomputable def qgeom (a : ℕ) : ℝ≥0∞ := if a = 0 then 0 else ENNReal.ofReal ((3 / 4 : ℝ) ^ a)

/-- The weight `(3/4)^{D_w}` of a word. -/
noncomputable def qwt (w : List ℕ) : ℝ≥0∞ := (w.map qgeom).prod

theorem qwt_cons (a : ℕ) (w : List ℕ) : qwt (a :: w) = qgeom a * qwt w := by
  simp [qwt]

/-- `E (3/2)^a = Σ_{a≥1} (3/4)^a = 3`. -/
theorem tsum_qgeom : ∑' a, qgeom a = 3 := by
  rw [tsum_eq_zero_add' ENNReal.summable]
  have h0 : qgeom 0 = 0 := by simp [qgeom]
  have hs : ∀ a, qgeom (a + 1) = ENNReal.ofReal (3 / 4 * (3 / 4 : ℝ) ^ a) := by
    intro a
    simp [qgeom, pow_succ']
  simp_rw [h0, zero_add, hs]
  rw [← ENNReal.ofReal_tsum_of_nonneg (fun a => by positivity)
      ((summable_geometric_of_lt_one (by norm_num) (by norm_num)).mul_left _),
    tsum_mul_left, tsum_geometric_of_lt_one (by norm_num) (by norm_num)]
  norm_num

/-- `Σ_{|w| = n} (3/4)^{D_w} = 3^n`. -/
theorem tsum_qwt (n : ℕ) : ∑' w : PositiveEnergy.Words n, qwt w.1 = 3 ^ n := by
  induction n with
  | zero =>
    rw [tsum_eq_single (⟨[], rfl⟩ : PositiveEnergy.Words 0)]
    · simp [qwt]
    · intro w hw
      exact absurd (Subtype.ext (List.eq_nil_of_length_eq_zero w.2)) hw
  | succ n ih =>
    rw [← (PositiveEnergy.consEquiv n).tsum_eq, ENNReal.tsum_prod']
    have : ∀ (a : ℕ) (w : PositiveEnergy.Words n),
        qwt (PositiveEnergy.consEquiv n (a, w)).1 = qgeom a * qwt w.1 :=
      fun a w => qwt_cons a w.1
    simp_rw [this, ENNReal.tsum_mul_left, ih, ENNReal.tsum_mul_right, tsum_qgeom]
    ring

theorem qwt_eq (w : List ℕ) (hpos : ∀ a ∈ w, 1 ≤ a) :
    qwt w = ENNReal.ofReal ((3 / 4 : ℝ) ^ w.sum) := by
  induction w with
  | nil => simp [qwt]
  | cons a w ih =>
    have ha : a ≠ 0 := by have := hpos a (List.mem_cons_self ..); omega
    rw [qwt_cons, ih fun x hx => hpos x (List.mem_cons_of_mem a hx), List.sum_cons, pow_add,
      ENNReal.ofReal_mul (by positivity)]
    simp [qgeom, ha]

/-- `Σ_{w∈W} (3/4)^{D_w} ≤ 3^n` for every finite family of words of length `n`. -/
theorem sum_three_quarters_le (n : ℕ) (W : Finset (List ℕ)) (hlen : ∀ w ∈ W, w.length = n)
    (hpos : ∀ w ∈ W, ∀ a ∈ w, 1 ≤ a) : ∑ w ∈ W, (3 / 4 : ℝ) ^ w.sum ≤ 3 ^ n := by
  have hE : ∑ w ∈ W.subtype (fun w => w.length = n), qwt w.1 ≤ 3 ^ n := by
    rw [← tsum_qwt n]
    exact ENNReal.sum_le_tsum _
  rw [sum_subtype_of_mem (fun w => qwt w) hlen, sum_congr rfl fun w hw => qwt_eq w (hpos w hw),
    ← ENNReal.ofReal_sum_of_nonneg (fun _ _ => by positivity)] at hE
  have h3 : (3 : ℝ≥0∞) ^ n = ENNReal.ofReal ((3 : ℝ) ^ n) := by
    rw [ENNReal.ofReal_pow (by norm_num)]
    simp
  rw [h3] at hE
  exact (ENNReal.ofReal_le_ofReal_iff (by positivity)).mp hE

/-- **Chernoff tail.** Words of length `n` with total `D > 8n` carry `Σ A_w ≤ 1`. -/
theorem chernoff_tail (n : ℕ) (W : Finset (List ℕ)) (hlen : ∀ w ∈ W, w.length = n)
    (hpos : ∀ w ∈ W, ∀ a ∈ w, 1 ≤ a) (hD : ∀ w ∈ W, 8 * n < w.sum) :
    ∑ w ∈ W, (multiplier w : ℝ) ≤ 1 := by
  have hpt : ∀ w ∈ W,
      (multiplier w : ℝ) ≤ (3 : ℝ) ^ n * (2 / 3) ^ (8 * n) * (3 / 4) ^ w.sum := by
    intro w hw
    obtain ⟨e, he⟩ : ∃ e, w.sum = 8 * n + e := ⟨w.sum - 8 * n, by have := hD w hw; omega⟩
    have hm : (multiplier w : ℝ) = (3 : ℝ) ^ n / 2 ^ w.sum := by
      rw [multiplier_eq, hlen w hw]
      push_cast
      rfl
    have h1 : (3 / 4 : ℝ) ^ w.sum = (3 / 2) ^ w.sum / 2 ^ w.sum := by
      rw [← div_pow]
      norm_num
    have h2 : (2 / 3 : ℝ) ^ (8 * n) * (3 / 2) ^ (8 * n) = 1 := by
      rw [← mul_pow]
      norm_num
    have h3 : (1 : ℝ) ≤ (3 / 2) ^ e := one_le_pow₀ (by norm_num)
    rw [hm, h1, he]
    have h4 : (3 : ℝ) ^ n * (2 / 3) ^ (8 * n) * ((3 / 2) ^ (8 * n + e) / 2 ^ (8 * n + e)) =
        (3 : ℝ) ^ n * ((2 / 3) ^ (8 * n) * (3 / 2) ^ (8 * n)) * (3 / 2) ^ e / 2 ^ (8 * n + e) := by
      rw [pow_add]
      ring
    rw [h4, h2, mul_one]
    have h5 : (0 : ℝ) < 2 ^ (8 * n + e) := by positivity
    rw [div_le_div_iff_of_pos_right h5]
    nlinarith [pow_pos (by norm_num : (0 : ℝ) < 3) n]
  calc ∑ w ∈ W, (multiplier w : ℝ)
      ≤ ∑ w ∈ W, (3 : ℝ) ^ n * (2 / 3) ^ (8 * n) * (3 / 4) ^ w.sum := sum_le_sum hpt
    _ = (3 : ℝ) ^ n * (2 / 3) ^ (8 * n) * ∑ w ∈ W, (3 / 4 : ℝ) ^ w.sum := by rw [mul_sum]
    _ ≤ (3 : ℝ) ^ n * (2 / 3) ^ (8 * n) * 3 ^ n := by
      gcongr
      exact sum_three_quarters_le n W hlen hpos
    _ = (9 * (2 / 3) ^ 8 : ℝ) ^ n := by
      rw [mul_pow, pow_mul, show (9 : ℝ) = 3 * 3 by norm_num, mul_pow]
      ring
    _ ≤ 1 := pow_le_one₀ (by positivity) (by norm_num)

/-! ### The cap bound -/

/-- **Cap bound** (first paragraph of Appendix A.6). Every finite family of words of
length `n` in one cylinder, each surviving at level `b`, carries
`Σ A_w ≤ (7n + 1) b (1 + n/6) + 1`. -/
theorem cap_sup_bound (n : ℕ) (r : ZMod (3 ^ n)) (b : ℝ) (hb : 0 ≤ b) (W : Finset (List ℕ))
    (hlen : ∀ w ∈ W, w.length = n) (hpos : ∀ w ∈ W, ∀ a ∈ w, 1 ≤ a)
    (hcyl : ∀ w ∈ W, cylinder n w = r)
    (hsurv : ∀ w ∈ W, ∀ i ≤ n, (multiplier (w.take i) : ℝ) ≤ b) :
    ∑ w ∈ W, (multiplier w : ℝ) ≤ (7 * n + 1) * (b * (1 + n / 6)) + 1 := by
  rw [← sum_filter_add_sum_filter_not W (fun w => w.sum ≤ 8 * n)]
  gcongr
  · set L := W.filter (fun w => w.sum ≤ 8 * n) with hL
    have hmaps : ∀ w ∈ L, w.sum ∈ Icc n (8 * n) := by
      intro w hw
      rw [hL, mem_filter] at hw
      rw [mem_Icc]
      refine ⟨?_, hw.2⟩
      rw [← hlen w hw.1]
      exact List.length_le_sum_of_one_le w (hpos w hw.1)
    rw [← sum_fiberwise_of_maps_to hmaps]
    calc ∑ D ∈ Icc n (8 * n), ∑ w ∈ L with w.sum = D, (multiplier w : ℝ)
        ≤ ∑ _D ∈ Icc n (8 * n), b * (1 + n / 6) := by
          refine sum_le_sum fun D _ => ?_
          have hsub : ∀ w ∈ L.filter (fun w => w.sum = D), w ∈ W :=
            fun w hw => (mem_filter.1 (mem_filter.1 hw).1).1
          exact cap_multiplicity n D r b hb _ (fun w hw => hlen w (hsub w hw))
            (fun w hw => hpos w (hsub w hw)) (fun w hw => (mem_filter.1 hw).2)
            (fun w hw => hcyl w (hsub w hw)) (fun w hw => hsurv w (hsub w hw))
      _ = (7 * n + 1) * (b * (1 + n / 6)) := by
          rw [sum_const, Nat.card_Icc, nsmul_eq_mul]
          congr 1
          rw [show 8 * n + 1 - n = 7 * n + 1 by omega]
          push_cast
          ring
  · have hsub : ∀ w ∈ W.filter (fun w => ¬ w.sum ≤ 8 * n), w ∈ W :=
      fun w hw => (mem_filter.1 hw).1
    exact chernoff_tail n _ (fun w hw => hlen w (hsub w hw)) (fun w hw => hpos w (hsub w hw))
      fun w hw => by have := (mem_filter.1 hw).2; omega

end CapBound

end CollatzBasins
