import Mathlib

/-!
# Algebra of the stripped carry transfer

Formal counterparts of the algebraic steps in the real carry-potential argument of
*Carry-Potential Contraction and Superpolynomial Convergence of Primitive Fourier
Energy for a Critical 3-Adic Self-Similar Measure* (Farrior–Sultanow).

The reverse binary map acts on an iterate `x` with parity bit `a` by
`x ↦ 3^a (x - a) / 2`.  Two iterates related by `y = 3^q x + t` and read with bits
`a` (for `x`) and `b` (for `y`) remain related, with new slope exponent
`q + b - a` and new translation `tNext q t a b` (`step_relation`).

Formalized here:
* `step_relation`: the exact affine update of the stripped relation;
* `absorbing`: the identity state `(0, 0)` is absorbing;
* `lattice_step`: the lattice `t ∈ 3^{min(q,0)} ℤ` is preserved under compatible
  parities, so a stripped translation at slope one is an integer;
* `pot_step`: the one-step bound `|V(q',t') - V(q,t)| ≤ log 4` for the real
  potential `V(q,t) = log (1 + |t| / max 1 3^q)`;
* `endpoint_bound`, `pot_endpoint`: the endpoint bound `V ≤ (4j+3) log 2` from the
  stated size bounds on the two terminal iterates and the removed shift;
* `hellinger_lambda`, `hellinger_lambda_lt_one`, `hellinger_unequal_normalized`:
  the Hellinger constants `λ = 2√(p₀p₁) = √3/2 < 1` and the normalized weights;
* `no_closed_finite_set`: the combinatorial core of the non-atomicity argument.

NOT formalized: the reverse binary coding of Syracuse words, the 2-adic valuation
of the removed shift, the code-length bounds that feed `endpoint_bound`, the
probabilistic block-drift estimate and all measure-theoretic statements.
-/

namespace CollatzBasins

namespace StrippedCarry

/-- The reverse binary map on an iterate with parity bit `a`. -/
noncomputable def bitStep (x : ℝ) (a : ℕ) : ℝ := (3:ℝ) ^ a * (x - a) / 2

/-- New slope exponent after reading bits `a` (of `x`) and `b` (of `y`). -/
def qNext (q : ℤ) (a b : ℕ) : ℤ := q + b - a

/-- New stripped translation after reading bits `a` (of `x`) and `b` (of `y`). -/
noncomputable def tNext (q : ℤ) (t : ℝ) (a b : ℕ) : ℝ :=
  ((3:ℝ) ^ (q + (b:ℤ)) * a + (3:ℝ) ^ b * t - (3:ℝ) ^ b * b) / 2

theorem step_relation (q : ℤ) (a b : ℕ) (x y t : ℝ) (h : y = (3:ℝ) ^ q * x + t) :
    bitStep y b = (3:ℝ) ^ (qNext q a b) * bitStep x a + tNext q t a b := by
  have h3 : (3:ℝ) ≠ 0 := by norm_num
  have e1 : (3:ℝ) ^ b * (3:ℝ) ^ q = (3:ℝ) ^ (q + (b:ℤ)) := by
    rw [← zpow_natCast, ← zpow_add₀ h3, add_comm]
  have e2 : (3:ℝ) ^ (qNext q a b) * (3:ℝ) ^ a = (3:ℝ) ^ (q + (b:ℤ)) := by
    rw [← zpow_natCast, ← zpow_add₀ h3]
    congr 1
    unfold qNext
    ring
  have e3 : (3:ℝ) ^ (qNext q a b) * ((3:ℝ) ^ a * (x - a) / 2) =
      (3:ℝ) ^ (q + (b:ℤ)) * (x - a) / 2 := by
    rw [← e2]
    ring
  unfold bitStep tNext
  rw [e3, h]
  linear_combination (x / 2) * e1

theorem absorbing (a : ℕ) : qNext 0 a a = 0 ∧ tNext 0 0 a a = 0 := by
  constructor
  · simp [qNext]
  · simp [tNext, zpow_natCast]

