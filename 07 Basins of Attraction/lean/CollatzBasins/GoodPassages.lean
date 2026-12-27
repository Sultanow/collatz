import CollatzBasins.CarryOverlapPower
import Mathlib.Topology.Algebra.InfiniteSum.Real

/-!
# Theorem 6.6 for the families of all good first passages, as a series over the shifts

The family `T_s^good` of all good first passages over `s` with positive exponents is finite:
goodness bounds the length, and a first passage over `s ≥ 1` has division total less than twice
its length (`3^k 2^{-D} > 1`), so every exponent is at most `2⌊(1+ω) log s / μ_*⌋`. It is
therefore a `Finset` (`goodFP`), and Theorem 6.6 of Farrior–Sultanow holds for these families
themselves, with the weighted overlap written as the series over all shifts `j ≥ 1`.

* `wordsUpTo`, `mem_wordsUpTo`: lists of length at most `L` with entries in `[1, M]`;
* `sum_lt_two_length`: a first passage over `s ≥ 1` has `D < 2k`;
* `goodFP`, `mem_goodFP`: `T_s^good` as a `Finset`, with membership exactly goodness, first
  passage and positive exponents;
* `carry_overlap_power_series`: given the block drift of Lemma 6.2 there are `ω, α, δ, κ₁ > 0`
  and `C` such that for `1 ≤ b ≤ c ≤ b^{1+δ}` and every depth `N ≥ ⌊(1+ω) log c / μ_*⌋` the
  series `𝒪(b,c) = Σ_{j≥1} w_j ∫ H_b (H_c ∘ g_{2j})` and `𝒪(c,b)` converge and
  `𝒪(b,c) + 𝒪(c,b) ≤ C b^{-κ₁}`.
-/

namespace CollatzBasins

namespace GoodPassages

open Finset OffsetSpacing TiltedAggregation OverlapModel FirstPassage NearSum

/-! ### Finitely many words -/

/-- Lists of length at most `L` with entries in `[1, M]` (and possibly fewer). -/
def wordsUpTo (M : ℕ) : ℕ → Finset (List ℕ)
  | 0 => {[]}
  | L + 1 => {[]} ∪ ((wordsUpTo M L) ×ˢ Icc 1 M).image (fun p => p.2 :: p.1)

theorem mem_wordsUpTo (M : ℕ) : ∀ (L : ℕ) (w : List ℕ), w.length ≤ L →
    (∀ a ∈ w, 1 ≤ a ∧ a ≤ M) → w ∈ wordsUpTo M L
  | 0, w, hl, _ => by
    have : w = [] := List.length_eq_zero_iff.mp (by omega)
    simp [wordsUpTo, this]
  | L + 1, [], _, _ => by simp [wordsUpTo]
  | L + 1, a :: w, hl, ha => by
    simp only [wordsUpTo]
    apply mem_union_right
    apply mem_image.mpr
    refine ⟨(w, a), mem_product.mpr ⟨mem_wordsUpTo M L w ?_ ?_, mem_Icc.mpr (ha a (by simp))⟩, rfl⟩
    · simp only [List.length_cons] at hl; omega
    · exact fun x hx => ha x (by simp [hx])

/-- A first passage over `s ≥ 1` has division total less than twice its length. -/
theorem sum_lt_two_length {s : ℚ} (hs : 1 ≤ s) {w : List ℕ} (h : IsFirstPassage s w) :
    w.sum < 2 * w.length := by
  have h1 : 1 < multiplier w := lt_of_le_of_lt hs h.2.1
  rw [multiplier_eq] at h1
  have hpos : (0 : ℚ) < 2 ^ w.sum := by positivity
  have h2 : (2 : ℚ) ^ w.sum < 3 ^ w.length := by rwa [one_lt_div hpos] at h1
  have h3 : (3 : ℚ) ^ w.length ≤ 2 ^ (2 * w.length) := by
    rw [pow_mul]; exact pow_le_pow_left₀ (by norm_num) (by norm_num) _
  have h4 : (2 : ℚ) ^ w.sum < 2 ^ (2 * w.length) := lt_of_lt_of_le h2 h3
  by_contra hc
  push Not at hc
  have := pow_le_pow_right₀ (by norm_num : (1 : ℚ) ≤ 2) hc
  linarith

/-! ### The family of all good first passages -/

/-- The length bound `⌊(1+ω) log s / μ_*⌋` of good words at level `s`. -/
noncomputable def lenBound (ω s : ℝ) : ℕ := ⌊(1 + ω) * Real.log s / CarryCount.muStar⌋₊

