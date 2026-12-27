import CollatzBasins.OverlapTail

/-!
# Theorem 6.6: power-saving cylinder overlaps (given Lemma 6.2)

Formal counterpart of Theorem 6.6 in Farrior–Sultanow, *Carry-Potential Contraction and
Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic Self-Similar
Measure*, in the finite model of `OverlapModel` and given the block drift of Lemma 6.2: the
parameters are chosen, the logarithmic factors are absorbed into a small power of `b`, and the
two assignments of the levels are added.

* `exists_params`: `ε₀`, `m = min(κ₂, ε₀ log 4)` and `t = ω = α = δ` with the inequalities used
  below, from `θ ≤ 1`, `μ_* > 0` and `|log ρ'| > 0`;
* `near_exponent_le`, `tail_exponent_le`: with `ω = α = δ = t`, both exponents are at most
  `-3m/4`;
* `one_add_log_le`: `1 + log b ≤ (1 + 1/η) b^η`;
* `carry_overlap_power`: for every `K ≥ 1` and `γ ∈ (0,1)` with the block drift of Lemma 6.2,
  there are `ω, α, δ, κ₁ > 0` and `C` such that for `1 ≤ b ≤ c ≤ b^{1+δ}`, all finite families
  `W`, `W'` of good first passages over `b` and over `c` with positive exponents, every depth `N`
  and every number of shifts `n`,
  `Σ_{1≤j≤n} w_j (∫ H_W (H_{W'} ∘ g_{2j}) + ∫ H_{W'} (H_W ∘ g_{2j})) ≤ C b^{-κ₁}`.
-/

namespace CollatzBasins

namespace CarryOverlapPower

open Finset OffsetSpacing TiltedAggregation OverlapModel FirstPassage NearSum OverlapTail

/-! ### The parameters -/

theorem exists_params {μ lam θ : ℝ} (K : ℕ) (hK : 1 ≤ K) (hμ : 0 < μ) (hlam : 0 < lam)
    (hθ1 : θ ≤ 1) :
    ∃ ε₀ t m : ℝ, 0 < ε₀ ∧ ε₀ ≤ 1 / (8 * μ) ∧
      2 * θ * ε₀ * Real.log 2 / K ≤ 1 / (2 * μ) * lam / (4 * K) ∧
      0 < m ∧ m ≤ 3 * (1 / (2 * μ)) * lam / (4 * K) ∧ m ≤ ε₀ * Real.log 4 ∧
      0 < t ∧ t ≤ 1 / 4 ∧ t * (16 + 8 * (Real.log 3 / μ)) ≤ m := by
  have hK0 : (0 : ℝ) < K := by exact_mod_cast hK
  have hl2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hl3 : 0 < Real.log 3 := Real.log_pos (by norm_num)
  have hl4 : 0 < Real.log 4 := Real.log_pos (by norm_num)
  set ε₀ := min (1 / (8 * μ)) (1 / (2 * μ) * lam / (8 * Real.log 2)) with hε
  have hε0 : 0 < ε₀ := lt_min (by positivity) (by positivity)
  have hε1 : ε₀ ≤ 1 / (8 * μ) := min_le_left _ _
  have hε2 : ε₀ ≤ 1 / (2 * μ) * lam / (8 * Real.log 2) := min_le_right _ _
  set m := min (3 * (1 / (2 * μ)) * lam / (4 * K)) (ε₀ * Real.log 4) with hm
  have hm0 : 0 < m := lt_min (by positivity) (by positivity)
  set Q := 16 + 8 * (Real.log 3 / μ) with hQ
  have hQ0 : 0 < Q := by positivity
  set t := min (1 / 4) (m / Q) with ht
  have ht0 : 0 < t := lt_min (by norm_num) (by positivity)
  refine ⟨ε₀, t, m, hε0, hε1, ?_, hm0, min_le_left _ _, min_le_right _ _, ht0, min_le_left _ _, ?_⟩
  · have h1 : 2 * θ * ε₀ * Real.log 2 ≤ 2 * ε₀ * Real.log 2 := by
      have : 0 ≤ ε₀ * Real.log 2 := by positivity
      nlinarith
    have h2 : 2 * ε₀ * Real.log 2 ≤ 1 / (2 * μ) * lam / 4 := by
      have := mul_le_mul_of_nonneg_left hε2 (show (0 : ℝ) ≤ 2 * Real.log 2 by positivity)
      calc 2 * ε₀ * Real.log 2 = 2 * Real.log 2 * ε₀ := by ring
        _ ≤ 2 * Real.log 2 * (1 / (2 * μ) * lam / (8 * Real.log 2)) := this
        _ = 1 / (2 * μ) * lam / 4 := by field_simp; ring
    calc 2 * θ * ε₀ * Real.log 2 / K ≤ (1 / (2 * μ) * lam / 4) / K :=
          div_le_div_of_nonneg_right (h1.trans h2) hK0.le
      _ = 1 / (2 * μ) * lam / (4 * K) := by field_simp
  · calc t * Q ≤ m / Q * Q := mul_le_mul_of_nonneg_right (min_le_right _ _) hQ0.le
      _ = m := div_mul_cancel₀ m hQ0.ne'

