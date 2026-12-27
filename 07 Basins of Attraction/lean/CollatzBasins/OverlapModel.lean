import CollatzBasins.TiltedAggregation
import CollatzBasins.RecordMoments

/-!
# A finite model of the cylinder overlaps

Formal counterpart of §4.3 of Farrior–Sultanow, *Carry-Potential Contraction and
Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic Self-Similar
Measure*, for the proof of Theorem 6.6. Functions on `ℤ₃` that are constant on residue classes
modulo `3^N` are modelled as functions of `x ∈ {0, …, 3^N - 1}`, and the Haar integral as
`integ N f = 3^{-N} Σ_{x < 3^N} f(x)`.

* `H W x = Σ_{w ∈ W} A_w 1_{I_w}(x)`, with the cylinder `I_w` of `TiltedAggregation`
  (the residue class of `B_w` modulo `3^{ℓ(w)}`), and `g j x = 4^j x + (4^j - 1)/3`;
* `Compat j w v`: the cylinders of `w` and `v` meet after the shift `g_{2j}`, that is,
  `4^j B_w + c_j ≡ B_v mod 3^{min(ℓ(w), ℓ(v))}`;
* `integ_overlap`: `∫ H_W (H_{W'} ∘ g_{2j}) = Σ_{w, v compatible} A_w A_v 3^{-max(ℓ(w), ℓ(v))}`,
  the identity stated before Proposition 4.3, for all depths `≤ N`;
* `integ_overlap_le`: by Cauchy–Schwarz and the invariance of the residues under `g_{2j}`,
  the overlap at one shift is at most `‖H_W‖₂ ‖H_{W'}‖₂`;
* `integ_sq_le`: `‖H_W‖₂² ≤ n · (π²/2) Σ_{w ∈ W} P_*(w) (1 + V_w²)` for a family with `n`
  lengths, from `tilted_aggregation` at each length;
* `sum_tiltedProb_le`: words of one length with positive exponents have tilted mass at most one;
* `integ_sq_le_uniform`: hence `‖H_W‖₂² ≤ n² (π²/2)(1 + B²)` when `V_w ≤ B` on the family.
-/

namespace CollatzBasins

namespace OverlapModel

open Finset OffsetSpacing TiltedAggregation

/-! ### Counting residues -/

instance (q : ℕ) : NeZero (3 ^ q) := ⟨by positivity⟩

