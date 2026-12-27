import CollatzBasins.NearShift

/-!
# The sum over lengths and near shifts in the proof of Theorem 6.6

Formal counterpart of the second step of the proof of Theorem 6.6 in Farrior–Sultanow,
*Carry-Potential Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a
Critical 3-Adic Self-Similar Measure*: the near-shift bound of `NearShift` at fixed lengths is
summed over the lengths and over the shifts `1 ≤ j ≤ J` with the weights `w_j = 2·4^{-j}`.

* `integ_eq_lengths`: the overlap integral at one shift splits into the overlaps at fixed lengths;
* `weighted_near_le`: `w_j` times the bound at fixed lengths is at most
  `14 b^{δ+(1+δ)α} 3^{|l-k|/2} 4^θ 2^{θ(2j+1)/K} ρ^{⌊(min(k,l)-2j)/K⌋}`; the weight cancels `4^j`;
* `near_sum_core`: if all length gaps are at most `G` and all lengths at least `L₀`, then
  `Σ_{1≤j≤J} w_j ∫ H_W (H_{W'} ∘ g_{2j})` is at most
  `J n n' · 14 b^{δ+(1+δ)α} 3^{G/2} 4^θ 2^{θ(2J+1)/K} ρ^{⌊(L₀-2J)/K⌋}`, with `n, n'` the numbers of
  lengths, given the conclusions of `raw_contract`;
* `near_sum`: the same with `θ, ρ` from the block drift of Lemma 6.2;
* `near_power`: with `G`, `L₀`, `J` and the numbers of lengths taken from the length range of good
  first passages (`gap_le`, `ceil_le_length`, `card_lengths_le`) and `J = ⌊ε₀ log b⌋`, the near
  shifts contribute `O((1 + log b)^3 b^{ξ₀ - κ₂})`, `ξ₀ = δ + (1+δ)α + (2ω+δ+ωδ) log 3/(2μ_*)`,
  `κ₂ = 3c₀|log ρ'|/(4K)`, `c₀ = 1/(2μ_*)`, `ρ' = max(ρ, 1/2)`, with an explicit constant
  (`sqrt_three_pow_le`, `two_rpow_le`, `rho_pow_le` turn the factors into powers of `b`).
-/

namespace CollatzBasins

namespace NearSum

open Finset OffsetSpacing TiltedAggregation OverlapModel FixedCarry FirstPassage NearShift

/-- The shift weight `w_j = 2·4^{-j}`. -/
noncomputable def wj (j : ℕ) : ℝ := 2 * (1 / 4 : ℝ) ^ j

theorem wj_nonneg (j : ℕ) : 0 ≤ wj j := by unfold wj; positivity

