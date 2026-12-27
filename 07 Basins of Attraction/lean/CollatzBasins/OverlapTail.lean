import CollatzBasins.NearSum

/-!
# The shift tail and the overlap at one assignment of scales

Formal counterpart of the end of the proof of Theorem 6.6 in Farrior–Sultanow,
*Carry-Potential Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a
Critical 3-Adic Self-Similar Measure*: the shifts `j > J` are bounded by Cauchy–Schwarz and the
`L²` bound of `OverlapModel`, and added to the near shifts of `NearSum`.

* `sum_wj_Ioc_le`: `Σ_{J<j≤n} w_j ≤ (2/3) 4^{-J}`;
* `tail_le`: for families with positive exponents and `V_w ≤ B`, `V_v ≤ B'`, the shifts
  `J < j ≤ n` contribute at most `(2/3) 4^{-J} n n' (π²/2)(1 + B)(1 + B')`;
* `tail_power`: for good first passages over levels in `[b, c]` and `J = ⌊ε₀ log b⌋`, with
  `V ≤ s^α ≤ b^{(1+δ)α}` in place of the record moments, the tail is at most
  `(32/3)(π²/2) A² (1 + log b)² b^{2(1+δ)α - ε₀ log 4}`, `A = 1 + (1+ω)(1+δ)/μ_*`;
* `overlap_power`: the weighted overlap `Σ_{1≤j≤n} w_j ∫ H_W (H_{W'} ∘ g_{2j})`, for every `n`,
  is at most the near-shift bound of `near_power` plus the tail bound.
-/

namespace CollatzBasins

namespace OverlapTail

open Finset OffsetSpacing TiltedAggregation OverlapModel FirstPassage NearSum

/-! ### Weights -/

theorem sum_quarter_Ioc (J d : ℕ) :
    ∑ j ∈ Ioc J (J + d), (1 / 4 : ℝ) ^ j = ((1 / 4) ^ J - (1 / 4) ^ (J + d)) / 3 := by
  induction d with
  | zero => simp
  | succ d ih =>
    rw [← add_assoc, sum_Ioc_succ_top (by omega), ih]
    ring

theorem sum_wj_Ioc_le (J n : ℕ) : ∑ j ∈ Ioc J n, wj j ≤ 2 / 3 * (1 / 4 : ℝ) ^ J := by
  rcases le_or_gt n J with h | h
  · rw [Ioc_eq_empty_of_le h, sum_empty]
    positivity
  · obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le h.le
    unfold wj
    rw [← mul_sum, sum_quarter_Ioc]
    have : (0 : ℝ) ≤ (1 / 4) ^ (J + d) := by positivity
    linarith

/-! ### The tail -/

theorem integ_nonneg (N : ℕ) {f : ℕ → ℝ} (hf : ∀ x, 0 ≤ f x) : 0 ≤ integ N f := by
  unfold integ
  exact div_nonneg (sum_nonneg fun x _ => hf x) (by positivity)

