import CollatzBasins.GoodPassages
import Mathlib.NumberTheory.Padics.ProperSpace
import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set

/-!
# The finite overlap model is the Haar integral on `ℤ₃`

The overlaps of `OverlapModel` are averages over the residues modulo `3^N`. Here they are
identified with integrals for the normalized Haar measure on the `3`-adic integers, so that
Theorem 6.6 of Farrior–Sultanow holds verbatim on `ℤ₃` (given Lemma 6.2).

* `haarZ3`: the additive Haar measure on `ℤ₃` with the Borel σ-algebra, normalized by
  `haar_univ : m(ℤ₃) = 1`;
* `haar_fib`: every fibre of the reduction `ℤ₃ → ℤ/3^N`, a closed ball of radius `3^{-N}`, has
  measure `3^{-N}` (translation invariance and the partition into `3^N` fibres);
* `integral_comp_toZModPow`, `integ_eq_integral`: for `F : ℤ/3^N → ℝ`,
  `∫ F(z mod 3^N) dm(z) = 3^{-N} Σ_r F(r)`, which is the discrete integral `integ N`;
* `cylP`, `HP`, `gP`: cylinders `I_w`, densities `H_W = Σ A_w 1_{I_w}` and the shift
  `g_{2j}(z) = 4^j z + (4^j - 1)/3` on `ℤ₃`;
* `integral_overlap`: `∫_{ℤ₃} H_W (H_{W'} ∘ g_{2j}) dm = integ N (H_W · H_{W'} ∘ g_{2j})` for
  families of depth at most `N`;
* `carry_overlap_power_haar`: given the block drift of Lemma 6.2 there are `ω, α, δ, κ₁ > 0` and
  `C` such that for `1 ≤ b ≤ c ≤ b^{1+δ}`, with `H_b` over `T_b^good` (`GoodPassages.goodFP`),
  the series `𝒪(b,c) = Σ_{j≥1} w_j ∫_{ℤ₃} H_b (H_c ∘ g_{2j}) dm` and `𝒪(c,b)` converge and
  `𝒪(b,c) + 𝒪(c,b) ≤ C b^{-κ₁}`.
-/

open MeasureTheory

namespace CollatzBasins

namespace HaarModel

open Finset OffsetSpacing TiltedAggregation OverlapModel

/-- The Borel σ-algebra on `ℤ₃`. -/
noncomputable instance : MeasurableSpace ℤ_[3] := borel ℤ_[3]

instance : BorelSpace ℤ_[3] := ⟨rfl⟩

/-- The normalized Haar measure on `ℤ₃`: `m(ℤ₃) = 1`. -/
noncomputable def haarZ3 : Measure ℤ_[3] := Measure.addHaarMeasure ⊤

theorem haar_univ : haarZ3 Set.univ = 1 := by
  have h := Measure.addHaarMeasure_self (G := ℤ_[3]) (K₀ := ⊤)
  rwa [TopologicalSpace.PositiveCompacts.coe_top] at h

instance : IsFiniteMeasure haarZ3 := ⟨by rw [haar_univ]; exact ENNReal.one_lt_top⟩

instance : haarZ3.IsAddLeftInvariant := by unfold haarZ3; infer_instance

/-- The fibre of the reduction `ℤ₃ → ℤ/3^N`. -/
def fib (N : ℕ) (r : ZMod (3 ^ N)) : Set ℤ_[3] := PadicInt.toZModPow N ⁻¹' {r}

theorem mem_fib_iff (N : ℕ) (a z : ℤ_[3]) :
    z ∈ fib N (PadicInt.toZModPow N a) ↔ ‖z - a‖ ≤ (3 : ℝ) ^ (-(N : ℤ)) := by
  have h := PadicInt.norm_le_pow_iff_mem_span_pow (p := 3) (z - a) N
  rw [← PadicInt.ker_toZModPow, RingHom.mem_ker, map_sub, sub_eq_zero] at h
  simp only [Nat.cast_ofNat] at h
  simp only [fib, Set.mem_preimage, Set.mem_singleton_iff]
  exact h.symm

