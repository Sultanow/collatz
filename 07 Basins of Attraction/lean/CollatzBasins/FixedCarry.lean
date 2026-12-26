import CollatzBasins.Hellinger
import CollatzBasins.StrippedLemma

/-!
# The fixed-carry overlap bound

Formal counterpart of Proposition 5.3 of Farrior–Sultanow, *Carry-Potential Contraction and
Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic Self-Similar
Measure*, on the ring `ℤ_[2]` of 2-adic integers, with `T`, `π_N`, `r_N` and `λ = √3/2` as in
`CollatzBasins.Hellinger`.

* `T_iter_two_pow`: `T^d (2^d z + t) = 3^s z + T^d t`, where `s` counts the ones among the first
  `d` bits of `t`: after the `d` alignment steps the output is a unit-affine image of `x`;
* `sum_piN_le`, `sum_piN_class`: points with distinct codes of length `D` have total mass at most
  one, and at most `π_m(x₀)` above a prefix `x₀ mod 2^m`;
* `matching_bound`: the core of the proof. If `y = 2^d u x + t` with a unit `u` on a family of
  pairs whose `x`-codes of length `D_x` and `y`-codes of length `D_y` are distinct, the
  Hellinger mass `Σ √(π_{D_x}(x) π_{D_y}(y))` of the pairs with at least `R` discordances among
  the `m` compared bits is at most `λ^R`. The proof groups the pairs by `x mod 2^m`, applies
  Cauchy–Schwarz in each class and then Proposition 5.2;
* `fixed_carry_pos`, `fixed_carry_neg`: Proposition 5.3 for the two orientations of the integer
  carry. For fixed lengths `k, l`, totals `D_w, D_v`, `j` and carry `Z`, the compatible pairs with
  `r ≥ R` have total weight `A_w A_v 3^{-l}` at most `3^{-(l-k)/2} λ^R`. The common translation of
  all pairs is obtained from the rational relation of `CarryShift` through the embedding
  `ℤ_[2] → ℚ_[2]`;
* `fixed_carry_total`: the unrestricted bound of Proposition 5.3: all compatible pairs together
  have weight at most `3^{-(l-k)/2}`, with no condition on the code lengths.
-/

namespace CollatzBasins

namespace FixedCarry

open Finset Hellinger OffsetSpacing StrippedLemma

/-! ### Alignment -/

/-- The number of ones among the first `d` bits of `x`. -/
noncomputable def onesN (d : ℕ) (x : ℤ_[2]) : ℕ :=
  ((range d).filter fun i => pbit (T^[i] x) = 1).card

