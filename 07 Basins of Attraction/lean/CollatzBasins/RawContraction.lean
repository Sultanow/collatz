import CollatzBasins.MassPotential
import CollatzBasins.CarryAlgebra

/-!
# The global raw Hellinger contraction

Formal counterpart of Proposition 6.4 of Farrior–Sultanow, *Carry-Potential Contraction and
Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic Self-Similar
Measure*: the application of the mass–potential lemma (`MassPotential`) to the stripped carry
transfer (`StrippedCarry`).

States are lattice points `(q, τ) ∈ ℤ × ℤ`, standing for the stripped state `(q, t)` with
`t = τ 3^{min(q,0)}` (`tr`); the potential is `V(q, t) = log(1 + |t| / max(1, 3^q))`. At a state
with `τ` even the bits agree and the equal-bit kernel `Ek` acts, with weights `1/4` and `3/4`
for the common bits `0` and `1`; at a state with `τ` odd the unequal-bit kernel `Dk` acts, with
weights `1/2` and `1/2` for the bit pairs `(0,1)` and `(1,0)`. Transitions into `(0,0)` are
killed, and `(0,0)` has no transitions. The raw Hellinger transfer is `Ek + λ Dk` with
`λ = √3/2`.

* `sub_markov`: `(E + D) 1 ≤ 1`;
* `exclusive`: at every state at most one of `Ek`, `Dk` acts;
* `step_bound`: `F(y) ≤ e^{log 4 / K} F(x)` along every transition, for `F = exp(-V/K)`, from
  the one-step bound `pot_step`;
* `raw_contract`: given the block drift `E^K F ≤ γ F` at every state `≠ (0,0)`, with `K ≥ 1`
  and `γ < 1` (Lemma 6.2, an assumption here), there are `θ, ρ ∈ (0,1)` such that `g = exp(-θ V / K)` satisfies
  `(Ek + λ Dk)^K g ≤ ρ g`, and `(Ek + λ Dk)^r g ≤ 4^{θ r / K} g` for every `r`.
-/

namespace CollatzBasins

namespace RawContraction

open MassPotential StrippedCarry

/-- Lattice states `(q, τ)`. -/
abbrev State := ℤ × ℤ

/-- The real translation `t = τ 3^{min(q,0)}`. -/
noncomputable def tr (s : State) : ℝ := (s.2 : ℝ) * (3 : ℝ) ^ (min s.1 0)

/-- The potential `V(q, t)`. -/
noncomputable def V (s : State) : ℝ := pot s.1 (tr s)

/-- The state after reading bit `a` of `x` and bit `b` of `y`, when the parities agree. -/
noncomputable def next (s : State) (a b : ℕ) : State :=
  (qNext s.1 a b,
    if h : Even ((a : ℤ) + s.2 - b) then Classical.choose (lattice_step s.1 s.2 a b h) else 0)

theorem tr_next (s : State) (a b : ℕ) (h : Even ((a : ℤ) + s.2 - b)) :
    tr (next s a b) = tNext s.1 (tr s) a b := by
  unfold tr next
  simp only [h, ↓reduceDIte]
  exact (Classical.choose_spec (lattice_step s.1 s.2 a b h)).symm

theorem V_next (s : State) (a b : ℕ) (ha : a ≤ 1) (hb : b ≤ 1) (h : Even ((a : ℤ) + s.2 - b)) :
    |V (next s a b) - V s| ≤ Real.log 4 := by
  unfold V
  rw [tr_next s a b h]
  exact pot_step s.1 (tr s) a b ha hb

/-- A weight `w` on the state `y`, killed if `y = (0,0)`. -/
noncomputable def entry (y : State) (w : ℝ) : State →₀ ℝ :=
  if y = (0, 0) then 0 else Finsupp.single y w

/-- The equal-bit kernel (weights `1/4`, `3/4`). -/
noncomputable def Ek (s : State) : State →₀ ℝ :=
  if s = (0, 0) ∨ ¬ Even s.2 then 0 else entry (next s 0 0) (1 / 4) + entry (next s 1 1) (3 / 4)

/-- The unequal-bit kernel (weights `1/2`, `1/2`). -/
noncomputable def Dk (s : State) : State →₀ ℝ :=
  if s = (0, 0) ∨ Even s.2 then 0 else entry (next s 0 1) (1 / 2) + entry (next s 1 0) (1 / 2)

