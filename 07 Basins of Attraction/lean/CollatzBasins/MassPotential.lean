import Mathlib

/-!
# Complementary mass–potential contraction

Formal counterpart of the complementary mass–potential lemma in
*Carry-Potential Contraction and Superpolynomial Convergence of Primitive
Fourier Energy for a Critical 3-Adic Self-Similar Measure* (Farrior–Sultanow).

Kernels are row-finite (`S → S →₀ ℝ`): every state has finitely many
successors, as for the binary carry transfer of the paper (at most two
successors per state).  For nonnegative kernels `E`, `D` with `(E + D) 1 ≤ 1`,
`0 ≤ λ ≤ 1`, a positive potential `F` with `E^K F ≤ γ F`, and
`F y ≤ e^c F x` along every transition, the main theorem
`mass_potential_contraction` proves the pointwise inequality

  `(E + λ D)^K F^θ ≤ max (γ^θ, θ γ^θ + λ e^{c θ K}) F^θ`,

and `exists_contraction_exponent` chooses `θ ∈ (0,1)` with factor below one
when `γ < 1` and `λ < 1`.  `raw_contraction` combines both.

Also formalized: the finite expectation split and the choice of `ε` used at
the end of the block-drift estimate.  The probabilistic part of the
block-drift estimate (strong law, small-ball bound) is NOT formalized here.
-/

namespace CollatzBasins

namespace MassPotential

variable {S : Type*}

/-- Action of a row-finite real kernel on a real function. -/
noncomputable def kapply (P : S → S →₀ ℝ) (f : S → ℝ) (x : S) : ℝ :=
  (P x).sum fun y w => w * f y

theorem kapply_def (P : S → S →₀ ℝ) (f : S → ℝ) (x : S) :
    kapply P f x = ∑ y ∈ (P x).support, P x y * f y := rfl

theorem kapply_mono {P : S → S →₀ ℝ} (hP : ∀ x y, 0 ≤ P x y) {f g : S → ℝ}
    (h : ∀ y, f y ≤ g y) (x : S) : kapply P f x ≤ kapply P g x := by
  rw [kapply_def, kapply_def]
  exact Finset.sum_le_sum fun y _ => mul_le_mul_of_nonneg_left (h y) (hP x y)

theorem kapply_nonneg {P : S → S →₀ ℝ} (hP : ∀ x y, 0 ≤ P x y) {f : S → ℝ}
    (h : ∀ y, 0 ≤ f y) (x : S) : 0 ≤ kapply P f x := by
  rw [kapply_def]
  exact Finset.sum_nonneg fun y _ => mul_nonneg (hP x y) (h y)

theorem kapply_smul_fun (P : S → S →₀ ℝ) (α : ℝ) (f : S → ℝ) (x : S) :
    kapply P (fun y => α * f y) x = α * kapply P f x := by
  rw [kapply_def, kapply_def, Finset.mul_sum]
  refine Finset.sum_congr rfl fun y _ => ?_
  ring

