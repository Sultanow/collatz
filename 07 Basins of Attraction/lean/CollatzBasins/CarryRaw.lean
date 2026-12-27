import CollatzBasins.PathBridge
import CollatzBasins.StrippedLemma

/-!
# The fixed-carry raw bound

Formal counterpart of Proposition 6.5 of Farrior–Sultanow, *Carry-Potential Contraction and
Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic Self-Similar
Measure*: for fixed lengths, totals, `j ≠ 0` and carry `Z`, the total overlap weight of the
compatible pairs is at most `4^θ 2^{θ(2|j|+1)/K} ρ^{⌊m/K⌋} 3^{-(l-k)/2}`, with `θ, ρ` from
Proposition 6.4.

The proof connects three representations: the 2-adic pairs of `FixedCarry`, the lattice states
of `RawContraction` and `PathBridge`, and the stripped states of `StrippedLemma`.

* `srel_start`: relation (6.1) at `i = 0` is the stripped relation of the lattice state
  `σ₀ = toLat (state d)` modulo `2^m`, in `ℤ_[2]`;
* `st_state`: the states `st i` of the bridge are the stripped states `state (d + i)`, so the
  paths of actual pairs avoid `(0,0)` and end at potential at most `(2|j|+1) log 2`;
* `state_common`: the starting state depends only on the first `d` bits of `y`;
* `raw_core`: the matching argument over the classes of `x mod 2^m`, the path bridge on one
  representative per class and the iterated block bound;
* `carry_raw`: Proposition 6.5 in both orientations, with `θ, ρ` from `raw_contract`, given the
  block drift of Lemma 6.2.
-/

namespace CollatzBasins

namespace CarryRaw

open Finset Hellinger MassPotential RawContraction PathBridge FixedCarry StrippedLemma
  OffsetSpacing

/-! ### Steps of paths -/

theorem st_succ_last (i : ℕ) : ∀ (s : State) (x y : ℤ_[2]),
    st (i + 1) s x y = next (st i s x y) (pbit (T^[i] x)) (pbit (T^[i] y)) := by
  induction i with
  | zero => intro s x y; rfl
  | succ i ih =>
    intro s x y
    rw [st_succ, ih, st_succ, Function.iterate_succ_apply, Function.iterate_succ_apply]