/-- With `ω = α = δ = t`, the near-shift exponent is at most `-3m/4`. -/
theorem near_exponent_le {t μ m k2 : ℝ} (hμ : 0 < μ) (ht0 : 0 ≤ t) (ht1 : t ≤ 1 / 4)
    (htm : t * (16 + 8 * (Real.log 3 / μ)) ≤ m) (hmk : m ≤ k2) :
    t + (1 + t) * t + (2 * t + t + t * t) * Real.log 3 / (2 * μ) - k2 ≤ -(3 * m / 4) := by
  set u := Real.log 3 / μ with hu
  have hu0 : 0 ≤ u := div_nonneg (Real.log_nonneg (by norm_num)) hμ.le
  have e : (2 * t + t + t * t) * Real.log 3 / (2 * μ) = (3 * t + t * t) * u / 2 := by
    rw [hu]; field_simp; ring
  rw [e]
  have h1 : t * t ≤ t / 4 := by nlinarith
  have h2 : t * t * u ≤ t / 4 * u := mul_le_mul_of_nonneg_right h1 hu0
  have h3 : 0 ≤ t * u := mul_nonneg ht0 hu0
  linarith

/-- With `ω = α = δ = t`, the tail exponent is at most `-3m/4`. -/
theorem tail_exponent_le {t μ m ε₀ : ℝ} (hμ : 0 < μ) (ht0 : 0 ≤ t) (ht1 : t ≤ 1 / 4)
    (htm : t * (16 + 8 * (Real.log 3 / μ)) ≤ m) (hmε : m ≤ ε₀ * Real.log 4) :
    2 * ((1 + t) * t) - ε₀ * Real.log 4 ≤ -(3 * m / 4) := by
  have hu0 : 0 ≤ t * (Real.log 3 / μ) := mul_nonneg ht0 (div_nonneg
    (Real.log_nonneg (by norm_num)) hμ.le)
  have h1 : t * t ≤ t / 4 := by nlinarith
  linarith

/-! ### Logarithms -/

theorem one_add_log_le {b η : ℝ} (hb : 1 ≤ b) (hη : 0 < η) :
    1 + Real.log b ≤ (1 + 1 / η) * b ^ η := by
  have hb0 : 0 < b := by linarith
  have hbη : 1 ≤ b ^ η := Real.one_le_rpow hb hη.le
  have hlog : η * Real.log b ≤ b ^ η - 1 := by
    have := Real.log_le_sub_one_of_pos (Real.rpow_pos_of_pos hb0 η)
    rwa [Real.log_rpow hb0] at this
  have h2 : Real.log b ≤ b ^ η / η := by
    rw [le_div_iff₀ hη]; linarith
  calc 1 + Real.log b ≤ b ^ η + b ^ η / η := by linarith
    _ = (1 + 1 / η) * b ^ η := by field_simp