/-- **One far shift.** `∫ H_W (H_{W'} ∘ g_{2j}) ≤ n n' (π²/2)(1 + B)(1 + B')`. -/
theorem far_shift_le (N j : ℕ) (W W' : Finset (List ℕ)) (hNW : ∀ w ∈ W, w.length ≤ N)
    (hNW' : ∀ v ∈ W', v.length ≤ N) (hpW : ∀ w ∈ W, ∀ a ∈ w, 1 ≤ a)
    (hpW' : ∀ v ∈ W', ∀ a ∈ v, 1 ≤ a) {B B' : ℝ} (hB0 : 0 ≤ B) (hB'0 : 0 ≤ B')
    (hB : ∀ w ∈ W, (normOffset w : ℝ) ≤ B) (hB' : ∀ v ∈ W', (normOffset v : ℝ) ≤ B') :
    integ N (fun x => H W x * H W' (g j x)) ≤
      ((W.image List.length).card : ℝ) * (W'.image List.length).card * (Real.pi ^ 2 / 2) *
        ((1 + B) * (1 + B')) := by
  set n : ℝ := ((W.image List.length).card : ℝ)
  set n' : ℝ := ((W'.image List.length).card : ℝ)
  set P : ℝ := Real.pi ^ 2 / 2
  have hn : 0 ≤ n := Nat.cast_nonneg _
  have hn' : 0 ≤ n' := Nat.cast_nonneg _
  have hP : 0 ≤ P := by positivity
  set X := integ N (fun x => H W x ^ 2)
  set X' := integ N (fun x => H W' x ^ 2)
  have hX0 : 0 ≤ X := integ_nonneg N fun x => sq_nonneg _
  have hX'0 : 0 ≤ X' := integ_nonneg N fun x => sq_nonneg _
  have hX : X ≤ n ^ 2 * (P * (1 + B ^ 2)) := integ_sq_le_uniform N W hNW hpW B hB
  have hX' : X' ≤ n' ^ 2 * (P * (1 + B' ^ 2)) := integ_sq_le_uniform N W' hNW' hpW' B' hB'
  have hsq1 : 1 + B ^ 2 ≤ (1 + B) ^ 2 := by nlinarith
  have hsq2 : 1 + B' ^ 2 ≤ (1 + B') ^ 2 := by nlinarith
  have hprod : X * X' ≤ (n * n' * P * ((1 + B) * (1 + B'))) ^ 2 := by
    calc X * X' ≤ (n ^ 2 * (P * (1 + B ^ 2))) * (n' ^ 2 * (P * (1 + B' ^ 2))) :=
          mul_le_mul hX hX' hX'0 (by positivity)
      _ ≤ (n ^ 2 * (P * (1 + B) ^ 2)) * (n' ^ 2 * (P * (1 + B') ^ 2)) := by gcongr
      _ = (n * n' * P * ((1 + B) * (1 + B'))) ^ 2 := by ring
  calc integ N (fun x => H W x * H W' (g j x)) ≤ Real.sqrt X * Real.sqrt X' :=
        integ_overlap_le N j W W' hNW'
    _ = Real.sqrt (X * X') := (Real.sqrt_mul hX0 X').symm
    _ ≤ Real.sqrt ((n * n' * P * ((1 + B) * (1 + B'))) ^ 2) := Real.sqrt_le_sqrt hprod
    _ = n * n' * P * ((1 + B) * (1 + B')) := Real.sqrt_sq (by positivity)