/-- Paths depend only on the bits read. -/
theorem st_congr (i : ℕ) : ∀ (s : State) (x y y' : ℤ_[2]), 2 ^ i ∣ y - y' →
    st i s x y = st i s x y' := by
  induction i with
  | zero => intro s x y y' _; rfl
  | succ i ih =>
    intro s x y y' h
    have hb : pbit y = pbit y' :=
      pbit_congr (dvd_trans (dvd_pow_self 2 (Nat.succ_ne_zero i)) h)
    rw [st_succ, st_succ, hb]
    exact ih _ _ _ _ ((T_congr hb).mp h)

/-! ### The stripped relation modulo `2^m` -/

/-- The stripped relation of `s` modulo `2^m`. -/
def SRelMod (s : State) (m : ℕ) (x y : ℤ_[2]) : Prop :=
  2 ^ m ∣ (3 : ℤ_[2]) ^ (-s.1).toNat * y - 3 ^ s.1.toNat * x - s.2

theorem inv3_pow_mul (n : ℕ) : inv3 ^ n * (3 : ℤ_[2]) ^ n = 1 := by
  rw [← mul_pow, mul_comm, three_mul_inv3, one_pow]

/-- A pair in the relation modulo `2^m` agrees in `m` bits with a pair in the exact relation. -/
theorem srel_of_mod {s : State} {m : ℕ} {x y : ℤ_[2]} (h : SRelMod s m x y) :
    ∃ y' : ℤ_[2], SRel s x y' ∧ 2 ^ m ∣ y - y' := by
  set D := (3 : ℤ_[2]) ^ (-s.1).toNat * y - 3 ^ s.1.toNat * x - s.2 with hD
  refine ⟨y - inv3 ^ (-s.1).toNat * D, ?_, ?_⟩
  · unfold SRel
    have e := inv3_pow_mul (-s.1).toNat
    linear_combination (-D) * e
  · rw [sub_sub_cancel]
    exact Dvd.dvd.mul_left h _

/-- Congruent 2-adic integers have the same approximation. -/
theorem appr_eq_of_dvd {m : ℕ} {x x' : ℤ_[2]} (h : 2 ^ m ∣ x - x') : x.appr m = x'.appr m := by
  have h1 := dvd_sub_appr x m
  have h2 := dvd_sub_appr x' m
  have h3 : (2 : ℤ_[2]) ^ m ∣ (((x.appr m : ℤ) - (x'.appr m : ℤ) : ℤ) : ℤ_[2]) := by
    have e : (((x.appr m : ℤ) - (x'.appr m : ℤ) : ℤ) : ℤ_[2]) =
        (x - x') - (x - (x.appr m : ℤ_[2])) + (x' - (x'.appr m : ℤ_[2])) := by push_cast; ring
    rw [e]
    exact dvd_add (dvd_sub h h1) h2
  rw [show (2 : ℤ_[2]) ^ m = ((2 : ℕ) : ℤ_[2]) ^ m by norm_num, PadicInt.pow_p_dvd_int_iff] at h3
  have l1 := PadicInt.appr_lt x m
  have l2 := PadicInt.appr_lt x' m
  simp only [Nat.cast_ofNat] at h3
  have l1' : ((x.appr m : ℕ) : ℤ) < (2 : ℤ) ^ m := by exact_mod_cast l1
  have l2' : ((x'.appr m : ℕ) : ℤ) < (2 : ℤ) ^ m := by exact_mod_cast l2
  have h4 : ((x.appr m : ℤ) - (x'.appr m : ℤ)) = 0 := by
    apply Int.eq_zero_of_abs_lt_dvd h3
    rw [abs_lt]
    constructor <;> omega
  omega

/-! ### Lattice form of stripped states -/

/-- The lattice state `(q, t 3^{-min(q,0)})` of a stripped state `(q, t)`. -/
noncomputable def toLat (s : ℤ × ℚ) : State := (s.1, ⌊s.2 * 3 ^ (-min s.1 0)⌋)

theorem toLat_of_lattice {s : ℤ × ℚ} {τ : ℤ} (h : s.2 = 3 ^ min s.1 0 * τ) :
    toLat s = (s.1, τ) := by
  unfold toLat
  congr 1
  rw [h, show (3 : ℚ) ^ min s.1 0 * τ * 3 ^ (-min s.1 0) = τ by
    rw [mul_comm, ← mul_assoc, ← zpow_add₀ (by norm_num : (3 : ℚ) ≠ 0), neg_add_cancel, zpow_zero,
      one_mul], Int.floor_intCast]

theorem tr_toLat {s : ℤ × ℚ} {τ : ℤ} (h : s.2 = 3 ^ min s.1 0 * τ) :
    tr (toLat s) = (s.2 : ℝ) := by
  rw [toLat_of_lattice h, tr, h]
  push_cast
  ring

theorem toLat_ne_zero {s : ℤ × ℚ} {τ : ℤ} (h : s.2 = 3 ^ min s.1 0 * τ) (hs : s ≠ (0, 0)) :
    toLat s ≠ (0, 0) := by
  rw [toLat_of_lattice h]
  intro h0
  apply hs
  simp only [Prod.mk.injEq] at h0
  obtain ⟨h1, h2⟩ := h0
  refine Prod.ext h1 ?_
  rw [h, h2]
  simp

/-! ### Bits of `X_u` -/

theorem pbit_iter (u : List ℕ) (i : ℕ) : pbit (T^[i] (X u)) = BinaryCode.bit (iter u i) :=
  pbit_of_numer (iterate_of_numer (X_spec u) i)

theorem tNext_cast (q : ℤ) (t : ℚ) (a b : ℕ) :
    ((CarryShift.tNext q t a b : ℚ) : ℝ) = StrippedCarry.tNext q (t : ℝ) a b := by
  unfold CarryShift.tNext StrippedCarry.tNext
  push_cast
  ring

/-- **The path is the stripped run.** -/
theorem st_state {u u' : List ℕ} {d m J : ℕ} {t₀ : ℚ} (h : Stripped u u' d m J t₀) :
    ∀ i ≤ m, st i (toLat (state u u' d t₀ d)) (X u) (T^[d] (X u')) =
      toLat (state u u' d t₀ (d + i)) := by
  intro i
  induction i with
  | zero => intro _; rfl
  | succ i ih =>
    intro hi
    obtain ⟨τ, hτ⟩ := h.lattice i (by omega)
    obtain ⟨τ', hτ'⟩ := h.lattice (i + 1) hi
    have hpar := h.parity i (by omega) τ hτ
    have ha : pbit (T^[i] (X u)) = BinaryCode.bit (iter u i) := pbit_iter u i
    have hb : pbit (T^[i] (T^[d] (X u'))) = BinaryCode.bit (iter u' (d + i)) := by
      rw [← Function.iterate_add_apply, add_comm i d]
      exact pbit_iter u' (d + i)
    have hs := state_joint u u' d t₀ i
    rw [st_succ_last, ih (by omega), ha, hb, toLat_of_lattice hτ]
    set a := BinaryCode.bit (iter u i) with hadef
    set b := BinaryCode.bit (iter u' (d + i)) with hbdef
    have ha1 : a ≤ 1 := bit_le_one _
    have hb1 : b ≤ 1 := bit_le_one _
    have heven : Even ((a : ℤ) + (state u u' d t₀ (d + i), τ).2 - b) := by
      simp only
      rw [Int.even_iff]
      by_cases hab : a = b
      · have : ¬ Odd τ := fun ho => (hpar.mpr ho) hab
        rw [Int.not_odd_iff] at this
        rw [hab]; omega
      · have := hpar.mp hab
        rw [Int.odd_iff] at this
        omega
    have hfst : (state u u' d t₀ (d + (i + 1))).1 =
        StrippedCarry.qNext (state u u' d t₀ (d + i)).1 a b := by
      rw [← add_assoc, hs]; rfl
    have hsnd : (state u u' d t₀ (d + (i + 1))).2 =
        CarryShift.tNext (state u u' d t₀ (d + i)).1 (state u u' d t₀ (d + i)).2 a b := by
      rw [← add_assoc, hs]
    rw [toLat_of_lattice hτ']
    refine Prod.ext (by rw [hfst]; rfl) ?_
    -- the translations agree
    have htr := tr_next ((state u u' d t₀ (d + i)).1, τ) a b heven
    have htrσ : tr ((state u u' d t₀ (d + i)).1, τ) = ((state u u' d t₀ (d + i)).2 : ℝ) := by
      unfold tr; rw [hτ]; push_cast; ring
    rw [htrσ, ← tNext_cast, ← hsnd, hτ'] at htr
    unfold tr at htr
    have hq : (next ((state u u' d t₀ (d + i)).1, τ) a b).1 =
        (state u u' d t₀ (d + (i + 1))).1 := by rw [hfst]; rfl
    rw [hq] at htr
    push_cast at htr
    have h3 : (3 : ℝ) ^ min (state u u' d t₀ (d + (i + 1))).1 0 ≠ 0 := zpow_ne_zero _ (by norm_num)
    have h4 : ((next ((state u u' d t₀ (d + i)).1, τ) a b).2 : ℝ) = τ' := by
      apply mul_right_cancel₀ h3
      rw [htr]; ring
    exact_mod_cast h4

/-- The start: relation (6.1) at `i = 0` in `ℤ_[2]`, modulo `2^m`. -/
theorem srel_start {u u' : List ℕ} {d m J : ℕ} {t₀ : ℚ} (h : Stripped u u' d m J t₀) :
    SRelMod (toLat (state u u' d t₀ d)) m (X u) (T^[d] (X u')) := by
  obtain ⟨c, -, hrel⟩ := h.relation
  have hr := hrel 0 (Nat.zero_le _)
  obtain ⟨τ, hτ⟩ := h.lattice 0 (Nat.zero_le _)
  simp only [Nat.add_zero, Nat.sub_zero] at hr hτ
  rw [toLat_of_lattice hτ]
  set q := (state u u' d t₀ d).1 with hq
  set t := (state u u' d t₀ d).2 with ht
  set n := ones (u'.length - 1) (numer u') d with hn
  set A := (-q).toNat with hA
  set B := q.toNat with hB
  unfold SRelMod
  simp only
  refine ⟨(c : ℤ_[2]) * 3 ^ (A + n) * inv3 ^ u'.length, ?_⟩
  -- compare in `ℚ_[2]`
  have h3 : (3 : ℚ) ≠ 0 := by norm_num
  have z1 : (3 : ℚ) ^ A * 3 ^ q = 3 ^ B := by
    rw [← zpow_natCast, ← zpow_natCast, ← zpow_add₀ h3]
    congr 1
    rw [hA, hB, Int.toNat_eq_max, Int.toNat_eq_max]; omega
  have z2 : (3 : ℚ) ^ A * 3 ^ min q 0 = 1 := by
    rw [← zpow_natCast, ← zpow_add₀ h3]
    have e : (A : ℤ) + min q 0 = 0 := by rw [hA, Int.toNat_eq_max]; omega
    rw [e, zpow_zero]
  have hQ : (3 : ℚ) ^ A * (((iter u' d : ℤ) : ℚ) / 3 ^ (u'.length - 1)) -
      3 ^ B * (((iter u 0 : ℤ) : ℚ) / 3 ^ (u.length - 1)) - τ =
      2 ^ m * (c * 3 ^ (A + n) / 3 ^ u'.length) := by
    rw [hr, hτ, pow_add]
    linear_combination (((iter u 0 : ℤ) : ℚ) / 3 ^ (u.length - 1)) * z1 +
      (τ : ℚ) * z2
  have hiter0 : iter u 0 = (numer u : ℤ) := rfl
  rw [hiter0] at hQ
  apply emb_injective
  have hY : emb (T^[d] (X u')) = ((iter u' d : ℤ) : ℚ_[2]) / 3 ^ (u'.length - 1) := by
    have e := congrArg emb (iterate_of_numer (X_spec u') d)
    rw [map_mul, map_pow, map_ofNat, map_intCast] at e
    rw [eq_div_iff (pow_ne_zero _ (by norm_num)), mul_comm, e]
    rfl
  have hX : emb (X u) = ((numer u : ℤ) : ℚ_[2]) / 3 ^ (u.length - 1) := by
    rw [emb_X]; push_cast; rfl
  have hc := congrArg (Rat.castHom ℚ_[2]) hQ
  simp only [map_sub, map_mul, map_div₀, map_pow, map_intCast, map_ofNat] at hc
  simp only [map_sub, map_mul, map_pow, map_ofNat, map_intCast, hY, hX, emb_inv3]
  rw [hc]
  rw [inv_pow, div_eq_mul_inv]

/-- The starting state depends only on the first `d` bits of `y`. -/
theorem state_common {u₁ u₁' u₂ u₂' : List ℕ} {d : ℕ} {t₀ : ℚ}
    (hl : u₁.length = u₂.length) (hl' : u₁'.length = u₂'.length)
    (hb : ∀ i < d, BinaryCode.bit (iter u₁' i) = BinaryCode.bit (iter u₂' i)) :
    ∀ i ≤ d, state u₁ u₁' d t₀ i = state u₂ u₂' d t₀ i := by
  intro i
  induction i with
  | zero =>
    intro _
    simp only [state, run, hl, hl']
  | succ i ih =>
    intro hi
    rw [state_align _ _ _ _ (by omega), state_align _ _ _ _ (by omega), ih (by omega),
      hb i (by omega)]

/-! ### The potential at the endpoint -/

theorem V_nonneg (s : State) : 0 ≤ V s := by
  unfold V StrippedCarry.pot
  apply Real.log_nonneg
  have : 0 ≤ |tr s| / max 1 ((3 : ℝ) ^ s.1) := div_nonneg (abs_nonneg _) (by positivity)
  linarith

theorem g_le_one (K : ℕ) {θ : ℝ} (hθ : 0 ≤ θ) (s : State) : g K θ s ≤ 1 := by
  unfold g
  rw [Real.exp_le_one_iff]
  have : 0 ≤ θ * V s / K := div_nonneg (mul_nonneg hθ (V_nonneg s)) (Nat.cast_nonneg K)
  linarith

/-- At the endpoint of an actual pair, `g ≥ 2^{-θ(2|j|+1)/K}` (Lemma 6.1(3)). -/
theorem g_endpoint (K : ℕ) (hK : 1 ≤ K) {θ : ℝ} (hθ : 0 ≤ θ) {u u' : List ℕ} {d m J : ℕ}
    {t₀ : ℚ} (h : Stripped u u' d m J t₀) :
    (2 : ℝ) ^ (-(θ * (2 * J + 1) / K)) ≤ g K θ (toLat (state u u' d t₀ (d + m))) := by
  obtain ⟨τ, hτ⟩ := h.lattice m le_rfl
  have hV : V (toLat (state u u' d t₀ (d + m))) ≤ (2 * J + 1) * Real.log 2 := by
    unfold V StrippedCarry.pot
    rw [tr_toLat hτ]
    exact h.potential_sharp
  unfold g
  rw [Real.rpow_def_of_pos (by norm_num), Real.exp_le_exp]
  have hK0 : (0 : ℝ) < K := by exact_mod_cast hK
  have h1 : θ * V (toLat (state u u' d t₀ (d + m))) / K ≤ θ * ((2 * J + 1) * Real.log 2) / K :=
    div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hV hθ) hK0.le
  have e : Real.log 2 * -(θ * (2 * J + 1) / K) = -(θ * ((2 * J + 1) * Real.log 2) / K) := by ring
  linarith

/-! ### The core -/

/-- **Core of Proposition 6.5.** A finite family of pairs `(X_{w_x}, X_{w_y})` with the data of
Lemma 6.1 (common `d, m, J, t₀`), distinct codes, common first `d` bits of `y`, and
`T^d y` determined modulo `2^m` by `x` modulo `2^m`, has Hellinger mass at most
`4^θ 2^{θ(2J+1)/K} ρ^{⌊m/K⌋}` whenever `g = exp(-θ V / K)` satisfies the two bounds of
Proposition 6.4. -/
theorem raw_core {α : Type*} (S : Finset α) (wx wy : α → List ℕ) {kx ky Dx Dy d m J : ℕ}
    {t₀ : ℚ}
    (hS : ∀ p ∈ S, wx p ≠ [] ∧ wy p ≠ [] ∧ (∀ c ∈ wx p, 1 ≤ c) ∧ (∀ c ∈ wy p, 1 ≤ c) ∧
      (wx p).length = kx ∧ (wy p).length = ky ∧ (wx p).sum = Dx ∧ (wy p).sum = Dy)
    (hstr : ∀ p ∈ S, Stripped (wx p) (wy p) d m J t₀) (hm : m ≤ Dx) (hdm : d + m ≤ Dy)
    (hxinj : ∀ p ∈ S, ∀ q ∈ S, 2 ^ Dx ∣ X (wx p) - X (wx q) → p = q)
    (hyinj : ∀ p ∈ S, ∀ q ∈ S, 2 ^ Dy ∣ X (wy p) - X (wy q) → p = q)
    (hcom : ∀ p ∈ S, ∀ q ∈ S, 2 ^ d ∣ X (wy p) - X (wy q))
    (hcls : ∀ p ∈ S, ∀ q ∈ S, 2 ^ m ∣ X (wx p) - X (wx q) →
      2 ^ m ∣ T^[d] (X (wy p)) - T^[d] (X (wy q)))
    (K : ℕ) (hK : 1 ≤ K) {θ ρ : ℝ} (hθ : 0 ≤ θ)
    (hblock : ∀ s, it (Ek + RawContraction.lam • Dk) K (g K θ) s ≤ ρ * g K θ s)
    (hstep : ∀ r s, it (Ek + RawContraction.lam • Dk) r (g K θ) s ≤
      (4 : ℝ) ^ (θ * r / K) * g K θ s) :
    ∑ p ∈ S, Real.sqrt (piN Dx (X (wx p)) * piN Dy (X (wy p))) ≤
      (4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * J + 1) / K) * ρ ^ (m / K) := by
  have hg0 : ∀ s, 0 < g K θ s := fun s => Real.exp_pos _
  have hρ : 0 ≤ ρ := by
    have h1 := hblock (0, 0)
    have h2 := it_nonneg T_nonneg (fun s => (hg0 s).le) K (0, 0)
    by_contra hc
    push Not at hc
    nlinarith [hg0 (0, 0)]
  rcases S.eq_empty_or_nonempty with hSe | ⟨p₀, hp₀⟩
  · rw [hSe, sum_empty]; positivity
  have : Nonempty α := ⟨p₀⟩
  -- the common starting state
  set σ₀ := toLat (state (wx p₀) (wy p₀) d t₀ d) with hσ₀
  have hσ : ∀ p ∈ S, toLat (state (wx p) (wy p) d t₀ d) = σ₀ := by
    intro p hp
    obtain ⟨-, -, -, -, h5, h6, -, -⟩ := hS p hp
    obtain ⟨-, -, -, -, h5', h6', -, -⟩ := hS p₀ hp₀
    rw [hσ₀, state_common (h5.trans h5'.symm) (h6.trans h6'.symm) ?_ d le_rfl]
    intro i hi
    rw [← pbit_iter, ← pbit_iter]
    exact (bits_eq_iff d _ _).mpr (hcom p hp p₀ hp₀) i hi
  -- the classes of `x mod 2^m` and one representative per class
  set key : α → ℕ := fun p => (X (wx p)).appr m with hkey
  have hrep : ∀ n ∈ S.image key, ∃ p ∈ S, key p = n := fun n hn => by
    obtain ⟨p, hp, h⟩ := mem_image.mp hn
    exact ⟨p, hp, h⟩
  choose! rep hrepS hrepk using hrep
  have hclass : ∀ p ∈ S, ∀ q ∈ S, key p = key q → 2 ^ m ∣ X (wx p) - X (wx q) := by
    intro p _ q _ h
    have h1 := dvd_sub_appr (X (wx p)) m
    have h2 := dvd_sub_appr (X (wx q)) m
    simp only [hkey] at h
    rw [h] at h1
    have := dvd_sub h1 h2
    simpa using this
  -- the bound on one class
  have hone : ∀ n ∈ S.image key,
      ∑ p ∈ S with key p = n, Real.sqrt (piN Dx (X (wx p)) * piN Dy (X (wy p))) ≤
        Real.sqrt (piN m (X (wx (rep n))) * piN m (T^[d] (X (wy (rep n))))) := by
    intro n hn
    have hr := hrepS n hn
    have hsub : ∀ p ∈ S.filter (fun p => key p = n), p ∈ S ∧ key p = n :=
      fun p hp => mem_filter.mp hp
    have hxc : ∀ p ∈ S.filter (fun p => key p = n), 2 ^ m ∣ X (wx p) - X (wx (rep n)) :=
      fun p hp => hclass p (hsub p hp).1 _ hr ((hsub p hp).2.trans (hrepk n hn).symm)
    have hA : ∑ p ∈ S with key p = n, piN Dx (X (wx p)) ≤ piN m (X (wx (rep n))) :=
      sum_piN_class hm _ (fun p => X (wx p)) _
        (fun p hp q hq => hxinj p (hsub p hp).1 q (hsub q hq).1) hxc
    have hB : ∑ p ∈ S with key p = n, piN Dy (X (wy p)) ≤ piN m (T^[d] (X (wy (rep n)))) := by
      have h1 : ∑ p ∈ S with key p = n, piN Dy (X (wy p)) ≤ piN (d + m) (X (wy (rep n))) :=
        sum_piN_class hdm _ (fun p => X (wy p)) _
          (fun p hp q hq => hyinj p (hsub p hp).1 q (hsub q hq).1)
          (fun p hp => dvd_of_iterate (hcom p (hsub p hp).1 _ hr)
            (hcls p (hsub p hp).1 _ hr (hxc p hp)))
      have h2 : piN (d + m) (X (wy (rep n))) ≤ piN m (T^[d] (X (wy (rep n)))) := by
        rw [piN_add]
        calc piN d (X (wy (rep n))) * piN m (T^[d] (X (wy (rep n)))) ≤
              1 * piN m (T^[d] (X (wy (rep n)))) :=
              mul_le_mul_of_nonneg_right (piN_le_one _ _) (piN_nonneg _ _)
          _ = _ := one_mul _
      exact h1.trans h2
    calc ∑ p ∈ S with key p = n, Real.sqrt (piN Dx (X (wx p)) * piN Dy (X (wy p)))
        = ∑ p ∈ S with key p = n,
            Real.sqrt (piN Dx (X (wx p))) * Real.sqrt (piN Dy (X (wy p))) :=
          sum_congr rfl fun p _ => Real.sqrt_mul (piN_nonneg _ _) _
      _ ≤ Real.sqrt (∑ p ∈ S with key p = n, piN Dx (X (wx p))) *
            Real.sqrt (∑ p ∈ S with key p = n, piN Dy (X (wy p))) :=
          Real.sum_sqrt_mul_sqrt_le _ (fun p => piN_nonneg _ _) (fun p => piN_nonneg _ _)
      _ ≤ Real.sqrt (piN m (X (wx (rep n)))) * Real.sqrt (piN m (T^[d] (X (wy (rep n))))) :=
          mul_le_mul (Real.sqrt_le_sqrt hA) (Real.sqrt_le_sqrt hB) (Real.sqrt_nonneg _)
            (Real.sqrt_nonneg _)
      _ = _ := (Real.sqrt_mul (piN_nonneg _ _) _).symm
  -- exact partners for the representatives
  have hpart : ∀ n ∈ S.image key, ∃ y' : ℤ_[2], SRel σ₀ (X (wx (rep n))) y' ∧
      2 ^ m ∣ T^[d] (X (wy (rep n))) - y' := by
    intro n hn
    have h := srel_start (hstr _ (hrepS n hn))
    rw [hσ _ (hrepS n hn)] at h
    exact srel_of_mod h
  choose! ys hys1 hys2 using hpart
  have hst : ∀ n ∈ S.image key, ∀ i ≤ m,
      st i σ₀ (X (wx (rep n))) (ys n) = toLat (state (wx (rep n)) (wy (rep n)) d t₀ (d + i)) := by
    intro n hn i hi
    rw [st_congr i _ _ _ (T^[d] (X (wy (rep n))))
      (dvd_trans (pow_dvd_pow 2 hi) (by rw [← neg_sub]; exact (hys2 n hn).neg_right)),
      ← hσ _ (hrepS n hn)]
    exact st_state (hstr _ (hrepS n hn)) i hi
  -- the path bridge on the representatives
  have hbr := bridge (g K θ) (fun s => (hg0 s).le) m (S.image key)
    (fun n => X (wx (rep n))) ys σ₀ hys1
    (fun n hn n' hn' h => by
      have := appr_eq_of_dvd h
      rw [← hrepk n hn, ← hrepk n' hn']
      exact this)
    (fun n hn i hi => by
      rw [hst n hn i hi]
      have hs := hstr _ (hrepS n hn)
      obtain ⟨τ, hτ⟩ := hs.lattice i hi
      exact toLat_ne_zero hτ (hs.ne_zero i hi))
  have hit := kernel_iterate K hK hθ (g K θ) hg0 hblock hstep m σ₀
  set c₀ : ℝ := (2 : ℝ) ^ (-(θ * (2 * J + 1) / K)) with hc₀
  have hc₀pos : 0 < c₀ := by positivity
  have hlow : c₀ * ∑ n ∈ S.image key,
      Real.sqrt (piN m (X (wx (rep n))) * piN m (T^[d] (X (wy (rep n))))) ≤
      ∑ n ∈ S.image key, Real.sqrt (piN m (X (wx (rep n))) * piN m (ys n)) *
        g K θ (st m σ₀ (X (wx (rep n))) (ys n)) := by
    rw [mul_sum]
    refine sum_le_sum fun n hn => ?_
    rw [piN_congr (N := m) (x := ys n) (x' := T^[d] (X (wy (rep n))))
      (by rw [← neg_sub]; exact (hys2 n hn).neg_right), hst n hn m le_rfl, mul_comm]
    exact mul_le_mul_of_nonneg_left (g_endpoint K hK hθ (hstr _ (hrepS n hn)))
      (Real.sqrt_nonneg _)
  have hfin : ∑ n ∈ S.image key,
      Real.sqrt (piN m (X (wx (rep n))) * piN m (T^[d] (X (wy (rep n))))) ≤
      (4 : ℝ) ^ θ * ρ ^ (m / K) / c₀ := by
    rw [le_div_iff₀ hc₀pos, mul_comm]
    calc _ ≤ _ := hlow
      _ ≤ _ := hbr
      _ ≤ (4 : ℝ) ^ θ * ρ ^ (m / K) * g K θ σ₀ := hit
      _ ≤ (4 : ℝ) ^ θ * ρ ^ (m / K) * 1 :=
          mul_le_mul_of_nonneg_left (g_le_one K hθ σ₀) (by positivity)
      _ = _ := mul_one _
  have hdiv : (4 : ℝ) ^ θ * ρ ^ (m / K) / c₀ =
      (4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * J + 1) / K) * ρ ^ (m / K) := by
    rw [hc₀, Real.rpow_neg (by norm_num), div_inv_eq_mul]
    ring
  rw [← sum_fiberwise_of_maps_to (fun p hp => mem_image_of_mem key hp)]
  calc _ ≤ ∑ n ∈ S.image key,
        Real.sqrt (piN m (X (wx (rep n))) * piN m (T^[d] (X (wy (rep n))))) :=
        sum_le_sum hone
    _ ≤ _ := hfin
    _ = _ := hdiv

/-! ### Proposition 6.5 -/

/-- **Proposition 6.5, first orientation** (`e ≥ 0`). -/
theorem carry_raw_pos (S : Finset (List ℕ × List ℕ)) {k l Dw Dv d m : ℕ} {j Z : ℤ}
    (hj : j ≠ 0) (hd : (d : ℤ) = (Dv : ℤ) - Dw + 2 * j) (hm : (m : ℤ) = min (Dw : ℤ) (Dv - d))
    (hS : ∀ p ∈ S, Compatible k l Dw Dv j Z p) (K : ℕ) (hK : 1 ≤ K) {θ ρ : ℝ} (hθ : 0 ≤ θ)
    (hblock : ∀ s, it (Ek + RawContraction.lam • Dk) K (g K θ) s ≤ ρ * g K θ s)
    (hstep : ∀ r s, it (Ek + RawContraction.lam • Dk) r (g K θ) s ≤
      (4 : ℝ) ^ (θ * r / K) * g K θ s) :
    ∑ _p ∈ S, (3 : ℝ) ^ k / 2 ^ Dw * (3 ^ l / 2 ^ Dv) / 3 ^ l ≤
      Real.sqrt (3 ^ k / 3 ^ l) *
        ((4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * j.natAbs + 1) / K) * ρ ^ (m / K)) := by
  obtain ⟨⟨t, ht⟩, hx, hy⟩ := fixed_carry_setup S Prod.fst Prod.snd (a := k) (b := l)
    (tauPos k l Dw Dv j Z) (fun p hp => compatible_words (hS p hp))
    (fun p hp => rel_pos hd (hS p hp)) (fun p _ q _ h1 h2 => Prod.ext h1 h2)
  have hcore := raw_core S Prod.fst Prod.snd (t₀ := Z * 3 ^ ((k : ℤ) - l + 1)) (J := j.natAbs)
    (fun p hp => compatible_words (hS p hp))
    (fun p hp => by
      obtain ⟨hw, hv, pw, pv, hk, hl, hDw, hDv, hZ⟩ := hS p hp
      have h := stripped_carry_pos hw hv pw pv hj (d := d) (m := m)
        (by rw [hDw, hDv]; exact hd) (by rw [hDw, hDv]; exact hm) hZ
      rwa [hk, hl] at h)
    (by omega) (by omega) hx hy
    (fun p hp q hq => by
      rw [ht p hp, ht q hq]
      exact ⟨pow3 k l * (X p.1 - X q.1), by ring⟩)
    (fun p hp q hq h => by
      obtain ⟨c, hc⟩ := h
      rw [ht p hp, ht q hq, T_iter_two_pow, T_iter_two_pow]
      exact ⟨3 ^ onesN d t * (pow3 k l * c), by linear_combination (3 ^ onesN d t * pow3 k l) * hc⟩)
    K hK hθ hblock hstep
  rw [sum_congr rfl fun p hp => weight_pair (hS p hp), ← mul_sum]
  exact mul_le_mul_of_nonneg_left hcore (Real.sqrt_nonneg _)

/-- **Proposition 6.5, second orientation** (`e < 0`). -/
theorem carry_raw_neg (S : Finset (List ℕ × List ℕ)) {k l Dw Dv d m : ℕ} {j Z : ℤ}
    (hj : j ≠ 0) (he : (Dv : ℤ) - Dw + 2 * j < 0) (hd : (d : ℤ) = -((Dv : ℤ) - Dw + 2 * j))
    (hm : (m : ℤ) = min (Dv : ℤ) (Dw - d))
    (hS : ∀ p ∈ S, Compatible k l Dw Dv j Z p) (K : ℕ) (hK : 1 ≤ K) {θ ρ : ℝ} (hθ : 0 ≤ θ)
    (hblock : ∀ s, it (Ek + RawContraction.lam • Dk) K (g K θ) s ≤ ρ * g K θ s)
    (hstep : ∀ r s, it (Ek + RawContraction.lam • Dk) r (g K θ) s ≤
      (4 : ℝ) ^ (θ * r / K) * g K θ s) :
    ∑ _p ∈ S, (3 : ℝ) ^ k / 2 ^ Dw * (3 ^ l / 2 ^ Dv) / 3 ^ l ≤
      Real.sqrt (3 ^ k / 3 ^ l) *
        ((4 : ℝ) ^ θ * (2 : ℝ) ^ (θ * (2 * j.natAbs + 1) / K) * ρ ^ (m / K)) := by
  have hswap : ∀ p ∈ S, p.2 ≠ [] ∧ p.1 ≠ [] ∧ (∀ c ∈ p.2, 1 ≤ c) ∧ (∀ c ∈ p.1, 1 ≤ c) ∧
      p.2.length = l ∧ p.1.length = k ∧ p.2.sum = Dv ∧ p.1.sum = Dw := fun p hp => by
    obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8⟩ := compatible_words (hS p hp)
    exact ⟨h2, h1, h4, h3, h6, h5, h8, h7⟩
  obtain ⟨⟨t, ht⟩, hx, hy⟩ := fixed_carry_setup S Prod.snd Prod.fst (a := l) (b := k)
    (tauNeg k Dw Dv j Z) hswap (fun p hp => rel_neg he hd (hS p hp))
    (fun p _ q _ h1 h2 => Prod.ext h2 h1)
  have hcore := raw_core S Prod.snd Prod.fst (t₀ := -(3 * Z)) (J := j.natAbs) hswap
    (fun p hp => by
      obtain ⟨hw, hv, pw, pv, hk, hl, hDw, hDv, hZ⟩ := hS p hp
      exact stripped_carry_neg hw hv pw pv hj (d := d) (m := m)
        (by rw [hDw, hDv]; exact he) (by rw [hDw, hDv]; exact hd) (by rw [hDw, hDv]; exact hm) hZ)
    (by omega) (by omega) hx hy
    (fun p hp q hq => by
      rw [ht p hp, ht q hq]
      exact ⟨pow3 l k * (X p.2 - X q.2), by ring⟩)
    (fun p hp q hq h => by
      obtain ⟨c, hc⟩ := h
      rw [ht p hp, ht q hq, T_iter_two_pow, T_iter_two_pow]
      exact ⟨3 ^ onesN d t * (pow3 l k * c), by linear_combination (3 ^ onesN d t * pow3 l k) * hc⟩)
    K hK hθ hblock hstep
  rw [sum_congr rfl fun p hp => weight_pair (hS p hp), ← mul_sum]
  refine mul_le_mul_of_nonneg_left (le_trans (le_of_eq ?_) hcore) (Real.sqrt_nonneg _)
  exact sum_congr rfl fun p _ => by rw [mul_comm]

/-- **Fixed-carry raw bound** (Proposition 6.5). Given the block drift of Lemma 6.2, there are
`θ, ρ ∈ (0,1)` (those of Proposition 6.4) such that, for fixed lengths `k, l`, totals
`D_w, D_v`, `j ≠ 0` and carry `Z`, every finite set of compatible pairs has total weight
`A_w A_v 3^{-l}` at most `4^θ 2^{θ(2|j|+1)/K} ρ^{⌊m/K⌋} 3^{-(l-k)/2}`, in both orientations, with
`m = min(D_x, D_y - d)`. -/
theorem carry_raw (K : ℕ) (hK : 1 ≤ K) {γ : ℝ} (hγ0 : 0 < γ) (hγ1 : γ < 1)
    (hdrift : ∀ s, s ≠ (0, 0) → it Ek K (F K) s ≤ γ * F K s) :
    ∃ θ ρ : ℝ, 0 < θ ∧ θ < 1 ∧ ρ < 1 ∧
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
  obtain ⟨θ, ρ, hθ0, hθ1, hρ, hblock, hstep⟩ := raw_contract K hK hγ0 hγ1 hdrift
  refine ⟨θ, ρ, hθ0, hθ1, hρ, fun S k l Dw Dv d m j Z hj hd hm hS => ?_,
    fun S k l Dw Dv d m j Z hj he hd hm hS => ?_⟩
  · rw [mul_comm _ (Real.sqrt _)]
    exact carry_raw_pos S hj hd hm hS K hK hθ0.le hblock hstep
  · rw [mul_comm _ (Real.sqrt _)]
    exact carry_raw_neg S hj he hd hm hS K hK hθ0.le hblock hstep

end CarryRaw

end CollatzBasins