theorem one_add_log_cube_le {b η : ℝ} (hb : 1 ≤ b) (hη : 0 < η) :
    (1 + Real.log b) ^ 3 ≤ (1 + 1 / η) ^ 3 * b ^ (3 * η) := by
  have hb0 : 0 < b := by linarith
  have h0 : 0 ≤ 1 + Real.log b := by have := Real.log_nonneg hb; linarith
  calc (1 + Real.log b) ^ 3 ≤ ((1 + 1 / η) * b ^ η) ^ 3 :=
        pow_le_pow_left₀ h0 (one_add_log_le hb hη) 3
    _ = (1 + 1 / η) ^ 3 * b ^ (3 * η) := by
        rw [mul_pow, ← Real.rpow_natCast (b ^ η), ← Real.rpow_mul hb0.le]
        congr 2
        push_cast
        ring

/-! ### Collecting the two assignments -/

theorem one_order {S Cn Ct L b En Et m : ℝ} (hb : 1 ≤ b) (hL0 : 0 ≤ L)
    (hS : S ≤ Cn * (1 + L) ^ 3 * b ^ En + Ct * (1 + L) ^ 2 * b ^ Et)
    (hEn : En ≤ -(3 * m / 4)) (hEt : Et ≤ -(3 * m / 4)) (hCn : 0 ≤ Cn) (hCt : 0 ≤ Ct)
    (hL3 : (1 + L) ^ 3 ≤ (1 + 1 / (m / 12)) ^ 3 * b ^ (3 * (m / 12))) :
    S ≤ (Cn + Ct) * (1 + 1 / (m / 12)) ^ 3 * b ^ (-(m / 2)) := by
  have hb0 : 0 < b := by linarith
  have hn : b ^ En ≤ b ^ (-(3 * m / 4)) := Real.rpow_le_rpow_of_exponent_le hb hEn
  have ht : b ^ Et ≤ b ^ (-(3 * m / 4)) := Real.rpow_le_rpow_of_exponent_le hb hEt
  have h2 : (1 + L) ^ 2 ≤ (1 + L) ^ 3 := by
    have e : (1 + L) ^ 3 = (1 + L) ^ 2 * (1 + L) := by ring
    rw [e]; exact le_mul_of_one_le_right (by positivity) (by linarith)
  have hB : 0 ≤ b ^ (-(3 * m / 4)) := Real.rpow_nonneg hb0.le _
  have hP : b ^ (3 * (m / 12)) * b ^ (-(3 * m / 4)) = b ^ (-(m / 2)) := by
    rw [← Real.rpow_add hb0]; congr 1; ring
  calc S ≤ Cn * (1 + L) ^ 3 * b ^ En + Ct * (1 + L) ^ 2 * b ^ Et := hS
    _ ≤ Cn * (1 + L) ^ 3 * b ^ (-(3 * m / 4)) + Ct * (1 + L) ^ 3 * b ^ (-(3 * m / 4)) := by
        gcongr
    _ = (Cn + Ct) * (1 + L) ^ 3 * b ^ (-(3 * m / 4)) := by ring
    _ ≤ (Cn + Ct) * ((1 + 1 / (m / 12)) ^ 3 * b ^ (3 * (m / 12))) * b ^ (-(3 * m / 4)) := by
        gcongr
    _ = (Cn + Ct) * (1 + 1 / (m / 12)) ^ 3 * (b ^ (3 * (m / 12)) * b ^ (-(3 * m / 4))) := by
        ring
    _ = _ := by rw [hP]

/-! ### Theorem 6.6 -/