/-- **The shift tail.** -/
theorem tail_le (N J n : ℕ) (W W' : Finset (List ℕ)) (hNW : ∀ w ∈ W, w.length ≤ N)
    (hNW' : ∀ v ∈ W', v.length ≤ N) (hpW : ∀ w ∈ W, ∀ a ∈ w, 1 ≤ a)
    (hpW' : ∀ v ∈ W', ∀ a ∈ v, 1 ≤ a) {B B' : ℝ} (hB0 : 0 ≤ B) (hB'0 : 0 ≤ B')
    (hB : ∀ w ∈ W, (normOffset w : ℝ) ≤ B) (hB' : ∀ v ∈ W', (normOffset v : ℝ) ≤ B') :
    ∑ j ∈ Ioc J n, wj j * integ N (fun x => H W x * H W' (g j x)) ≤
      2 / 3 * (1 / 4 : ℝ) ^ J * (((W.image List.length).card : ℝ) * (W'.image List.length).card *
        (Real.pi ^ 2 / 2) * ((1 + B) * (1 + B'))) := by
  set Y := ((W.image List.length).card : ℝ) * (W'.image List.length).card * (Real.pi ^ 2 / 2) *
    ((1 + B) * (1 + B'))
  have hY0 : 0 ≤ Y := by positivity
  calc ∑ j ∈ Ioc J n, wj j * integ N (fun x => H W x * H W' (g j x)) ≤
        ∑ j ∈ Ioc J n, wj j * Y := sum_le_sum fun j _ =>
          mul_le_mul_of_nonneg_left (far_shift_le N j W W' hNW hNW' hpW hpW' hB0 hB'0 hB hB')
            (wj_nonneg j)
    _ = (∑ j ∈ Ioc J n, wj j) * Y := by rw [sum_mul]
    _ ≤ 2 / 3 * (1 / 4 : ℝ) ^ J * Y := mul_le_mul_of_nonneg_right (sum_wj_Ioc_le J n) hY0

/-! ### The tail as a power of `b` -/

theorem quarter_pow_le {ε b : ℝ} (hb : 1 ≤ b) :
    (1 / 4 : ℝ) ^ ⌊ε * Real.log b⌋₊ ≤ 4 * b ^ (-(ε * Real.log 4)) := by
  have hb0 : 0 < b := by linarith
  have hJ := Nat.lt_floor_add_one (ε * Real.log b)
  have h4 : 0 < Real.log 4 := Real.log_pos (by norm_num)
  calc (1 / 4 : ℝ) ^ ⌊ε * Real.log b⌋₊ = Real.exp (-(⌊ε * Real.log b⌋₊ * Real.log 4)) := by
        rw [Real.exp_neg, ← Real.log_pow, Real.exp_log (by positivity), one_div, inv_pow]
    _ ≤ Real.exp (-((ε * Real.log b - 1) * Real.log 4)) := by
        rw [Real.exp_le_exp, neg_le_neg_iff]
        exact mul_le_mul_of_nonneg_right (by linarith) h4.le
    _ = 4 * b ^ (-(ε * Real.log 4)) := by
        rw [Real.rpow_def_of_pos hb0, show (4 : ℝ) = Real.exp (Real.log 4) from
          (Real.exp_log (by norm_num)).symm, ← Real.exp_add, Real.exp_log (by norm_num)]
        congr 1
        ring

/-- Offsets of good words at levels in `[b, c]`, `c ≤ b^{1+δ}`: `V ≤ b^{(1+δ)α}`. -/
theorem offset_le {ω α δ : ℝ} {b c s : ℝ} {w : List ℕ} (hb : 1 ≤ b) (hbs : b ≤ s) (hsc : s ≤ c)
    (hc : c ≤ b ^ (1 + δ)) (hα : 0 ≤ α) (hw : CarryCount.Good ω α s w) :
    (normOffset w : ℝ) ≤ b ^ ((1 + δ) * α) := by
  have hb0 : 0 < b := by linarith
  calc (normOffset w : ℝ) ≤ s ^ α := hw.2.2
    _ ≤ c ^ α := Real.rpow_le_rpow (by linarith) hsc hα
    _ ≤ (b ^ (1 + δ)) ^ α := Real.rpow_le_rpow (by linarith) hc hα
    _ = b ^ ((1 + δ) * α) := by rw [← Real.rpow_mul hb0.le]

/-- The arithmetic of `tail_power`. -/
theorem assemble_tail {S Q nW nV P B A L E : ℝ} (hS : S ≤ 2 / 3 * Q * (nW * nV * P * ((1 + B) * (1 + B))))
    (hQ : Q ≤ 4 * E) (hnW : nW ≤ A * (1 + L)) (hnW0 : 0 ≤ nW) (hnV : nV ≤ A * (1 + L))
    (hnV0 : 0 ≤ nV) (hP : 0 ≤ P) (hB1 : 1 ≤ B) (hA0 : 0 ≤ A) (hL0 : 0 ≤ L) (hE0 : 0 ≤ E) :
    S ≤ 32 / 3 * P * A ^ 2 * (1 + L) ^ 2 * (B ^ 2 * E) := by
  have h1 : (1 + B) * (1 + B) ≤ 4 * B ^ 2 := by nlinarith
  have h2 : 2 / 3 * Q * (nW * nV * P * ((1 + B) * (1 + B))) ≤
      2 / 3 * (4 * E) * ((A * (1 + L)) * (A * (1 + L)) * P * (4 * B ^ 2)) := by
    gcongr
  calc S ≤ _ := hS.trans h2
    _ = 32 / 3 * P * A ^ 2 * (1 + L) ^ 2 * (B ^ 2 * E) := by ring

/-- **The tail as a power of `b`.** -/
theorem tail_power {ω α δ ε₀ : ℝ} {b c s t : ℚ} (hb : 1 ≤ (b : ℝ)) (hbs : b ≤ s) (hsc : s ≤ c)
    (hbt : b ≤ t) (htc : t ≤ c) (hω0 : 0 ≤ ω) (hα : 0 ≤ α) (hδ : 0 ≤ δ)
    (hc : (c : ℝ) ≤ (b : ℝ) ^ (1 + δ)) (W W' : Finset (List ℕ))
    (hW : ∀ w ∈ W, (∀ a ∈ w, 1 ≤ a) ∧ IsFirstPassage s w ∧ CarryCount.Good ω α s w)
    (hW' : ∀ v ∈ W', (∀ a ∈ v, 1 ≤ a) ∧ IsFirstPassage t v ∧ CarryCount.Good ω α t v)
    (N : ℕ) (hNW : ∀ w ∈ W, w.length ≤ N) (hNW' : ∀ v ∈ W', v.length ≤ N) (n : ℕ) :
    ∑ j ∈ Ioc ⌊ε₀ * Real.log b⌋₊ n, wj j * integ N (fun x => H W x * H W' (g j x)) ≤
      32 / 3 * (Real.pi ^ 2 / 2) * (1 + (1 + ω) * (1 + δ) / CarryCount.muStar) ^ 2 *
        (1 + Real.log b) ^ 2 * (b : ℝ) ^ (2 * ((1 + δ) * α) - ε₀ * Real.log 4) := by
  have hb0 : (0 : ℝ) < b := by linarith
  have hbs' : (b : ℝ) ≤ s := by exact_mod_cast hbs
  have hsc' : (s : ℝ) ≤ c := by exact_mod_cast hsc
  have hbt' : (b : ℝ) ≤ t := by exact_mod_cast hbt
  have htc' : (t : ℝ) ≤ c := by exact_mod_cast htc
  have hμ0 := CarryCount.muStar_pos
  set L := Real.log b with hL
  have hL0 : 0 ≤ L := Real.log_nonneg hb
  set B := (b : ℝ) ^ ((1 + δ) * α) with hB
  have hB1 : 1 ≤ B := Real.one_le_rpow hb (by positivity)
  have htail := tail_le N ⌊ε₀ * L⌋₊ n W W' hNW hNW' (fun w hw => (hW w hw).1)
    (fun v hv => (hW' v hv).1) (by linarith) (by linarith)
    (fun w hw => offset_le hb hbs' hsc' hc hα (hW w hw).2.2)
    (fun v hv => offset_le hb hbt' htc' hc hα (hW' v hv).2.2)
  have hQ := quarter_pow_le hb (ε := ε₀)
  have hnW := card_lengths_le W hω0 hb hbs' hsc' hc hδ fun w hw => (hW w hw).2.2
  have hnV := card_lengths_le W' hω0 hb hbt' htc' hc hδ fun v hv => (hW' v hv).2.2
  set A := 1 + (1 + ω) * (1 + δ) / CarryCount.muStar with hA
  have hAW : (1 + ω) * (1 + δ) * L / CarryCount.muStar + 1 ≤ A * (1 + L) := by
    rw [hA]
    have hX : 0 ≤ (1 + ω) * (1 + δ) / CarryCount.muStar := by positivity
    have e : (1 + (1 + ω) * (1 + δ) / CarryCount.muStar) * (1 + L) =
        ((1 + ω) * (1 + δ) * L / CarryCount.muStar + 1) +
          (L + (1 + ω) * (1 + δ) / CarryCount.muStar) := by ring
    rw [e]
    linarith
  have hA0 : 0 ≤ A := by rw [hA]; positivity
  have hfin := assemble_tail htail hQ (hnW.trans hAW) (Nat.cast_nonneg _)
    (hnV.trans hAW) (Nat.cast_nonneg _) (by positivity) hB1 hA0 hL0 (Real.rpow_nonneg hb0.le _)
  have hpow : B ^ 2 * (b : ℝ) ^ (-(ε₀ * Real.log 4)) =
      (b : ℝ) ^ (2 * ((1 + δ) * α) - ε₀ * Real.log 4) := by
    rw [hB, ← Real.rpow_natCast, ← Real.rpow_mul hb0.le, ← Real.rpow_add hb0]
    congr 1
    push_cast
    ring
  rw [hpow] at hfin
  exact hfin

/-! ### One assignment of scales -/

/-- **The weighted overlap at one assignment of scales.** For every `n`, the weighted overlap
`Σ_{1≤j≤n} w_j ∫ H_W (H_{W'} ∘ g_{2j})` is at most the near-shift bound of `near_power` plus the
tail bound of `tail_power`, given the conclusions of `raw_contract`. -/
theorem overlap_power {ω α δ ε₀ : ℝ} {b c s t : ℚ} (hb : 1 ≤ (b : ℝ)) (hbs : b ≤ s)
    (hsc : s ≤ c) (hbt : b ≤ t) (htc : t ≤ c) (hω0 : 0 ≤ ω) (hω1 : ω ≤ 1 / 4) (hα : 0 ≤ α)
    (hδ : 0 ≤ δ) (hc : (c : ℝ) ≤ (b : ℝ) ^ (1 + δ)) (hε0 : 0 ≤ ε₀)
    (hε1 : ε₀ ≤ 1 / (8 * CarryCount.muStar)) (W W' : Finset (List ℕ))
    (hW : ∀ w ∈ W, (∀ a ∈ w, 1 ≤ a) ∧ IsFirstPassage s w ∧ CarryCount.Good ω α s w)
    (hW' : ∀ v ∈ W', (∀ a ∈ v, 1 ≤ a) ∧ IsFirstPassage t v ∧ CarryCount.Good ω α t v)
    (N : ℕ) (hNW : ∀ w ∈ W, w.length ≤ N) (hNW' : ∀ v ∈ W', v.length ≤ N)
    (K : ℕ) (hK : 1 ≤ K) {θ ρ : ℝ} (hθ : 0 ≤ θ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1)
    (hθε : 2 * θ * ε₀ * Real.log 2 / K ≤
      1 / (2 * CarryCount.muStar) * |Real.log (max ρ (1 / 2))| / (4 * K))
    (hblock : ∀ s, MassPotential.it (RawContraction.Ek + RawContraction.lam • RawContraction.Dk) K
      (RawContraction.g K θ) s ≤ ρ * RawContraction.g K θ s)
    (hstep : ∀ r s, MassPotential.it (RawContraction.Ek + RawContraction.lam • RawContraction.Dk) r
      (RawContraction.g K θ) s ≤ (4 : ℝ) ^ (θ * r / K) * RawContraction.g K θ s) (n : ℕ) :
    ∑ j ∈ Icc 1 n, wj j * integ N (fun x => H W x * H W' (g j x)) ≤
      14 * ε₀ * (1 + (1 + ω) * (1 + δ) / CarryCount.muStar) ^ 2 * (4 : ℝ) ^ θ *
        (2 : ℝ) ^ (θ / K) * (max ρ (1 / 2))⁻¹ * (1 + Real.log b) ^ 3 *
        (b : ℝ) ^ (δ + (1 + δ) * α + (2 * ω + δ + ω * δ) * Real.log 3 / (2 * CarryCount.muStar) -
          3 * (1 / (2 * CarryCount.muStar)) * |Real.log (max ρ (1 / 2))| / (4 * K)) +
      32 / 3 * (Real.pi ^ 2 / 2) * (1 + (1 + ω) * (1 + δ) / CarryCount.muStar) ^ 2 *
        (1 + Real.log b) ^ 2 * (b : ℝ) ^ (2 * ((1 + δ) * α) - ε₀ * Real.log 4) := by
  set J := ⌊ε₀ * Real.log b⌋₊
  have hnn : ∀ j, 0 ≤ wj j * integ N (fun x => H W x * H W' (g j x)) :=
    fun j => mul_nonneg (wj_nonneg j)
      (integ_nonneg N fun x => mul_nonneg (H_nonneg W x) (H_nonneg W' _))
  have hsplit : Icc 1 n ⊆ Icc 1 J ∪ Ioc J n := by
    intro j hj
    obtain ⟨h1, h2⟩ := mem_Icc.mp hj
    rcases le_or_gt j J with h | h
    · exact mem_union_left _ (mem_Icc.mpr ⟨h1, h⟩)
    · exact mem_union_right _ (mem_Ioc.mpr ⟨h, h2⟩)
  have hdisj : Disjoint (Icc 1 J) (Ioc J n) := by
    rw [disjoint_left]
    intro j hj hj'
    have := (mem_Icc.mp hj).2
    have := (mem_Ioc.mp hj').1
    omega
  calc ∑ j ∈ Icc 1 n, wj j * integ N (fun x => H W x * H W' (g j x)) ≤
        ∑ j ∈ Icc 1 J ∪ Ioc J n, wj j * integ N (fun x => H W x * H W' (g j x)) :=
        sum_le_sum_of_subset_of_nonneg hsplit fun j _ _ => hnn j
    _ = _ := sum_union hdisj
    _ ≤ _ := add_le_add
        (near_power hb hbs hsc hbt htc hω0 hω1 hα hδ hc hε0 hε1 W W' hW hW' N hNW hNW' K hK hθ
          hρ0 hρ1 hθε hblock hstep)
        (tail_power (ε₀ := ε₀) hb hbs hsc hbt htc hω0 hα hδ hc W W' hW hW' N hNW hNW' n)

end OverlapTail

end CollatzBasins
