import Mathlib

/-! Uncompiled specification scaffold. All analytic inputs remain obligations. -/
namespace SyracuseEnergy
open scoped BigOperators

def OffsetSpacing {n : ℕ} (V : Fin n → ℝ) : Prop :=
  ∀ i j, i ≠ j → 2 ≤ |V i - V j|

def OffsetCubeBound {n : ℕ} (V : Fin n → ℝ) : Prop :=
  (n : ℝ)^3 ≤ 2 * ∑ i, (1 + (V i)^2)

def GeometricAggregation {n : ℕ} (u : Fin n → ℝ) (N : Fin n → ℕ) : Prop :=
  (∑ i, u i * (N i : ℝ))^2 ≤
    Real.pi^2 / 2 * ∑ i, (u i)^2 * (N i : ℝ)^3

def TiltedAggregation (normSquared moment : ℝ) : Prop :=
  normSquared ≤ Real.pi^2 * moment

structure ShellInputs where
  energy : ℕ → ℝ
  primitiveNorm : ℕ → ℝ
  B C_rec C_late : ℝ
  B_nonneg : 0 ≤ B
  C_rec_nonneg : 0 ≤ C_rec
  C_late_nonneg : 0 ≤ C_late
  norm_nonneg : ∀ n, 0 ≤ primitiveNorm n
  parseval : ∀ n, 1 ≤ n → energy n = (primitiveNorm n)^2
  chronological : ∀ n, 1 ≤ n →
    primitiveNorm n ≤ (1 + C_rec) * B + C_rec + C_late

-- Only an abstract final algebraic step; not a proof of the analytic inputs.
theorem uniformEnergy_of_shellInputs (I : ShellInputs) (n : ℕ) (hn : 1 ≤ n) :
    I.energy n ≤ ((1 + I.C_rec) * I.B + I.C_rec + I.C_late)^2 := by
  rw [I.parseval n hn]
  have h := I.chronological n hn
  have hz := I.norm_nonneg n
  have hp := mul_nonneg (sub_nonneg.mpr h) (add_nonneg (le_trans hz h) hz)
  nlinarith only [hp]

end SyracuseEnergy