/-- **Theorem 6.6 (power-saving cylinder overlaps), given Lemma 6.2.** -/
theorem carry_overlap_power (K : ℕ) (hK : 1 ≤ K) {γ : ℝ} (hγ0 : 0 < γ) (hγ1 : γ < 1)
    (hdrift : ∀ s, s ≠ (0, 0) →
      MassPotential.it RawContraction.Ek K (RawContraction.F K) s ≤ γ * RawContraction.F K s) :
    ∃ ω α δ κ₁ C : ℝ, 0 < ω ∧ 0 < α ∧ 0 < δ ∧ 0 < κ₁ ∧
      ∀ b c : ℚ, 1 ≤ (b : ℝ) → b ≤ c → (c : ℝ) ≤ (b : ℝ) ^ (1 + δ) →
      ∀ W W' : Finset (List ℕ),
        (∀ w ∈ W, (∀ a ∈ w, 1 ≤ a) ∧ IsFirstPassage b w ∧ CarryCount.Good ω α b w) →
        (∀ v ∈ W', (∀ a ∈ v, 1 ≤ a) ∧ IsFirstPassage c v ∧ CarryCount.Good ω α c v) →
      ∀ N : ℕ, (∀ w ∈ W, w.length ≤ N) → (∀ v ∈ W', v.length ≤ N) → ∀ n : ℕ,
        ∑ j ∈ Icc 1 n, wj j * integ N (fun x => H W x * H W' (g j x)) +
          ∑ j ∈ Icc 1 n, wj j * integ N (fun x => H W' x * H W (g j x)) ≤
          C * (b : ℝ) ^ (-κ₁) := by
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
  have hμ := CarryCount.muStar_pos
  have hρ'0 : 0 < max ρ (1 / 2) := lt_of_lt_of_le (by norm_num) (le_max_right _ _)
  have hρ'1 : max ρ (1 / 2) < 1 := max_lt hρ (by norm_num)
  have hlam : 0 < |Real.log (max ρ (1 / 2))| :=
    abs_pos.mpr (Real.log_neg hρ'0 hρ'1).ne
  obtain ⟨ε₀, t, m, hε0, hε1, hθε, hm0, hmk, hmε, ht0, ht1, htm⟩ :=
    exists_params K hK hμ hlam hθ1.le
  set A := 1 + (1 + t) * (1 + t) / CarryCount.muStar with hA
  set Cn := 14 * ε₀ * A ^ 2 * (4 : ℝ) ^ θ * (2 : ℝ) ^ (θ / K) * (max ρ (1 / 2))⁻¹ with hCn
  set Ct := 32 / 3 * (Real.pi ^ 2 / 2) * A ^ 2 with hCt
  have hCn0 : 0 ≤ Cn := by rw [hCn]; have := inv_pos.mpr hρ'0; positivity
  have hCt0 : 0 ≤ Ct := by rw [hCt]; positivity
  refine ⟨t, t, t, m / 2, 2 * ((Cn + Ct) * (1 + 1 / (m / 12)) ^ 3), ht0, ht0, ht0,
    by positivity, ?_⟩
  intro b c hb hbc hc W W' hW hW' N hNW hNW' n
  have hb0 : (0 : ℝ) < b := by linarith
  have hEn := near_exponent_le hμ ht0.le ht1 htm hmk
  have hEt := tail_exponent_le hμ ht0.le ht1 htm hmε
  have hL3 := one_add_log_cube_le hb (show 0 < m / 12 by positivity)
  have hL0 : 0 ≤ Real.log b := Real.log_nonneg hb
  have h1 := overlap_power hb le_rfl hbc hbc le_rfl ht0.le ht1 ht0.le ht0.le hc hε0.le hε1 W W'
    hW hW' N hNW hNW' K hK hθ0.le hρ0 hρ hθε hblock hstep n
  have h2 := overlap_power hb hbc le_rfl le_rfl hbc ht0.le ht1 ht0.le ht0.le hc hε0.le hε1 W' W
    hW' hW N hNW' hNW K hK hθ0.le hρ0 hρ hθε hblock hstep n
  have o1 := one_order hb hL0 h1 hEn hEt hCn0 hCt0 hL3
  have o2 := one_order hb hL0 h2 hEn hEt hCn0 hCt0 hL3
  calc _ ≤ (Cn + Ct) * (1 + 1 / (m / 12)) ^ 3 * (b : ℝ) ^ (-(m / 2)) +
        (Cn + Ct) * (1 + 1 / (m / 12)) ^ 3 * (b : ℝ) ^ (-(m / 2)) := add_le_add o1 o2
    _ = _ := by ring

end CarryOverlapPower

end CollatzBasins