/-- `T_s^good`: the good first passages over `s` with positive exponents. -/
noncomputable def goodFP (ω α : ℝ) (s : ℚ) : Finset (List ℕ) :=
  @Finset.filter _ (fun w => (∀ a ∈ w, 1 ≤ a) ∧ IsFirstPassage s w ∧ CarryCount.Good ω α s w)
    (Classical.decPred _) (wordsUpTo (2 * lenBound ω s) (lenBound ω s))

theorem mem_goodFP {ω α : ℝ} {s : ℚ} (hs : 1 ≤ s) {w : List ℕ} :
    w ∈ goodFP ω α s ↔ (∀ a ∈ w, 1 ≤ a) ∧ IsFirstPassage s w ∧ CarryCount.Good ω α s w := by
  rw [goodFP, @Finset.mem_filter _ _ (Classical.decPred _)]
  refine ⟨fun h => h.2, fun h => ⟨mem_wordsUpTo _ _ w (Nat.le_floor h.2.2.2.1) ?_, h⟩⟩
  intro a ha
  refine ⟨h.1 a ha, ?_⟩
  have h1 : a ≤ w.sum := List.le_sum_of_mem ha
  have h2 := sum_lt_two_length hs h.2.1
  have h3 : w.length ≤ lenBound ω s := Nat.le_floor h.2.2.2.1
  omega

theorem length_le_lenBound {ω α : ℝ} {s : ℚ} (hs : 1 ≤ s) {w : List ℕ} (hw : w ∈ goodFP ω α s) :
    w.length ≤ lenBound ω s :=
  Nat.le_floor ((mem_goodFP hs).mp hw).2.2.2.1

theorem lenBound_mono {ω : ℝ} (hω : 0 ≤ 1 + ω) {b c : ℝ} (hb : 0 < b) (hbc : b ≤ c) :
    lenBound ω b ≤ lenBound ω c := by
  unfold lenBound
  apply Nat.floor_le_floor
  have hμ := CarryCount.muStar_pos
  have := Real.log_le_log hb hbc
  apply div_le_div_of_nonneg_right _ hμ.le
  exact mul_le_mul_of_nonneg_left this hω

/-! ### Series over the shifts -/

theorem sum_range_succ_eq_Icc (F : ℕ → ℝ) (n : ℕ) :
    ∑ i ∈ range n, F (i + 1) = ∑ j ∈ Icc 1 n, F j := by
  have hI : ∀ m, Icc 1 m = Ioc 0 m := fun m => by ext x; simp only [mem_Icc, mem_Ioc]; omega
  induction n with
  | zero => simp
  | succ n ih => rw [sum_range_succ, ih, hI, hI, sum_Ioc_succ_top (Nat.zero_le n)]