/-- `λ = √3/2`. -/
noncomputable def lam : ℝ := Real.sqrt 3 / 2

theorem entry_nonneg {y : State} {w : ℝ} (hw : 0 ≤ w) (z : State) : 0 ≤ entry y w z := by
  unfold entry
  split_ifs
  · simp
  · rw [Finsupp.single_apply]; split_ifs <;> linarith

theorem entry_ne_zero {y z : State} {w : ℝ} (h : entry y w z ≠ 0) : z = y := by
  unfold entry at h
  split_ifs at h
  · simp at h
  · rw [Finsupp.single_apply] at h
    split_ifs at h with hyz
    · exact hyz.symm
    · exact absurd rfl h

theorem Ek_nonneg (s z : State) : 0 ≤ Ek s z := by
  unfold Ek
  split_ifs
  · simp
  · rw [Finsupp.add_apply]
    exact add_nonneg (entry_nonneg (by norm_num) z) (entry_nonneg (by norm_num) z)

theorem Dk_nonneg (s z : State) : 0 ≤ Dk s z := by
  unfold Dk
  split_ifs
  · simp
  · rw [Finsupp.add_apply]
    exact add_nonneg (entry_nonneg (by norm_num) z) (entry_nonneg (by norm_num) z)

theorem sum_entry (y : State) (w : ℝ) (f : State → ℝ) :
    (entry y w).sum (fun z v => v * f z) = if y = (0, 0) then 0 else w * f y := by
  unfold entry
  split_ifs
  · simp
  · rw [Finsupp.sum_single_index (zero_mul _)]

theorem kapply_two {P : State → State →₀ ℝ} {s y₁ y₂ : State} {w₁ w₂ : ℝ}
    (h : P s = entry y₁ w₁ + entry y₂ w₂) (f : State → ℝ) :
    kapply P f s = (if y₁ = (0, 0) then 0 else w₁ * f y₁) +
      (if y₂ = (0, 0) then 0 else w₂ * f y₂) := by
  rw [kapply, h, Finsupp.sum_add_index' (fun _ => zero_mul _) (fun _ _ _ => add_mul _ _ _),
    sum_entry, sum_entry]

theorem kapply_zero {P : State → State →₀ ℝ} {s : State} (h : P s = 0) (f : State → ℝ) :
    kapply P f s = 0 := by
  rw [kapply, h, Finsupp.sum_zero_index]

theorem ite_le {p : Prop} [Decidable p] {w : ℝ} (hw : 0 ≤ w) :
    (if p then 0 else w * 1) ≤ w := by
  split_ifs <;> linarith

/-- **Sub-Markov property.** `(E + D) 1 ≤ 1`. -/
theorem sub_markov (s : State) :
    kapply Ek (fun _ => 1) s + kapply Dk (fun _ => 1) s ≤ 1 := by
  by_cases h0 : s = (0, 0)
  · rw [kapply_zero (P := Ek) (by simp [Ek, h0]), kapply_zero (P := Dk) (by simp [Dk, h0])]
    norm_num
  by_cases hev : Even s.2
  · have hE : Ek s = entry (next s 0 0) (1 / 4) + entry (next s 1 1) (3 / 4) := by
      unfold Ek; split_ifs with hc
      · exfalso; tauto
      · rfl
    rw [kapply_two hE, kapply_zero (P := Dk) (by simp [Dk, hev])]
    have := ite_le (p := next s 0 0 = (0, 0)) (by norm_num : (0 : ℝ) ≤ 1 / 4)
    have := ite_le (p := next s 1 1 = (0, 0)) (by norm_num : (0 : ℝ) ≤ 3 / 4)
    linarith
  · have hD : Dk s = entry (next s 0 1) (1 / 2) + entry (next s 1 0) (1 / 2) := by
      unfold Dk; split_ifs with hc
      · exfalso; tauto
      · rfl
    rw [kapply_zero (P := Ek) (by simp [Ek, hev]), kapply_two hD]
    have := ite_le (p := next s 0 1 = (0, 0)) (by norm_num : (0 : ℝ) ≤ 1 / 2)
    have := ite_le (p := next s 1 0 = (0, 0)) (by norm_num : (0 : ℝ) ≤ 1 / 2)
    linarith

/-- At every state at most one of the two kernels acts, according to the parity of `τ`. -/
theorem exclusive (s : State) : Ek s = 0 ∨ Dk s = 0 := by
  by_cases hev : Even s.2
  · right; simp [Dk, hev]
  · left; simp [Ek, hev]