theorem toZModPow_natCast_val (N : ℕ) (r : ZMod (3 ^ N)) :
    PadicInt.toZModPow N ((r.val : ℕ) : ℤ_[3]) = r := by
  rw [map_natCast, ZMod.natCast_zmod_val]

theorem measurableSet_fib (N : ℕ) (r : ZMod (3 ^ N)) : MeasurableSet (fib N r) := by
  rw [← toZModPow_natCast_val N r]
  have : fib N (PadicInt.toZModPow N ((r.val : ℕ) : ℤ_[3])) =
      (fun z => z - ((r.val : ℕ) : ℤ_[3])) ⁻¹' Metric.closedBall 0 ((3 : ℝ) ^ (-(N : ℤ))) := by
    ext z
    rw [mem_fib_iff]
    simp
  rw [this]
  exact (Metric.isClosed_closedBall.preimage (continuous_sub_right _)).measurableSet

theorem haar_fib_eq (N : ℕ) (r : ZMod (3 ^ N)) : haarZ3 (fib N r) = haarZ3 (fib N 0) := by
  set a : ℤ_[3] := ((r.val : ℕ) : ℤ_[3])
  have ha : PadicInt.toZModPow N a = r := toZModPow_natCast_val N r
  have : fib N r = (fun h => -a + h) ⁻¹' fib N 0 := by
    ext z
    simp only [fib, Set.mem_preimage, Set.mem_singleton_iff, map_add, map_neg, ha]
    constructor
    · intro hz; rw [hz]; ring
    · intro hz; linear_combination hz
  rw [this, measure_preimage_add]

