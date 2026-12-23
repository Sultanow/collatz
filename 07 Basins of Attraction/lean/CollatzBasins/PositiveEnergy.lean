import CollatzBasins.OffsetSpacing
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Topology.Algebra.InfiniteSum.NatInt
import Mathlib.Topology.Instances.ENNReal.Lemmas


/-!
# The positive energy identity

Formal counterpart of equation (2.2) of Farrior–Sultanow, *Carry-Potential Contraction and
Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic Self-Similar
Measure*, imported there from the companion preprint (Proposition 9.1, after Proposition A6
of Sultanow 2026):
`E_{n+1} = Σ_{j≥1} w_j ∫ f_n (f_n ∘ g_{2j}) dm` with `w_j = 2 · 4^{-j}`.

The exponents `aᵢ ≥ 1` are independent with `P(aᵢ = j) = 2^{-j}` (`geom`); a word of length
`n` has probability `wt w = 2^{-D_w}`. `S_n = Σ_{j≤n} 3^{j-1} 2^{-D_j} = B_w = Γ_w 2^{-D_w}`
modulo `3^n` is `S n w`, with `Γ_w = numer w` from `CollatzBasins.OffsetSpacing`, and
`law n x = P(S_n ≡ x mod 3^n)`, so `f_n = 3^n · law n` on residue classes. The finite-level
energies are `H2 n = 3^n Σ_x law(x)^2 = ∫ f_n^2 dm` and
`Cor n h = 3^n Σ_x law(x) law(h x) = ∫ f_n (f_n ∘ h) dm` for the maps
`g n d y = 2^d y + (2^d - 1)/3` on `ℤ/3^nℤ`. With `E_{n+1} = H_2(n+1) - H_2(n)` the identity
reads `H2 (n+1) = H2 n + Σ_{j≥0} 2 · 4^{-(j+1)} Cor n (g n (2(j+1)))` (`positive_energy`).
All quantities are sums of nonnegative terms in `ℝ≥0∞`; `sum_law` shows that `law n` is a
probability distribution, so all of them are finite.

Formalized here:
* `res_cons`: the self-similarity `S = 2^{-a}(1 + 3S')` (Lemma 3.1 of the preprint);
* `cons_eq_iff`: two first steps `2^{-a}(1 + 3X)` and `2^{-b}(1 + 3Y)` coincide modulo
  `3^{n+1}` exactly when `b - a` is even and `Y ≡ g_{b-a}(X)` modulo `3^n`;
* `pairSum_succ`, `geom_pair_sum`, `odd_even_sum`: the pair recursion and its regrouping
  by the exponent difference;
* `positive_energy`: the identity.

Not formalized: the identification of the finite sums `H2`, `Cor` with the Haar integrals on
`ℤ₃` of the functions `f_n` constant on residue classes; the maps `g_d` send residue
classes modulo `3^n` to residue classes.
-/

namespace CollatzBasins

namespace PositiveEnergy

open OffsetSpacing
open scoped ENNReal

/-! ### Residues modulo powers of three -/

theorem coprime_two_three_pow (m : ℕ) : Nat.Coprime 2 (3 ^ m) :=
  Nat.Coprime.pow_right _ (by decide)

/-- `2` as a unit modulo `3^m`. -/
def two (m : ℕ) : (ZMod (3 ^ m))ˣ := ZMod.unitOfCoprime 2 (coprime_two_three_pow m)

@[simp] theorem two_val (m : ℕ) : ((two m : (ZMod (3 ^ m))ˣ) : ZMod (3 ^ m)) = 2 := by
  simp [two]

/-- The residue of `S_n = B_w = Γ_w 2^{-D_w}` modulo `3^m`. -/
def res (m : ℕ) (w : List ℕ) : ZMod (3 ^ m) :=
  (numer w : ZMod (3 ^ m)) * ((two m ^ w.sum)⁻¹ : (ZMod (3 ^ m))ˣ)

theorem two_pow_mul_inv (m s : ℕ) :
    (2 : ZMod (3 ^ m)) ^ s * ((two m ^ s)⁻¹ : (ZMod (3 ^ m))ˣ) = 1 := by
  rw [← two_val m, ← Units.val_pow_eq_pow_val, Units.mul_inv]