theorem onesN_succ (d : ℕ) (x : ℤ_[2]) : onesN (d + 1) x = pbit x + onesN d (T x) := by
  have hb : (if pbit x = 1 then 1 else 0) = pbit x := by
    rcases pbit_cases x with h | h <;> simp [h]
  simp only [onesN, card_filter]
  rw [sum_range_succ', Function.iterate_zero_apply, hb, add_comm]
  rfl

/-- **Alignment.** `T^d (2^d z + t) = 3^s z + T^d t` with `s` the number of ones among the first
`d` bits of `t`. -/
theorem T_iter_two_pow (d : ℕ) : ∀ z t : ℤ_[2],
    T^[d] (2 ^ d * z + t) = 3 ^ onesN d t * z + T^[d] t := by
  induction d with
  | zero => intro z t; simp [onesN]
  | succ d ih =>
    intro z t
    have h : (2 : ℤ_[2]) ^ (d + 1) * z + t = 2 * (2 ^ d * z) + t := by ring
    have h' : (3 : ℤ_[2]) ^ pbit t * (2 ^ d * z) = 2 ^ d * (3 ^ pbit t * z) := by ring
    rw [h, Function.iterate_succ_apply, Function.iterate_succ_apply, T_two_mul_add, h', ih,
      onesN_succ, pow_add]
    ring

theorem piN_add (a b : ℕ) (x : ℤ_[2]) : piN (a + b) x = piN a x * piN b (T^[a] x) := by
  simp only [piN]
  rw [prod_range_add]
  congr 1
  refine prod_congr rfl fun i _ => ?_
  rw [add_comm a i, Function.iterate_add_apply]

theorem bitMass_le_one (b : ℕ) : bitMass b ≤ 1 := by
  unfold bitMass
  split_ifs <;> norm_num

theorem piN_le_one (N : ℕ) (x : ℤ_[2]) : piN N x ≤ 1 :=
  prod_le_one₀ (fun _ _ => (bitMass_pos _).le) fun _ _ => bitMass_le_one _

theorem piN_congr {N : ℕ} {x x' : ℤ_[2]} (h : 2 ^ N ∣ x - x') : piN N x = piN N x' := by
  rw [← bits_eq_iff] at h
  exact prod_congr rfl fun i hi => by rw [h i (mem_range.mp hi)]

theorem rN_congr {N : ℕ} {x x' y y' : ℤ_[2]} (hx : 2 ^ N ∣ x - x') (hy : 2 ^ N ∣ y - y') :
    rN N x y = rN N x' y' := by
  rw [← bits_eq_iff] at hx hy
  unfold rN
  congr 1
  exact filter_congr fun i hi => by rw [hx i (mem_range.mp hi), hy i (mem_range.mp hi)]

/-- Agreement of the first `m` bits and of the next `n` bits gives agreement of `m + n` bits. -/
theorem dvd_of_iterate {m n : ℕ} {a b : ℤ_[2]} (h1 : 2 ^ m ∣ a - b)
    (h2 : 2 ^ n ∣ T^[m] a - T^[m] b) : 2 ^ (m + n) ∣ a - b := by
  rw [← bits_eq_iff] at h1 h2 ⊢
  intro i hi
  rcases Nat.lt_or_ge i m with h | h
  · exact h1 i h
  · obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le h
    have h3 := h2 k (by omega)
    rwa [← Function.iterate_add_apply, ← Function.iterate_add_apply, add_comm k m] at h3

/-! ### Masses of distinct codes -/

theorem dvd_sub_appr (x : ℤ_[2]) (n : ℕ) : 2 ^ n ∣ x - (x.appr n : ℤ_[2]) := by
  have h := PadicInt.appr_spec n x
  rw [Ideal.mem_span_singleton] at h
  simpa using h

theorem term_self (N : ℕ) (x : ℤ_[2]) : term N x x = piN N x := by
  have h0 : rN N x x = 0 := by simp [rN]
  rw [term, h0, pow_zero, mul_one, Real.sqrt_mul_self (piN_nonneg N x)]

theorem sum_piN_range (N : ℕ) : ∑ x ∈ range (2 ^ N), piN N ((x : ℕ) : ℤ_[2]) = 1 := by
  have h := sum_term_affine N 1 1 0 0 not_two_dvd_one not_two_dvd_one
  simp only [one_mul, add_zero] at h
  simpa only [term_self] using h

/-- Points whose codes of length `N` are distinct have total mass at most one. -/
theorem sum_piN_le {α : Type*} (N : ℕ) (S : Finset α) (z : α → ℤ_[2])
    (hz : ∀ p ∈ S, ∀ q ∈ S, 2 ^ N ∣ z p - z q → p = q) :
    ∑ p ∈ S, piN N (z p) ≤ 1 := by
  have hc : ∀ p ∈ S, piN N (z p) = piN N (((z p).appr N : ℕ) : ℤ_[2]) :=
    fun p _ => piN_congr (dvd_sub_appr _ _)
  have hinj : Set.InjOn (fun p => (z p).appr N) S := by
    intro p hp q hq h
    apply hz p hp q hq
    have h1 := dvd_sub_appr (z p) N
    have h2 := dvd_sub_appr (z q) N
    simp only at h
    rw [h] at h1
    have := dvd_sub h1 h2
    simpa using this
  rw [sum_congr rfl hc, ← sum_image (f := fun n : ℕ => piN N (n : ℤ_[2])) hinj]
  calc _ ≤ ∑ n ∈ range (2 ^ N), piN N (n : ℤ_[2]) := by
        refine sum_le_sum_of_subset_of_nonneg ?_ fun _ _ _ => piN_nonneg _ _
        intro n hn
        obtain ⟨p, -, rfl⟩ := mem_image.mp hn
        exact mem_range.mpr (by simpa using PadicInt.appr_lt (z p) N)
    _ = 1 := sum_piN_range N

/-- Points with distinct codes of length `D` above the prefix `z₀ mod 2^m` have total mass at
most `π_m(z₀)`. -/
theorem sum_piN_class {α : Type*} {D m : ℕ} (hm : m ≤ D) (S : Finset α) (z : α → ℤ_[2])
    (z₀ : ℤ_[2]) (hz : ∀ p ∈ S, ∀ q ∈ S, 2 ^ D ∣ z p - z q → p = q)
    (hcl : ∀ p ∈ S, 2 ^ m ∣ z p - z₀) :
    ∑ p ∈ S, piN D (z p) ≤ piN m z₀ := by
  obtain ⟨n, rfl⟩ := Nat.exists_eq_add_of_le hm
  have hs : ∀ p ∈ S, piN (m + n) (z p) = piN m z₀ * piN n (T^[m] (z p)) := by
    intro p hp
    rw [piN_add, piN_congr (hcl p hp)]
  rw [sum_congr rfl hs, ← mul_sum]
  have h1 : ∑ p ∈ S, piN n (T^[m] (z p)) ≤ 1 := by
    apply sum_piN_le n S (fun p => T^[m] (z p))
    intro p hp q hq h
    apply hz p hp q hq
    have hpq : 2 ^ m ∣ z p - z q := by
      have := dvd_sub (hcl p hp) (hcl q hq)
      simpa using this
    exact dvd_of_iterate hpq h
  calc piN m z₀ * ∑ p ∈ S, piN n (T^[m] (z p)) ≤ piN m z₀ * 1 :=
        mul_le_mul_of_nonneg_left h1 (piN_nonneg _ _)
    _ = piN m z₀ := mul_one _

/-! ### The matching argument -/

/-- **The matching bound.** Let `y = 2^d u x + t` with a unit `u` on a family of pairs whose
`x`-codes of length `D_x` and `y`-codes of length `D_y` are distinct, and compare the `m` bits of
`x` with the bits `d, …, d + m - 1` of `y`. The pairs with at least `R` discordances have
Hellinger mass at most `λ^R`. -/
theorem matching_bound {α : Type*} (S : Finset α) (x y : α → ℤ_[2]) {Dx Dy d m : ℕ} (R : ℕ)
    (hm : m ≤ Dx) (hdm : d + m ≤ Dy) {u t : ℤ_[2]} (hu : IsUnit u)
    (hrel : ∀ p ∈ S, y p = 2 ^ d * (u * x p) + t)
    (hx : ∀ p ∈ S, ∀ q ∈ S, 2 ^ Dx ∣ x p - x q → p = q)
    (hy : ∀ p ∈ S, ∀ q ∈ S, 2 ^ Dy ∣ y p - y q → p = q) :
    ∑ p ∈ S with R ≤ rN m (x p) (T^[d] (y p)),
      Real.sqrt (piN Dx (x p) * piN Dy (y p)) ≤ lam ^ R := by
  obtain ⟨u', hu'⟩ : ∃ u', u' = 3 ^ onesN d t * u := ⟨_, rfl⟩
  obtain ⟨t', ht'⟩ : ∃ t', t' = T^[d] t := ⟨_, rfl⟩
  have hu'u : IsUnit u' := hu' ▸ (isUnit_three.pow _).mul hu
  have hTy : ∀ p ∈ S, T^[d] (y p) = u' * x p + t' := by
    intro p hp
    rw [hrel p hp, T_iter_two_pow, hu', ht', mul_assoc]
  have hc : ∀ p, 2 ^ m ∣ x p - ((x p).appr m : ℤ_[2]) := fun p => dvd_sub_appr _ _
  have hcond : ∀ p ∈ S, (R ≤ rN m (x p) (T^[d] (y p)) ↔
      R ≤ rN m (((x p).appr m : ℕ) : ℤ_[2]) (u' * ((x p).appr m : ℕ) + t')) := by
    intro p hp
    have h2 : 2 ^ m ∣ (u' * x p + t') - (u' * (((x p).appr m : ℕ) : ℤ_[2]) + t') := by
      have e : (u' * x p + t') - (u' * (((x p).appr m : ℕ) : ℤ_[2]) + t') =
          u' * (x p - ((x p).appr m : ℤ_[2])) := by ring
      rw [e]
      exact Dvd.dvd.mul_left (hc p) _
    rw [hTy p hp, rN_congr (hc p) h2]
  -- the bound on one class `x ≡ n mod 2^m`
  have hclass : ∀ n : ℕ, ∑ p ∈ S with (x p).appr m = n,
      Real.sqrt (piN Dx (x p) * piN Dy (y p)) ≤
        Real.sqrt (piN m (n : ℤ_[2]) * piN m (u' * n + t')) := by
    intro n
    have hsub : ∀ p ∈ S.filter (fun p => (x p).appr m = n), p ∈ S ∧ (x p).appr m = n :=
      fun p hp => mem_filter.mp hp
    have hxn : ∀ p ∈ S.filter (fun p => (x p).appr m = n), 2 ^ m ∣ x p - (n : ℤ_[2]) := by
      intro p hp
      have := hc p
      rwa [(hsub p hp).2] at this
    have hA : ∑ p ∈ S with (x p).appr m = n, piN Dx (x p) ≤ piN m (n : ℤ_[2]) :=
      sum_piN_class hm _ x n (fun p hp q hq => hx p (hsub p hp).1 q (hsub q hq).1) hxn
    have hB : ∑ p ∈ S with (x p).appr m = n, piN Dy (y p) ≤ piN m (u' * n + t') := by
      have hB1 : ∑ p ∈ S with (x p).appr m = n, piN Dy (y p) ≤
          piN (d + m) (2 ^ d * (u * (n : ℤ_[2])) + t) := by
        refine sum_piN_class hdm _ y _ (fun p hp q hq => hy p (hsub p hp).1 q (hsub q hq).1) ?_
        intro p hp
        rw [hrel p (hsub p hp).1]
        have e : 2 ^ d * (u * x p) + t - (2 ^ d * (u * (n : ℤ_[2])) + t) =
            2 ^ d * (u * (x p - n)) := by ring
        rw [e, pow_add]
        exact mul_dvd_mul_left _ (Dvd.dvd.mul_left (hxn p hp) _)
      have hB2 : piN (d + m) (2 ^ d * (u * (n : ℤ_[2])) + t) ≤ piN m (u' * n + t') := by
        have e : T^[d] (2 ^ d * (u * (n : ℤ_[2])) + t) = u' * n + t' := by
          rw [T_iter_two_pow, hu', ht', mul_assoc]
        rw [piN_add, e]
        calc piN d (2 ^ d * (u * (n : ℤ_[2])) + t) * piN m (u' * n + t') ≤
              1 * piN m (u' * n + t') :=
              mul_le_mul_of_nonneg_right (piN_le_one _ _) (piN_nonneg _ _)
          _ = piN m (u' * n + t') := one_mul _
      exact hB1.trans hB2
    calc ∑ p ∈ S with (x p).appr m = n, Real.sqrt (piN Dx (x p) * piN Dy (y p))
        = ∑ p ∈ S with (x p).appr m = n,
            Real.sqrt (piN Dx (x p)) * Real.sqrt (piN Dy (y p)) :=
          sum_congr rfl fun p _ => Real.sqrt_mul (piN_nonneg _ _) _
      _ ≤ Real.sqrt (∑ p ∈ S with (x p).appr m = n, piN Dx (x p)) *
            Real.sqrt (∑ p ∈ S with (x p).appr m = n, piN Dy (y p)) :=
          Real.sum_sqrt_mul_sqrt_le _ (fun p => piN_nonneg _ _) (fun p => piN_nonneg _ _)
      _ ≤ Real.sqrt (piN m (n : ℤ_[2])) * Real.sqrt (piN m (u' * n + t')) :=
          mul_le_mul (Real.sqrt_le_sqrt hA) (Real.sqrt_le_sqrt hB) (Real.sqrt_nonneg _)
            (Real.sqrt_nonneg _)
      _ = Real.sqrt (piN m (n : ℤ_[2]) * piN m (u' * n + t')) :=
          (Real.sqrt_mul (piN_nonneg _ _) _).symm
  -- assemble the classes
  have hfilter : S.filter (fun p => R ≤ rN m (x p) (T^[d] (y p))) =
      S.filter (fun p => R ≤ rN m (((x p).appr m : ℕ) : ℤ_[2]) (u' * ((x p).appr m : ℕ) + t')) :=
    filter_congr fun p hp => hcond p hp
  have hmaps : ∀ p ∈ S.filter
      (fun p => R ≤ rN m (((x p).appr m : ℕ) : ℤ_[2]) (u' * ((x p).appr m : ℕ) + t')),
      (x p).appr m ∈ (range (2 ^ m)).filter
        (fun n : ℕ => R ≤ rN m (n : ℤ_[2]) (u' * n + t')) := by
    intro p hp
    rw [mem_filter] at hp ⊢
    exact ⟨mem_range.mpr (by simpa using PadicInt.appr_lt (x p) m), hp.2⟩
  rw [hfilter, ← sum_fiberwise_of_maps_to hmaps]
  calc _ ≤ ∑ n ∈ range (2 ^ m) with R ≤ rN m ((n : ℕ) : ℤ_[2]) (u' * (n : ℕ) + t'),
        Real.sqrt (piN m ((n : ℕ) : ℤ_[2]) * piN m (u' * (n : ℕ) + t')) := by
        refine sum_le_sum fun n _ => le_trans ?_ (hclass n)
        refine sum_le_sum_of_subset_of_nonneg ?_ fun _ _ _ => Real.sqrt_nonneg _
        intro p hp
        simp only [mem_filter] at hp ⊢
        exact ⟨hp.1.1, hp.2⟩
    _ ≤ lam ^ R := hellinger_mass_le m R hu'u t'

/-! ### The embedding into `ℚ_[2]` -/

/-- The embedding `ℤ_[2] → ℚ_[2]`. -/
noncomputable abbrev emb : ℤ_[2] →+* ℚ_[2] := PadicInt.Coe.ringHom

theorem emb_injective : Function.Injective emb := fun _ _ h => PadicInt.ext h

theorem emb_X (w : List ℕ) : emb (X w) = (numer w : ℚ_[2]) / 3 ^ (w.length - 1) := by
  have h := congrArg emb (X_spec w)
  rw [map_mul, map_pow, map_ofNat, map_intCast] at h
  rw [eq_div_iff (pow_ne_zero _ (by norm_num)), mul_comm, h]
  exact Int.cast_natCast _

/-- `3⁻¹ ∈ ℤ_[2]`. -/
noncomputable def inv3 : ℤ_[2] := ((isUnit_three.unit⁻¹ : ℤ_[2]ˣ) : ℤ_[2])

theorem three_mul_inv3 : (3 : ℤ_[2]) * inv3 = 1 := isUnit_three.mul_val_inv

theorem emb_inv3 : emb inv3 = 3⁻¹ := by
  have h := congrArg emb three_mul_inv3
  rw [map_mul, map_ofNat, map_one] at h
  exact eq_inv_of_mul_eq_one_right h

/-- The unit `3^a / 3^b` of `ℤ_[2]`. -/
noncomputable def pow3 (a b : ℕ) : ℤ_[2] := 3 ^ a * inv3 ^ b

theorem isUnit_pow3 (a b : ℕ) : IsUnit (pow3 a b) :=
  (isUnit_three.pow a).mul ((Units.isUnit _).pow b)

theorem emb_pow3 (a b : ℕ) : emb (pow3 a b) = 3 ^ a / 3 ^ b := by
  rw [pow3, map_mul, map_pow, map_pow, map_ofNat, emb_inv3, inv_pow, div_eq_mul_inv]

/-- Words with positive exponents and the same total whose codes of that length agree are equal. -/
theorem X_inj {w w' : List ℕ} (hw : w ≠ []) (hw' : w' ≠ []) (pw : ∀ a ∈ w, 1 ≤ a)
    (pw' : ∀ a ∈ w', 1 ≤ a) (hs : w.sum = w'.sum) (h : 2 ^ w.sum ∣ X w - X w') : w = w' := by
  rw [← bits_eq_iff] at h
  apply BinaryCode.wordCode_injective pw pw'
  rw [← code_X w hw pw, ← code_X w' hw' pw', ← hs]
  exact List.map_congr_left fun i hi => h i (List.mem_range.mp hi)

/-! ### Compatible pairs -/

/-- The setup of the matching bound for words. If every pair of a family satisfies the rational
relation `N_y / 3^{k_y - 1} - 2^d (3^a / 3^b) N_x / 3^{k_x - 1} = τ` between the numerators of its
two words, with the same `τ`, then all pairs share one translation `t` with
`X_{w_y} = 2^d (3^a / 3^b) X_{w_x} + t`, and the codes of length `D_x` of the `X_{w_x}` and of
length `D_y` of the `X_{w_y}` are distinct. -/
theorem fixed_carry_setup {α : Type*} (S : Finset α) (wx wy : α → List ℕ)
    {kx ky Dx Dy d a b : ℕ} (τ : ℚ)
    (hS : ∀ p ∈ S, wx p ≠ [] ∧ wy p ≠ [] ∧ (∀ c ∈ wx p, 1 ≤ c) ∧ (∀ c ∈ wy p, 1 ≤ c) ∧
      (wx p).length = kx ∧ (wy p).length = ky ∧ (wx p).sum = Dx ∧ (wy p).sum = Dy)
    (hrel : ∀ p ∈ S, (numer (wy p) : ℚ) / 3 ^ (ky - 1) -
      2 ^ d * ((3 : ℚ) ^ a / 3 ^ b) * ((numer (wx p) : ℚ) / 3 ^ (kx - 1)) = τ)
    (hinj : ∀ p ∈ S, ∀ q ∈ S, wx p = wx q → wy p = wy q → p = q) :
    (∃ t, ∀ p ∈ S, X (wy p) = 2 ^ d * (pow3 a b * X (wx p)) + t) ∧
    (∀ p ∈ S, ∀ q ∈ S, 2 ^ Dx ∣ X (wx p) - X (wx q) → p = q) ∧
    (∀ p ∈ S, ∀ q ∈ S, 2 ^ Dy ∣ X (wy p) - X (wy q) → p = q) := by
  have hτ : ∀ p ∈ S, emb (X (wy p) - 2 ^ d * (pow3 a b * X (wx p))) = Rat.castHom ℚ_[2] τ := by
    intro p hp
    obtain ⟨-, -, -, -, hkx, hky, -, -⟩ := hS p hp
    have h := congrArg (Rat.castHom ℚ_[2]) (hrel p hp)
    simp only [map_sub, map_mul, map_div₀, map_pow, map_natCast, map_ofNat] at h
    rw [← h, map_sub, map_mul, map_mul, map_pow, map_ofNat, emb_X, emb_X, emb_pow3, hkx, hky]
    ring
  have hconst : ∀ p ∈ S, ∀ q ∈ S, X (wy p) - 2 ^ d * (pow3 a b * X (wx p)) =
      X (wy q) - 2 ^ d * (pow3 a b * X (wx q)) :=
    fun p hp q hq => emb_injective ((hτ p hp).trans (hτ q hq).symm)
  obtain ⟨t, ht⟩ : ∃ t, ∀ p ∈ S, X (wy p) = 2 ^ d * (pow3 a b * X (wx p)) + t := by
    rcases S.eq_empty_or_nonempty with h | ⟨p₀, hp₀⟩
    · exact ⟨0, by simp [h]⟩
    · refine ⟨X (wy p₀) - 2 ^ d * (pow3 a b * X (wx p₀)), fun p hp => ?_⟩
      rw [← hconst p hp p₀ hp₀]
      ring
  have hX : ∀ p ∈ S, ∀ q ∈ S, X (wx p) = X (wx q) ↔ X (wy p) = X (wy q) := by
    intro p hp q hq
    rw [ht p hp, ht q hq]
    constructor
    · intro h
      rw [h]
    · intro h
      have h1 := add_right_cancel h
      have h2 := mul_left_cancel₀ (pow_ne_zero d prime_two.ne_zero) h1
      exact (isUnit_pow3 a b).mul_left_cancel h2
  have hwx : ∀ p ∈ S, ∀ q ∈ S, 2 ^ Dx ∣ X (wx p) - X (wx q) → wx p = wx q := by
    intro p hp q hq h
    obtain ⟨hxp, -, pxp, -, -, -, hsp, -⟩ := hS p hp
    obtain ⟨hxq, -, pxq, -, -, -, hsq, -⟩ := hS q hq
    exact X_inj hxp hxq pxp pxq (hsp.trans hsq.symm) (by rw [hsp]; exact h)
  have hwy : ∀ p ∈ S, ∀ q ∈ S, 2 ^ Dy ∣ X (wy p) - X (wy q) → wy p = wy q := by
    intro p hp q hq h
    obtain ⟨-, hyp, -, pyp, -, -, -, hsp⟩ := hS p hp
    obtain ⟨-, hyq, -, pyq, -, -, -, hsq⟩ := hS q hq
    exact X_inj hyp hyq pyp pyq (hsp.trans hsq.symm) (by rw [hsp]; exact h)
  have hxinj : ∀ p ∈ S, ∀ q ∈ S, 2 ^ Dx ∣ X (wx p) - X (wx q) → p = q := by
    intro p hp q hq h
    have e1 := hwx p hp q hq h
    have e2 : X (wy p) = X (wy q) := (hX p hp q hq).mp (by rw [e1])
    have e3 := hwy p hp q hq (by rw [e2, sub_self]; exact dvd_zero _)
    exact hinj p hp q hq e1 e3
  have hyinj : ∀ p ∈ S, ∀ q ∈ S, 2 ^ Dy ∣ X (wy p) - X (wy q) → p = q := by
    intro p hp q hq h
    have e1 := hwy p hp q hq h
    have e2 : X (wx p) = X (wx q) := (hX p hp q hq).mpr (by rw [e1])
    have e3 := hwx p hp q hq (by rw [e2, sub_self]; exact dvd_zero _)
    exact hinj p hp q hq e3 e1
  exact ⟨⟨t, ht⟩, hxinj, hyinj⟩

/-- **The matching bound for words.** If every pair of a family satisfies the rational relation
`N_y / 3^{k_y - 1} - 2^d (3^a / 3^b) N_x / 3^{k_x - 1} = τ` between the numerators of its two
words, with the same `τ`, the bound of `matching_bound` holds for `x = X_{w_x}`, `y = X_{w_y}`. -/
theorem fixed_carry_core {α : Type*} (S : Finset α) (wx wy : α → List ℕ)
    {kx ky Dx Dy d m a b : ℕ} (R : ℕ) (τ : ℚ) (hm : m ≤ Dx) (hdm : d + m ≤ Dy)
    (hS : ∀ p ∈ S, wx p ≠ [] ∧ wy p ≠ [] ∧ (∀ c ∈ wx p, 1 ≤ c) ∧ (∀ c ∈ wy p, 1 ≤ c) ∧
      (wx p).length = kx ∧ (wy p).length = ky ∧ (wx p).sum = Dx ∧ (wy p).sum = Dy)
    (hrel : ∀ p ∈ S, (numer (wy p) : ℚ) / 3 ^ (ky - 1) -
      2 ^ d * ((3 : ℚ) ^ a / 3 ^ b) * ((numer (wx p) : ℚ) / 3 ^ (kx - 1)) = τ)
    (hinj : ∀ p ∈ S, ∀ q ∈ S, wx p = wx q → wy p = wy q → p = q) :
    ∑ p ∈ S with R ≤ rN m (X (wx p)) (T^[d] (X (wy p))),
      Real.sqrt (piN Dx (X (wx p)) * piN Dy (X (wy p))) ≤ lam ^ R := by
  obtain ⟨⟨t, ht⟩, hxinj, hyinj⟩ := fixed_carry_setup S wx wy τ hS hrel hinj
  exact matching_bound S (fun p => X (wx p)) (fun p => X (wy p)) R hm hdm (isUnit_pow3 a b) ht
    hxinj hyinj

/-- Without restriction on the discordances: pairs whose codes are distinct on both sides have
Hellinger mass at most one. -/
theorem matching_total {α : Type*} (S : Finset α) (x y : α → ℤ_[2]) {Dx Dy : ℕ}
    (hx : ∀ p ∈ S, ∀ q ∈ S, 2 ^ Dx ∣ x p - x q → p = q)
    (hy : ∀ p ∈ S, ∀ q ∈ S, 2 ^ Dy ∣ y p - y q → p = q) :
    ∑ p ∈ S, Real.sqrt (piN Dx (x p) * piN Dy (y p)) ≤ 1 := by
  calc ∑ p ∈ S, Real.sqrt (piN Dx (x p) * piN Dy (y p))
      = ∑ p ∈ S, Real.sqrt (piN Dx (x p)) * Real.sqrt (piN Dy (y p)) :=
        sum_congr rfl fun p _ => Real.sqrt_mul (piN_nonneg _ _) _
    _ ≤ Real.sqrt (∑ p ∈ S, piN Dx (x p)) * Real.sqrt (∑ p ∈ S, piN Dy (y p)) :=
        Real.sum_sqrt_mul_sqrt_le _ (fun p => piN_nonneg _ _) (fun p => piN_nonneg _ _)
    _ ≤ Real.sqrt 1 * Real.sqrt 1 :=
        mul_le_mul (Real.sqrt_le_sqrt (sum_piN_le Dx S x hx))
          (Real.sqrt_le_sqrt (sum_piN_le Dy S y hy)) (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
    _ = 1 := by simp

/-- The pairs of Proposition 5.3: words with positive exponents, lengths `k, l`, totals
`D_w, D_v`, and carry `Z = 2^L (B_v - 4^j B_w - c_j) / 3^k`. -/
def Compatible (k l Dw Dv : ℕ) (j Z : ℤ) (p : List ℕ × List ℕ) : Prop :=
  p.1 ≠ [] ∧ p.2 ≠ [] ∧ (∀ a ∈ p.1, 1 ≤ a) ∧ (∀ a ∈ p.2, 1 ≤ a) ∧ p.1.length = k ∧
    p.2.length = l ∧ p.1.sum = Dw ∧ p.2.sum = Dv ∧
    (2 : ℚ) ^ max (p.2.sum : ℤ) (p.1.sum - 2 * j) *
      (offset p.2 - 4 ^ j * offset p.1 - CarryShift.cj j) / 3 ^ p.1.length = Z

/-- The translation `t_* + C_*` for `e ≥ 0`. -/
noncomputable def tauPos (k l Dw Dv : ℕ) (j Z : ℤ) : ℚ :=
  Z * 3 ^ ((k : ℤ) - l + 1) + 2 ^ max (Dv : ℤ) (Dw - 2 * j) * CarryShift.cj j / 3 ^ (l - 1)

/-- The translation `t_* + C_*` for `e < 0`. -/
noncomputable def tauNeg (k Dw Dv : ℕ) (j Z : ℤ) : ℚ :=
  -(3 * Z) - 2 ^ max (Dv : ℤ) (Dw - 2 * j) * CarryShift.cj j / 3 ^ (k - 1)

/-- The weight of a pair: `A_w A_v 3^{-l} = 3^{-(l-k)/2} √(P_*(w) P_*(v))`. -/
theorem weight_eq (k l Dw Dv : ℕ) :
    (3 : ℝ) ^ k / 2 ^ Dw * (3 ^ l / 2 ^ Dv) / 3 ^ l =
      Real.sqrt (3 ^ k / 3 ^ l) * Real.sqrt (3 ^ k / 4 ^ Dw * (3 ^ l / 4 ^ Dv)) := by
  rw [← Real.sqrt_mul (by positivity)]
  have h4 : ∀ n : ℕ, (4 : ℝ) ^ n = (2 ^ n) ^ 2 := fun n => by
    rw [← pow_mul, mul_comm, pow_mul]
    norm_num
  have e : (3 : ℝ) ^ k / 3 ^ l * (3 ^ k / 4 ^ Dw * (3 ^ l / 4 ^ Dv)) =
      (3 ^ k / 2 ^ Dw * (3 ^ l / 2 ^ Dv) / 3 ^ l) ^ 2 := by
    rw [h4, h4]
    field_simp
  rw [e, Real.sqrt_sq (by positivity)]

theorem rel_pos {k l Dw Dv d : ℕ} {j Z : ℤ} (hd : (d : ℤ) = (Dv : ℤ) - Dw + 2 * j)
    {p : List ℕ × List ℕ} (hp : Compatible k l Dw Dv j Z p) :
    (numer p.2 : ℚ) / 3 ^ (l - 1) -
      2 ^ d * ((3 : ℚ) ^ k / 3 ^ l) * ((numer p.1 : ℚ) / 3 ^ (k - 1)) = tauPos k l Dw Dv j Z := by
  obtain ⟨hw, hv, -, -, hk, hl, hDw, hDv, hZ⟩ := hp
  have hr := CarryShift.relation_pos (offset p.1) (offset p.2) p.1.sum p.2.sum p.1.length
    p.2.length j (by omega)
  rw [hZ, two_pow_mul_offset, two_pow_mul_offset, zpow_length hw, zpow_length hv, hk, hl, hDw,
    hDv, ← hd, zpow_natCast] at hr
  rw [tauPos, hr, zpow_sub₀ (by norm_num : (3 : ℚ) ≠ 0), zpow_natCast, zpow_natCast]
  ring

theorem rel_neg {k l Dw Dv d : ℕ} {j Z : ℤ} (he : (Dv : ℤ) - Dw + 2 * j < 0)
    (hd : (d : ℤ) = -((Dv : ℤ) - Dw + 2 * j)) {p : List ℕ × List ℕ}
    (hp : Compatible k l Dw Dv j Z p) :
    (numer p.1 : ℚ) / 3 ^ (k - 1) -
      2 ^ d * ((3 : ℚ) ^ l / 3 ^ k) * ((numer p.2 : ℚ) / 3 ^ (l - 1)) = tauNeg k Dw Dv j Z := by
  obtain ⟨hw, hv, -, -, hk, hl, hDw, hDv, hZ⟩ := hp
  have hr := CarryShift.relation_neg (offset p.1) (offset p.2) p.1.sum p.2.sum p.1.length
    p.2.length j (by omega)
  rw [hZ, two_pow_mul_offset, two_pow_mul_offset, zpow_length hw, zpow_length hv, hk, hl, hDw,
    hDv, ← hd, zpow_natCast] at hr
  rw [tauNeg, hr, zpow_sub₀ (by norm_num : (3 : ℚ) ≠ 0), zpow_natCast, zpow_natCast]
  ring

theorem weight_pair {k l Dw Dv : ℕ} {j Z : ℤ} {p : List ℕ × List ℕ}
    (hp : Compatible k l Dw Dv j Z p) :
    (3 : ℝ) ^ k / 2 ^ Dw * (3 ^ l / 2 ^ Dv) / 3 ^ l =
      Real.sqrt (3 ^ k / 3 ^ l) * Real.sqrt (piN Dw (X p.1) * piN Dv (X p.2)) := by
  obtain ⟨hw, hv, pw, pv, hk, hl, hDw, hDv, -⟩ := hp
  rw [weight_eq, ← hDw, ← hDv, piN_X _ hw pw, piN_X _ hv pv, hk, hl]

theorem compatible_words {k l Dw Dv : ℕ} {j Z : ℤ} {p : List ℕ × List ℕ}
    (hp : Compatible k l Dw Dv j Z p) :
    p.1 ≠ [] ∧ p.2 ≠ [] ∧ (∀ c ∈ p.1, 1 ≤ c) ∧ (∀ c ∈ p.2, 1 ≤ c) ∧ p.1.length = k ∧
      p.2.length = l ∧ p.1.sum = Dw ∧ p.2.sum = Dv := by
  obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, -⟩ := hp
  exact ⟨h1, h2, h3, h4, h5, h6, h7, h8⟩

/-- **Proposition 5.3, first orientation** (`e = D_v - D_w + 2j ≥ 0`, `x = X_w`, `y = X_v`,
`d = e`). For `m ≤ D_w` and `d + m ≤ D_v`, the compatible pairs with at least `R` discordances
among the `m` compared bits have total weight `A_w A_v 3^{-l}` at most `3^{-(l-k)/2} λ^R`. -/
theorem fixed_carry_pos (S : Finset (List ℕ × List ℕ)) {k l Dw Dv d m : ℕ} {j Z : ℤ} (R : ℕ)
    (hd : (d : ℤ) = (Dv : ℤ) - Dw + 2 * j) (hm : m ≤ Dw) (hdm : d + m ≤ Dv)
    (hS : ∀ p ∈ S, Compatible k l Dw Dv j Z p) :
    ∑ p ∈ S with R ≤ rN m (X p.1) (T^[d] (X p.2)),
      (3 : ℝ) ^ k / 2 ^ Dw * (3 ^ l / 2 ^ Dv) / 3 ^ l ≤ Real.sqrt (3 ^ k / 3 ^ l) * lam ^ R := by
  have hcore := fixed_carry_core S Prod.fst Prod.snd (kx := k) (ky := l) (a := k) (b := l) R
    (tauPos k l Dw Dv j Z) hm hdm (fun p hp => compatible_words (hS p hp))
    (fun p hp => rel_pos hd (hS p hp)) (fun p _ q _ h1 h2 => Prod.ext h1 h2)
  rw [sum_congr rfl fun p hp => weight_pair (hS p (mem_filter.mp hp).1), ← mul_sum]
  exact mul_le_mul_of_nonneg_left hcore (Real.sqrt_nonneg _)

/-- **Proposition 5.3, second orientation** (`e = D_v - D_w + 2j < 0`, `x = X_v`, `y = X_w`,
`d = -e`). For `m ≤ D_v` and `d + m ≤ D_w`, the compatible pairs with at least `R` discordances
among the `m` compared bits have total weight `A_w A_v 3^{-l}` at most `3^{-(l-k)/2} λ^R`. -/
theorem fixed_carry_neg (S : Finset (List ℕ × List ℕ)) {k l Dw Dv d m : ℕ} {j Z : ℤ} (R : ℕ)
    (he : (Dv : ℤ) - Dw + 2 * j < 0) (hd : (d : ℤ) = -((Dv : ℤ) - Dw + 2 * j)) (hm : m ≤ Dv)
    (hdm : d + m ≤ Dw) (hS : ∀ p ∈ S, Compatible k l Dw Dv j Z p) :
    ∑ p ∈ S with R ≤ rN m (X p.2) (T^[d] (X p.1)),
      (3 : ℝ) ^ k / 2 ^ Dw * (3 ^ l / 2 ^ Dv) / 3 ^ l ≤ Real.sqrt (3 ^ k / 3 ^ l) * lam ^ R := by
  have hcore := fixed_carry_core S Prod.snd Prod.fst (kx := l) (ky := k) (a := l) (b := k) R
    (tauNeg k Dw Dv j Z) hm hdm
    (fun p hp => by
      obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8⟩ := compatible_words (hS p hp)
      exact ⟨h2, h1, h4, h3, h6, h5, h8, h7⟩)
    (fun p hp => rel_neg he hd (hS p hp)) (fun p _ q _ h1 h2 => Prod.ext h2 h1)
  rw [sum_congr rfl fun p hp => (weight_pair (hS p (mem_filter.mp hp).1)).trans
    (by rw [mul_comm (piN Dw _)]), ← mul_sum]
  exact mul_le_mul_of_nonneg_left hcore (Real.sqrt_nonneg _)

/-- **Proposition 5.3, unrestricted bound.** For fixed lengths `k, l`, totals `D_w, D_v`, `j`
and carry `Z`, all compatible pairs together have weight `A_w A_v 3^{-l}` at most
`3^{-(l-k)/2}`, in both orientations and with no condition on the code lengths (also when
`d > D_y`, where no bits are compared). -/
theorem fixed_carry_total (S : Finset (List ℕ × List ℕ)) {k l Dw Dv : ℕ} {j Z : ℤ}
    (hS : ∀ p ∈ S, Compatible k l Dw Dv j Z p) :
    ∑ _p ∈ S, (3 : ℝ) ^ k / 2 ^ Dw * (3 ^ l / 2 ^ Dv) / 3 ^ l ≤ Real.sqrt (3 ^ k / 3 ^ l) := by
  have hmass : ∑ p ∈ S, Real.sqrt (piN Dw (X p.1) * piN Dv (X p.2)) ≤ 1 := by
    rcases le_or_gt 0 ((Dv : ℤ) - Dw + 2 * j) with he | he
    · obtain ⟨d, hd⟩ := Int.eq_ofNat_of_zero_le he
      obtain ⟨-, hx, hy⟩ := fixed_carry_setup S Prod.fst Prod.snd (a := k) (b := l)
        (tauPos k l Dw Dv j Z) (fun p hp => compatible_words (hS p hp))
        (fun p hp => rel_pos hd.symm (hS p hp)) (fun p _ q _ h1 h2 => Prod.ext h1 h2)
      exact matching_total S _ _ hx hy
    · obtain ⟨d, hd⟩ := Int.eq_ofNat_of_zero_le (by omega : (0 : ℤ) ≤ -((Dv : ℤ) - Dw + 2 * j))
      obtain ⟨-, hx, hy⟩ := fixed_carry_setup S Prod.snd Prod.fst (a := l) (b := k)
        (tauNeg k Dw Dv j Z)
        (fun p hp => by
          obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8⟩ := compatible_words (hS p hp)
          exact ⟨h2, h1, h4, h3, h6, h5, h8, h7⟩)
        (fun p hp => rel_neg he hd.symm (hS p hp)) (fun p _ q _ h1 h2 => Prod.ext h2 h1)
      calc ∑ p ∈ S, Real.sqrt (piN Dw (X p.1) * piN Dv (X p.2))
          = ∑ p ∈ S, Real.sqrt (piN Dv (X p.2) * piN Dw (X p.1)) :=
            sum_congr rfl fun p _ => by rw [mul_comm]
        _ ≤ 1 := matching_total S _ _ hx hy
  rw [sum_congr rfl fun p hp => weight_pair (hS p hp), ← mul_sum]
  calc _ ≤ Real.sqrt (3 ^ k / 3 ^ l) * 1 := mul_le_mul_of_nonneg_left hmass (Real.sqrt_nonneg _)
    _ = _ := mul_one _

end FixedCarry

end CollatzBasins