theorem haar_fib (N : ℕ) (r : ZMod (3 ^ N)) : haarZ3 (fib N r) = ((3 : ENNReal) ^ N)⁻¹ := by
  have hsum := sum_measure_preimage_singleton (μ := haarZ3)
    (Finset.univ : Finset (ZMod (3 ^ N))) (f := PadicInt.toZModPow N)
    (fun y _ => measurableSet_fib N y)
  simp only [Finset.coe_univ, Set.preimage_univ, haar_univ] at hsum
  have h2 : ∀ y : ZMod (3 ^ N), haarZ3 (PadicInt.toZModPow N ⁻¹' {y}) = haarZ3 (fib N 0) :=
    fun y => haar_fib_eq N y
  simp only [h2, Finset.sum_const, Finset.card_univ, ZMod.card, nsmul_eq_mul] at hsum
  rw [haar_fib_eq N r]
  push_cast at hsum
  exact ENNReal.eq_inv_of_mul_eq_one_left (by rw [mul_comm]; exact hsum)

/-! ### Integrals of functions of the residue -/

/-- **Integral of a function of the residue modulo `3^N`.** -/
theorem integral_comp_toZModPow (N : ℕ) (F : ZMod (3 ^ N) → ℝ) :
    ∫ z, F (PadicInt.toZModPow N z) ∂haarZ3 = (∑ r, F r) / 3 ^ N := by
  have hpt : (fun z => F (PadicInt.toZModPow N z)) =
      fun z => ∑ r, (fib N r).indicator (fun _ => F r) z := by
    funext z
    rw [Finset.sum_eq_single (PadicInt.toZModPow N z)]
    · simp [fib, Set.indicator]
    · intro r _ hr
      have : z ∉ fib N r := by
        simp only [fib, Set.mem_preimage, Set.mem_singleton_iff]
        exact fun h => hr h.symm
      simp [Set.indicator, this]
    · intro h; exact absurd (Finset.mem_univ _) h
  rw [hpt, integral_finsetSum]
  · simp_rw [integral_indicator_const _ (measurableSet_fib N _), measureReal_def, haar_fib,
      ENNReal.toReal_inv, ENNReal.toReal_pow, ENNReal.toReal_ofNat, smul_eq_mul]
    rw [← Finset.mul_sum, div_eq_inv_mul]
  · intro r _
    exact (integrable_const (F r)).indicator (measurableSet_fib N r)

theorem sum_range_eq_sum_zmod (N : ℕ) (G : ZMod (3 ^ N) → ℝ) :
    ∑ x ∈ range (3 ^ N), G (x : ZMod (3 ^ N)) = ∑ r, G r := by
  refine Finset.sum_nbij' (fun x => (x : ZMod (3 ^ N))) (fun r => r.val) (fun _ _ => mem_univ _)
    (fun r _ => mem_range.mpr (ZMod.val_lt r)) (fun x hx => ?_) (fun r _ => ZMod.natCast_zmod_val r)
    (fun _ _ => rfl)
  rw [ZMod.val_natCast, Nat.mod_eq_of_lt (mem_range.mp hx)]

/-- **The discrete integral is the Haar integral.** If `f(x)` depends only on `x mod 3^N`,
`f(x) = F(x mod 3^N)`, then `integ N f = ∫_{ℤ₃} F(z mod 3^N) dm(z)`. -/
theorem integ_eq_integral (N : ℕ) (f : ℕ → ℝ) (F : ZMod (3 ^ N) → ℝ)
    (hf : ∀ x, f x = F (x : ZMod (3 ^ N))) :
    integ N f = ∫ z, F (PadicInt.toZModPow N z) ∂haarZ3 := by
  rw [integral_comp_toZModPow, ← sum_range_eq_sum_zmod]
  unfold integ
  congr 1
  exact Finset.sum_congr rfl fun x _ => hf x

/-! ### Cylinder densities on `ℤ₃` -/

/-- `1_{I_w}` on `ℤ₃`: the residue of `z` modulo `3^{ℓ(w)}` is that of `B_w`. -/
noncomputable def cylP (w : List ℕ) (z : ℤ_[3]) : ℝ :=
  if PadicInt.toZModPow w.length z = cylinder w.length w then 1 else 0

/-- `H_W = Σ_{w ∈ W} A_w 1_{I_w}` on `ℤ₃`. -/
noncomputable def HP (W : Finset (List ℕ)) (z : ℤ_[3]) : ℝ :=
  ∑ w ∈ W, (multiplier w : ℝ) * cylP w z

/-- `g_{2j}(z) = 4^j z + (4^j - 1)/3` on `ℤ₃`. -/
noncomputable def gP (j : ℕ) (z : ℤ_[3]) : ℤ_[3] := 4 ^ j * z + (cN j : ℤ_[3])

/-- `H_W` as a function of the residue modulo `3^N`. -/
noncomputable def HN (N : ℕ) (W : Finset (List ℕ)) (r : ZMod (3 ^ N)) : ℝ :=
  ∑ w ∈ W, (multiplier w : ℝ) *
    if (ZMod.cast r : ZMod (3 ^ w.length)) = cylinder w.length w then 1 else 0

theorem HP_eq (N : ℕ) (W : Finset (List ℕ)) (hW : ∀ w ∈ W, w.length ≤ N) (z : ℤ_[3]) :
    HP W z = HN N W (PadicInt.toZModPow N z) := by
  unfold HP HN cylP
  refine Finset.sum_congr rfl fun w hw => ?_
  rw [PadicInt.cast_toZModPow _ _ (hW w hw)]

theorem H_eq (N : ℕ) (W : Finset (List ℕ)) (hW : ∀ w ∈ W, w.length ≤ N) (x : ℕ) :
    H W x = HN N W (x : ZMod (3 ^ N)) := by
  unfold H HN cyl
  refine Finset.sum_congr rfl fun w hw => ?_
  rw [ZMod.cast_natCast (pow_dvd_pow 3 (hW w hw))]

theorem toZModPow_gP (N j : ℕ) (z : ℤ_[3]) :
    PadicInt.toZModPow N (gP j z) =
      (4 : ZMod (3 ^ N)) ^ j * PadicInt.toZModPow N z + (cN j : ZMod (3 ^ N)) := by
  unfold gP
  rw [map_add, map_mul, map_pow, map_natCast, map_ofNat]

/-- **The overlap at one shift is a Haar integral.** For families of depth at most `N`,
`∫_{ℤ₃} H_W (H_{W'} ∘ g_{2j}) dm = integ N (H_W · H_{W'} ∘ g_{2j})`. -/
theorem integral_overlap (N j : ℕ) (W W' : Finset (List ℕ)) (hW : ∀ w ∈ W, w.length ≤ N)
    (hW' : ∀ v ∈ W', v.length ≤ N) :
    ∫ z, HP W z * HP W' (gP j z) ∂haarZ3 = integ N (fun x => H W x * H W' (g j x)) := by
  set Φ : ZMod (3 ^ N) → ℝ := fun r =>
    HN N W r * HN N W' ((4 : ZMod (3 ^ N)) ^ j * r + (cN j : ZMod (3 ^ N)))
  have hL : (fun z => HP W z * HP W' (gP j z)) = fun z => Φ (PadicInt.toZModPow N z) := by
    funext z
    rw [HP_eq N W hW, HP_eq N W' hW', toZModPow_gP]
  rw [hL, integ_eq_integral N _ Φ]
  intro x
  rw [H_eq N W hW, H_eq N W' hW', g_cast]

/-! ### Theorem 6.6 on `ℤ₃` -/

open GoodPassages NearSum in
/-- **Theorem 6.6 (power-saving cylinder overlaps) on `ℤ₃`, given Lemma 6.2.** With `m` the
normalized Haar measure on `ℤ₃`, `H_b = Σ_{w ∈ T_b^good} A_w 1_{I_w}` and
`𝒪(b,c) = Σ_{j≥1} w_j ∫ H_b (H_c ∘ g_{2j}) dm`, the series `𝒪(b,c)` and `𝒪(c,b)` converge and
`𝒪(b,c) + 𝒪(c,b) ≤ C b^{-κ₁}` for `1 ≤ b ≤ c ≤ b^{1+δ}`. -/
theorem carry_overlap_power_haar (K : ℕ) (hK : 1 ≤ K) {γ : ℝ} (hγ0 : 0 < γ) (hγ1 : γ < 1)
    (hdrift : ∀ s, s ≠ (0, 0) →
      MassPotential.it RawContraction.Ek K (RawContraction.F K) s ≤ γ * RawContraction.F K s) :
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
  obtain ⟨ω, α, δ, κ₁, C, hω, hα, hδ, hκ, hser⟩ :=
    carry_overlap_power_series K hK hγ0 hγ1 hdrift
  refine ⟨ω, α, δ, κ₁, C, hω, hα, hδ, hκ, ?_⟩
  intro b c hb hbc hc
  have hbq : (1 : ℚ) ≤ b := by exact_mod_cast hb
  have hcq : (1 : ℚ) ≤ c := le_trans hbq hbc
  have hb0 : (0 : ℝ) < b := by linarith
  have hbc' : (b : ℝ) ≤ c := by exact_mod_cast hbc
  set N := lenBound ω c
  have hmono := lenBound_mono (ω := ω) (by linarith) hb0 hbc'
  have hNW : ∀ w ∈ goodFP ω α b, w.length ≤ N := fun w hw =>
    (length_le_lenBound hbq hw).trans hmono
  have hNW' : ∀ v ∈ goodFP ω α c, v.length ≤ N := fun v hv => length_le_lenBound hcq hv
  have e1 : (fun j : ℕ => wj (j + 1) *
      ∫ z, HP (goodFP ω α b) z * HP (goodFP ω α c) (gP (j + 1) z) ∂haarZ3) =
      fun j : ℕ => wj (j + 1) *
        integ N (fun x => H (goodFP ω α b) x * H (goodFP ω α c) (g (j + 1) x)) := by
    funext j; rw [integral_overlap N (j + 1) _ _ hNW hNW']
  have e2 : (fun j : ℕ => wj (j + 1) *
      ∫ z, HP (goodFP ω α c) z * HP (goodFP ω α b) (gP (j + 1) z) ∂haarZ3) =
      fun j : ℕ => wj (j + 1) *
        integ N (fun x => H (goodFP ω α c) x * H (goodFP ω α b) (g (j + 1) x)) := by
    funext j; rw [integral_overlap N (j + 1) _ _ hNW' hNW]
  rw [e1, e2]
  exact hser b c hb hbc hc N le_rfl

end HaarModel

end CollatzBasins