/-- Self-similarity: `S = 2^{-a} (1 + 3 S')`. -/
theorem res_cons (m a : ℕ) (w : List ℕ) :
    res m (a :: w) = ((two m ^ a)⁻¹ : (ZMod (3 ^ m))ˣ) * (1 + 3 * res m w) := by
  simp only [res, numer, List.sum_cons, pow_add, mul_inv_rev, Units.val_mul, Nat.cast_add,
    Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat]
  linear_combination
    (((two m ^ a)⁻¹ : (ZMod (3 ^ m))ˣ) : ZMod (3 ^ m)) * two_pow_mul_inv m w.sum

/-- Reduction from `3^(m+1)` to `3^m`. -/
abbrev down (m : ℕ) : ZMod (3 ^ (m + 1)) →+* ZMod (3 ^ m) :=
  ZMod.castHom (pow_dvd_pow 3 (Nat.le_succ m)) (ZMod (3 ^ m))

theorem down_res (m : ℕ) (w : List ℕ) : down m (res (m + 1) w) = res m w := by
  have hu : Units.map (down m : ZMod (3 ^ (m + 1)) →* ZMod (3 ^ m)) (two (m + 1)) = two m :=
    Units.ext (by rw [Units.coe_map, two_val, two_val]; exact map_ofNat (down m) 2)
  simp only [res, map_mul, map_natCast]
  congr 1
  rw [← hu, ← map_pow, ← map_inv]
  rfl