/-- Lattice preservation: if `t = τ 3^{min(q,0)}` and the parities are compatible,
the new translation lies in `3^{min(q',0)} ℤ`. -/
theorem lattice_step (q τ : ℤ) (a b : ℕ) (hpar : Even ((a:ℤ) + τ - b)) :
    ∃ τ' : ℤ, tNext q ((τ:ℝ) * (3:ℝ) ^ (min q 0)) a b =
      (τ':ℝ) * (3:ℝ) ^ (min (qNext q a b) 0) := by
  have h3 : (3:ℝ) ≠ 0 := by norm_num
  have hn1 : 0 ≤ q + (b:ℤ) - min (qNext q a b) 0 := by
    unfold qNext; omega
  have hn2 : 0 ≤ (b:ℤ) + min q 0 - min (qNext q a b) 0 := by
    unfold qNext; omega
  have hn3 : 0 ≤ (b:ℤ) - min (qNext q a b) 0 := by
    omega
  obtain ⟨n1, hn1'⟩ := Int.eq_ofNat_of_zero_le hn1
  obtain ⟨n2, hn2'⟩ := Int.eq_ofNat_of_zero_le hn2
  obtain ⟨n3, hn3'⟩ := Int.eq_ofNat_of_zero_le hn3
  have hodd : Odd (3:ℤ) := ⟨1, by norm_num⟩
  obtain ⟨k1, hk1⟩ : Odd ((3:ℤ) ^ n1) := hodd.pow
  obtain ⟨k2, hk2⟩ : Odd ((3:ℤ) ^ n2) := hodd.pow
  obtain ⟨k3, hk3⟩ : Odd ((3:ℤ) ^ n3) := hodd.pow
  obtain ⟨m, hm⟩ := hpar
  refine ⟨a * k1 + τ * k2 - b * k3 + m, ?_⟩
  set e' := min (qNext q a b) 0 with he'
  set Q : ℝ := (3:ℝ) ^ e' with hQ
  have z1 : (3:ℝ) ^ (q + (b:ℤ)) = (2 * (k1:ℝ) + 1) * Q := by
    have : (3:ℝ) ^ (q + (b:ℤ)) = (3:ℝ) ^ n1 * Q := by
      rw [hQ, ← zpow_natCast, ← zpow_add₀ h3]
      congr 1
      omega
    rw [this]
    congr 1
    exact_mod_cast hk1
  have z2 : (3:ℝ) ^ b * (3:ℝ) ^ (min q 0) = (2 * (k2:ℝ) + 1) * Q := by
    have : (3:ℝ) ^ b * (3:ℝ) ^ (min q 0) = (3:ℝ) ^ n2 * Q := by
      rw [hQ, ← zpow_natCast, ← zpow_add₀ h3, ← zpow_natCast, ← zpow_add₀ h3]
      congr 1
      omega
    rw [this]
    congr 1
    exact_mod_cast hk2
  have z3 : (3:ℝ) ^ b = (2 * (k3:ℝ) + 1) * Q := by
    have : (3:ℝ) ^ b = (3:ℝ) ^ n3 * Q := by
      rw [hQ, ← zpow_natCast (3:ℝ) b, ← zpow_natCast, ← zpow_add₀ h3]
      congr 1
      omega
    rw [this]
    congr 1
    exact_mod_cast hk3
  have hm' : (a:ℝ) + (τ:ℝ) - (b:ℝ) = (m:ℝ) + (m:ℝ) := by exact_mod_cast hm
  unfold tNext
  push_cast
  linear_combination ((a:ℝ) / 2) * z1 + ((τ:ℝ) / 2) * z2 - ((b:ℝ) / 2) * z3 + (Q / 2) * hm'

/-! ## The real potential and its one-step bound -/

/-- Triangle inequality, proved from `abs_le` (independent of Mathlib renamings). -/
theorem abs_add_tri (a b : ℝ) : |a + b| ≤ |a| + |b| :=
  abs_le.mpr ⟨by linarith [neg_abs_le a, neg_abs_le b], by linarith [le_abs_self a, le_abs_self b]⟩

/-- The real carry potential `V(q, t) = log (1 + |t| / max 1 3^q)`. -/
noncomputable def pot (q : ℤ) (t : ℝ) : ℝ := Real.log (1 + |t| / max 1 ((3:ℝ) ^ q))

theorem max_up {x : ℝ} (hx : 0 < x) : max 1 x ≤ max 1 (x * 3) :=
  max_le (le_max_left _ _) (le_trans (by linarith) (le_max_right _ _))

theorem max_up' {x : ℝ} (hx : 0 < x) : max 1 (x * 3) ≤ 3 * max 1 x := by
  have h1 := le_max_left 1 x
  have h2 := le_max_right 1 x
  exact max_le (by linarith) (by linarith)

theorem max_down {x : ℝ} (hx : 0 < x) : max 1 x ≤ 3 * max 1 (x * 3⁻¹) := by
  have h1 := le_max_left 1 (x * 3⁻¹)
  have h2 := le_max_right 1 (x * 3⁻¹)
  exact max_le (by linarith) (by linarith)

theorem max_down' {x : ℝ} (hx : 0 < x) : max 1 (x * 3⁻¹) ≤ max 1 x :=
  max_le (le_max_left _ _) (le_trans (by linarith) (le_max_right _ _))

/-- The four scale comparisons used in the one-step bound. -/
theorem scale_bounds (q : ℤ) (a b : ℕ) (ha : a ≤ 1) (hb : b ≤ 1) :
    (3:ℝ) ^ b * max 1 ((3:ℝ) ^ q) ≤ 3 * max 1 ((3:ℝ) ^ (qNext q a b)) ∧
    max 1 ((3:ℝ) ^ (qNext q a b)) ≤ (3:ℝ) ^ b * max 1 ((3:ℝ) ^ q) ∧
    (a:ℝ) * (3:ℝ) ^ (q + (b:ℤ)) ≤ 3 * max 1 ((3:ℝ) ^ (qNext q a b)) ∧
    (b:ℝ) * (3:ℝ) ^ b ≤ 3 * max 1 ((3:ℝ) ^ (qNext q a b)) := by
  have h3 : (3:ℝ) ≠ 0 := by norm_num
  have hx : 0 < (3:ℝ) ^ q := zpow_pos (by norm_num) q
  have hup : (3:ℝ) ^ (q + 1) = (3:ℝ) ^ q * 3 := zpow_add_one₀ h3 q
  have hdown : (3:ℝ) ^ (q - 1) = (3:ℝ) ^ q * 3⁻¹ := zpow_sub_one₀ h3 q
  have hM := le_max_left (1:ℝ) ((3:ℝ) ^ q)
  have hMx := le_max_right (1:ℝ) ((3:ℝ) ^ q)
  interval_cases a <;> interval_cases b
  · -- a = 0, b = 0
    simp only [qNext, Nat.cast_zero, add_zero, sub_zero, pow_zero, one_mul, zero_mul]
    refine ⟨by linarith, le_refl _, by linarith, by linarith⟩
  · -- a = 0, b = 1
    simp only [qNext, Nat.cast_zero, Nat.cast_one, sub_zero, pow_one, one_mul, zero_mul]
    rw [hup]
    have hM' := le_max_left (1:ℝ) ((3:ℝ) ^ q * 3)
    refine ⟨by linarith [max_up hx], max_up' hx, by linarith, by linarith⟩
  · -- a = 1, b = 0
    simp only [qNext, Nat.cast_zero, Nat.cast_one, add_zero, pow_zero, one_mul, zero_mul,
      zero_sub]
    rw [hdown]
    have hM' := le_max_left (1:ℝ) ((3:ℝ) ^ q * 3⁻¹)
    have hMx' := le_max_right (1:ℝ) ((3:ℝ) ^ q * 3⁻¹)
    refine ⟨max_down hx, by linarith [max_down' hx], by linarith, by linarith⟩
  · -- a = 1, b = 1
    simp only [qNext, Nat.cast_one, add_sub_cancel_right, pow_one, one_mul]
    rw [hup]
    refine ⟨le_refl _, by linarith, by linarith, by linarith⟩

theorem pot_step (q : ℤ) (t : ℝ) (a b : ℕ) (ha : a ≤ 1) (hb : b ≤ 1) :
    |pot (qNext q a b) (tNext q t a b) - pot q t| ≤ Real.log 4 := by
  obtain ⟨h1, h2, h3, h4⟩ := scale_bounds q a b ha hb
  unfold pot
  set M := max 1 ((3:ℝ) ^ q) with hM
  set M' := max 1 ((3:ℝ) ^ (qNext q a b)) with hM'
  set X := (a:ℝ) * (3:ℝ) ^ (q + (b:ℤ)) - (b:ℝ) * (3:ℝ) ^ b with hX
  have hrel : 2 * tNext q t a b = (3:ℝ) ^ b * t + X := by
    rw [hX]
    unfold tNext
    ring
  set t' := tNext q t a b with ht'
  have hM1 : 1 ≤ M := le_max_left _ _
  have hM'1 : 1 ≤ M' := le_max_left _ _
  have hMpos : 0 < M := by linarith
  have hM'pos : 0 < M' := by linarith
  have h3b : (0:ℝ) < 3 ^ b := by positivity
  have hA : 0 ≤ (a:ℝ) * (3:ℝ) ^ (q + (b:ℤ)) := by positivity
  have hB : 0 ≤ (b:ℝ) * (3:ℝ) ^ b := by positivity
  have hdiff : |X| ≤ 3 * M' := by
    rw [hX, abs_sub_le_iff]
    constructor <;> linarith
  have h2pos : (0:ℝ) < 2 := by norm_num
  -- (i) forward size bound
  have hi : 2 * |t'| ≤ (3:ℝ) ^ b * |t| + 3 * M' := by
    have e1 : 2 * |t'| = |(3:ℝ) ^ b * t + X| := by
      rw [← hrel, abs_mul, abs_of_pos h2pos]
    rw [e1]
    calc |(3:ℝ) ^ b * t + X| ≤ |(3:ℝ) ^ b * t| + |X| := abs_add_tri _ _
      _ ≤ (3:ℝ) ^ b * |t| + 3 * M' := by
          rw [abs_mul, abs_of_pos h3b]
          linarith
  -- (iv) backward size bound
  have hiv : (3:ℝ) ^ b * |t| ≤ 2 * |t'| + 3 * M' := by
    have e2 : (3:ℝ) ^ b * |t| = |2 * t' + -X| := by
      rw [show 2 * t' + -X = (3:ℝ) ^ b * t by linarith, abs_mul, abs_of_pos h3b]
    rw [e2]
    calc |2 * t' + -X| ≤ |2 * t'| + |-X| := abs_add_tri _ _
      _ ≤ 2 * |t'| + 3 * M' := by
          rw [abs_mul, abs_of_pos h2pos, abs_neg]
          linarith
  -- normalized forms
  have hz'1 : |t'| / M' ≤ 3 / 2 * (|t| / M) + 3 / 2 := by
    rw [div_le_iff₀ hM'pos]
    have k1 : (3:ℝ) ^ b * |t| ≤ 3 * M' * (|t| / M) := by
      rw [mul_div_assoc', le_div_iff₀ hMpos]
      nlinarith [mul_le_mul_of_nonneg_right h1 (abs_nonneg t)]
    nlinarith
  have hz2 : |t| / M ≤ 2 * (|t'| / M') + 3 := by
    rw [div_le_iff₀ hMpos]
    have hq : 0 ≤ 2 * (|t'| / M') + 3 := by positivity
    have k2 : (2 * (|t'| / M') + 3) * M' ≤ (2 * (|t'| / M') + 3) * ((3:ℝ) ^ b * M) :=
      mul_le_mul_of_nonneg_left h2 hq
    have k3 : (2 * (|t'| / M') + 3) * M' = 2 * |t'| + 3 * M' := by
      rw [add_mul, mul_assoc, div_mul_cancel₀ _ hM'pos.ne']
    have k4 : (3:ℝ) ^ b * |t| ≤ (3:ℝ) ^ b * ((2 * (|t'| / M') + 3) * M) := by
      calc (3:ℝ) ^ b * |t| ≤ 2 * |t'| + 3 * M' := hiv
        _ = (2 * (|t'| / M') + 3) * M' := k3.symm
        _ ≤ (2 * (|t'| / M') + 3) * ((3:ℝ) ^ b * M) := k2
        _ = (3:ℝ) ^ b * ((2 * (|t'| / M') + 3) * M) := by ring
    exact le_of_mul_le_mul_left k4 h3b
  have hz0 : 0 ≤ |t| / M := div_nonneg (abs_nonneg t) hMpos.le
  have hz0' : 0 ≤ |t'| / M' := div_nonneg (abs_nonneg t') hM'pos.le
  have hr : 0 < 1 + |t| / M := by linarith
  have hr' : 0 < 1 + |t'| / M' := by linarith
  have u1 : 1 + |t'| / M' ≤ 4 * (1 + |t| / M) := by linarith
  have u2 : 1 + |t| / M ≤ 4 * (1 + |t'| / M') := by linarith
  rw [abs_sub_le_iff]
  constructor
  · have := Real.log_le_log hr' u1
    rw [Real.log_mul (by norm_num) hr.ne'] at this
    linarith
  · have := Real.log_le_log hr u2
    rw [Real.log_mul (by norm_num) hr'.ne'] at this
    linarith

/-! ## The endpoint bound -/

theorem two_pow_eq (j : ℕ) : (2:ℝ) ^ (4 * j + 3) = 8 * ((4:ℝ) ^ j) ^ 2 := by
  have h1 : (2:ℝ) ^ (4 * j + 3) = 16 ^ j * 8 := by
    rw [pow_add, pow_mul]
    norm_num
  have h2 : ((4:ℝ) ^ j) ^ 2 = 16 ^ j := by
    rw [← pow_mul, mul_comm, pow_mul]
    norm_num
  rw [h1, h2]
  ring

/-- If the terminal iterates have size at most `4^j` and the removed shift has size at
most `4^j (1 + 4^j)`, then `1 + |t| / max 1 3^q ≤ 2^(4j+3)`. -/
theorem endpoint_bound (q : ℤ) (x y t C : ℝ) (j : ℕ)
    (hrel : y = (3:ℝ) ^ q * x + t + C)
    (hx : |x| ≤ 4 ^ j) (hy : |y| ≤ 4 ^ j) (hC : |C| ≤ 4 ^ j * (1 + 4 ^ j)) :
    1 + |t| / max 1 ((3:ℝ) ^ q) ≤ 2 ^ (4 * j + 3) := by
  set M := max 1 ((3:ℝ) ^ q) with hM
  have hM1 : 1 ≤ M := le_max_left _ _
  have hMpos : 0 < M := by linarith
  have h3q : (3:ℝ) ^ q ≤ M := le_max_right _ _
  have h3qpos : 0 < (3:ℝ) ^ q := zpow_pos (by norm_num) q
  have ht : t = y + -((3:ℝ) ^ q * x) + -C := by linarith
  have habs : |t| ≤ |y| + (3:ℝ) ^ q * |x| + |C| := by
    rw [ht]
    calc |y + -((3:ℝ) ^ q * x) + -C| ≤ |y + -((3:ℝ) ^ q * x)| + |-C| := abs_add_tri _ _
      _ ≤ |y| + |-((3:ℝ) ^ q * x)| + |-C| := by
          have := abs_add_tri y (-((3:ℝ) ^ q * x))
          linarith
      _ = |y| + (3:ℝ) ^ q * |x| + |C| := by
          rw [abs_neg, abs_neg, abs_mul, abs_of_pos h3qpos]
  have hX : (1:ℝ) ≤ 4 ^ j := one_le_pow₀ (by norm_num)
  have hdiv : |t| / M ≤ 2 * 4 ^ j + 4 ^ j * (1 + 4 ^ j) := by
    rw [div_le_iff₀ hMpos]
    have hqx : (3:ℝ) ^ q * |x| ≤ M * 4 ^ j := mul_le_mul h3q hx (abs_nonneg x) hMpos.le
    have hnn : 0 ≤ (4:ℝ) ^ j + 4 ^ j * (1 + 4 ^ j) := by positivity
    have hprod := mul_nonneg (sub_nonneg.mpr hM1) hnn
    calc |t| ≤ |y| + (3:ℝ) ^ q * |x| + |C| := habs
      _ ≤ 4 ^ j + M * 4 ^ j + 4 ^ j * (1 + 4 ^ j) := by linarith
      _ ≤ (2 * 4 ^ j + 4 ^ j * (1 + 4 ^ j)) * M := by nlinarith
  rw [two_pow_eq]
  nlinarith [mul_self_nonneg ((4:ℝ) ^ j - 1)]

theorem pot_endpoint (q : ℤ) (x y t C : ℝ) (j : ℕ)
    (hrel : y = (3:ℝ) ^ q * x + t + C)
    (hx : |x| ≤ 4 ^ j) (hy : |y| ≤ 4 ^ j) (hC : |C| ≤ 4 ^ j * (1 + 4 ^ j)) :
    pot q t ≤ (4 * j + 3) * Real.log 2 := by
  unfold pot
  have hM : 0 < max 1 ((3:ℝ) ^ q) := lt_of_lt_of_le zero_lt_one (le_max_left _ _)
  have hpos : 0 < 1 + |t| / max 1 ((3:ℝ) ^ q) := by positivity
  calc Real.log (1 + |t| / max 1 ((3:ℝ) ^ q))
      ≤ Real.log ((2:ℝ) ^ (4 * j + 3)) :=
        Real.log_le_log hpos (endpoint_bound q x y t C j hrel hx hy hC)
    _ = (4 * j + 3) * Real.log 2 := by
        rw [Real.log_pow]
        push_cast
        ring

/-! ## Hellinger constants -/

theorem hellinger_lambda : 2 * Real.sqrt ((1 / 4 : ℝ) * (3 / 4)) = Real.sqrt 3 / 2 := by
  have h : (1 / 4 : ℝ) * (3 / 4) = (Real.sqrt 3 / 4) ^ 2 := by
    rw [div_pow, Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 3)]
    norm_num
  rw [h, Real.sqrt_sq (by positivity)]
  ring

theorem hellinger_lambda_lt_one : Real.sqrt 3 / 2 < 1 := by
  have h : Real.sqrt 3 < 2 := by
    rw [Real.sqrt_lt' (by norm_num : (0:ℝ) < 2)]
    norm_num
  linarith

/-- At an unequal step each of the two choices has normalized weight `1/2`. -/
theorem hellinger_unequal_normalized :
    Real.sqrt ((1 / 4 : ℝ) * (3 / 4)) / (Real.sqrt 3 / 2) = 1 / 2 := by
  have hval : Real.sqrt ((1 / 4 : ℝ) * (3 / 4)) = Real.sqrt 3 / 4 := by
    linarith [hellinger_lambda]
  have hne : Real.sqrt 3 / 2 ≠ 0 := by positivity
  rw [hval, div_eq_iff hne]
  ring

/-! ## Combinatorial core of non-atomicity -/

/-- No nonempty finite set of nonnegative reals is closed under both inverse branches
`z ↦ z/2` and `z ↦ 3(z-1)/2`. -/
theorem no_closed_finite_set (s : Finset ℝ) (hs : s.Nonempty) (hnn : ∀ z ∈ s, 0 ≤ z)
    (hclosed : ∀ z ∈ s, z / 2 ∈ s ∧ 3 * (z - 1) / 2 ∈ s) : False := by
  have hm : s.min' hs ∈ s := Finset.min'_mem s hs
  have h1 : s.min' hs ≤ s.min' hs / 2 := Finset.min'_le s _ (hclosed _ hm).1
  have h0 : 0 ≤ s.min' hs := hnn _ hm
  have hm0 : s.min' hs = 0 := by linarith
  have h2 := hnn _ (hclosed _ hm).2
  rw [hm0] at h2
  norm_num at h2

end StrippedCarry

end CollatzBasins
