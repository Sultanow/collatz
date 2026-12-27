import CollatzBasins.VirtualDrift
import CollatzBasins.HaarModel

/-!
# The block drift and the unconditional results (Lemma 6.2, block L4)

Last building block of the block drift (Lemma 6.2) in Farrior–Sultanow, *Carry-Potential
Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic
Self-Similar Measure*. Genuine equal-bit paths of the lattice kernel `Ek` follow the virtual
dynamics of `VirtualDrift` while they live and are killed otherwise, so for every nonnegative
function of `(q, t)` the `K`-step kernel is at most the virtual sum over bit strings
(`it_Ek_le`). With `virtual_drift` this gives the block drift `E^K F ≤ γ F` at every state
`≠ (0,0)` (`block_drift`), the hypothesis `hdrift` of `RawContraction.raw_contract`,
`CarryRaw.carry_raw` and `HaarModel.carry_overlap_power_haar`. Hence Propositions 6.4 and 6.5
and Theorem 6.6 hold without hypotheses: `raw_contract_unconditional`,
`carry_raw_unconditional` and `carry_overlap_power_unconditional`.
-/

open MeasureTheory

namespace CollatzBasins

namespace BlockDrift

open MassPotential RawContraction StrippedCarry BitSums VirtualDrift FixedCarry
open HaarModel GoodPassages NearSum

/-- **Genuine paths are dominated by virtual ones.** For every nonnegative `g`, the `n`-step
equal-bit kernel applied to `y ↦ g(q_y, t_y)` is at most the virtual sum over bit strings. -/
theorem it_Ek_le (g : ℤ → ℝ → ℝ) (hg : ∀ q t, 0 ≤ g q t) :
    ∀ (n : ℕ) (s : State), it Ek n (fun y => g y.1 (tr y)) s ≤
      bitE n (fun l => g s.1 (vt s.1 (tr s) l))
  | 0, s => le_rfl
  | n + 1, s => by
    rw [it_succ]
    have hnn : ∀ y, 0 ≤ it Ek n (fun y => g y.1 (tr y)) y :=
      it_nonneg Ek_nonneg (fun y => hg _ _) n
    by_cases h : s = (0, 0) ∨ ¬ Even s.2
    · have hE : Ek s = 0 := by unfold Ek; rw [ite_eq_left h]
      rw [kapply_zero hE]
      exact bitE_nonneg _ fun l => hg _ _
    · have hE : Ek s = entry (next s 0 0) (1 / 4) + entry (next s 1 1) (3 / 4) := by
        unfold Ek; rw [ite_eq_right h]
      have hev : Even s.2 := by
        push Not at h
        exact h.2
      have hq : ∀ b : ℕ, (next s b b).1 = s.1 := fun b => by simp [next, qNext]
      have htr0 : tr (next s 0 0) = tNext s.1 (tr s) 0 0 := tr_next s 0 0 (by simpa using hev)
      have htr1 : tr (next s 1 1) = tNext s.1 (tr s) 1 1 := tr_next s 1 1 (by simpa using hev)
      have e0 : it Ek n (fun y => g y.1 (tr y)) (next s 0 0) ≤
          bitE n (fun l => g s.1 (vt s.1 (tr s) (false :: l))) := by
        have h0 := it_Ek_le g hg n (next s 0 0)
        rw [hq 0, htr0] at h0
        simpa only [vt, Bool.toNat_false] using h0
      have e1 : it Ek n (fun y => g y.1 (tr y)) (next s 1 1) ≤
          bitE n (fun l => g s.1 (vt s.1 (tr s) (true :: l))) := by
        have h1 := it_Ek_le g hg n (next s 1 1)
        rw [hq 1, htr1] at h1
        simpa only [vt, Bool.toNat_true] using h1
      rw [kapply_two hE]
      simp only [bitE]
      have n0 := hnn (next s 0 0)
      have n1 := hnn (next s 1 1)
      split_ifs <;> linarith

/-- **Block drift** (Lemma 6.2): there are `K ≥ 1` and `0 < γ < 1` with `E^K F ≤ γ F` at every
state `≠ (0,0)`, where `F = exp(-V/K)`. -/
theorem block_drift : ∃ K : ℕ, 1 ≤ K ∧ ∃ γ : ℝ, 0 < γ ∧ γ < 1 ∧
    ∀ s : State, s ≠ (0, 0) → it Ek K (F K) s ≤ γ * F K s := by
  obtain ⟨K, hK, γ, hγ0, hγ1, hv⟩ := virtual_drift
  refine ⟨K, hK, γ, hγ0, hγ1, fun s hs => ?_⟩
  have hF : F K = fun y : State => Real.exp (-(pot y.1 (tr y) / K)) := rfl
  rw [hF]
  refine (it_Ek_le (fun q t => Real.exp (-(pot q t / K))) (fun q t => (Real.exp_pos _).le) K
    s).trans (hv s.1 (tr s) fun hq => ?_)
  have h2 : s.2 ≠ 0 := fun h => hs (Prod.ext hq h)
  have htr : tr s = (s.2 : ℝ) := by simp [tr, hq]
  rw [htr]
  exact_mod_cast Int.one_le_abs h2