/-- Every transition reads a bit pair whose parity agrees with `τ`. -/
theorem transition (s y : State) (h : Ek s y ≠ 0 ∨ Dk s y ≠ 0) :
    ∃ a b : ℕ, a ≤ 1 ∧ b ≤ 1 ∧ Even ((a : ℤ) + s.2 - b) ∧ y = next s a b := by
  rcases h with h | h
  · unfold Ek at h
    split_ifs at h with hc
    · simp at h
    · push Not at hc
      rw [Finsupp.add_apply] at h
      by_cases h1 : entry (next s 0 0) (1 / 4) y = 0
      · rw [h1, zero_add] at h
        exact ⟨1, 1, le_rfl, le_rfl, by simpa using hc.2, entry_ne_zero h⟩
      · exact ⟨0, 0, zero_le_one, zero_le_one, by simpa using hc.2, entry_ne_zero h1⟩
  · unfold Dk at h
    split_ifs at h with hc
    · simp at h
    · push Not at hc
      have hodd : Odd s.2 := Int.not_even_iff_odd.mp hc.2
      rw [Finsupp.add_apply] at h
      by_cases h1 : entry (next s 0 1) (1 / 2) y = 0
      · rw [h1, zero_add] at h
        refine ⟨1, 0, le_rfl, zero_le_one, ?_, entry_ne_zero h⟩
        have : ((1 : ℕ) : ℤ) + s.2 - ((0 : ℕ) : ℤ) = s.2 + 1 := by push_cast; ring
        rw [this]; exact hodd.add_one
      · refine ⟨0, 1, zero_le_one, le_rfl, ?_, entry_ne_zero h1⟩
        have : ((0 : ℕ) : ℤ) + s.2 - ((1 : ℕ) : ℤ) = s.2 - 1 := by push_cast; ring
        rw [this]; exact hodd.sub_odd odd_one

/-- The potential function `F = exp(-V/K)`. -/
noncomputable def F (K : ℕ) (s : State) : ℝ := Real.exp (-(V s / K))

/-- The fractional potential function `g = exp(-θ V / K)`. -/
noncomputable def g (K : ℕ) (θ : ℝ) (s : State) : ℝ := Real.exp (-(θ * V s / K))

/-- **One-step bound.** `F(y) ≤ e^{log 4 / K} F(x)` along every transition. -/
theorem step_bound (K : ℕ) (s y : State) (h : Ek s y ≠ 0 ∨ Dk s y ≠ 0) :
    F K y ≤ Real.exp (Real.log 4 / K) * F K s := by
  obtain ⟨a, b, ha, hb, hpar, rfl⟩ := transition s y h
  have hV := (abs_le.mp (V_next s a b ha hb hpar)).1
  unfold F
  rw [← Real.exp_add, Real.exp_le_exp]
  have hK : (0 : ℝ) ≤ K := Nat.cast_nonneg K
  have : (V s - Real.log 4) / K ≤ V (next s a b) / K := div_le_div_of_nonneg_right (by linarith) hK
  have e : (V s - Real.log 4) / K = V s / K - Real.log 4 / K := sub_div _ _ _
  linarith

theorem F_pos (K : ℕ) (s : State) : 0 < F K s := Real.exp_pos _

theorem F_rpow (K : ℕ) (θ : ℝ) (s : State) : F K s ^ θ = g K θ s := by
  unfold F g
  rw [← Real.exp_mul]
  congr 1
  ring

theorem lam_nonneg : 0 ≤ lam := by unfold lam; positivity

theorem lam_lt_one : lam < 1 := hellinger_lambda_lt_one

theorem T_nonneg (s z : State) : 0 ≤ (Ek + lam • Dk) s z := by
  simp only [Pi.add_apply, Pi.smul_apply, Finsupp.add_apply, Finsupp.smul_apply, smul_eq_mul]
  exact add_nonneg (Ek_nonneg s z) (mul_nonneg lam_nonneg (Dk_nonneg s z))