/-- **Splitting by lengths.** -/
theorem integ_eq_lengths (N j : ℕ) (W W' : Finset (List ℕ)) (hW : ∀ w ∈ W, w.length ≤ N)
    (hW' : ∀ v ∈ W', v.length ≤ N) :
    integ N (fun x => H W x * H W' (g j x)) =
      ∑ k ∈ W.image List.length, ∑ l ∈ W'.image List.length, overlapKL j k l W W' := by
  rw [integ_overlap N j W W' hW hW',
    ← sum_fiberwise_of_maps_to (fun w hw => mem_image_of_mem List.length hw)]
  refine sum_congr rfl fun k _ => ?_
  unfold overlapKL
  calc _ = ∑ w ∈ W with w.length = k, ∑ l ∈ W'.image List.length, ∑ v ∈ W' with v.length = l,
        (if Compat j w v then (multiplier w : ℝ) * multiplier v / 3 ^ max w.length v.length
          else 0) :=
        sum_congr rfl fun w _ => by
          rw [sum_fiberwise_of_maps_to (fun v hv => mem_image_of_mem List.length hv)]
    _ = ∑ l ∈ W'.image List.length, ∑ w ∈ W with w.length = k, ∑ v ∈ W' with v.length = l,
        (if Compat j w v then (multiplier w : ℝ) * multiplier v / 3 ^ max w.length v.length
          else 0) := sum_comm
    _ = _ := sum_congr rfl fun l _ => sum_congr rfl fun w hw => sum_congr rfl fun v hv => by
        rw [(mem_filter.mp hw).2, (mem_filter.mp hv).2]

/-- **The weight cancels `4^j`.** -/
theorem weighted_near_le (K : ℕ) {θ ρ α δ b : ℝ} (hρ : 0 ≤ ρ) (hb : 1 ≤ b) (hα : 0 ≤ α)
    (hδ : 0 ≤ δ) (j k l : ℕ) :
    wj j * nearBound K θ ρ α δ b j k l ≤
      14 * b ^ (δ + (1 + δ) * α) * Real.sqrt (3 ^ (max k l - min k l)) *
        ((4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * j + 1) / K) * ρ ^ ((min k l - 2 * j) / K)) := by
  set B := b ^ (δ + (1 + δ) * α) with hB
  set n := max k l - min k l with hn
  set F := (4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * j + 1) / K) * ρ ^ ((min k l - 2 * j) / K) with hF
  have hB1 : 1 ≤ B := Real.one_le_rpow hb (by positivity)
  have hF0 : 0 ≤ F := by rw [hF]; positivity
  have h3 : (1 : ℝ) ≤ 3 ^ n := one_le_pow₀ (by norm_num)
  have hq : (1 / 4 : ℝ) ^ j ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  have hmx : (3 : ℝ) ^ max k l = 3 ^ min k l * 3 ^ n := by
    rw [← pow_add]; congr 1; omega
  have hs : Real.sqrt (3 ^ min k l / 3 ^ max k l) * 3 ^ n = Real.sqrt (3 ^ n) := by
    have e : (3 : ℝ) ^ min k l / 3 ^ max k l = 1 / 3 ^ n := by
      rw [hmx]; field_simp
    have hpos : (0 : ℝ) < 3 ^ n := by positivity
    rw [e, Real.sqrt_div' _ hpos.le, Real.sqrt_one]
    have hsq : Real.sqrt (3 ^ n) * Real.sqrt (3 ^ n) = 3 ^ n := Real.mul_self_sqrt hpos.le
    have hne : Real.sqrt ((3 : ℝ) ^ n) ≠ 0 := (Real.sqrt_pos.mpr hpos).ne'
    field_simp
    linarith [hsq]
  have hw : wj j * (6 * 3 ^ n * 4 ^ j * B + 1) ≤ 14 * B * 3 ^ n := by
    unfold wj
    have e : (2 : ℝ) * (1 / 4) ^ j * (6 * 3 ^ n * 4 ^ j * B + 1) =
        12 * 3 ^ n * B * ((1 / 4) ^ j * 4 ^ j) + 2 * (1 / 4) ^ j := by ring
    rw [e, ← mul_pow, show (1 / 4 : ℝ) * 4 = 1 by norm_num, one_pow, mul_one]
    nlinarith
  unfold nearBound
  rw [← hB, ← hn, ← hF]
  calc wj j * ((6 * 3 ^ n * 4 ^ j * B + 1) * (Real.sqrt (3 ^ min k l / 3 ^ max k l) * F)) =
        (wj j * (6 * 3 ^ n * 4 ^ j * B + 1)) * Real.sqrt (3 ^ min k l / 3 ^ max k l) * F := by
        ring
    _ ≤ (14 * B * 3 ^ n) * Real.sqrt (3 ^ min k l / 3 ^ max k l) * F := by
        gcongr
    _ = 14 * B * Real.sqrt (3 ^ n) * F := by rw [← hs]; ring

/-- **Near shifts, summed** (finite form). -/
theorem near_sum_core {ω α δ : ℝ} {b c s t : ℚ} (hb : 1 ≤ (b : ℝ)) (hbs : b ≤ s) (hsc : s ≤ c)
    (hbt : b ≤ t) (htc : t ≤ c) (hα : 0 ≤ α)
    (hδ : 0 ≤ δ) (hc : (c : ℝ) ≤ (b : ℝ) ^ (1 + δ)) (W W' : Finset (List ℕ))
    (hW : ∀ w ∈ W, (∀ a ∈ w, 1 ≤ a) ∧ IsFirstPassage s w ∧ CarryCount.Good ω α s w)
    (hW' : ∀ v ∈ W', (∀ a ∈ v, 1 ≤ a) ∧ IsFirstPassage t v ∧ CarryCount.Good ω α t v)
    (N : ℕ) (hNW : ∀ w ∈ W, w.length ≤ N) (hNW' : ∀ v ∈ W', v.length ≤ N)
    (J G L₀ : ℕ)
    (hG : ∀ w ∈ W, ∀ v ∈ W', max w.length v.length - min w.length v.length ≤ G)
    (hL : ∀ w ∈ W, ∀ v ∈ W', L₀ ≤ min w.length v.length)
    (K : ℕ) (hK : 1 ≤ K) {θ ρ : ℝ} (hθ : 0 ≤ θ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ ≤ 1)
    (hblock : ∀ s, MassPotential.it (RawContraction.Ek + RawContraction.lam • RawContraction.Dk) K
      (RawContraction.g K θ) s ≤ ρ * RawContraction.g K θ s)
    (hstep : ∀ r s, MassPotential.it (RawContraction.Ek + RawContraction.lam • RawContraction.Dk) r
      (RawContraction.g K θ) s ≤ (4 : ℝ) ^ (θ * r / K) * RawContraction.g K θ s) :
    ∑ j ∈ Icc 1 J, wj j * integ N (fun x => H W x * H W' (g j x)) ≤
      J * (((W.image List.length).card : ℝ) * (W'.image List.length).card) *
        (14 * (b : ℝ) ^ (δ + (1 + δ) * α) * Real.sqrt (3 ^ G) *
          ((4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * J + 1) / K) * ρ ^ ((L₀ - 2 * J) / K))) := by
  set T := 14 * (b : ℝ) ^ (δ + (1 + δ) * α) * Real.sqrt (3 ^ G) *
    ((4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * J + 1) / K) * ρ ^ ((L₀ - 2 * J) / K)) with hT
  have hterm : ∀ j ∈ Icc 1 J, ∀ k ∈ W.image List.length, ∀ l ∈ W'.image List.length,
      wj j * overlapKL j k l W W' ≤ T := by
    intro j hj k hk l hl
    obtain ⟨hj1, hjJ⟩ := mem_Icc.mp hj
    obtain ⟨w, hw, rfl⟩ := mem_image.mp hk
    obtain ⟨v, hv, rfl⟩ := mem_image.mp hl
    have hgap := hG w hw v hv
    have hlow := hL w hw v hv
    calc wj j * overlapKL j w.length v.length W W' ≤
          wj j * nearBound K θ ρ α δ b j w.length v.length :=
          mul_le_mul_of_nonneg_left (near_shift_core hb hbs hsc hbt htc hα hδ hc W W' hW hW' hj1
            _ _ K hK hθ
            hρ0 hρ1 hblock hstep) (wj_nonneg j)
      _ ≤ _ := weighted_near_le K hρ0 hb hα hδ j _ _
      _ ≤ T := by
          rw [hT]
          have h1 : Real.sqrt ((3 : ℝ) ^ (max w.length v.length - min w.length v.length)) ≤
              Real.sqrt (3 ^ G) := Real.sqrt_le_sqrt (pow_le_pow_right₀ (by norm_num) hgap)
          have h2 : (2 : ℝ) ^ (θ * (2 * j + 1) / K) ≤ (2 : ℝ) ^ (θ * (2 * J + 1) / K) := by
            apply Real.rpow_le_rpow_of_exponent_le (by norm_num)
            have hjJ' : (j : ℝ) ≤ J := by exact_mod_cast hjJ
            have hK0 : (0 : ℝ) ≤ K := Nat.cast_nonneg K
            gcongr
          have h3 : ρ ^ ((min w.length v.length - 2 * j) / K) ≤ ρ ^ ((L₀ - 2 * J) / K) :=
            pow_le_pow_of_le_one hρ0 hρ1 (Nat.div_le_div_right (by omega))
          have hB : 0 ≤ (b : ℝ) ^ (δ + (1 + δ) * α) := Real.rpow_nonneg (by linarith) _
          gcongr
  calc ∑ j ∈ Icc 1 J, wj j * integ N (fun x => H W x * H W' (g j x)) =
        ∑ j ∈ Icc 1 J, ∑ k ∈ W.image List.length, ∑ l ∈ W'.image List.length,
          wj j * overlapKL j k l W W' := by
        refine sum_congr rfl fun j _ => ?_
        rw [integ_eq_lengths N j W W' hNW hNW', mul_sum]
        exact sum_congr rfl fun k _ => by rw [mul_sum]
    _ ≤ ∑ _j ∈ Icc 1 J, ∑ _k ∈ W.image List.length, ∑ _l ∈ W'.image List.length, T :=
        sum_le_sum fun j hj => sum_le_sum fun k hk => sum_le_sum fun l hl => hterm j hj k hk l hl
    _ = _ := by
        simp only [sum_const, nsmul_eq_mul, Nat.card_Icc, add_tsub_cancel_right]
        ring

/-- **Near shifts, summed, from the block drift.** -/
theorem near_sum (K : ℕ) (hK : 1 ≤ K) {γ : ℝ} (hγ0 : 0 < γ) (hγ1 : γ < 1)
    (hdrift : ∀ s, s ≠ (0, 0) →
      MassPotential.it RawContraction.Ek K (RawContraction.F K) s ≤ γ * RawContraction.F K s) :
    ∃ θ ρ : ℝ, 0 < θ ∧ θ < 1 ∧ 0 ≤ ρ ∧ ρ < 1 ∧
      ∀ (ω α δ : ℝ) (b c s t : ℚ), 1 ≤ (b : ℝ) → b ≤ s → s ≤ c → b ≤ t → t ≤ c → 0 ≤ α →
        0 ≤ δ → (c : ℝ) ≤ (b : ℝ) ^ (1 + δ) → ∀ W W' : Finset (List ℕ),
        (∀ w ∈ W, (∀ a ∈ w, 1 ≤ a) ∧ IsFirstPassage s w ∧ CarryCount.Good ω α s w) →
        (∀ v ∈ W', (∀ a ∈ v, 1 ≤ a) ∧ IsFirstPassage t v ∧ CarryCount.Good ω α t v) →
        ∀ N : ℕ, (∀ w ∈ W, w.length ≤ N) → (∀ v ∈ W', v.length ≤ N) → ∀ J G L₀ : ℕ,
        (∀ w ∈ W, ∀ v ∈ W', max w.length v.length - min w.length v.length ≤ G) →
        (∀ w ∈ W, ∀ v ∈ W', L₀ ≤ min w.length v.length) →
        ∑ j ∈ Icc 1 J, wj j * integ N (fun x => H W x * H W' (g j x)) ≤
          J * (((W.image List.length).card : ℝ) * (W'.image List.length).card) *
            (14 * (b : ℝ) ^ (δ + (1 + δ) * α) * Real.sqrt (3 ^ G) *
              ((4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * J + 1) / K) * ρ ^ ((L₀ - 2 * J) / K))) := by
  obtain ⟨θ, ρ, hθ0, hθ1, hρ, hblock, hstep⟩ := RawContraction.raw_contract K hK hγ0 hγ1 hdrift
  have hρ0 : 0 ≤ ρ := by
    have h1 := hblock (0, 0)
    have h2 : 0 ≤ MassPotential.it (RawContraction.Ek + RawContraction.lam • RawContraction.Dk) K
        (RawContraction.g K θ) (0, 0) :=
      MassPotential.it_nonneg RawContraction.T_nonneg (fun y => (Real.exp_pos _).le) K (0, 0)
    have h3 : 0 < RawContraction.g K θ (0, 0) := Real.exp_pos _
    by_contra h
    push Not at h
    nlinarith
  exact ⟨θ, ρ, hθ0, hθ1, hρ0, hρ, fun ω α δ b c s t hb hbs hsc hbt htc hα hδ hc W W' hW hW' N hNW
    hNW' J G L₀ hG hL => near_sum_core hb hbs hsc hbt htc hα hδ hc W W' hW hW' N hNW hNW' J G L₀
      hG hL K hK hθ0.le hρ0
    hρ.le hblock hstep⟩

/-! ### Powers of `b` -/

theorem sqrt_three_pow_le {b g : ℝ} (hb : 1 ≤ b) {G : ℕ} (hG : (G : ℝ) ≤ g * Real.log b) :
    Real.sqrt (3 ^ G) ≤ b ^ (g * Real.log 3 / 2) := by
  have hb0 : 0 < b := by linarith
  have e : (3 : ℝ) ^ G = Real.exp (G * Real.log 3 / 2) * Real.exp (G * Real.log 3 / 2) := by
    rw [← Real.exp_add, show (G : ℝ) * Real.log 3 / 2 + G * Real.log 3 / 2 = G * Real.log 3 by
      ring, ← Real.log_pow, Real.exp_log (by positivity)]
  rw [e, Real.sqrt_mul_self (Real.exp_pos _).le, Real.rpow_def_of_pos hb0, Real.exp_le_exp]
  have h3 : 0 < Real.log 3 := Real.log_pos (by norm_num)
  nlinarith

theorem two_rpow_le {θ ε b : ℝ} (K : ℕ) (hK : 1 ≤ K) (hθ : 0 ≤ θ) (hb : 1 ≤ b) {J : ℕ}
    (hJ : (J : ℝ) ≤ ε * Real.log b) :
    (2 : ℝ) ^ (θ * (2 * J + 1) / K) ≤ 2 ^ (θ / K) * b ^ (2 * θ * ε * Real.log 2 / K) := by
  have hb0 : 0 < b := by linarith
  have hK0 : (0 : ℝ) < K := by exact_mod_cast hK
  rw [show θ * (2 * J + 1) / K = θ / K + 2 * θ * J / K by ring,
    Real.rpow_add (by norm_num)]
  gcongr
  rw [Real.rpow_def_of_pos (by norm_num), Real.rpow_def_of_pos hb0, Real.exp_le_exp]
  have h2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have : 2 * θ * J / K * Real.log 2 ≤ 2 * θ * (ε * Real.log b) / K * Real.log 2 := by gcongr
  calc Real.log 2 * (2 * θ * J / K) = 2 * θ * J / K * Real.log 2 := by ring
    _ ≤ 2 * θ * (ε * Real.log b) / K * Real.log 2 := this
    _ = Real.log b * (2 * θ * ε * Real.log 2 / K) := by ring

theorem rho_pow_le {ρ ρ' : ℝ} (hρ0 : 0 ≤ ρ) (hρρ' : ρ ≤ ρ') (hρ'0 : 0 < ρ') (hρ'1 : ρ' < 1)
    (K : ℕ) (hK : 1 ≤ K) {x : ℕ} {c₀ b : ℝ} (hb : 1 ≤ b) (hx : c₀ * Real.log b ≤ x) :
    ρ ^ (x / K) ≤ ρ'⁻¹ * b ^ (c₀ * Real.log ρ' / K) := by
  have hb0 : 0 < b := by linarith
  have hK0 : (0 : ℝ) < K := by exact_mod_cast hK
  have hl : Real.log ρ' < 0 := Real.log_neg hρ'0 hρ'1
  set n := x / K with hn
  have hxn : (x : ℝ) < K * (n + 1) := by
    have h1 := Nat.div_add_mod x K
    have h2 := Nat.mod_lt x (by omega : 0 < K)
    have : x < K * (n + 1) := by rw [hn]; nlinarith
    exact_mod_cast this
  have hnx : (x : ℝ) / K - 1 ≤ n := by
    rw [div_sub_one hK0.ne', div_le_iff₀ hK0]; nlinarith
  calc ρ ^ n ≤ ρ' ^ n := pow_le_pow_left₀ hρ0 hρρ' n
    _ = Real.exp (n * Real.log ρ') := by
        rw [← Real.log_pow, Real.exp_log (by positivity)]
    _ ≤ Real.exp ((x / K - 1) * Real.log ρ') := by
        rw [Real.exp_le_exp]; nlinarith
    _ ≤ Real.exp ((c₀ * Real.log b / K - 1) * Real.log ρ') := by
        rw [Real.exp_le_exp]
        have : c₀ * Real.log b / K ≤ x / K := div_le_div_of_nonneg_right hx hK0.le
        nlinarith
    _ = ρ'⁻¹ * b ^ (c₀ * Real.log ρ' / K) := by
        rw [Real.rpow_def_of_pos hb0, ← Real.exp_log (inv_pos.mpr hρ'0), ← Real.exp_add,
          Real.log_inv]
        congr 1
        ring

/-! ### Lengths of good first passages -/

/-- At most `(1+ω)(1+δ) log b / μ_* + 1` lengths. -/
theorem card_lengths_le {ω α δ : ℝ} {b c s : ℝ} (W : Finset (List ℕ)) (hω : 0 ≤ ω) (hb : 1 ≤ b)
    (hbs : b ≤ s) (hsc : s ≤ c) (hc : c ≤ b ^ (1 + δ)) (hδ : 0 ≤ δ)
    (hW : ∀ w ∈ W, CarryCount.Good ω α s w) :
    ((W.image List.length).card : ℝ) ≤ (1 + ω) * (1 + δ) * Real.log b / CarryCount.muStar + 1 := by
  have hb0 : 0 < b := by linarith
  have hmu := CarryCount.muStar_pos
  have hX : 0 ≤ (1 + ω) * (1 + δ) * Real.log b / CarryCount.muStar := by
    have := Real.log_nonneg hb; positivity
  set U := ⌊(1 + ω) * (1 + δ) * Real.log b / CarryCount.muStar⌋₊ with hU
  have hsub : W.image List.length ⊆ range (U + 1) := by
    intro x hx
    obtain ⟨w, hw, rfl⟩ := mem_image.mp hx
    have h := CarryCount.length_le (by linarith) hb0 hbs hsc hc (hW w hw)
    exact mem_range.mpr (Nat.lt_succ_of_le (Nat.le_floor h))
  calc ((W.image List.length).card : ℝ) ≤ (range (U + 1)).card := by
        exact_mod_cast card_le_card hsub
    _ = U + 1 := by simp
    _ ≤ _ := by gcongr; exact Nat.floor_le hX

/-- Two good words at scales in `[b, c]`: `|ℓ(v) - ℓ(w)| ≤ (2ω+δ+ωδ) log b / μ_*`. -/
theorem gap_le {ω α δ : ℝ} {b c s t : ℝ} {w v : List ℕ} (hω0 : 0 ≤ ω) (hω1 : ω ≤ 1)
    (hb : 1 ≤ b) (hbs : b ≤ s) (hsc : s ≤ c) (hbt : b ≤ t) (htc : t ≤ c) (hc : c ≤ b ^ (1 + δ))
    (hw : CarryCount.Good ω α s w) (hv : CarryCount.Good ω α t v) :
    max w.length v.length - min w.length v.length ≤
      ⌊(2 * ω + δ + ω * δ) * Real.log b / CarryCount.muStar⌋₊ := by
  have hb0 : 0 < b := by linarith
  have h1 := CarryCount.length_diff (by linarith) hω1 hb0 hbs hbt htc hc hw hv
  have h2 := CarryCount.length_diff (by linarith) hω1 hb0 hbt hbs hsc hc hv hw
  apply Nat.le_floor
  rcases le_total w.length v.length with h | h
  · rw [max_eq_right h, min_eq_left h, Nat.cast_sub h]; exact h1
  · rw [max_eq_left h, min_eq_right h, Nat.cast_sub h]; exact h2

/-- Good words at scales `≥ b` have length at least `⌈(1-ω) log b / μ_*⌉`. -/
theorem ceil_le_length {ω α b s : ℝ} {w : List ℕ} (hω1 : ω ≤ 1) (hb : 1 ≤ b) (hbs : b ≤ s)
    (hw : CarryCount.Good ω α s w) :
    ⌈(1 - ω) * Real.log b / CarryCount.muStar⌉₊ ≤ w.length :=
  Nat.ceil_le.mpr (CarryCount.length_ge hω1 (by linarith) hbs hw)

/-! ### The near-shift contribution as a power of `b` -/

/-- The arithmetic that collects the factors in `near_power`. -/
theorem assemble {S J nW nV B s F4 F2 Fr L A ε b1 b2 b3 c2 ρi P : ℝ}
    (hS : S ≤ J * (nW * nV) * (14 * B * s * (F4 * F2 * Fr)))
    (hJ : J ≤ ε * L) (hnW : nW ≤ A * (1 + L)) (hnW0 : 0 ≤ nW)
    (hnV : nV ≤ A * (1 + L)) (hnV0 : 0 ≤ nV) (hs : s ≤ b1) (hs0 : 0 ≤ s)
    (hF2 : F2 ≤ c2 * b2) (hF20 : 0 ≤ F2) (hFr : Fr ≤ ρi * b3) (hFr0 : 0 ≤ Fr) (hB0 : 0 ≤ B)
    (hF40 : 0 ≤ F4) (hL0 : 0 ≤ L) (hε0 : 0 ≤ ε) (hA0 : 0 ≤ A) (hc20 : 0 ≤ c2) (hρi0 : 0 ≤ ρi)
    (hb10 : 0 ≤ b1) (hb20 : 0 ≤ b2) (hb30 : 0 ≤ b3) (hP : B * b1 * b2 * b3 ≤ P) :
    S ≤ 14 * ε * A ^ 2 * F4 * c2 * ρi * (1 + L) ^ 3 * P := by
  have h1 : J * (nW * nV) * (14 * B * s * (F4 * F2 * Fr)) ≤
      (ε * L) * ((A * (1 + L)) * (A * (1 + L))) * (14 * B * b1 * (F4 * (c2 * b2) * (ρi * b3))) := by
    gcongr
  have hL3 : L * (1 + L) ^ 2 ≤ (1 + L) ^ 3 := by
    have e : (1 + L) ^ 3 = L * (1 + L) ^ 2 + (1 + L) ^ 2 := by ring
    rw [e]; exact le_add_of_nonneg_right (sq_nonneg _)
  have e2 : (ε * L) * ((A * (1 + L)) * (A * (1 + L))) * (14 * B * b1 * (F4 * (c2 * b2) * (ρi * b3)))
      = (14 * ε * A ^ 2 * F4 * c2 * ρi) * (L * (1 + L) ^ 2) * (B * b1 * b2 * b3) := by ring
  have hC0 : 0 ≤ 14 * ε * A ^ 2 * F4 * c2 * ρi := by positivity
  have hQ0 : 0 ≤ B * b1 * b2 * b3 := by positivity
  calc S ≤ _ := hS.trans h1
    _ = _ := e2
    _ ≤ (14 * ε * A ^ 2 * F4 * c2 * ρi) * ((1 + L) ^ 3) * (B * b1 * b2 * b3) := by gcongr
    _ ≤ (14 * ε * A ^ 2 * F4 * c2 * ρi) * ((1 + L) ^ 3) * P := by gcongr

/-- **Near shifts as a power of `b`** (first half of the proof of Theorem 6.6). Let
`0 ≤ ω ≤ 1/4`, `0 ≤ ε₀ ≤ 1/(8μ_*)`, `c₀ = 1/(2μ_*)`, `ρ' = max(ρ, 1/2)` and
`2θε₀ log 2 / K ≤ c₀ |log ρ'| / (4K)`. Then the shifts `1 ≤ j ≤ ⌊ε₀ log b⌋` contribute at most
`C (1 + log b)^3 b^{ξ₀ - κ₂}`, with `ξ₀ = δ + (1+δ)α + (2ω+δ+ωδ) log 3 / (2μ_*)`,
`κ₂ = 3c₀|log ρ'|/(4K)` and `C = 14 ε₀ (1 + (1+ω)(1+δ)/μ_*)² 4^θ 2^{θ/K} / ρ'`, given the
conclusions of `raw_contract`. -/
theorem near_power {ω α δ ε₀ : ℝ} {b c s t : ℚ} (hb : 1 ≤ (b : ℝ)) (hbs : b ≤ s) (hsc : s ≤ c)
    (hbt : b ≤ t) (htc : t ≤ c) (hω0 : 0 ≤ ω)
    (hω1 : ω ≤ 1 / 4) (hα : 0 ≤ α) (hδ : 0 ≤ δ) (hc : (c : ℝ) ≤ (b : ℝ) ^ (1 + δ))
    (hε0 : 0 ≤ ε₀) (hε1 : ε₀ ≤ 1 / (8 * CarryCount.muStar)) (W W' : Finset (List ℕ))
    (hW : ∀ w ∈ W, (∀ a ∈ w, 1 ≤ a) ∧ IsFirstPassage s w ∧ CarryCount.Good ω α s w)
    (hW' : ∀ v ∈ W', (∀ a ∈ v, 1 ≤ a) ∧ IsFirstPassage t v ∧ CarryCount.Good ω α t v)
    (N : ℕ) (hNW : ∀ w ∈ W, w.length ≤ N) (hNW' : ∀ v ∈ W', v.length ≤ N)
    (K : ℕ) (hK : 1 ≤ K) {θ ρ : ℝ} (hθ : 0 ≤ θ) (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1)
    (hθε : 2 * θ * ε₀ * Real.log 2 / K ≤
      1 / (2 * CarryCount.muStar) * |Real.log (max ρ (1 / 2))| / (4 * K))
    (hblock : ∀ s, MassPotential.it (RawContraction.Ek + RawContraction.lam • RawContraction.Dk) K
      (RawContraction.g K θ) s ≤ ρ * RawContraction.g K θ s)
    (hstep : ∀ r s, MassPotential.it (RawContraction.Ek + RawContraction.lam • RawContraction.Dk) r
      (RawContraction.g K θ) s ≤ (4 : ℝ) ^ (θ * r / K) * RawContraction.g K θ s) :
    ∑ j ∈ Icc 1 ⌊ε₀ * Real.log b⌋₊, wj j * integ N (fun x => H W x * H W' (g j x)) ≤
      14 * ε₀ * (1 + (1 + ω) * (1 + δ) / CarryCount.muStar) ^ 2 * (4 : ℝ) ^ θ *
        (2 : ℝ) ^ (θ / K) * (max ρ (1 / 2))⁻¹ * (1 + Real.log b) ^ 3 *
        (b : ℝ) ^ (δ + (1 + δ) * α + (2 * ω + δ + ω * δ) * Real.log 3 / (2 * CarryCount.muStar) -
          3 * (1 / (2 * CarryCount.muStar)) * |Real.log (max ρ (1 / 2))| / (4 * K)) := by
  set μ := CarryCount.muStar with hμ
  have hμ0 : 0 < μ := CarryCount.muStar_pos
  set ρ' := max ρ (1 / 2) with hρ'
  have hρ'0 : 0 < ρ' := lt_of_lt_of_le (by norm_num) (le_max_right _ _)
  have hρ'1 : ρ' < 1 := max_lt hρ1 (by norm_num)
  have hρρ' : ρ ≤ ρ' := le_max_left _ _
  have hlρ : Real.log ρ' < 0 := Real.log_neg hρ'0 hρ'1
  have habs : |Real.log ρ'| = -Real.log ρ' := abs_of_neg hlρ
  set L := Real.log b with hL
  have hL0 : 0 ≤ L := Real.log_nonneg hb
  have hb0 : (0 : ℝ) < b := by linarith
  have hbs' : (b : ℝ) ≤ s := by exact_mod_cast hbs
  have hsc' : (s : ℝ) ≤ c := by exact_mod_cast hsc
  have hbt' : (b : ℝ) ≤ t := by exact_mod_cast hbt
  have htc' : (t : ℝ) ≤ c := by exact_mod_cast htc
  have hK0 : (0 : ℝ) < K := by exact_mod_cast hK
  set J := ⌊ε₀ * L⌋₊ with hJdef
  have hJ : (J : ℝ) ≤ ε₀ * L := Nat.floor_le (by positivity)
  set G := ⌊(2 * ω + δ + ω * δ) * L / μ⌋₊ with hGdef
  have hG : (G : ℝ) ≤ (2 * ω + δ + ω * δ) / μ * L := by
    have := Nat.floor_le (show 0 ≤ (2 * ω + δ + ω * δ) * L / μ by positivity)
    calc (G : ℝ) ≤ (2 * ω + δ + ω * δ) * L / μ := this
      _ = (2 * ω + δ + ω * δ) / μ * L := by ring
  set L₀ := ⌈(1 - ω) * L / μ⌉₊ with hL0def
  have hL₀ : (1 - ω) * L / μ ≤ L₀ := Nat.le_ceil _
  -- the length data
  have hgap : ∀ w ∈ W, ∀ v ∈ W', max w.length v.length - min w.length v.length ≤ G :=
    fun w hw v hv => gap_le hω0 (by linarith) hb hbs' hsc' hbt' htc' hc (hW w hw).2.2
      (hW' v hv).2.2
  have hlow : ∀ w ∈ W, ∀ v ∈ W', L₀ ≤ min w.length v.length := fun w hw v hv =>
    le_min (ceil_le_length (by linarith) hb hbs' (hW w hw).2.2)
      (ceil_le_length (by linarith) hb hbt' (hW' v hv).2.2)
  have hεL : ε₀ * L ≤ L / (8 * μ) := by
    have := mul_le_mul_of_nonneg_right hε1 hL0
    calc ε₀ * L ≤ 1 / (8 * μ) * L := this
      _ = L / (8 * μ) := by ring
  have hωL : 3 / 4 * L / μ ≤ (1 - ω) * L / μ := by
    apply div_le_div_of_nonneg_right _ hμ0.le
    exact mul_le_mul_of_nonneg_right (by linarith) hL0
  have h2J : ((2 * J : ℕ) : ℝ) ≤ L₀ := by
    push_cast
    have : L / (8 * μ) * 2 ≤ 3 / 4 * L / μ := by
      have e1 : L / (8 * μ) * 2 = 1 / 4 * (L / μ) := by field_simp; ring
      have e2 : 3 / 4 * L / μ = 3 / 4 * (L / μ) := by ring
      have : 0 ≤ L / μ := div_nonneg hL0 hμ0.le
      rw [e1, e2]; linarith
    linarith
  have hx : 1 / (2 * μ) * L ≤ ((L₀ - 2 * J : ℕ) : ℝ) := by
    rw [Nat.cast_sub (by exact_mod_cast h2J)]
    push_cast
    have e1 : 1 / (2 * μ) * L = 3 / 4 * L / μ - 2 * (L / (8 * μ)) := by field_simp; ring
    linarith
  -- the factors
  have hnW := card_lengths_le W hω0 hb hbs' hsc' hc hδ fun w hw => (hW w hw).2.2
  have hnV := card_lengths_le W' hω0 hb hbt' htc' hc hδ fun v hv => (hW' v hv).2.2
  set A := 1 + (1 + ω) * (1 + δ) / μ with hA
  have hAW : (1 + ω) * (1 + δ) * L / μ + 1 ≤ A * (1 + L) := by
    rw [hA]
    have hX : 0 ≤ (1 + ω) * (1 + δ) / μ := by positivity
    have e : (1 + (1 + ω) * (1 + δ) / μ) * (1 + L) =
        ((1 + ω) * (1 + δ) * L / μ + 1) + (L + (1 + ω) * (1 + δ) / μ) := by ring
    rw [e]
    linarith
  have hsq := sqrt_three_pow_le hb hG
  have h2 := two_rpow_le (ε := ε₀) K hK hθ hb hJ
  have hρp := rho_pow_le hρ0 hρρ' hρ'0 hρ'1 K hK hb hx
  have hmain := near_sum_core hb hbs hsc hbt htc hα hδ hc W W' hW hW' N hNW hNW' J G L₀ hgap hlow
    K hK hθ hρ0
    hρ1.le hblock hstep
  set B := (b : ℝ) ^ (δ + (1 + δ) * α) with hB
  have hB0 : 0 ≤ B := Real.rpow_nonneg hb0.le _
  set e1 := (2 * ω + δ + ω * δ) / μ * Real.log 3 / 2 with he1
  set e2 := 2 * θ * ε₀ * Real.log 2 / K with he2
  set e3 := 1 / (2 * μ) * Real.log ρ' / K with he3
  have hb1 : 0 ≤ (b : ℝ) ^ e1 := Real.rpow_nonneg hb0.le _
  have hb2 : 0 ≤ (b : ℝ) ^ e2 := Real.rpow_nonneg hb0.le _
  have hb3 : 0 ≤ (b : ℝ) ^ e3 := Real.rpow_nonneg hb0.le _
  have hnW0 : (0 : ℝ) ≤ (W.image List.length).card := Nat.cast_nonneg _
  have hnV0 : (0 : ℝ) ≤ (W'.image List.length).card := Nat.cast_nonneg _
  have hexp : δ + (1 + δ) * α + e1 + e2 + e3 ≤
      δ + (1 + δ) * α + (2 * ω + δ + ω * δ) * Real.log 3 / (2 * μ) -
        3 * (1 / (2 * μ)) * |Real.log ρ'| / (4 * K) := by
    have q1 : e1 = (2 * ω + δ + ω * δ) * Real.log 3 / (2 * μ) := by rw [he1]; field_simp
    have q2 : e3 = -(1 / (2 * μ) * |Real.log ρ'| / K) := by rw [he3, habs]; ring
    have q3 : 1 / (2 * μ) * |Real.log ρ'| / (4 * K) = (1 / (2 * μ) * |Real.log ρ'| / K) / 4 := by
      field_simp
    have q4 : 3 * (1 / (2 * μ)) * |Real.log ρ'| / (4 * K) =
        3 * ((1 / (2 * μ) * |Real.log ρ'| / K) / 4) := by field_simp
    rw [q3] at hθε
    rw [q1, q2, q4]
    linarith
  have hpow : B * (b : ℝ) ^ e1 * (b : ℝ) ^ e2 * (b : ℝ) ^ e3 ≤
      (b : ℝ) ^ (δ + (1 + δ) * α + (2 * ω + δ + ω * δ) * Real.log 3 / (2 * μ) -
        3 * (1 / (2 * μ)) * |Real.log ρ'| / (4 * K)) := by
    rw [hB, ← Real.rpow_add hb0, ← Real.rpow_add hb0, ← Real.rpow_add hb0]
    exact Real.rpow_le_rpow_of_exponent_le hb hexp
  have hA0 : 0 ≤ A := by rw [hA]; positivity
  have hnW1 := hnW.trans hAW
  have hnV1 := hnV.trans hAW
  clear_value μ ρ' L J G L₀ A B e1 e2 e3
  exact assemble hmain hJ hnW1 hnW0 hnV1 hnV0 hsq
    (Real.sqrt_nonneg _) h2 (Real.rpow_nonneg (by norm_num) _) hρp (pow_nonneg hρ0 _) hB0
    (Real.rpow_nonneg (by norm_num) _) hL0 hε0 hA0 (Real.rpow_nonneg (by norm_num) _)
    (inv_nonneg.mpr hρ'0.le) hb1 hb2 hb3 hpow

end NearSum

end CollatzBasins