/-- **Proposition 6.4, unconditional.** -/
theorem raw_contract_unconditional : ∃ K : ℕ, 1 ≤ K ∧ ∃ θ ρ : ℝ, 0 < θ ∧ θ < 1 ∧ ρ < 1 ∧
    (∀ s, it (Ek + lam • Dk) K (g K θ) s ≤ ρ * g K θ s) ∧
    (∀ r s, it (Ek + lam • Dk) r (g K θ) s ≤ (4 : ℝ) ^ (θ * r / K) * g K θ s) := by
  obtain ⟨K, hK, γ, hγ0, hγ1, hd⟩ := block_drift
  exact ⟨K, hK, raw_contract K hK hγ0 hγ1 hd⟩

/-- **Proposition 6.5, unconditional.** -/
theorem carry_raw_unconditional : ∃ K : ℕ, 1 ≤ K ∧ ∃ θ ρ : ℝ, 0 < θ ∧ θ < 1 ∧ ρ < 1 ∧
    (∀ (S : Finset (List ℕ × List ℕ)) (k l Dw Dv d m : ℕ) (j Z : ℤ), j ≠ 0 →
      (d : ℤ) = (Dv : ℤ) - Dw + 2 * j → (m : ℤ) = min (Dw : ℤ) (Dv - d) →
      (∀ p ∈ S, Compatible k l Dw Dv j Z p) →
      ∑ _p ∈ S, (3 : ℝ) ^ k / 2 ^ Dw * (3 ^ l / 2 ^ Dv) / 3 ^ l ≤
        (4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * j.natAbs + 1) / K) * ρ ^ (m / K) *
          Real.sqrt (3 ^ k / 3 ^ l)) ∧
    (∀ (S : Finset (List ℕ × List ℕ)) (k l Dw Dv d m : ℕ) (j Z : ℤ), j ≠ 0 →
      (Dv : ℤ) - Dw + 2 * j < 0 → (d : ℤ) = -((Dv : ℤ) - Dw + 2 * j) →
      (m : ℤ) = min (Dv : ℤ) (Dw - d) → (∀ p ∈ S, Compatible k l Dw Dv j Z p) →
      ∑ _p ∈ S, (3 : ℝ) ^ k / 2 ^ Dw * (3 ^ l / 2 ^ Dv) / 3 ^ l ≤
        (4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * j.natAbs + 1) / K) * ρ ^ (m / K) *
          Real.sqrt (3 ^ k / 3 ^ l)) := by
  obtain ⟨K, hK, γ, hγ0, hγ1, hd⟩ := block_drift
  exact ⟨K, hK, CarryRaw.carry_raw K hK hγ0 hγ1 hd⟩

/-- **Theorem 6.6, unconditional**, on `ℤ₃` with the normalized Haar measure: for
`1 ≤ b ≤ c ≤ b^{1+δ}` the overlap series over the good first passages over `b` and `c` converge
and `𝒪(b,c) + 𝒪(c,b) ≤ C b^{-κ₁}`. -/
theorem carry_overlap_power_unconditional :
    ∃ ω α δ κ₁ C : ℝ, 0 < ω ∧ 0 < α ∧ 0 < δ ∧ 0 < κ₁ ∧
      ∀ b c : ℚ, 1 ≤ (b : ℝ) → b ≤ c → (c : ℝ) ≤ (b : ℝ) ^ (1 + δ) →
        Summable (fun j : ℕ => wj (j + 1) *
          ∫ z, HP (goodFP ω α b) z * HP (goodFP ω α c) (gP (j + 1) z) ∂haarZ3) ∧
        Summable (fun j : ℕ => wj (j + 1) *
          ∫ z, HP (goodFP ω α c) z * HP (goodFP ω α b) (gP (j + 1) z) ∂haarZ3) ∧
        (∑' j : ℕ, wj (j + 1) *
            ∫ z, HP (goodFP ω α b) z * HP (goodFP ω α c) (gP (j + 1) z) ∂haarZ3) +
          (∑' j : ℕ, wj (j + 1) *
            ∫ z, HP (goodFP ω α c) z * HP (goodFP ω α b) (gP (j + 1) z) ∂haarZ3) ≤
          C * (b : ℝ) ^ (-κ₁) := by
  obtain ⟨K, hK, γ, hγ0, hγ1, hd⟩ := block_drift
  exact carry_overlap_power_haar K hK hγ0 hγ1 hd

end BlockDrift

end CollatzBasins