theorem three_mul_eq_iff (m : ℕ) (X Y : ZMod (3 ^ (m + 1))) :
    3 * X = 3 * Y ↔ down m X = down m Y := by
  have : NeZero (3 ^ (m + 1)) := ⟨by positivity⟩
  obtain ⟨x, rfl⟩ : ∃ x : ℕ, (x : ZMod (3 ^ (m + 1))) = X := ⟨X.val, ZMod.natCast_zmod_val X⟩
  obtain ⟨y, rfl⟩ : ∃ y : ℕ, (y : ZMod (3 ^ (m + 1))) = Y := ⟨Y.val, ZMod.natCast_zmod_val Y⟩
  rw [map_natCast, map_natCast,
    show (3 : ZMod (3 ^ (m + 1))) * x = ((3 * x : ℕ) : ZMod (3 ^ (m + 1))) by push_cast; ring,
    show (3 : ZMod (3 ^ (m + 1))) * y = ((3 * y : ℕ) : ZMod (3 ^ (m + 1))) by push_cast; ring,
    ZMod.natCast_eq_natCast_iff, ZMod.natCast_eq_natCast_iff, pow_succ',
    Nat.ModEq.mul_left_cancel_iff' (by norm_num)]

/-- A coincidence modulo `3` forces an even exponent difference. -/
theorem even_of_two_pow_eq (m d : ℕ) (X Y : ZMod (3 ^ (m + 1)))
    (h : (2 : ZMod (3 ^ (m + 1))) ^ d * (1 + 3 * X) = 1 + 3 * Y) : Even d := by
  have h3 := congrArg (ZMod.castHom (dvd_pow_self 3 (Nat.succ_ne_zero m)) (ZMod 3)) h
  simp only [map_mul, map_add, map_one, map_pow, map_ofNat] at h3
  have h30 : (3 : ZMod 3) = 0 := by decide
  simp only [h30, zero_mul, add_zero, mul_one] at h3
  by_contra hd
  obtain ⟨k, rfl⟩ := Nat.not_even_iff_odd.mp hd
  rw [pow_succ, pow_mul] at h3
  have : (2 : ZMod 3) ^ 2 = 1 := by decide
  rw [this, one_pow, one_mul] at h3
  exact absurd h3 (by decide)

/-- `3 · (2^d - 1)/3 + 1 = 2^d` for even `d`. -/
theorem three_mul_div_add_one {d : ℕ} (hd : Even d) : 3 * ((2 ^ d - 1) / 3) + 1 = 2 ^ d := by
  obtain ⟨k, rfl⟩ := hd
  have h1 : 2 ^ (k + k) % 3 = 1 := by
    rw [← two_mul, pow_mul, Nat.pow_mod]; norm_num
  have h2 : 1 ≤ 2 ^ (k + k) := Nat.one_le_two_pow
  omega

/-- The affine isometries `g_d(y) = 2^d y + (2^d - 1)/3`. -/
def g (m d : ℕ) (y : ZMod (3 ^ m)) : ZMod (3 ^ m) :=
  (2 : ZMod (3 ^ m)) ^ d * y + (((2 ^ d - 1) / 3 : ℕ) : ZMod (3 ^ m))

theorem g_zero (m : ℕ) : g m 0 = id := by
  funext y; simp [g]

/-- The coincidence of two first steps. -/
theorem cons_eq_iff (m a b : ℕ) (hab : a ≤ b) (X Y : ZMod (3 ^ (m + 1))) :
    ((two (m + 1) ^ a)⁻¹ : (ZMod (3 ^ (m + 1)))ˣ) * (1 + 3 * X) =
        ((two (m + 1) ^ b)⁻¹ : (ZMod (3 ^ (m + 1)))ˣ) * (1 + 3 * Y) ↔
      Even (b - a) ∧ down m Y = g m (b - a) (down m X) := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hab
  rw [Nat.add_sub_cancel_left]
  set ia : ZMod (3 ^ (m + 1)) := ↑((two (m + 1) ^ a)⁻¹ : (ZMod (3 ^ (m + 1)))ˣ)
  set ib : ZMod (3 ^ (m + 1)) := ↑((two (m + 1) ^ (a + d))⁻¹ : (ZMod (3 ^ (m + 1)))ˣ)
  set ua : ZMod (3 ^ (m + 1)) := ↑(two (m + 1) ^ a : (ZMod (3 ^ (m + 1)))ˣ)
  set ub : ZMod (3 ^ (m + 1)) := ↑(two (m + 1) ^ (a + d) : (ZMod (3 ^ (m + 1)))ˣ)
  have hA : ua * ia = 1 := Units.mul_inv _
  have hB : ub * ib = 1 := Units.mul_inv _
  have hb : ub = ua * 2 ^ d := by
    simp only [ub, ua, pow_add, Units.val_pow_eq_pow_val, two_val]
  have key : ia * (1 + 3 * X) = ib * (1 + 3 * Y) ↔
      (2 : ZMod (3 ^ (m + 1))) ^ d * (1 + 3 * X) = 1 + 3 * Y := by
    constructor
    · intro h
      linear_combination ub * h - 2 ^ d * (1 + 3 * X) * hA - ia * (1 + 3 * X) * hb +
        (1 + 3 * Y) * hB
    · intro h
      linear_combination (-(ia * (1 + 3 * X))) * hB + ib * (1 + 3 * X) * ia * hb +
        ib * (1 + 3 * X) * 2 ^ d * hA + ib * h
  rw [key]
  constructor
  · intro h
    have hd := even_of_two_pow_eq m d X Y h
    refine ⟨hd, ?_⟩
    have hc := three_mul_div_add_one hd
    have h2 : (2 : ZMod (3 ^ (m + 1))) ^ d = 3 * (((2 ^ d - 1) / 3 : ℕ) : ZMod (3 ^ (m + 1))) + 1 := by
      have := congrArg (Nat.cast : ℕ → ZMod (3 ^ (m + 1))) hc
      simp only [Nat.cast_add, Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat, Nat.cast_one] at this
      exact this.symm
    have h3 : 3 * Y = 3 * ((((2 ^ d - 1) / 3 : ℕ) : ZMod (3 ^ (m + 1))) + 2 ^ d * X) := by
      linear_combination -h + h2
    rw [three_mul_eq_iff] at h3
    rw [h3, g]
    simp only [map_add, map_mul, map_pow, map_natCast, map_ofNat]
    ring
  · rintro ⟨hd, h⟩
    have hc := three_mul_div_add_one hd
    have h2 : (2 : ZMod (3 ^ (m + 1))) ^ d = 3 * (((2 ^ d - 1) / 3 : ℕ) : ZMod (3 ^ (m + 1))) + 1 := by
      have := congrArg (Nat.cast : ℕ → ZMod (3 ^ (m + 1))) hc
      simp only [Nat.cast_add, Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat, Nat.cast_one] at this
      exact this.symm
    have h3 : 3 * Y = 3 * ((((2 ^ d - 1) / 3 : ℕ) : ZMod (3 ^ (m + 1))) + 2 ^ d * X) := by
      rw [three_mul_eq_iff, h, g]
      simp only [map_add, map_mul, map_pow, map_natCast, map_ofNat]
      ring
    linear_combination h2 - h3

/-! ### Words and the law of `S_n` -/

/-- Words of length `n`, i.e. exponent vectors `(a₁, …, a_n)`. -/
abbrev Words (n : ℕ) := {w : List ℕ // w.length = n}

/-- Splitting off the first exponent. -/
def consEquiv (n : ℕ) : ℕ × Words n ≃ Words (n + 1) where
  toFun p := ⟨p.1 :: p.2.1, by simp [p.2.2]⟩
  invFun w := (w.1.headI, ⟨w.1.tail, by simp [w.2]⟩)
  left_inv p := by rcases p with ⟨a, w, hw⟩; rfl
  right_inv w := by
    rcases w with ⟨_ | ⟨a, w⟩, hw⟩
    · simp at hw
    · rfl

/-- The geometric law `P(a = j) = 2^{-j}` for `j ≥ 1`. -/
noncomputable def geom (a : ℕ) : ℝ≥0∞ := if a = 0 then 0 else 2⁻¹ ^ a

/-- The probability `2^{-D_w}` of a word. -/
noncomputable def wt (w : List ℕ) : ℝ≥0∞ := (w.map geom).prod

theorem wt_cons (a : ℕ) (w : List ℕ) : wt (a :: w) = geom a * wt w := by
  simp [wt]

/-- `S_n` modulo `3^n` as a function of the first `n` exponents. -/
def S (n : ℕ) (w : Words n) : ZMod (3 ^ n) := res n w.1

/-- The law of `S_n` modulo `3^n`, so `f_n(x) = 3^n · law n x`. -/
noncomputable def law (n : ℕ) (x : ZMod (3 ^ n)) : ℝ≥0∞ :=
  ∑' w : Words n, if S n w = x then wt w.1 else 0

/-- The probability that `S'_n ≡ h(S_n)` for independent copies. -/
noncomputable def pairSum (n : ℕ) (h : ZMod (3 ^ n) → ZMod (3 ^ n)) : ℝ≥0∞ :=
  ∑' u : Words n, ∑' v : Words n, if S n v = h (S n u) then wt u.1 * wt v.1 else 0

/-- `H_2(n) = ∫ f_n^2 dm`. -/
noncomputable def H2 (n : ℕ) : ℝ≥0∞ := 3 ^ n * ∑ x, law n x ^ 2

/-- `∫ f_n (f_n ∘ h) dm`. -/
noncomputable def Cor (n : ℕ) (h : ZMod (3 ^ n) → ZMod (3 ^ n)) : ℝ≥0∞ :=
  3 ^ n * ∑ x, law n x * law n (h x)

theorem sum_law_mul (n : ℕ) (h : ZMod (3 ^ n) → ZMod (3 ^ n)) :
    ∑ x, law n x * law n (h x) = pairSum n h := by
  have : ∀ x, law n x * law n (h x) = ∑' u : Words n, ∑' v : Words n,
      (if S n u = x then wt u.1 else 0) * (if S n v = h x then wt v.1 else 0) := by
    intro x
    rw [law, law, ← ENNReal.tsum_mul_right]
    exact tsum_congr fun u => by rw [← ENNReal.tsum_mul_left]
  simp_rw [this]
  rw [← Summable.tsum_finsetSum (fun _ _ => ENNReal.summable)]
  refine tsum_congr fun u => ?_
  rw [← Summable.tsum_finsetSum (fun _ _ => ENNReal.summable)]
  refine tsum_congr fun v => ?_
  simp_rw [ite_mul, zero_mul]
  rw [Finset.sum_ite_eq Finset.univ (S n u)]
  simp only [Finset.mem_univ, ↓reduceIte, mul_ite, mul_zero]

theorem H2_eq (n : ℕ) : H2 n = 3 ^ n * pairSum n id := by
  rw [H2, ← sum_law_mul]
  simp [sq]

theorem Cor_eq (n : ℕ) (h : ZMod (3 ^ n) → ZMod (3 ^ n)) : Cor n h = 3 ^ n * pairSum n h := by
  rw [Cor, sum_law_mul]

/-! ### The pair recursion -/

/-- Distance of two exponents. -/
def dist (a b : ℕ) : ℕ := if a ≤ b then b - a else a - b

/-- Contribution of exponent pairs at distance `d`: only even `d` are compatible. -/
noncomputable def F (n d : ℕ) : ℝ≥0∞ := if Even d then pairSum n (g n d) else 0

theorem S_cons (n a : ℕ) (u : Words n) :
    S (n + 1) (consEquiv n (a, u)) =
      ((two (n + 1) ^ a)⁻¹ : (ZMod (3 ^ (n + 1)))ˣ) * (1 + 3 * res (n + 1) u.1) :=
  res_cons (n + 1) a u.1

theorem inner_eq (n a b : ℕ) :
    (∑' u : Words n, ∑' v : Words n,
      if ((two (n + 1) ^ b)⁻¹ : (ZMod (3 ^ (n + 1)))ˣ) * (1 + 3 * res (n + 1) v.1) =
          ((two (n + 1) ^ a)⁻¹ : (ZMod (3 ^ (n + 1)))ˣ) * (1 + 3 * res (n + 1) u.1)
      then wt u.1 * wt v.1 else 0) = F n (dist a b) := by
  rcases le_or_gt a b with hab | hab
  · have hiff : ∀ u v : Words n,
        ((((two (n + 1) ^ b)⁻¹ : (ZMod (3 ^ (n + 1)))ˣ) : ZMod (3 ^ (n + 1))) *
            (1 + 3 * res (n + 1) v.1) =
          ((two (n + 1) ^ a)⁻¹ : (ZMod (3 ^ (n + 1)))ˣ) * (1 + 3 * res (n + 1) u.1)) ↔
          Even (b - a) ∧ S n v = g n (b - a) (S n u) := by
      intro u v
      rw [eq_comm, cons_eq_iff n a b hab, down_res, down_res]
      rfl
    simp_rw [hiff]
    simp only [dist, hab, ↓reduceIte, F]
    by_cases he : Even (b - a)
    · simp only [he, true_and, ↓reduceIte, pairSum]
    · simp only [he, false_and, ↓reduceIte, tsum_zero]
  · have hiff : ∀ u v : Words n,
        ((((two (n + 1) ^ b)⁻¹ : (ZMod (3 ^ (n + 1)))ˣ) : ZMod (3 ^ (n + 1))) *
            (1 + 3 * res (n + 1) v.1) =
          ((two (n + 1) ^ a)⁻¹ : (ZMod (3 ^ (n + 1)))ˣ) * (1 + 3 * res (n + 1) u.1)) ↔
          Even (a - b) ∧ S n u = g n (a - b) (S n v) := by
      intro u v
      rw [cons_eq_iff n b a hab.le, down_res, down_res]
      rfl
    simp_rw [hiff]
    simp only [dist, not_le.mpr hab, ↓reduceIte, F]
    by_cases he : Even (a - b)
    · simp only [he, true_and, ↓reduceIte, pairSum]
      rw [ENNReal.tsum_comm]
      exact tsum_congr fun v => tsum_congr fun u => by rw [mul_comm]
    · simp only [he, false_and, ↓reduceIte, tsum_zero]

theorem pairSum_succ (n : ℕ) :
    pairSum (n + 1) id = ∑' a : ℕ, ∑' b : ℕ, geom a * geom b * F n (dist a b) := by
  have h1 : ∀ f : Words (n + 1) → ℝ≥0∞,
      ∑' v, f v = ∑' a : ℕ, ∑' v' : Words n, f (consEquiv n (a, v')) := fun f => by
    rw [← (consEquiv n).tsum_eq, ENNReal.tsum_prod']
  rw [pairSum]
  simp_rw [h1]
  refine tsum_congr fun a => ?_
  rw [ENNReal.tsum_comm]
  refine tsum_congr fun b => ?_
  rw [← inner_eq n a b, ← ENNReal.tsum_mul_left]
  refine tsum_congr fun u => ?_
  rw [← ENNReal.tsum_mul_left]
  refine tsum_congr fun v => ?_
  have hu : (consEquiv n (a, u)).1 = a :: u.1 := rfl
  have hv : (consEquiv n (b, v)).1 = b :: v.1 := rfl
  simp only [S_cons, hu, hv, wt_cons, id]
  split_ifs <;> ring

/-! ### Summing over exponent pairs -/

/-- `ℕ × ℕ` as the pairs `(a, a + d)` and `(b + d + 1, b)`. -/
def splitEquiv : (ℕ × ℕ) ⊕ (ℕ × ℕ) ≃ ℕ × ℕ where
  toFun := Sum.elim (fun p => (p.1, p.1 + p.2)) (fun p => (p.1 + p.2 + 1, p.1))
  invFun p := if p.1 ≤ p.2 then .inl (p.1, p.2 - p.1) else .inr (p.2, p.1 - p.2 - 1)
  left_inv := by
    rintro (⟨a, d⟩ | ⟨b, d⟩)
    · simp only [Sum.elim_inl, Nat.le_add_right, ↓reduceIte, Nat.add_sub_cancel_left]
    · have h : ¬ (b + d + 1 ≤ b) := by omega
      simp only [Sum.elim_inr, h, ↓reduceIte, Sum.inr.injEq, Prod.mk.injEq, true_and]
      omega
  right_inv := by
    rintro ⟨a, b⟩
    by_cases h : a ≤ b
    · simp only [h, ↓reduceIte, Sum.elim_inl, Prod.mk.injEq, true_and]
      omega
    · simp only [h, ↓reduceIte, Sum.elim_inr, Prod.mk.injEq, and_true]
      omega

theorem quarter_geom : (4 : ℝ≥0∞)⁻¹ * (1 - 4⁻¹)⁻¹ = 3⁻¹ := by
  have h1 : (1 : ℝ≥0∞) - 4⁻¹ = 3 * 4⁻¹ := by
    refine ENNReal.sub_eq_of_eq_add (by simp) ?_
    rw [← add_one_mul, show (3 : ℝ≥0∞) + 1 = 4 by norm_num,
      ENNReal.mul_inv_cancel (by norm_num) (by norm_num)]
  rw [h1, ENNReal.mul_inv (by simp) (by simp), inv_inv, mul_comm 3⁻¹, ← mul_assoc,
    ENNReal.inv_mul_cancel (by norm_num) (by norm_num), one_mul]

theorem half_sq : (2⁻¹ : ℝ≥0∞) ^ 2 = 4⁻¹ := by rw [← ENNReal.inv_pow]; norm_num

theorem geom_succ (a : ℕ) : geom (a + 1) = 2⁻¹ ^ (a + 1) := by simp [geom]

/-- `Σ_a P(a) P(a + d) = 2^{-d} / 3`. -/
theorem tsum_geom_mul (d : ℕ) : ∑' a, geom a * geom (a + d) = 3⁻¹ * 2⁻¹ ^ d := by
  rw [tsum_eq_zero_add' ENNReal.summable]
  have h0 : geom 0 = 0 := by simp [geom]
  rw [h0, zero_mul, zero_add]
  have : ∀ a : ℕ, geom (a + 1) * geom (a + 1 + d) = 4⁻¹ ^ (a + 1) * 2⁻¹ ^ d := by
    intro a
    rw [geom_succ, show a + 1 + d = (a + d) + 1 by ring, geom_succ, ← half_sq]
    ring
  simp_rw [this]
  rw [ENNReal.tsum_mul_right, ENNReal.tsum_geometric_add_one, quarter_geom]

/-- Summing a function of the exponent distance against two independent exponents. -/
theorem geom_pair_sum (Φ : ℕ → ℝ≥0∞) :
    ∑' a : ℕ, ∑' b : ℕ, geom a * geom b * Φ (dist a b) =
      3⁻¹ * Φ 0 + 2 * ∑' d : ℕ, 3⁻¹ * 2⁻¹ ^ (d + 1) * Φ (d + 1) := by
  set f : ℕ × ℕ → ℝ≥0∞ := fun q => geom q.1 * geom q.2 * Φ (dist q.1 q.2) with hf
  have hprod : ∑' a : ℕ, ∑' b : ℕ, geom a * geom b * Φ (dist a b) = ∑' q, f q :=
    (ENNReal.tsum_prod' (f := f)).symm
  have hsplit : ∑' q, f q =
      ∑' p : ℕ × ℕ, geom p.1 * geom (p.1 + p.2) * Φ p.2 +
        ∑' p : ℕ × ℕ, geom (p.1 + p.2 + 1) * geom p.1 * Φ (p.2 + 1) := by
    rw [← splitEquiv.tsum_eq, Summable.tsum_sum ENNReal.summable ENNReal.summable]
    congr 1
    · refine tsum_congr fun p => ?_
      obtain ⟨a, d⟩ := p
      simp [hf, splitEquiv, dist]
    · refine tsum_congr fun p => ?_
      obtain ⟨b, d⟩ := p
      have h : ¬ (b + d + 1 ≤ b) := by omega
      have h' : b + d + 1 - b = d + 1 := by omega
      simp [hf, splitEquiv, dist, h, h']
  have first : ∑' p : ℕ × ℕ, geom p.1 * geom (p.1 + p.2) * Φ p.2 =
      ∑' d : ℕ, 3⁻¹ * 2⁻¹ ^ d * Φ d := by
    rw [ENNReal.tsum_prod', ENNReal.tsum_comm]
    refine tsum_congr fun d => ?_
    dsimp only
    rw [ENNReal.tsum_mul_right, tsum_geom_mul]
  have second : ∑' p : ℕ × ℕ, geom (p.1 + p.2 + 1) * geom p.1 * Φ (p.2 + 1) =
      ∑' d : ℕ, 3⁻¹ * 2⁻¹ ^ (d + 1) * Φ (d + 1) := by
    rw [ENNReal.tsum_prod', ENNReal.tsum_comm]
    refine tsum_congr fun d => ?_
    dsimp only
    rw [← tsum_geom_mul (d + 1), ← ENNReal.tsum_mul_right]
    refine tsum_congr fun b => ?_
    rw [show b + d + 1 = b + (d + 1) by ring]
    ring
  rw [hprod, hsplit, first, second,
    tsum_eq_zero_add' (f := fun d => 3⁻¹ * 2⁻¹ ^ d * Φ d) ENNReal.summable]
  simp only [pow_zero, mul_one]
  ring

/-- Only even distances contribute; `d = 2j` with `j ≥ 1`. -/
theorem odd_even_sum (n : ℕ) :
    ∑' d : ℕ, 3⁻¹ * 2⁻¹ ^ (d + 1) * F n (d + 1) =
      ∑' j : ℕ, 3⁻¹ * 4⁻¹ ^ (j + 1) * pairSum n (g n (2 * (j + 1))) := by
  rw [← tsum_even_add_odd (f := fun d => 3⁻¹ * 2⁻¹ ^ (d + 1) * F n (d + 1))
    ENNReal.summable ENNReal.summable]
  have hev : ∀ k : ℕ, 3⁻¹ * 2⁻¹ ^ (2 * k + 1) * F n (2 * k + 1) = 0 := by
    intro k
    have : ¬ Even (2 * k + 1) := by
      rw [Nat.not_even_iff_odd]; exact odd_two_mul_add_one k
    simp [F, this]
  have hod : ∀ k : ℕ, 3⁻¹ * 2⁻¹ ^ (2 * k + 1 + 1) * F n (2 * k + 1 + 1) =
      3⁻¹ * 4⁻¹ ^ (k + 1) * pairSum n (g n (2 * (k + 1))) := by
    intro k
    have he : Even (2 * k + 1 + 1) := ⟨k + 1, by ring⟩
    simp only [F, he, ↓reduceIte]
    rw [show 2 * k + 1 + 1 = 2 * (k + 1) by ring, pow_mul, half_sq]
  simp only [hev, hod, tsum_zero, zero_add]

/-! ### The positive energy identity -/

/-- **Positive energy identity** (Proposition 9.1 of the companion preprint, after
Proposition A6 of Sultanow 2026; equation (2.2) of the carry-potential paper):
`H_2(n+1) = H_2(n) + Σ_{j≥1} w_j ∫ f_n (f_n ∘ g_{2j}) dm` with `w_j = 2 · 4^{-j}`,
that is `E_{n+1} = Σ_{j≥1} w_j ∫ G_{n,j} dm`. -/
theorem positive_energy (n : ℕ) :
    H2 (n + 1) = H2 n + ∑' j : ℕ, 2 * 4⁻¹ ^ (j + 1) * Cor n (g n (2 * (j + 1))) := by
  have hF0 : F n 0 = pairSum n id := by simp [F, g_zero]
  have h3 : (3 : ℝ≥0∞) ^ (n + 1) * 3⁻¹ = 3 ^ n := by
    rw [pow_succ, mul_assoc, ENNReal.mul_inv_cancel (by norm_num) (by norm_num), mul_one]
  simp only [Cor_eq]
  have hsum : ∑' j : ℕ, 2 * 4⁻¹ ^ (j + 1) * (3 ^ n * pairSum n (g n (2 * (j + 1)))) =
      3 ^ (n + 1) * (2 * ∑' j : ℕ, 3⁻¹ * 4⁻¹ ^ (j + 1) * pairSum n (g n (2 * (j + 1)))) := by
    rw [← ENNReal.tsum_mul_left, ← ENNReal.tsum_mul_left]
    refine tsum_congr fun j => ?_
    rw [← h3]
    ring
  rw [H2_eq, H2_eq, pairSum_succ, geom_pair_sum, odd_even_sum, hF0, hsum, mul_add,
    ← mul_assoc, h3]

/-! ### The laws are probability distributions -/

theorem tsum_geom : ∑' a, geom a = 1 := by
  rw [tsum_eq_zero_add' ENNReal.summable]
  have h0 : geom 0 = 0 := by simp [geom]
  simp_rw [h0, zero_add, geom_succ]
  rw [ENNReal.tsum_geometric_add_one, ENNReal.one_sub_inv_two,
    ENNReal.mul_inv_cancel (by simp) (by simp)]

theorem tsum_wt (n : ℕ) : ∑' w : Words n, wt w.1 = 1 := by
  induction n with
  | zero =>
    rw [tsum_eq_single (⟨[], rfl⟩ : Words 0)]
    · simp [wt]
    · intro w hw
      exact absurd (Subtype.ext (List.eq_nil_of_length_eq_zero w.2)) hw
  | succ n ih =>
    rw [← (consEquiv n).tsum_eq, ENNReal.tsum_prod']
    have : ∀ (a : ℕ) (w : Words n), wt (consEquiv n (a, w)).1 = geom a * wt w.1 :=
      fun a w => wt_cons a w.1
    simp_rw [this, ENNReal.tsum_mul_left, ih, mul_one, tsum_geom]

/-- `law n` is a probability distribution on `ℤ/3^nℤ`. -/
theorem sum_law (n : ℕ) : ∑ x, law n x = 1 := by
  simp_rw [law]
  rw [← Summable.tsum_finsetSum (fun _ _ => ENNReal.summable)]
  simp only [Finset.sum_ite_eq, Finset.mem_univ, ↓reduceIte]
  exact tsum_wt n

end PositiveEnergy

end CollatzBasins