/-- **Theorem 6.6 for `T_b^good` and `T_c^good`, as series over the shifts, given Lemma 6.2.** -/
theorem carry_overlap_power_series (K : ℕ) (hK : 1 ≤ K) {γ : ℝ} (hγ0 : 0 < γ) (hγ1 : γ < 1)
    (hdrift : ∀ s, s ≠ (0, 0) →
      MassPotential.it RawContraction.Ek K (RawContraction.F K) s ≤ γ * RawContraction.F K s) :
    ∃ ω α δ κ₁ C : ℝ, 0 < ω ∧ 0 < α ∧ 0 < δ ∧ 0 < κ₁ ∧
      ∀ b c : ℚ, 1 ≤ (b : ℝ) → b ≤ c → (c : ℝ) ≤ (b : ℝ) ^ (1 + δ) →
      ∀ N : ℕ, lenBound ω c ≤ N →
        Summable (fun j : ℕ => wj (j + 1) *
          integ N (fun x => H (goodFP ω α b) x * H (goodFP ω α c) (g (j + 1) x))) ∧
        Summable (fun j : ℕ => wj (j + 1) *
          integ N (fun x => H (goodFP ω α c) x * H (goodFP ω α b) (g (j + 1) x))) ∧
        (∑' j : ℕ, wj (j + 1) *
            integ N (fun x => H (goodFP ω α b) x * H (goodFP ω α c) (g (j + 1) x))) +
          (∑' j : ℕ, wj (j + 1) *
            integ N (fun x => H (goodFP ω α c) x * H (goodFP ω α b) (g (j + 1) x))) ≤
          C * (b : ℝ) ^ (-κ₁) := by
  obtain ⟨ω, α, δ, κ₁, C, hω, hα, hδ, hκ, hmain⟩ :=
    CarryOverlapPower.carry_overlap_power K hK hγ0 hγ1 hdrift
  refine ⟨ω, α, δ, κ₁, C, hω, hα, hδ, hκ, ?_⟩
  intro b c hb hbc hc N hN
  have hbq : (1 : ℚ) ≤ b := by exact_mod_cast hb
  have hcq : (1 : ℚ) ≤ c := le_trans hbq hbc
  have hb0 : (0 : ℝ) < b := by linarith
  have hbc' : (b : ℝ) ≤ c := by exact_mod_cast hbc
  set W := goodFP ω α b with hW
  set W' := goodFP ω α c with hW'
  have hWm : ∀ w ∈ W, (∀ a ∈ w, 1 ≤ a) ∧ IsFirstPassage b w ∧ CarryCount.Good ω α b w :=
    fun w hw => (mem_goodFP hbq).mp hw
  have hW'm : ∀ v ∈ W', (∀ a ∈ v, 1 ≤ a) ∧ IsFirstPassage c v ∧ CarryCount.Good ω α c v :=
    fun v hv => (mem_goodFP hcq).mp hv
  have hmono := lenBound_mono (ω := ω) (by linarith) hb0 hbc'
  have hNW : ∀ w ∈ W, w.length ≤ N := fun w hw =>
    ((length_le_lenBound hbq hw).trans hmono).trans hN
  have hNW' : ∀ v ∈ W', v.length ≤ N := fun v hv => (length_le_lenBound hcq hv).trans hN
  have hall := hmain b c hb hbc hc W W' hWm hW'm N hNW hNW'
  set f₁ : ℕ → ℝ := fun j => wj (j + 1) * integ N (fun x => H W x * H W' (g (j + 1) x))
  set f₂ : ℕ → ℝ := fun j => wj (j + 1) * integ N (fun x => H W' x * H W (g (j + 1) x))
  have hf₁ : ∀ j, 0 ≤ f₁ j := fun j => mul_nonneg (wj_nonneg _)
    (OverlapTail.integ_nonneg N fun x => mul_nonneg (H_nonneg W x) (H_nonneg W' _))
  have hf₂ : ∀ j, 0 ≤ f₂ j := fun j => mul_nonneg (wj_nonneg _)
    (OverlapTail.integ_nonneg N fun x => mul_nonneg (H_nonneg W' x) (H_nonneg W _))
  have hs₁ : ∀ n, ∑ i ∈ range n, f₁ i =
      ∑ j ∈ Icc 1 n, wj j * integ N (fun x => H W x * H W' (g j x)) := fun n =>
    sum_range_succ_eq_Icc (fun j => wj j * integ N (fun x => H W x * H W' (g j x))) n
  have hs₂ : ∀ n, ∑ i ∈ range n, f₂ i =
      ∑ j ∈ Icc 1 n, wj j * integ N (fun x => H W' x * H W (g j x)) := fun n =>
    sum_range_succ_eq_Icc (fun j => wj j * integ N (fun x => H W' x * H W (g j x))) n
  have hb₁ : ∀ n, ∑ i ∈ range n, f₁ i ≤ C * (b : ℝ) ^ (-κ₁) := fun n => by
    have h := hall n
    have h0 : 0 ≤ ∑ i ∈ range n, f₂ i := sum_nonneg fun i _ => hf₂ i
    rw [← hs₁, ← hs₂] at h
    linarith
  have hb₂ : ∀ n, ∑ i ∈ range n, f₂ i ≤ C * (b : ℝ) ^ (-κ₁) := fun n => by
    have h := hall n
    have h0 : 0 ≤ ∑ i ∈ range n, f₁ i := sum_nonneg fun i _ => hf₁ i
    rw [← hs₁, ← hs₂] at h
    linarith
  have hS₁ : Summable f₁ := summable_of_sum_range_le hf₁ hb₁
  have hS₂ : Summable f₂ := summable_of_sum_range_le hf₂ hb₂
  refine ⟨hS₁, hS₂, ?_⟩
  rw [← hS₁.tsum_add hS₂]
  refine Real.tsum_le_of_sum_range_le (fun j => add_nonneg (hf₁ j) (hf₂ j)) fun n => ?_
  rw [sum_add_distrib, hs₁, hs₂]
  exact hall n

end GoodPassages

end CollatzBasins