/-- **Global raw Hellinger contraction** (Proposition 6.4). If the equal-bit kernel satisfies the
block drift `E^K F ≤ γ F` at every state `≠ (0,0)`, with `K ≥ 1` and `0 < γ < 1` (Lemma 6.2),
there are `θ, ρ ∈ (0,1)` such that
`g = exp(-θ V / K)` satisfies `(Ek + λ Dk)^K g ≤ ρ g` and `(Ek + λ Dk)^r g ≤ 4^{θ r / K} g` for
every `r`. -/
theorem raw_contract (K : ℕ) (hK : 1 ≤ K) {γ : ℝ} (hγ0 : 0 < γ) (hγ1 : γ < 1)
    (hdrift : ∀ s, s ≠ (0, 0) → it Ek K (F K) s ≤ γ * F K s) :
    ∃ θ ρ : ℝ, 0 < θ ∧ θ < 1 ∧ ρ < 1 ∧
      (∀ s, it (Ek + lam • Dk) K (g K θ) s ≤ ρ * g K θ s) ∧
      (∀ r s, it (Ek + lam • Dk) r (g K θ) s ≤ (4 : ℝ) ^ (θ * r / K) * g K θ s) := by
  have hdrift' : ∀ s, it Ek K (F K) s ≤ γ * F K s := by
    intro s
    by_cases hs : s = (0, 0)
    · obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le' hK
      rw [it_succ, kapply_zero (by simp [Ek, hs])]
      exact (mul_pos hγ0 (F_pos _ s)).le
    · exact hdrift s hs
  obtain ⟨θ, ρ, hθ0, hθ1, hρ, hmain⟩ := raw_contraction Ek Dk Ek_nonneg Dk_nonneg sub_markov
    lam_nonneg lam_lt_one (F K) (F_pos K) K hγ0 hγ1 hdrift' (step_bound K)
  have hg : (fun y => F K y ^ θ) = g K θ := funext fun y => F_rpow K θ y
  refine ⟨θ, ρ, hθ0, hθ1, hρ, fun s => ?_, fun r s => ?_⟩
  · have := hmain s
    rwa [hg, F_rpow] at this
  · -- iterate the one-step bound for `g`
    set C : ℝ := Real.exp (θ * Real.log 4 / K) with hC
    have hC0 : 0 ≤ C := (Real.exp_pos _).le
    have hsupp : ∀ x y, (Ek + lam • Dk) x y ≠ 0 → g K θ y ≤ C * g K θ x := by
      intro x y hxy
      have h : Ek x y ≠ 0 ∨ Dk x y ≠ 0 := by
        by_contra hc
        push Not at hc
        apply hxy
        simp [hc.1, hc.2]
      have h1 := step_bound K x y h
      rw [← F_rpow, ← F_rpow]
      calc F K y ^ θ ≤ (Real.exp (Real.log 4 / K) * F K x) ^ θ :=
            Real.rpow_le_rpow (F_pos K y).le h1 hθ0.le
        _ = C * F K x ^ θ := by
            rw [Real.mul_rpow (Real.exp_pos _).le (F_pos K x).le, ← Real.exp_mul, hC]
            congr 2; ring
    have hsubT : ∀ x, kapply (Ek + lam • Dk) (fun _ => 1) x ≤ 1 := by
      intro x
      rw [kapply_T]
      have h1 := sub_markov x
      have h2 : 0 ≤ kapply Dk (fun _ => 1) x := kapply_nonneg Dk_nonneg (fun _ => zero_le_one) x
      have h3 : lam * kapply Dk (fun _ => 1) x ≤ kapply Dk (fun _ => 1) x :=
        mul_le_of_le_one_left h2 lam_lt_one.le
      linarith
    have hb := it_support_bound T_nonneg hC0 hsupp r s
    have h1 : it (Ek + lam • Dk) r (fun _ => 1) s ≤ 1 := it_le_one T_nonneg hsubT r s
    have hg0 : 0 ≤ g K θ s := (Real.exp_pos _).le
    have hCr : C ^ r = (4 : ℝ) ^ (θ * r / K) := by
      rw [hC, ← Real.exp_nat_mul, Real.rpow_def_of_pos (by norm_num)]
      congr 1; ring
    calc it (Ek + lam • Dk) r (g K θ) s ≤ C ^ r * g K θ s * it (Ek + lam • Dk) r (fun _ => 1) s := hb
      _ ≤ C ^ r * g K θ s * 1 :=
          mul_le_mul_of_nonneg_left h1 (mul_nonneg (pow_nonneg hC0 r) hg0)
      _ = (4 : ℝ) ^ (θ * r / K) * g K θ s := by rw [mul_one, hCr]

end RawContraction

end CollatzBasins