theorem card_filter_mod (N q r : ℕ) (hq : q ≤ N) (hr : r < 3 ^ q) :
    ((range (3 ^ N)).filter (fun x : ℕ => x % 3 ^ q = r)).card = 3 ^ (N - q) := by
  have hpos : 0 < 3 ^ q := by positivity
  have himg : (range (3 ^ N)).filter (fun x : ℕ => x % 3 ^ q = r) =
      (range (3 ^ (N - q))).image (fun t => r + 3 ^ q * t) := by
    ext x
    simp only [mem_filter, mem_range, mem_image]
    constructor
    · rintro ⟨hx, hxr⟩
      refine ⟨x / 3 ^ q, ?_, ?_⟩
      · rw [Nat.div_lt_iff_lt_mul hpos, ← pow_add, Nat.sub_add_cancel hq]
        exact hx
      · rw [← hxr]
        exact Nat.mod_add_div x (3 ^ q)
    · rintro ⟨t, ht, rfl⟩
      constructor
      · calc r + 3 ^ q * t < 3 ^ q + 3 ^ q * t := by omega
          _ = 3 ^ q * (t + 1) := by ring
          _ ≤ 3 ^ q * 3 ^ (N - q) := Nat.mul_le_mul_left _ ht
          _ = 3 ^ N := by rw [← pow_add, Nat.add_sub_of_le hq]
      · rw [Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt hr]
  rw [himg, card_image_of_injective _ (fun a b h => by
    have h' : r + 3 ^ q * a = r + 3 ^ q * b := h
    exact Nat.eq_of_mul_eq_mul_left hpos (Nat.add_left_cancel h')), card_range]

/-- Each residue class modulo `3^q` meets `{0, …, 3^N - 1}` in `3^{N-q}` points. -/
theorem card_fiber (N q : ℕ) (hq : q ≤ N) (b : ZMod (3 ^ q)) :
    ((range (3 ^ N)).filter (fun x : ℕ => (x : ZMod (3 ^ q)) = b)).card = 3 ^ (N - q) := by
  have h : (range (3 ^ N)).filter (fun x : ℕ => (x : ZMod (3 ^ q)) = b) =
      (range (3 ^ N)).filter (fun x : ℕ => x % 3 ^ q = b.val) := by
    refine filter_congr fun x _ => ?_
    conv_lhs => rw [← ZMod.natCast_zmod_val b]
    rw [ZMod.natCast_eq_natCast_iff', Nat.mod_eq_of_lt (ZMod.val_lt b)]
  rw [h]
  exact card_filter_mod N q b.val hq (ZMod.val_lt b)

theorem cast_natCast_pow {p q : ℕ} (hpq : p ≤ q) (x : ℕ) :
    ZMod.castHom (pow_dvd_pow 3 hpq) (ZMod (3 ^ p)) (x : ZMod (3 ^ q)) = (x : ZMod (3 ^ p)) := by
  rw [ZMod.castHom_apply, ZMod.cast_natCast (pow_dvd_pow 3 hpq)]

/-- Two residue conditions at depths `p ≤ q ≤ N`. -/
theorem card_fiber2 (N p q : ℕ) (hpq : p ≤ q) (hq : q ≤ N) (a : ZMod (3 ^ p))
    (b : ZMod (3 ^ q)) :
    ((range (3 ^ N)).filter (fun x : ℕ => (x : ZMod (3 ^ p)) = a ∧ (x : ZMod (3 ^ q)) = b)).card =
      if ZMod.castHom (pow_dvd_pow 3 hpq) (ZMod (3 ^ p)) b = a then 3 ^ (N - q) else 0 := by
  have h : (range (3 ^ N)).filter (fun x : ℕ => (x : ZMod (3 ^ p)) = a ∧ (x : ZMod (3 ^ q)) = b) =
      (range (3 ^ N)).filter (fun x : ℕ => (x : ZMod (3 ^ q)) = b ∧
        ZMod.castHom (pow_dvd_pow 3 hpq) (ZMod (3 ^ p)) b = a) := by
    refine filter_congr fun x _ => ?_
    constructor
    · rintro ⟨h1, h2⟩
      exact ⟨h2, by rw [← h2, cast_natCast_pow hpq, h1]⟩
    · rintro ⟨h1, h2⟩
      exact ⟨by rw [← cast_natCast_pow hpq, h1, h2], h1⟩
  rw [h]
  split_ifs with hc
  · simp only [hc, and_true]
    exact card_fiber N q hq b
  · have he : (range (3 ^ N)).filter (fun x : ℕ => (x : ZMod (3 ^ q)) = b ∧
        ZMod.castHom (pow_dvd_pow 3 hpq) (ZMod (3 ^ p)) b = a) = ∅ :=
      filter_eq_empty_iff.mpr fun x _ hx => hc hx.2
    rw [he, card_empty]

/-! ### Units and casts -/

theorem isUnit_four_pow (q j : ℕ) : IsUnit ((4 : ZMod (3 ^ q)) ^ j) := by
  apply IsUnit.pow
  have h : Nat.Coprime 4 (3 ^ q) := Nat.Coprime.pow_right _ (by decide)
  simpa using (ZMod.isUnit_iff_coprime 4 (3 ^ q)).mpr h

theorem cast_inv_of_unit {p q : ℕ} (hpq : p ≤ q) {a : ZMod (3 ^ q)} (ha : IsUnit a) :
    ZMod.castHom (pow_dvd_pow 3 hpq) (ZMod (3 ^ p)) a⁻¹ =
      (ZMod.castHom (pow_dvd_pow 3 hpq) (ZMod (3 ^ p)) a)⁻¹ := by
  symm
  apply ZMod.inv_eq_of_mul_eq_one
  rw [← map_mul, ZMod.mul_inv_of_unit _ ha, map_one]

theorem cast_cylinder {p q : ℕ} (hpq : p ≤ q) (w : List ℕ) :
    ZMod.castHom (pow_dvd_pow 3 hpq) (ZMod (3 ^ p)) (cylinder q w) = cylinder p w := by
  unfold cylinder
  rw [map_mul, map_natCast, cast_inv_of_unit hpq (isUnit_two_pow q w.sum), map_pow, map_ofNat]

/-! ### The model -/

/-- The indicator of the cylinder `I_w` at the residue `x`. -/
noncomputable def cyl (w : List ℕ) (x : ℕ) : ℝ :=
  if (x : ZMod (3 ^ w.length)) = cylinder w.length w then 1 else 0

/-- `H_W(x) = Σ_{w ∈ W} A_w 1_{I_w}(x)`. -/
noncomputable def H (W : Finset (List ℕ)) (x : ℕ) : ℝ := ∑ w ∈ W, (multiplier w : ℝ) * cyl w x

/-- `c_j = (4^j - 1)/3`. -/
def cN (j : ℕ) : ℕ := (4 ^ j - 1) / 3

/-- `g_{2j}(x) = 4^j x + c_j`. -/
def g (j x : ℕ) : ℕ := 4 ^ j * x + cN j

/-- The discrete Haar integral `3^{-N} Σ_{x < 3^N} f(x)`. -/
noncomputable def integ (N : ℕ) (f : ℕ → ℝ) : ℝ := (∑ x ∈ range (3 ^ N), f x) / 3 ^ N

/-- Compatibility at depth `m`: `4^j B_w + c_j ≡ B_v mod 3^m`. -/
def CompatAt (m j : ℕ) (w v : List ℕ) : Prop :=
  (4 : ZMod (3 ^ m)) ^ j * cylinder m w + (cN j : ZMod (3 ^ m)) = cylinder m v

instance (m j : ℕ) (w v : List ℕ) : Decidable (CompatAt m j w v) := by
  unfold CompatAt; infer_instance

/-- The cylinders of `w` and `v` meet after the shift `g_{2j}`. -/
def Compat (j : ℕ) (w v : List ℕ) : Prop := CompatAt (min w.length v.length) j w v

instance (j : ℕ) (w v : List ℕ) : Decidable (Compat j w v) := by
  unfold Compat; infer_instance

theorem cyl_nonneg (w : List ℕ) (x : ℕ) : 0 ≤ cyl w x := by
  unfold cyl; split_ifs <;> norm_num

theorem H_nonneg (W : Finset (List ℕ)) (x : ℕ) : 0 ≤ H W x :=
  sum_nonneg fun w _ =>
    mul_nonneg (by exact_mod_cast (le_of_lt (RecordMoments.multiplier_pos w))) (cyl_nonneg w x)

theorem g_cast (j x q : ℕ) :
    ((g j x : ℕ) : ZMod (3 ^ q)) = (4 : ZMod (3 ^ q)) ^ j * x + (cN j : ZMod (3 ^ q)) := by
  unfold g; push_cast; ring

/-- The shifted condition solved for `x`. -/
theorem g_eq_iff (j x q : ℕ) (b : ZMod (3 ^ q)) :
    ((g j x : ℕ) : ZMod (3 ^ q)) = b ↔
      (x : ZMod (3 ^ q)) = ((4 : ZMod (3 ^ q)) ^ j)⁻¹ * (b - (cN j : ZMod (3 ^ q))) := by
  have hu := isUnit_four_pow q j
  rw [g_cast]
  constructor
  · intro h
    rw [← h, add_sub_cancel_right, ← mul_assoc, ZMod.inv_mul_of_unit _ hu, one_mul]
  · intro h
    rw [h, ← mul_assoc, ZMod.mul_inv_of_unit _ hu, one_mul, sub_add_cancel]

/-- **The pair count.** Two cylinders of depths `k, l ≤ N` meet after `g_{2j}` in
`3^{N - max(k,l)}` residues if they are compatible, and in none otherwise. -/
theorem card_pair (N j : ℕ) (w v : List ℕ) (hw : w.length ≤ N) (hv : v.length ≤ N) :
    ((range (3 ^ N)).filter (fun x : ℕ => (x : ZMod (3 ^ w.length)) = cylinder w.length w ∧
      ((g j x : ℕ) : ZMod (3 ^ v.length)) = cylinder v.length v)).card =
      if Compat j w v then 3 ^ (N - max w.length v.length) else 0 := by
  set k := w.length with hk
  set l := v.length with hl
  set u := (4 : ZMod (3 ^ l)) ^ j with hu
  have hU := isUnit_four_pow l j
  simp only [g_eq_iff]
  rcases le_total k l with hkl | hlk
  · rw [card_fiber2 N k l hkl hv, max_eq_right hkl]
    refine if_congr ?_ rfl rfl
    unfold Compat
    rw [min_eq_left hkl]
    unfold CompatAt
    rw [map_mul, cast_inv_of_unit hkl hU, map_sub, map_natCast, cast_cylinder hkl, map_pow,
      map_ofNat]
    have hU' := isUnit_four_pow k j
    constructor
    · intro h
      rw [← h, ← mul_assoc, ZMod.mul_inv_of_unit _ hU', one_mul, sub_add_cancel]
    · intro h
      rw [← h, add_sub_cancel_right, ← mul_assoc, ZMod.inv_mul_of_unit _ hU', one_mul]
  · have hswap : (range (3 ^ N)).filter (fun x : ℕ => (x : ZMod (3 ^ k)) = cylinder k w ∧
        (x : ZMod (3 ^ l)) = u⁻¹ * (cylinder l v - (cN j : ZMod (3 ^ l)))) =
        (range (3 ^ N)).filter (fun x : ℕ => (x : ZMod (3 ^ l)) =
          u⁻¹ * (cylinder l v - (cN j : ZMod (3 ^ l))) ∧ (x : ZMod (3 ^ k)) = cylinder k w) :=
      filter_congr fun x _ => and_comm
    rw [hswap, card_fiber2 N l k hlk hw, max_eq_left hlk, cast_cylinder hlk]
    refine if_congr ?_ rfl rfl
    unfold Compat
    rw [min_eq_right hlk]
    unfold CompatAt
    constructor
    · intro h
      rw [h, ← mul_assoc, ZMod.mul_inv_of_unit _ hU, one_mul, sub_add_cancel]
    · intro h
      rw [← h, add_sub_cancel_right, ← mul_assoc, ZMod.inv_mul_of_unit _ hU, one_mul]

theorem sum_cyl_mul_cyl (N j : ℕ) (w v : List ℕ) (hw : w.length ≤ N) (hv : v.length ≤ N) :
    ∑ x ∈ range (3 ^ N), cyl w x * cyl v (g j x) =
      if Compat j w v then (3 : ℝ) ^ (N - max w.length v.length) else 0 := by
  have h : ∀ x : ℕ, cyl w x * cyl v (g j x) =
      if (x : ZMod (3 ^ w.length)) = cylinder w.length w ∧
        ((g j x : ℕ) : ZMod (3 ^ v.length)) = cylinder v.length v then 1 else 0 := by
    intro x
    unfold cyl
    split_ifs <;> simp_all
  rw [sum_congr rfl fun x _ => h x, sum_ite, sum_const_zero, add_zero, sum_const,
    card_pair N j w v hw hv, nsmul_eq_mul, mul_one]
  split_ifs <;> push_cast <;> rfl

/-- **The overlap identity.** `∫ H_W (H_{W'} ∘ g_{2j}) = Σ A_w A_v 3^{-max(ℓ(w), ℓ(v))}` over
the compatible pairs, for families of depths at most `N`. -/
theorem integ_overlap (N j : ℕ) (W W' : Finset (List ℕ)) (hW : ∀ w ∈ W, w.length ≤ N)
    (hW' : ∀ v ∈ W', v.length ≤ N) :
    integ N (fun x => H W x * H W' (g j x)) =
      ∑ w ∈ W, ∑ v ∈ W', if Compat j w v then
        (multiplier w : ℝ) * multiplier v / 3 ^ max w.length v.length else 0 := by
  unfold integ H
  have e : ∀ x : ℕ, (∑ w ∈ W, (multiplier w : ℝ) * cyl w x) *
      (∑ v ∈ W', (multiplier v : ℝ) * cyl v (g j x)) =
      ∑ w ∈ W, ∑ v ∈ W', (multiplier w : ℝ) * multiplier v * (cyl w x * cyl v (g j x)) := by
    intro x
    rw [sum_mul_sum]
    refine sum_congr rfl fun w _ => sum_congr rfl fun v _ => by ring
  simp only [e]
  rw [sum_comm, sum_div]
  refine sum_congr rfl fun w hw => ?_
  rw [sum_comm, sum_div]
  refine sum_congr rfl fun v hv => ?_
  rw [← mul_sum, sum_cyl_mul_cyl N j w v (hW w hw) (hW' v hv)]
  have hmax : max w.length v.length ≤ N := max_le (hW w hw) (hW' v hv)
  split_ifs
  · rw [pow_sub₀ _ (by norm_num : (3 : ℝ) ≠ 0) hmax]
    field_simp
  · simp

/-! ### Invariance under the shift and Cauchy–Schwarz -/

theorem cyl_mod (N : ℕ) (w : List ℕ) (hw : w.length ≤ N) (x : ℕ) :
    cyl w (x % 3 ^ N) = cyl w x := by
  unfold cyl
  have h : ((x % 3 ^ N : ℕ) : ZMod (3 ^ w.length)) = (x : ZMod (3 ^ w.length)) := by
    rw [ZMod.natCast_eq_natCast_iff', Nat.mod_mod_of_dvd _ (pow_dvd_pow 3 hw)]
  rw [h]

theorem H_mod (N : ℕ) (W : Finset (List ℕ)) (hW : ∀ w ∈ W, w.length ≤ N) (x : ℕ) :
    H W (x % 3 ^ N) = H W x := by
  unfold H
  exact sum_congr rfl fun w hw => by rw [cyl_mod N w (hW w hw)]

/-- `x ↦ g_{2j}(x) mod 3^N` permutes the residues modulo `3^N`. -/
theorem sum_g_mod (N j : ℕ) (φ : ℕ → ℝ) :
    ∑ x ∈ range (3 ^ N), φ (g j x % 3 ^ N) = ∑ x ∈ range (3 ^ N), φ x := by
  have hmaps : ∀ x ∈ range (3 ^ N), g j x % 3 ^ N ∈ range (3 ^ N) :=
    fun x _ => mem_range.mpr (Nat.mod_lt _ (by positivity))
  have hinj : Set.InjOn (fun x => g j x % 3 ^ N) (range (3 ^ N) : Set ℕ) := by
    intro x hx y hy h
    simp only [coe_range, Set.mem_Iio] at hx hy
    have h1 : ((g j x : ℕ) : ZMod (3 ^ N)) = ((g j y : ℕ) : ZMod (3 ^ N)) := by
      rw [ZMod.natCast_eq_natCast_iff']
      exact h
    rw [g_cast, g_cast] at h1
    have h2 : (x : ZMod (3 ^ N)) = (y : ZMod (3 ^ N)) :=
      (isUnit_four_pow N j).mul_left_cancel (add_right_cancel h1)
    rw [ZMod.natCast_eq_natCast_iff', Nat.mod_eq_of_lt hx, Nat.mod_eq_of_lt hy] at h2
    exact h2
  have hsurj : Set.SurjOn (fun x => g j x % 3 ^ N) (range (3 ^ N) : Set ℕ)
      (range (3 ^ N) : Set ℕ) :=
    surjOn_of_injOn_of_card_le _ (fun x hx => mem_coe.mpr (hmaps x (mem_coe.mp hx))) hinj le_rfl
  exact sum_nbij (fun x => g j x % 3 ^ N) hmaps hinj hsurj (fun x _ => rfl)

/-- **Cauchy–Schwarz for the overlap at one shift.** -/
theorem integ_overlap_le (N j : ℕ) (W W' : Finset (List ℕ)) (hW' : ∀ v ∈ W', v.length ≤ N) :
    integ N (fun x => H W x * H W' (g j x)) ≤
      Real.sqrt (integ N (fun x => H W x ^ 2)) * Real.sqrt (integ N (fun x => H W' x ^ 2)) := by
  unfold integ
  have hsq : ∑ x ∈ range (3 ^ N), H W' (g j x) ^ 2 = ∑ x ∈ range (3 ^ N), H W' x ^ 2 := by
    rw [← sum_g_mod N j (fun y => H W' y ^ 2)]
    exact sum_congr rfl fun x _ => by rw [H_mod N W' hW']
  have hcs := Real.sum_mul_le_sqrt_mul_sqrt (range (3 ^ N)) (fun x => H W x)
    (fun x => H W' (g j x))
  rw [hsq] at hcs
  have h3 : (0 : ℝ) < 3 ^ N := by positivity
  calc (∑ x ∈ range (3 ^ N), H W x * H W' (g j x)) / 3 ^ N ≤
        (Real.sqrt (∑ x ∈ range (3 ^ N), H W x ^ 2) *
          Real.sqrt (∑ x ∈ range (3 ^ N), H W' x ^ 2)) / 3 ^ N :=
        div_le_div_of_nonneg_right hcs h3.le
    _ = _ := by
        rw [Real.sqrt_div' _ h3.le, Real.sqrt_div' _ h3.le, div_mul_div_comm,
          Real.mul_self_sqrt h3.le]

/-! ### The `L²` norm -/

/-- At one length `k ≤ N`: `‖H_W‖₂² = 3^{-k} Σ_r (Σ_{w : I_w = r} A_w)²`. -/
theorem integ_sq_single (N k : ℕ) (W : Finset (List ℕ)) (hk : k ≤ N)
    (hlen : ∀ w ∈ W, w.length = k) :
    integ N (fun x => H W x ^ 2) =
      1 / (3 : ℝ) ^ k * ∑ r ∈ W.image (cylinder k),
        (∑ w ∈ W with cylinder k w = r, (multiplier w : ℝ)) ^ 2 := by
  set F : ZMod (3 ^ k) → ℝ := fun r => ∑ w ∈ W with cylinder k w = r, (multiplier w : ℝ)
    with hF
  have hH : ∀ x : ℕ, H W x = F (x : ZMod (3 ^ k)) := by
    intro x
    unfold H cyl
    rw [hF]
    dsimp only
    rw [sum_filter]
    refine sum_congr rfl fun w hw => ?_
    have hl := hlen w hw
    rw [hl]
    by_cases h : (x : ZMod (3 ^ k)) = cylinder k w
    · simp only [h, ↓reduceIte, mul_one]
    · simp only [h, Ne.symm h, ↓reduceIte, mul_zero]
  have hfib : ∑ x ∈ range (3 ^ N), F (x : ZMod (3 ^ k)) ^ 2 =
      (3 : ℝ) ^ (N - k) * ∑ r : ZMod (3 ^ k), F r ^ 2 := by
    rw [← sum_fiberwise (range (3 ^ N)) (fun x : ℕ => (x : ZMod (3 ^ k))), mul_sum]
    refine sum_congr rfl fun r _ => ?_
    rw [sum_congr rfl fun x hx => by rw [(mem_filter.mp hx).2], sum_const, card_fiber N k hk r,
      nsmul_eq_mul]
    push_cast
    ring
  have hsub : ∑ r : ZMod (3 ^ k), F r ^ 2 = ∑ r ∈ W.image (cylinder k), F r ^ 2 := by
    symm
    refine sum_subset (subset_univ _) fun r _ hr => ?_
    have he : W.filter (fun w => cylinder k w = r) = ∅ :=
      filter_eq_empty_iff.mpr fun w hw h => hr (mem_image.mpr ⟨w, hw, h⟩)
    simp [hF, he]
  unfold integ
  simp only [hH]
  rw [hfib, hsub, pow_sub₀ _ (by norm_num : (3 : ℝ) ≠ 0) hk]
  field_simp
  rfl

/-- Over the lengths: `‖H_W‖₂² ≤ n Σ_k ‖H_{W_k}‖₂²` with `n` the number of lengths. -/
theorem integ_sq_le_lengths (N : ℕ) (W : Finset (List ℕ)) :
    integ N (fun x => H W x ^ 2) ≤ ((W.image List.length).card : ℝ) *
      ∑ k ∈ W.image List.length, integ N (fun x => H (W.filter (·.length = k)) x ^ 2) := by
  have hsplit : ∀ x : ℕ, H W x = ∑ k ∈ W.image List.length, H (W.filter (·.length = k)) x := by
    intro x
    unfold H
    rw [← sum_fiberwise_of_maps_to (fun w hw => mem_image_of_mem List.length hw)]
  unfold integ
  rw [mul_sum]
  simp only [hsplit, ← mul_div_assoc, ← sum_div]
  have h3 : (0 : ℝ) < 3 ^ N := by positivity
  apply div_le_div_of_nonneg_right _ h3.le
  have sq_sum_le_card : ∀ x : ℕ, (∑ k ∈ W.image List.length, H (W.filter (·.length = k)) x) ^ 2
      ≤ ((W.image List.length).card : ℝ) *
        ∑ k ∈ W.image List.length, H (W.filter (·.length = k)) x ^ 2 := by
    intro x
    have := sum_mul_sq_le_sq_mul_sq (W.image List.length)
      (fun k => H (W.filter (·.length = k)) x) (fun _ => (1 : ℝ))
    simp only [mul_one, one_pow, sum_const, nsmul_eq_mul] at this
    linarith
  calc _ ≤ ∑ x ∈ range (3 ^ N), ((W.image List.length).card : ℝ) *
        ∑ k ∈ W.image List.length, H (W.filter (·.length = k)) x ^ 2 :=
        sum_le_sum fun x _ => sq_sum_le_card x
    _ = _ := by simp_rw [mul_sum]; exact sum_comm

/-- **`L²` bound.** For a family of words with positive exponents, of depths at most `N` and
with `n` distinct lengths, `‖H_W‖₂² ≤ n (π²/2) Σ_{w ∈ W} P_*(w)(1 + V_w²)`. -/
theorem integ_sq_le (N : ℕ) (W : Finset (List ℕ)) (hW : ∀ w ∈ W, w.length ≤ N)
    (hpos : ∀ w ∈ W, ∀ a ∈ w, 1 ≤ a) :
    integ N (fun x => H W x ^ 2) ≤ ((W.image List.length).card : ℝ) *
      (Real.pi ^ 2 / 2 * ∑ w ∈ W, tiltedProb w * (1 + (normOffset w : ℝ) ^ 2)) := by
  refine (integ_sq_le_lengths N W).trans (mul_le_mul_of_nonneg_left ?_ (Nat.cast_nonneg _))
  rw [← sum_fiberwise_of_maps_to (fun w hw => mem_image_of_mem List.length hw), mul_sum]
  refine sum_le_sum fun k hk => ?_
  obtain ⟨w₀, hw₀, rfl⟩ := mem_image.mp hk
  have hlen : ∀ w ∈ W.filter (·.length = w₀.length), w.length = w₀.length :=
    fun w hw => (mem_filter.mp hw).2
  rw [integ_sq_single N w₀.length _ (hW w₀ hw₀) hlen]
  exact tilted_aggregation w₀.length _ hlen fun w hw => hpos w (mem_filter.mp hw).1

/-! ### Tilted mass -/

theorem geom_tilted (M : ℕ) : ∑ a ∈ range M, 3 * (1 / 4 : ℝ) ^ (a + 1) = 1 - (1 / 4) ^ M := by
  induction M with
  | zero => simp
  | succ M ih => rw [sum_range_succ, ih]; ring

theorem sum_geom_le_one (S : Finset ℕ) (hS : ∀ a ∈ S, 1 ≤ a) :
    ∑ a ∈ S, 3 * (1 / 4 : ℝ) ^ a ≤ 1 := by
  set M := S.sup id with hM
  have hsub : S ⊆ (range M).image (· + 1) := by
    intro a ha
    have h1 := hS a ha
    have h2 : a ≤ M := le_sup (f := id) ha
    exact mem_image.mpr ⟨a - 1, mem_range.mpr (by omega), by omega⟩
  calc ∑ a ∈ S, 3 * (1 / 4 : ℝ) ^ a ≤ ∑ a ∈ (range M).image (· + 1), 3 * (1 / 4 : ℝ) ^ a :=
        sum_le_sum_of_subset_of_nonneg hsub fun _ _ _ => by positivity
    _ = ∑ a ∈ range M, 3 * (1 / 4 : ℝ) ^ (a + 1) :=
        sum_image fun a _ b _ h => by simpa using h
    _ = 1 - (1 / 4) ^ M := geom_tilted M
    _ ≤ 1 := by have : (0 : ℝ) ≤ (1 / 4) ^ M := by positivity
                linarith

theorem tiltedProb_cons (a : ℕ) (t : List ℕ) :
    tiltedProb (a :: t) = 3 * (1 / 4 : ℝ) ^ a * tiltedProb t := by
  simp [tiltedProb]

theorem tiltedProb_nonneg (w : List ℕ) : 0 ≤ tiltedProb w := by
  unfold tiltedProb
  exact List.prod_nonneg fun x hx => by
    obtain ⟨a, -, rfl⟩ := List.mem_map.mp hx
    positivity

/-- **Tilted mass.** Distinct words of one length with positive exponents have
`Σ P_*(w) ≤ 1`. -/
theorem sum_tiltedProb_le (k : ℕ) : ∀ W : Finset (List ℕ), (∀ w ∈ W, w.length = k) →
    (∀ w ∈ W, ∀ a ∈ w, 1 ≤ a) → ∑ w ∈ W, tiltedProb w ≤ 1 := by
  induction k with
  | zero =>
    intro W hl _
    have hW : ∀ w ∈ W, w = [] := fun w hw => List.length_eq_zero_iff.mp (hl w hw)
    have hc : W.card ≤ 1 := card_le_one.mpr fun a ha b hb => by rw [hW a ha, hW b hb]
    calc ∑ w ∈ W, tiltedProb w = ∑ w ∈ W, (1 : ℝ) :=
          sum_congr rfl fun w hw => by rw [hW w hw]; simp [tiltedProb]
      _ = W.card := by simp
      _ ≤ 1 := by exact_mod_cast hc
  | succ k ih =>
    intro W hl hp
    rw [← sum_fiberwise_of_maps_to (fun w hw => mem_image_of_mem List.headI hw)]
    have hfib : ∀ a ∈ W.image List.headI,
        ∑ w ∈ W with w.headI = a, tiltedProb w ≤ 3 * (1 / 4 : ℝ) ^ a := by
      intro a _
      have hform : ∀ w ∈ W.filter (·.headI = a), w = a :: w.tail := by
        intro w hw
        obtain ⟨hwW, hwa⟩ := mem_filter.mp hw
        obtain ⟨b, t, rfl⟩ := List.exists_cons_of_length_eq_add_one (hl w hwW)
        simp only [List.headI_cons] at hwa
        rw [hwa, List.tail_cons]
      have e1 : ∑ w ∈ W with w.headI = a, tiltedProb w =
          3 * (1 / 4 : ℝ) ^ a * ∑ w ∈ W with w.headI = a, tiltedProb w.tail := by
        rw [mul_sum]
        exact sum_congr rfl fun w hw => by rw [hform w hw, tiltedProb_cons, List.tail_cons]
      have e2 : ∑ w ∈ W with w.headI = a, tiltedProb w.tail =
          ∑ t ∈ (W.filter (·.headI = a)).image List.tail, tiltedProb t := by
        rw [sum_image]
        intro w₁ h₁ w₂ h₂ h
        rw [hform w₁ h₁, hform w₂ h₂]
        exact congrArg _ h
      have hih := ih ((W.filter (·.headI = a)).image List.tail)
        (fun t ht => by
          obtain ⟨w, hw, rfl⟩ := mem_image.mp ht
          have := hl w (mem_filter.mp hw).1
          rw [List.length_tail, this]; rfl)
        (fun t ht c hc => by
          obtain ⟨w, hw, rfl⟩ := mem_image.mp ht
          exact hp w (mem_filter.mp hw).1 c (List.mem_of_mem_tail hc))
      rw [e1, e2]
      calc 3 * (1 / 4 : ℝ) ^ a * ∑ t ∈ _, tiltedProb t ≤ 3 * (1 / 4 : ℝ) ^ a * 1 :=
            mul_le_mul_of_nonneg_left hih (by positivity)
        _ = _ := mul_one _
    calc _ ≤ ∑ a ∈ W.image List.headI, 3 * (1 / 4 : ℝ) ^ a := sum_le_sum hfib
      _ ≤ 1 := by
          apply sum_geom_le_one
          intro a ha
          obtain ⟨w, hw, rfl⟩ := mem_image.mp ha
          obtain ⟨b, t, rfl⟩ := List.exists_cons_of_length_eq_add_one (hl w hw)
          simpa using hp _ hw b (by simp)

/-- Tilted mass of a family with `n` lengths: at most `n`. -/
theorem sum_tiltedProb_le_lengths (W : Finset (List ℕ)) (hpos : ∀ w ∈ W, ∀ a ∈ w, 1 ≤ a) :
    ∑ w ∈ W, tiltedProb w ≤ (W.image List.length).card := by
  rw [← sum_fiberwise_of_maps_to (fun w hw => mem_image_of_mem List.length hw)]
  calc _ ≤ ∑ _k ∈ W.image List.length, (1 : ℝ) := sum_le_sum fun k _ =>
        sum_tiltedProb_le k _ (fun w hw => (mem_filter.mp hw).2)
          (fun w hw => hpos w (mem_filter.mp hw).1)
    _ = _ := by simp

/-- **Uniform `L²` bound.** If `V_w ≤ B` on the family, then `‖H_W‖₂² ≤ n² (π²/2)(1 + B²)`. -/
theorem integ_sq_le_uniform (N : ℕ) (W : Finset (List ℕ)) (hW : ∀ w ∈ W, w.length ≤ N)
    (hpos : ∀ w ∈ W, ∀ a ∈ w, 1 ≤ a) (B : ℝ) (hB : ∀ w ∈ W, (normOffset w : ℝ) ≤ B) :
    integ N (fun x => H W x ^ 2) ≤
      ((W.image List.length).card : ℝ) ^ 2 * (Real.pi ^ 2 / 2 * (1 + B ^ 2)) := by
  set n : ℝ := ((W.image List.length).card : ℝ)
  have hn : 0 ≤ n := Nat.cast_nonneg _
  have hsum : ∑ w ∈ W, tiltedProb w * (1 + (normOffset w : ℝ) ^ 2) ≤ n * (1 + B ^ 2) := by
    calc _ ≤ ∑ w ∈ W, tiltedProb w * (1 + B ^ 2) := sum_le_sum fun w hw => by
          have h0 : (0 : ℝ) ≤ normOffset w := by exact_mod_cast normOffset_nonneg w
          have h1 : (normOffset w : ℝ) ^ 2 ≤ B ^ 2 := pow_le_pow_left₀ h0 (hB w hw) 2
          exact mul_le_mul_of_nonneg_left (by linarith) (tiltedProb_nonneg w)
      _ = (∑ w ∈ W, tiltedProb w) * (1 + B ^ 2) := by rw [sum_mul]
      _ ≤ n * (1 + B ^ 2) :=
          mul_le_mul_of_nonneg_right (sum_tiltedProb_le_lengths W hpos) (by positivity)
  calc _ ≤ n * (Real.pi ^ 2 / 2 * ∑ w ∈ W, tiltedProb w * (1 + (normOffset w : ℝ) ^ 2)) :=
        integ_sq_le N W hW hpos
    _ ≤ n * (Real.pi ^ 2 / 2 * (n * (1 + B ^ 2))) := by gcongr
    _ = _ := by ring

end OverlapModel

end CollatzBasins