theorem kapply_add_smul (P : S → S →₀ ℝ) (β : ℝ) (f g : S → ℝ) (x : S) :
    kapply P (fun y => f y + β * g y) x = kapply P f x + β * kapply P g x := by
  rw [kapply_def, kapply_def, kapply_def, Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun y _ => ?_
  ring

theorem kapply_lin_const (P : S → S →₀ ℝ) (α β : ℝ) (f : S → ℝ) (x : S) :
    kapply P (fun y => α * f y + β) x =
      α * kapply P f x + β * kapply P (fun _ => 1) x := by
  rw [kapply_def, kapply_def, kapply_def, Finset.mul_sum, Finset.mul_sum,
    ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun y _ => ?_
  ring

theorem kapply_sub (P : S → S →₀ ℝ) (f g : S → ℝ) (x : S) :
    kapply P (fun y => f y - g y) x = kapply P f x - kapply P g x := by
  rw [kapply_def, kapply_def, kapply_def, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun y _ => ?_
  ring

theorem kapply_add_kernel (E D : S → S →₀ ℝ) (f : S → ℝ) (x : S) :
    kapply (E + D) f x = kapply E f x + kapply D f x := by
  classical
  unfold kapply
  rw [Pi.add_apply]
  exact Finsupp.sum_add_index' (fun i => zero_mul (f i)) (fun i _ _ => add_mul _ _ _)

theorem kapply_smul_kernel (c : ℝ) (D : S → S →₀ ℝ) (f : S → ℝ) (x : S) :
    kapply (c • D) f x = c * kapply D f x := by
  unfold kapply
  rw [Pi.smul_apply, Finsupp.sum_smul_index' (fun i => zero_mul (f i)), Finsupp.mul_sum]
  congr 1
  funext i w
  rw [smul_eq_mul]
  ring

/-- Transitions along which `g` grows by at most the factor `C`. -/
theorem kapply_mul_le (P : S → S →₀ ℝ) (hP : ∀ x y, 0 ≤ P x y) (g φ : S → ℝ)
    (hφ : ∀ y, 0 ≤ φ y) (C : ℝ) (x : S) (hsupp : ∀ y, P x y ≠ 0 → g y ≤ C * g x) :
    kapply P (fun y => g y * φ y) x ≤ C * g x * kapply P φ x := by
  rw [kapply_def, kapply_def, Finset.mul_sum]
  apply Finset.sum_le_sum
  intro y hy
  have hne : P x y ≠ 0 := Finsupp.mem_support_iff.mp hy
  have h1 : g y * φ y ≤ C * g x * φ y := mul_le_mul_of_nonneg_right (hsupp y hne) (hφ y)
  calc P x y * (g y * φ y) ≤ P x y * (C * g x * φ y) :=
        mul_le_mul_of_nonneg_left h1 (hP x y)
    _ = C * g x * (P x y * φ y) := by ring

/-- `k`-fold application of a kernel. -/
noncomputable def it (P : S → S →₀ ℝ) (k : ℕ) (f : S → ℝ) : S → ℝ :=
  (kapply P)^[k] f

theorem it_zero (P : S → S →₀ ℝ) (f : S → ℝ) (x : S) : it P 0 f x = f x := rfl

theorem it_succ (P : S → S →₀ ℝ) (k : ℕ) (f : S → ℝ) (x : S) :
    it P (k + 1) f x = kapply P (it P k f) x :=
  congrFun (Function.iterate_succ_apply' (kapply P) k f) x

theorem it_mono {P : S → S →₀ ℝ} (hP : ∀ x y, 0 ≤ P x y) {f g : S → ℝ}
    (h : ∀ y, f y ≤ g y) : ∀ k x, it P k f x ≤ it P k g x := by
  intro k
  induction k with
  | zero => exact h
  | succ k ih =>
    intro x
    rw [it_succ, it_succ]
    exact kapply_mono hP ih x

theorem it_nonneg {P : S → S →₀ ℝ} (hP : ∀ x y, 0 ≤ P x y) {f : S → ℝ}
    (h : ∀ y, 0 ≤ f y) : ∀ k x, 0 ≤ it P k f x := by
  intro k
  induction k with
  | zero => exact h
  | succ k ih =>
    intro x
    rw [it_succ]
    exact kapply_nonneg hP ih x

theorem it_lin_const (P : S → S →₀ ℝ) (α β : ℝ) (f : S → ℝ) :
    ∀ k x, it P k (fun y => α * f y + β) x =
      α * it P k f x + β * it P k (fun _ => 1) x := by
  intro k
  induction k with
  | zero =>
    intro x
    simp [it_zero]
  | succ k ih =>
    intro x
    rw [it_succ, it_succ, it_succ]
    have hfun : it P k (fun y => α * f y + β) =
        fun y => α * it P k f y + β * it P k (fun _ => 1) y := funext ih
    rw [hfun, kapply_add_smul, kapply_smul_fun]

/-- Iterates of a sub-Markov kernel keep the constant one below one. -/
theorem it_le_one {P : S → S →₀ ℝ} (hP : ∀ x y, 0 ≤ P x y)
    (hsub : ∀ x, kapply P (fun _ => 1) x ≤ 1) : ∀ k x, it P k (fun _ => 1) x ≤ 1 := by
  intro k
  induction k with
  | zero => intro x; simp [it_zero]
  | succ k ih =>
    intro x
    rw [it_succ]
    exact (kapply_mono hP ih x).trans (hsub x)

/-- Growth of `g` along paths of length `k`. -/
theorem it_support_bound {P : S → S →₀ ℝ} (hP : ∀ x y, 0 ≤ P x y) {g : S → ℝ} {C : ℝ}
    (hC : 0 ≤ C) (hsupp : ∀ x y, P x y ≠ 0 → g y ≤ C * g x) :
    ∀ k x, it P k g x ≤ C ^ k * g x * it P k (fun _ => 1) x := by
  intro k
  induction k with
  | zero => intro x; simp [it_zero]
  | succ k ih =>
    intro x
    rw [it_succ, it_succ]
    have hφ : ∀ y, 0 ≤ it P k (fun _ => 1) y :=
      fun y => it_nonneg hP (fun _ => zero_le_one) k y
    have h1 : kapply P (it P k g) x ≤
        kapply P (fun y => C ^ k * (g y * it P k (fun _ => 1) y)) x := by
      apply kapply_mono hP
      intro y
      rw [← mul_assoc]
      exact ih y
    have h3 : kapply P (fun y => g y * it P k (fun _ => 1) y) x ≤
        C * g x * kapply P (it P k (fun _ => 1)) x :=
      kapply_mul_le P hP g _ hφ C x (hsupp x)
    calc kapply P (it P k g) x
        ≤ kapply P (fun y => C ^ k * (g y * it P k (fun _ => 1) y)) x := h1
      _ = C ^ k * kapply P (fun y => g y * it P k (fun _ => 1) y) x :=
          kapply_smul_fun P (C ^ k) _ x
      _ ≤ C ^ k * (C * g x * kapply P (it P k (fun _ => 1)) x) :=
          mul_le_mul_of_nonneg_left h3 (pow_nonneg hC k)
      _ = C ^ (k + 1) * g x * kapply P (it P k (fun _ => 1)) x := by ring

theorem add_kernel_nonneg {E D : S → S →₀ ℝ} (hE : ∀ x y, 0 ≤ E x y)
    (hD : ∀ x y, 0 ≤ D x y) : ∀ x y, 0 ≤ (E + D) x y := by
  intro x y
  simp only [Pi.add_apply, Finsupp.add_apply]
  exact add_nonneg (hE x y) (hD x y)

theorem delta_succ (E D : S → S →₀ ℝ) (h : S → ℝ) (k : ℕ) (x : S) :
    it (E + D) (k + 1) h x - it E (k + 1) h x =
      kapply E (fun y => it (E + D) k h y - it E k h y) x +
        kapply D (it (E + D) k h) x := by
  rw [it_succ, it_succ, kapply_add_kernel, kapply_sub]
  ring

/-- The words containing at least one `D`-step: nonnegativity and growth bound. -/
theorem delta_bound {E D : S → S →₀ ℝ} (hE : ∀ x y, 0 ≤ E x y) (hD : ∀ x y, 0 ≤ D x y)
    {g : S → ℝ} {C : ℝ} (hC : 0 ≤ C)
    (hsuppE : ∀ x y, E x y ≠ 0 → g y ≤ C * g x)
    (hsuppD : ∀ x y, D x y ≠ 0 → g y ≤ C * g x) :
    ∀ k x, 0 ≤ it (E + D) k (fun _ => 1) x - it E k (fun _ => 1) x ∧
      it (E + D) k g x - it E k g x ≤
        C ^ k * g x * (it (E + D) k (fun _ => 1) x - it E k (fun _ => 1) x) := by
  have hED := add_kernel_nonneg hE hD
  have hsuppED : ∀ x y, (E + D) x y ≠ 0 → g y ≤ C * g x := by
    intro x y hxy
    by_cases hE0 : E x y = 0
    · have hD0 : D x y ≠ 0 := by
        intro hD0
        apply hxy
        simp only [Pi.add_apply, Finsupp.add_apply, hE0, hD0, add_zero]
      exact hsuppD x y hD0
    · exact hsuppE x y hE0
  intro k
  induction k with
  | zero =>
    intro x
    simp [it_zero]
  | succ k ih =>
    intro x
    rw [delta_succ E D (fun _ => 1) k x, delta_succ E D g k x]
    have hΔ1 : ∀ y, 0 ≤ it (E + D) k (fun _ => 1) y - it E k (fun _ => 1) y :=
      fun y => (ih y).1
    have hone : ∀ y, 0 ≤ it (E + D) k (fun _ => 1) y :=
      fun y => it_nonneg hED (fun _ => zero_le_one) k y
    constructor
    · exact add_nonneg (kapply_nonneg hE hΔ1 x) (kapply_nonneg hD hone x)
    · -- the `E`-part
      have hEpart : kapply E (fun y => it (E + D) k g y - it E k g y) x ≤
          C ^ k * (C * g x *
            kapply E (fun y => it (E + D) k (fun _ => 1) y - it E k (fun _ => 1) y) x) := by
        calc kapply E (fun y => it (E + D) k g y - it E k g y) x
            ≤ kapply E (fun y => C ^ k * (g y *
                (it (E + D) k (fun _ => 1) y - it E k (fun _ => 1) y))) x := by
              apply kapply_mono hE
              intro y
              rw [← mul_assoc]
              exact (ih y).2
          _ = C ^ k * kapply E (fun y => g y *
                (it (E + D) k (fun _ => 1) y - it E k (fun _ => 1) y)) x :=
              kapply_smul_fun E (C ^ k) _ x
          _ ≤ C ^ k * (C * g x *
                kapply E (fun y => it (E + D) k (fun _ => 1) y - it E k (fun _ => 1) y) x) :=
              mul_le_mul_of_nonneg_left
                (kapply_mul_le E hE g _ hΔ1 C x (hsuppE x)) (pow_nonneg hC k)
      -- the `D`-part
      have hDpart : kapply D (it (E + D) k g) x ≤
          C ^ k * (C * g x * kapply D (it (E + D) k (fun _ => 1)) x) := by
        calc kapply D (it (E + D) k g) x
            ≤ kapply D (fun y => C ^ k * (g y * it (E + D) k (fun _ => 1) y)) x := by
              apply kapply_mono hD
              intro y
              rw [← mul_assoc]
              exact it_support_bound hED hC hsuppED k y
          _ = C ^ k * kapply D (fun y => g y * it (E + D) k (fun _ => 1) y) x :=
              kapply_smul_fun D (C ^ k) _ x
          _ ≤ C ^ k * (C * g x * kapply D (it (E + D) k (fun _ => 1)) x) :=
              mul_le_mul_of_nonneg_left
                (kapply_mul_le D hD g _ hone C x (hsuppD x)) (pow_nonneg hC k)
      calc kapply E (fun y => it (E + D) k g y - it E k g y) x +
            kapply D (it (E + D) k g) x
          ≤ C ^ k * (C * g x *
              kapply E (fun y => it (E + D) k (fun _ => 1) y - it E k (fun _ => 1) y) x) +
            C ^ k * (C * g x * kapply D (it (E + D) k (fun _ => 1)) x) :=
            add_le_add hEpart hDpart
        _ = C ^ (k + 1) * g x *
            (kapply E (fun y => it (E + D) k (fun _ => 1) y - it E k (fun _ => 1) y) x +
              kapply D (it (E + D) k (fun _ => 1)) x) := by ring

theorem kapply_T (E D : S → S →₀ ℝ) (lam : ℝ) (f : S → ℝ) (x : S) :
    kapply (E + lam • D) f x = kapply E f x + lam * kapply D f x := by
  rw [kapply_add_kernel, kapply_smul_kernel]

/-- Expansion of `(E + λD)^k`: the pure `E`-word plus at most `λ` times the rest. -/
theorem T_bound {E D : S → S →₀ ℝ} (hE : ∀ x y, 0 ≤ E x y) (hD : ∀ x y, 0 ≤ D x y)
    {lam : ℝ} (hlam0 : 0 ≤ lam) (hlam1 : lam ≤ 1) {h : S → ℝ} (hh : ∀ y, 0 ≤ h y) :
    ∀ k x, it (E + lam • D) k h x ≤ it E k h x + lam * (it (E + D) k h x - it E k h x) ∧
      it (E + lam • D) k h x ≤ it (E + D) k h x := by
  have hED := add_kernel_nonneg hE hD
  intro k
  induction k with
  | zero =>
    intro x
    simp [it_zero]
  | succ k ih =>
    intro x
    have hpos : 0 ≤ kapply D (it (E + D) k h) x :=
      kapply_nonneg hD (fun y => it_nonneg hED hh k y) x
    rw [it_succ (E + lam • D), kapply_T]
    constructor
    · calc kapply E (it (E + lam • D) k h) x + lam * kapply D (it (E + lam • D) k h) x
          ≤ kapply E (fun y => it E k h y + lam * (it (E + D) k h y - it E k h y)) x +
              lam * kapply D (it (E + D) k h) x :=
            add_le_add (kapply_mono hE (fun y => (ih y).1) x)
              (mul_le_mul_of_nonneg_left (kapply_mono hD (fun y => (ih y).2) x) hlam0)
        _ = it E (k + 1) h x + lam * (it (E + D) (k + 1) h x - it E (k + 1) h x) := by
            rw [kapply_add_smul, delta_succ, it_succ E]
            ring
    · calc kapply E (it (E + lam • D) k h) x + lam * kapply D (it (E + lam • D) k h) x
          ≤ kapply E (it (E + D) k h) x + lam * kapply D (it (E + D) k h) x :=
            add_le_add (kapply_mono hE (fun y => (ih y).2) x)
              (mul_le_mul_of_nonneg_left (kapply_mono hD (fun y => (ih y).2) x) hlam0)
        _ ≤ kapply E (it (E + D) k h) x + kapply D (it (E + D) k h) x := by
            have := mul_le_of_le_one_left hpos hlam1
            linarith
        _ = it (E + D) (k + 1) h x := by
            rw [it_succ, kapply_add_kernel]

/-- Weighted AM–GM in tangent-line form. -/
theorem tangent_rpow {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ ≤ 1) {t : ℝ} (ht : 0 < t) {y : ℝ}
    (hy : 0 ≤ y) : y ^ θ ≤ θ * t ^ (θ - 1) * y + (1 - θ) * t ^ θ := by
  have h := Real.geom_mean_le_arith_mean2_weighted hθ0 (by linarith : (0:ℝ) ≤ 1 - θ)
    hy ht.le (by ring : θ + (1 - θ) = 1)
  have hpos : 0 < t ^ (θ - 1) := by positivity
  have e1 : t ^ (1 - θ) * t ^ (θ - 1) = 1 := by
    rw [← Real.rpow_add ht, show (1 - θ) + (θ - 1) = (0:ℝ) by ring, Real.rpow_zero]
  have e2 : t * t ^ (θ - 1) = t ^ θ := by
    rw [show t ^ θ = t ^ ((1:ℝ) + (θ - 1)) by congr 1; ring, Real.rpow_add ht, Real.rpow_one]
  calc y ^ θ = y ^ θ * t ^ (1 - θ) * t ^ (θ - 1) := by rw [mul_assoc, e1, mul_one]
    _ ≤ (θ * y + (1 - θ) * t) * t ^ (θ - 1) := mul_le_mul_of_nonneg_right h hpos.le
    _ = θ * t ^ (θ - 1) * y + (1 - θ) * (t * t ^ (θ - 1)) := by ring
    _ = θ * t ^ (θ - 1) * y + (1 - θ) * t ^ θ := by rw [e2]

theorem rpow_step {u v c θ : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) (hθ : 0 ≤ θ)
    (h : u ≤ Real.exp c * v) : u ^ θ ≤ Real.exp (c * θ) * v ^ θ := by
  calc u ^ θ ≤ (Real.exp c * v) ^ θ := Real.rpow_le_rpow hu h hθ
    _ = Real.exp c ^ θ * v ^ θ := Real.mul_rpow (Real.exp_pos c).le hv
    _ = Real.exp (c * θ) * v ^ θ := by rw [← Real.exp_mul]

/-- The pure `E`-word, by the tangent-line form of Hölder's inequality. -/
theorem E_part {E : S → S →₀ ℝ} (hE : ∀ x y, 0 ≤ E x y) (F : S → ℝ) (hF : ∀ x, 0 < F x)
    (K : ℕ) {γ : ℝ} (hγ : 0 < γ) (hdrift : ∀ x, it E K F x ≤ γ * F x)
    {θ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (x : S) :
    it E K (fun y => F y ^ θ) x ≤
      γ ^ θ * F x ^ θ * (θ + (1 - θ) * it E K (fun _ => 1) x) := by
  obtain ⟨t, ht⟩ : ∃ t : ℝ, t = γ * F x := ⟨_, rfl⟩
  have htpos : 0 < t := by rw [ht]; exact mul_pos hγ (hF x)
  have hc1 : 0 ≤ θ * t ^ (θ - 1) := by positivity
  have hstep : ∀ y, F y ^ θ ≤ θ * t ^ (θ - 1) * F y + (1 - θ) * t ^ θ :=
    fun y => tangent_rpow hθ0.le hθ1.le htpos (hF y).le
  have hd : it E K F x ≤ t := by rw [ht]; exact hdrift x
  have e2 : t ^ (θ - 1) * t = t ^ θ := by
    rw [show t ^ θ = t ^ ((θ - 1) + 1) by congr 1; ring, Real.rpow_add htpos, Real.rpow_one]
  have ht' : t ^ θ = γ ^ θ * F x ^ θ := by rw [ht]; exact Real.mul_rpow hγ.le (hF x).le
  calc it E K (fun y => F y ^ θ) x
      ≤ it E K (fun y => θ * t ^ (θ - 1) * F y + (1 - θ) * t ^ θ) x :=
        it_mono hE hstep K x
    _ = θ * t ^ (θ - 1) * it E K F x + (1 - θ) * t ^ θ * it E K (fun _ => 1) x :=
        it_lin_const E _ _ F K x
    _ ≤ θ * t ^ (θ - 1) * t + (1 - θ) * t ^ θ * it E K (fun _ => 1) x := by
        have h := mul_le_mul_of_nonneg_left hd hc1
        linarith
    _ = θ * (t ^ (θ - 1) * t) + (1 - θ) * t ^ θ * it E K (fun _ => 1) x := by ring
    _ = t ^ θ * (θ + (1 - θ) * it E K (fun _ => 1) x) := by rw [e2]; ring
    _ = γ ^ θ * F x ^ θ * (θ + (1 - θ) * it E K (fun _ => 1) x) := by rw [ht']

/-- **Complementary mass–potential contraction** (the lemma of the paper). -/
theorem mass_potential_contraction
    (E D : S → S →₀ ℝ) (hE : ∀ x y, 0 ≤ E x y) (hD : ∀ x y, 0 ≤ D x y)
    (hsub : ∀ x, kapply E (fun _ => 1) x + kapply D (fun _ => 1) x ≤ 1)
    {lam : ℝ} (hlam0 : 0 ≤ lam) (hlam1 : lam ≤ 1)
    (F : S → ℝ) (hF : ∀ x, 0 < F x)
    (K : ℕ) {γ : ℝ} (hγ : 0 < γ) (hdrift : ∀ x, it E K F x ≤ γ * F x)
    {c : ℝ} (hstep : ∀ x y, (E x y ≠ 0 ∨ D x y ≠ 0) → F y ≤ Real.exp c * F x)
    {θ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (x : S) :
    it (E + lam • D) K (fun y => F y ^ θ) x ≤
      max (γ ^ θ) (θ * γ ^ θ + lam * Real.exp (c * θ * K)) * F x ^ θ := by
  have hED := add_kernel_nonneg hE hD
  have hgnn : ∀ y, 0 ≤ F y ^ θ := fun y => (Real.rpow_pos_of_pos (hF y) θ).le
  have hsubED : ∀ x, kapply (E + D) (fun _ => 1) x ≤ 1 := by
    intro x
    rw [kapply_add_kernel]
    exact hsub x
  have hsuppE : ∀ x y, E x y ≠ 0 → F y ^ θ ≤ Real.exp (c * θ) * F x ^ θ :=
    fun x y h => rpow_step (hF y).le (hF x).le hθ0.le (hstep x y (Or.inl h))
  have hsuppD : ∀ x y, D x y ≠ 0 → F y ^ θ ≤ Real.exp (c * θ) * F x ^ θ :=
    fun x y h => rpow_step (hF y).le (hF x).le hθ0.le (hstep x y (Or.inr h))
  have hB := (T_bound hE hD hlam0 hlam1 hgnn K x).1
  have hEp := E_part hE F hF K hγ hdrift hθ0 hθ1 x
  have hΔ := delta_bound hE hD (Real.exp_pos (c * θ)).le hsuppE hsuppD K x
  have hb1 : it (E + D) K (fun _ => 1) x ≤ 1 := it_le_one hED hsubED K x
  have ha0 : 0 ≤ it E K (fun _ => 1) x := it_nonneg hE (fun _ => zero_le_one) K x
  have hexp : Real.exp (c * θ) ^ K = Real.exp (c * θ * K) := by
    rw [← Real.exp_nat_mul]
    congr 1
    ring
  rw [hexp] at hΔ
  set a := it E K (fun _ => 1) x with ha
  set b := it (E + D) K (fun _ => 1) x with hb
  set G := F x ^ θ with hG
  have hGnn : 0 ≤ G := by rw [hG]; exact hgnn x
  have hexpnn : 0 ≤ Real.exp (c * θ * K) := (Real.exp_pos _).le
  have hLnn : 0 ≤ lam * Real.exp (c * θ * K) := mul_nonneg hlam0 hexpnn
  have h1a : 0 ≤ 1 - a := by linarith [hΔ.1, hb1]
  have hstep1 : it (E + lam • D) K (fun y => F y ^ θ) x ≤
      γ ^ θ * G * (θ + (1 - θ) * a) + lam * (Real.exp (c * θ * K) * G * (b - a)) :=
    hB.trans (add_le_add hEp (mul_le_mul_of_nonneg_left hΔ.2 hlam0))
  have hstep2 : lam * (Real.exp (c * θ * K) * G * (b - a)) ≤
      lam * Real.exp (c * θ * K) * G * (1 - a) := by
    calc lam * (Real.exp (c * θ * K) * G * (b - a))
        = lam * Real.exp (c * θ * K) * G * (b - a) := by ring
      _ ≤ lam * Real.exp (c * θ * K) * G * (1 - a) :=
          mul_le_mul_of_nonneg_left (by linarith) (mul_nonneg hLnn hGnn)
  have hmax : γ ^ θ * (θ + (1 - θ) * a) + lam * Real.exp (c * θ * K) * (1 - a) ≤
      max (γ ^ θ) (θ * γ ^ θ + lam * Real.exp (c * θ * K)) := by
    have e : γ ^ θ * (θ + (1 - θ) * a) + lam * Real.exp (c * θ * K) * (1 - a) =
        (1 - a) * (θ * γ ^ θ + lam * Real.exp (c * θ * K)) + a * γ ^ θ := by ring
    rw [e]
    calc (1 - a) * (θ * γ ^ θ + lam * Real.exp (c * θ * K)) + a * γ ^ θ
        ≤ (1 - a) * max (γ ^ θ) (θ * γ ^ θ + lam * Real.exp (c * θ * K)) +
            a * max (γ ^ θ) (θ * γ ^ θ + lam * Real.exp (c * θ * K)) :=
          add_le_add (mul_le_mul_of_nonneg_left (le_max_right _ _) h1a)
            (mul_le_mul_of_nonneg_left (le_max_left _ _) ha0)
      _ = max (γ ^ θ) (θ * γ ^ θ + lam * Real.exp (c * θ * K)) := by ring
  calc it (E + lam • D) K (fun y => F y ^ θ) x
      ≤ γ ^ θ * G * (θ + (1 - θ) * a) + lam * Real.exp (c * θ * K) * G * (1 - a) := by
        linarith
    _ = (γ ^ θ * (θ + (1 - θ) * a) + lam * Real.exp (c * θ * K) * (1 - a)) * G := by ring
    _ ≤ max (γ ^ θ) (θ * γ ^ θ + lam * Real.exp (c * θ * K)) * G :=
        mul_le_mul_of_nonneg_right hmax hGnn

/-- For `γ < 1` and `λ < 1` some `θ ∈ (0,1)` gives a factor below one. -/
theorem exists_contraction_exponent {γ lam : ℝ} (hγ0 : 0 < γ) (hγ1 : γ < 1)
    (hlam : lam < 1) (c : ℝ) (K : ℕ) :
    ∃ θ : ℝ, 0 < θ ∧ θ < 1 ∧
      max (γ ^ θ) (θ * γ ^ θ + lam * Real.exp (c * θ * K)) < 1 := by
  have hcont : Continuous fun θ : ℝ => θ * γ ^ θ + lam * Real.exp (c * θ * K) := by
    have h1 : Continuous fun θ : ℝ => γ ^ θ :=
      continuous_const.rpow continuous_id (fun _ => Or.inl hγ0.ne')
    exact (continuous_id.mul h1).add
      (continuous_const.mul (Real.continuous_exp.comp
        ((continuous_const.mul continuous_id).mul continuous_const)))
  have h0 : (fun θ : ℝ => θ * γ ^ θ + lam * Real.exp (c * θ * K)) 0 < 1 := by
    simp only [zero_mul, mul_zero, Real.exp_zero, mul_one, zero_add]
    exact hlam
  have hev : ∀ᶠ θ in nhds (0:ℝ), θ * γ ^ θ + lam * Real.exp (c * θ * K) < 1 :=
    Filter.Tendsto.eventually_lt_const h0 (hcont.tendsto 0)
  obtain ⟨ε, hε, hball⟩ := Metric.eventually_nhds_iff.mp hev
  have hθpos : 0 < min (ε / 2) (1 / 2 : ℝ) := lt_min (by linarith) (by norm_num)
  have hθlt : min (ε / 2) (1 / 2 : ℝ) < ε := lt_of_le_of_lt (min_le_left _ _) (by linarith)
  have hθ1 : min (ε / 2) (1 / 2 : ℝ) < 1 := lt_of_le_of_lt (min_le_right _ _) (by norm_num)
  refine ⟨min (ε / 2) (1 / 2), hθpos, hθ1, max_lt (Real.rpow_lt_one hγ0.le hγ1 hθpos) ?_⟩
  apply hball
  rw [Real.dist_eq, sub_zero, abs_of_pos hθpos]
  exact hθlt

/-- The raw transfer contracts the fractional potential. -/
theorem raw_contraction
    (E D : S → S →₀ ℝ) (hE : ∀ x y, 0 ≤ E x y) (hD : ∀ x y, 0 ≤ D x y)
    (hsub : ∀ x, kapply E (fun _ => 1) x + kapply D (fun _ => 1) x ≤ 1)
    {lam : ℝ} (hlam0 : 0 ≤ lam) (hlam1 : lam < 1)
    (F : S → ℝ) (hF : ∀ x, 0 < F x)
    (K : ℕ) {γ : ℝ} (hγ0 : 0 < γ) (hγ1 : γ < 1) (hdrift : ∀ x, it E K F x ≤ γ * F x)
    {c : ℝ} (hstep : ∀ x y, (E x y ≠ 0 ∨ D x y ≠ 0) → F y ≤ Real.exp c * F x) :
    ∃ θ ρ : ℝ, 0 < θ ∧ θ < 1 ∧ ρ < 1 ∧
      ∀ x, it (E + lam • D) K (fun y => F y ^ θ) x ≤ ρ * F x ^ θ := by
  obtain ⟨θ, hθ0, hθ1, hρ⟩ := exists_contraction_exponent hγ0 hγ1 hlam1 c K
  exact ⟨θ, _, hθ0, hθ1, hρ, fun x =>
    mass_potential_contraction E D hE hD hsub hlam0 hlam1.le F hF K hγ0 hdrift hstep
      hθ0 hθ1 x⟩

/-! ## Two finite facts used at the end of the block-drift estimate -/

/-- Splitting a finite expectation into a good and a bad event. -/
theorem expectation_split {ι : Type*} [DecidableEq ι] (s bad : Finset ι) (w Z : ι → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) (hsum : ∑ i ∈ s, w i = 1) (hZ : ∀ i ∈ s, Z i ≤ 4)
    {u ε : ℝ} (hu : u ≤ 4) (hgood : ∀ i ∈ s, i ∉ bad → Z i ≤ u)
    (hbad : ∑ i ∈ s.filter (fun i => i ∈ bad), w i ≤ ε) :
    ∑ i ∈ s, w i * Z i ≤ u + (4 - u) * ε := by
  have hsplit := Finset.sum_filter_add_sum_filter_not s (fun i => i ∈ bad)
    (fun i => w i * Z i)
  have hsplitw := Finset.sum_filter_add_sum_filter_not s (fun i => i ∈ bad) w
  have h1 : ∑ i ∈ s.filter (fun i => i ∈ bad), w i * Z i ≤
      ∑ i ∈ s.filter (fun i => i ∈ bad), w i * 4 := by
    apply Finset.sum_le_sum
    intro i hi
    rw [Finset.mem_filter] at hi
    exact mul_le_mul_of_nonneg_left (hZ i hi.1) (hw i hi.1)
  have h2 : ∑ i ∈ s.filter (fun i => ¬ i ∈ bad), w i * Z i ≤
      ∑ i ∈ s.filter (fun i => ¬ i ∈ bad), w i * u := by
    apply Finset.sum_le_sum
    intro i hi
    rw [Finset.mem_filter] at hi
    exact mul_le_mul_of_nonneg_left (hgood i hi.1 hi.2) (hw i hi.1)
  rw [← Finset.sum_mul] at h1 h2
  have h3 : (4 - u) * ∑ i ∈ s.filter (fun i => i ∈ bad), w i ≤ (4 - u) * ε :=
    mul_le_mul_of_nonneg_left hbad (by linarith)
  have hWg : ∑ i ∈ s.filter (fun i => ¬ i ∈ bad), w i =
      1 - ∑ i ∈ s.filter (fun i => i ∈ bad), w i := by linarith
  rw [hWg] at h2
  calc ∑ i ∈ s, w i * Z i
      = ∑ i ∈ s.filter (fun i => i ∈ bad), w i * Z i +
          ∑ i ∈ s.filter (fun i => ¬ i ∈ bad), w i * Z i := hsplit.symm
    _ ≤ (∑ i ∈ s.filter (fun i => i ∈ bad), w i) * 4 +
          (1 - ∑ i ∈ s.filter (fun i => i ∈ bad), w i) * u := add_le_add h1 h2
    _ = u + (4 - u) * ∑ i ∈ s.filter (fun i => i ∈ bad), w i := by ring
    _ ≤ u + (4 - u) * ε := by linarith

/-- The choice `ε = (1-u)/(2(4-u))` with `u = e^{-a₀}` gives the factor `(1+u)/2 < 1`. -/
theorem block_drift_constant {u : ℝ} (hu0 : 0 < u) (hu1 : u < 1) :
    0 < (1 - u) / (2 * (4 - u)) ∧
      u + (4 - u) * ((1 - u) / (2 * (4 - u))) = (1 + u) / 2 ∧ (1 + u) / 2 < 1 := by
  have h4 : (4:ℝ) - u ≠ 0 := by linarith
  refine ⟨div_pos (by linarith) (by linarith), ?_, by linarith⟩
  field_simp
  ring

end MassPotential

end CollatzBasins
