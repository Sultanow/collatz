import CollatzBasins.FixedCarry
import CollatzBasins.RawContraction

/-!
# The path bridge

The step from the 2-adic matching sums of `FixedCarry` to the iterated raw Hellinger transfer of
`RawContraction`, the first half of the proof of Proposition 6.5 of Farrior–Sultanow,
*Carry-Potential Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a
Critical 3-Adic Self-Similar Measure*.

* `SRel s x y`: the stripped relation `y = 3^q x + τ 3^{min(q,0)}` for the lattice state
  `s = (q, τ)`, in `ℤ_[2]` and multiplied by `3^{max(-q,0)}`, so that only natural powers of `3`
  occur: `3^{max(-q,0)} y = 3^{max(q,0)} x + τ`;
* `srel_parity`: the bits `a` of `x` and `b` of `y` satisfy `a + τ - b ≡ 0 mod 2`;
* `srel_step`: one step of `T` on both points leads to the state `next s a b` of the transfer
  (`T x`, `T y` satisfy the relation of that state), from the integer form `two_mul_next` of the
  lattice update;
* `st i s x y`: the state after `i` joint steps;
* `kernel_eval`: at a state `s ≠ (0,0)` the raw transfer `E + λ D` has the two successors
  `next s a (pb s a)`, `a = 0, 1`, with the Hellinger weights `√(π(a) π(pb s a))`, where `pb s a`
  is the bit of `y` forced by `a` and the parity of `τ`;
* `bridge`: for every finite family of pairs in the relation of `s` whose `x`-codes of length `m`
  are distinct and whose paths avoid `(0,0)` for `m` steps,
  `Σ √(π_m(x) π_m(y)) G(st m s x y) ≤ (E + λ D)^m G (s)` for every `G ≥ 0`;
* `kernel_iterate`: block bounds `(E + λ D)^K G ≤ ρ G` and `(E + λ D)^r G ≤ 4^{θ r / K} G` give
  `(E + λ D)^m G ≤ 4^θ ρ^{⌊m/K⌋} G` for every `m`.
-/

namespace CollatzBasins

namespace PathBridge

open Finset Hellinger MassPotential StrippedCarry RawContraction

/-! ### The stripped relation in `ℤ_[2]` -/

/-- The stripped relation `y = 3^q x + τ 3^{min(q,0)}` of the state `s = (q, τ)`, multiplied by
`3^{max(-q,0)}`. -/
def SRel (s : State) (x y : ℤ_[2]) : Prop :=
  (3 : ℤ_[2]) ^ (-s.1).toNat * y = 3 ^ s.1.toNat * x + (s.2 : ℤ_[2])

theorem two_dvd_three_pow_sub_one (n : ℕ) : (2 : ℤ) ∣ 3 ^ n - 1 := by
  obtain ⟨k, hk⟩ := (show Odd (3 : ℤ) from ⟨1, by norm_num⟩).pow (n := n)
  exact ⟨k, by rw [hk]; ring⟩

/-- **Parity.** In the relation of `(q, τ)`, the bits satisfy `a + τ - b ≡ 0 mod 2`. -/
theorem srel_parity {s : State} {x y : ℤ_[2]} (h : SRel s x y) :
    Even ((pbit x : ℤ) + s.2 - pbit y) := by
  have hx := half_spec x
  have hy := half_spec y
  have hD : (2 : ℤ_[2]) ∣ (((3 : ℤ) ^ (-s.1).toNat * (pbit y : ℤ) - 3 ^ s.1.toNat * (pbit x : ℤ)
      - s.2 : ℤ) : ℤ_[2]) := by
    refine ⟨3 ^ s.1.toNat * half x - 3 ^ (-s.1).toNat * half y, ?_⟩
    push_cast
    unfold SRel at h
    linear_combination h + (3 : ℤ_[2]) ^ s.1.toNat * hx - (3 : ℤ_[2]) ^ (-s.1).toNat * hy
  rw [two_dvd_intCast] at hD
  rw [even_iff_two_dvd]
  have e : (pbit x : ℤ) + s.2 - pbit y = -((3 : ℤ) ^ (-s.1).toNat * (pbit y : ℤ) -
      3 ^ s.1.toNat * (pbit x : ℤ) - s.2) + (3 ^ (-s.1).toNat - 1) * (pbit y : ℤ) -
      (3 ^ s.1.toNat - 1) * (pbit x : ℤ) := by ring
  rw [e]
  exact dvd_sub (dvd_add (dvd_neg.mpr hD) ((two_dvd_three_pow_sub_one _).mul_right _))
    ((two_dvd_three_pow_sub_one _).mul_right _)

/-- The lattice update `t' = tNext` in integer form:
`2 τ' 3^{max(-q,0)} = a 3^{max(-q,0) + max(q',0) + a} + τ 3^{max(-q',0) + b}
  - b 3^{max(-q,0) + max(-q',0) + b}` with `q' = q + b - a`. -/
theorem two_mul_next (s : State) (a b : ℕ) (h : Even ((a : ℤ) + s.2 - b)) :
    2 * (next s a b).2 * 3 ^ (-s.1).toNat =
      a * 3 ^ ((-s.1).toNat + (qNext s.1 a b).toNat + a) +
        s.2 * 3 ^ ((-qNext s.1 a b).toNat + b) -
        b * 3 ^ ((-s.1).toNat + (-qNext s.1 a b).toNat + b) := by
  have hr := tr_next s a b h
  have hq : (next s a b).1 = qNext s.1 a b := rfl
  unfold tr tNext at hr
  rw [hq] at hr
  have h3 : (3 : ℝ) ≠ 0 := by norm_num
  have z1 : (3 : ℝ) ^ (s.1 + (b : ℤ)) * 3 ^ (-s.1).toNat * 3 ^ (-qNext s.1 a b).toNat =
      3 ^ ((-s.1).toNat + (qNext s.1 a b).toNat + a) := by
    rw [← zpow_natCast (3 : ℝ) (-s.1).toNat, ← zpow_natCast (3 : ℝ) (-qNext s.1 a b).toNat,
      ← zpow_natCast (3 : ℝ) ((-s.1).toNat + (qNext s.1 a b).toNat + a), ← zpow_add₀ h3,
      ← zpow_add₀ h3]
    congr 1
    push_cast
    rw [Int.toNat_eq_max, Int.toNat_eq_max, Int.toNat_eq_max]
    unfold qNext
    omega
  have z2 : (3 : ℝ) ^ (min s.1 0) * 3 ^ (-s.1).toNat = 1 := by
    rw [← zpow_natCast, ← zpow_add₀ h3]
    have e : min s.1 0 + ((-s.1).toNat : ℤ) = 0 := by rw [Int.toNat_eq_max]; omega
    rw [e, zpow_zero]
  have z3 : (3 : ℝ) ^ (min (qNext s.1 a b) 0) * 3 ^ (-qNext s.1 a b).toNat = 1 := by
    rw [← zpow_natCast, ← zpow_add₀ h3]
    have e : min (qNext s.1 a b) 0 + ((-qNext s.1 a b).toNat : ℤ) = 0 := by
      rw [Int.toNat_eq_max]; omega
    rw [e, zpow_zero]
  refine Int.cast_injective (α := ℝ) ?_
  push_cast
  linear_combination (2 * (3 : ℝ) ^ (-s.1).toNat * 3 ^ (-qNext s.1 a b).toNat) * hr -
    (2 * ((next s a b).2 : ℝ) * 3 ^ (-s.1).toNat) * z3 + (a : ℝ) * z1 +
    ((3 : ℝ) ^ b * (s.2 : ℝ) * 3 ^ (-qNext s.1 a b).toNat) * z2

/-- **One step.** If `x, y` are in the relation of `s`, then `T x, T y` are in the relation of the
next state of the transfer. -/
theorem srel_step {s : State} {x y : ℤ_[2]} (h : SRel s x y) :
    SRel (next s (pbit x) (pbit y)) (T x) (T y) := by
  have hI := congrArg (Int.cast : ℤ → ℤ_[2]) (two_mul_next s (pbit x) (pbit y) (srel_parity h))
  push_cast at hI
  have hTx := T_spec x
  have hTy := T_spec y
  have hq : (next s (pbit x) (pbit y)).1 = qNext s.1 (pbit x) (pbit y) := rfl
  unfold SRel at h ⊢
  rw [hq]
  have he : (-qNext s.1 (pbit x) (pbit y)).toNat + pbit y + s.1.toNat =
      (-s.1).toNat + (qNext s.1 (pbit x) (pbit y)).toNat + pbit x := by
    zify
    rw [Int.toNat_eq_max, Int.toNat_eq_max, Int.toNat_eq_max, Int.toNat_eq_max]
    unfold qNext
    omega
  have e : (3 : ℤ_[2]) ^ ((-qNext s.1 (pbit x) (pbit y)).toNat + pbit y + s.1.toNat) =
      3 ^ ((-s.1).toNat + (qNext s.1 (pbit x) (pbit y)).toNat + pbit x) := by rw [he]
  apply mul_left_cancel₀ (mul_ne_zero prime_two.ne_zero
    (pow_ne_zero (-s.1).toNat isUnit_three.ne_zero))
  linear_combination (3 : ℤ_[2]) ^ (-s.1).toNat * 3 ^ (-qNext s.1 (pbit x) (pbit y)).toNat * hTy -
    (3 : ℤ_[2]) ^ (-s.1).toNat * 3 ^ (qNext s.1 (pbit x) (pbit y)).toNat * hTx - hI +
    (3 : ℤ_[2]) ^ ((-qNext s.1 (pbit x) (pbit y)).toNat + pbit y) * h + x * e

/-! ### Paths -/

/-- The state after `i` joint steps of `T` on `x` and `y`, starting at `s`. -/
noncomputable def st : ℕ → State → ℤ_[2] → ℤ_[2] → State
  | 0, s, _, _ => s
  | i + 1, s, x, y => st i (next s (pbit x) (pbit y)) (T x) (T y)

theorem st_zero (s : State) (x y : ℤ_[2]) : st 0 s x y = s := rfl

theorem st_succ (i : ℕ) (s : State) (x y : ℤ_[2]) :
    st (i + 1) s x y = st i (next s (pbit x) (pbit y)) (T x) (T y) := rfl

/-- Along the path, the iterates are in the relation of the current state. -/
theorem srel_st (i : ℕ) : ∀ (s : State) (x y : ℤ_[2]), SRel s x y →
    SRel (st i s x y) (T^[i] x) (T^[i] y) := by
  induction i with
  | zero => intro s x y h; exact h
  | succ i ih =>
    intro s x y h
    rw [st_succ, Function.iterate_succ_apply, Function.iterate_succ_apply]
    exact ih _ _ _ (srel_step h)

/-! ### The raw transfer at a state -/

/-- The bit of `y` forced by the bit `a` of `x` and the parity of `τ`. -/
def pb (s : State) (a : ℕ) : ℕ := if Even s.2 then a else 1 - a

theorem pb_spec {s : State} {a b : ℕ} (ha : a ≤ 1) (hb : b ≤ 1)
    (h : Even ((a : ℤ) + s.2 - b)) : b = pb s a := by
  unfold pb
  rw [Int.even_iff] at h
  split_ifs with he
  · rw [Int.even_iff] at he; omega
  · rw [Int.not_even_iff_odd, Int.odd_iff] at he; omega

/-- The Hellinger weight `√(π(a) π(pb s a))` of the bit pair `(a, pb s a)`. -/
noncomputable def wt (s : State) (a : ℕ) : ℝ := Real.sqrt (bitMass a * bitMass (pb s a))

theorem wt_nonneg (s : State) (a : ℕ) : 0 ≤ wt s a := Real.sqrt_nonneg _

theorem sqrt_mass_zero_one : Real.sqrt (bitMass 0 * bitMass 1) = RawContraction.lam / 2 := by
  have e : RawContraction.lam = Hellinger.lam := rfl
  rw [e, Hellinger.lam_eq]
  ring

/-- **The raw transfer at a state `≠ (0,0)`**: two successors with the Hellinger weights. -/
theorem kernel_eval (s : State) (hs : s ≠ (0, 0)) (f : State → ℝ) :
    kapply (Ek + RawContraction.lam • Dk) f s =
      (if next s 0 (pb s 0) = (0, 0) then 0 else wt s 0 * f (next s 0 (pb s 0))) +
        (if next s 1 (pb s 1) = (0, 0) then 0 else wt s 1 * f (next s 1 (pb s 1))) := by
  rw [kapply_T]
  by_cases hev : Even s.2
  · have hE : Ek s = entry (next s 0 0) (1 / 4) + entry (next s 1 1) (3 / 4) := by
      unfold Ek
      split_ifs with hc
      · exfalso; tauto
      · rfl
    have hD : Dk s = 0 := by simp [Dk, hev]
    have p0 : pb s 0 = 0 := by simp [pb, hev]
    have p1 : pb s 1 = 1 := by simp [pb, hev]
    have w0 : wt s 0 = 1 / 4 := by
      rw [wt, p0, Real.sqrt_mul_self (bitMass_pos 0).le]; unfold bitMass; norm_num
    have w1 : wt s 1 = 3 / 4 := by
      rw [wt, p1, Real.sqrt_mul_self (bitMass_pos 1).le]; unfold bitMass; norm_num
    rw [kapply_two hE, kapply_zero hD, p0, p1, w0, w1, mul_zero, add_zero]
  · have hE : Ek s = 0 := by simp [Ek, hev]
    have hD : Dk s = entry (next s 0 1) (1 / 2) + entry (next s 1 0) (1 / 2) := by
      unfold Dk
      split_ifs with hc
      · exfalso; tauto
      · rfl
    have p0 : pb s 0 = 1 := by simp [pb, hev]
    have p1 : pb s 1 = 0 := by simp [pb, hev]
    have w0 : wt s 0 = RawContraction.lam / 2 := by rw [wt, p0, sqrt_mass_zero_one]
    have w1 : wt s 1 = RawContraction.lam / 2 := by rw [wt, p1, mul_comm, sqrt_mass_zero_one]
    rw [kapply_zero hE, kapply_two hD, p0, p1, w0, w1, zero_add]
    split_ifs <;> ring

/-! ### The bridge -/

/-- **Path bridge.** For a finite family of pairs `(x_p, y_p)` in the relation of `s`, with
distinct `x`-codes of length `m` and paths that avoid `(0,0)` for `m` steps, and every `G ≥ 0`:
`Σ_p √(π_m(x_p) π_m(y_p)) G(st m s x_p y_p) ≤ (E + λ D)^m G (s)`. -/
theorem bridge {ι : Type*} (G : State → ℝ) (hG : ∀ s, 0 ≤ G s) (m : ℕ) :
    ∀ (S : Finset ι) (x y : ι → ℤ_[2]) (s : State),
      (∀ p ∈ S, SRel s (x p) (y p)) →
      (∀ p ∈ S, ∀ q ∈ S, 2 ^ m ∣ x p - x q → p = q) →
      (∀ p ∈ S, ∀ i ≤ m, st i s (x p) (y p) ≠ (0, 0)) →
      ∑ p ∈ S, Real.sqrt (piN m (x p) * piN m (y p)) * G (st m s (x p) (y p)) ≤
        it (Ek + RawContraction.lam • Dk) m G s := by
  induction m with
  | zero =>
    intro S x y s _ hx _
    have hcard : S.card ≤ 1 := Finset.card_le_one.mpr fun p hp q hq => hx p hp q hq (by simp)
    simp only [piN, prod_range_zero, mul_one, Real.sqrt_one, one_mul, st_zero, it_zero,
      sum_const, nsmul_eq_mul]
    calc (S.card : ℝ) * G s ≤ 1 * G s :=
          mul_le_mul_of_nonneg_right (by exact_mod_cast hcard) (hG s)
      _ = G s := one_mul _
  | succ m ih =>
    intro S x y s hrel hx hk
    rcases S.eq_empty_or_nonempty with hS | ⟨p₀, hp₀⟩
    · rw [hS, sum_empty]
      exact it_nonneg T_nonneg hG (m + 1) s
    have hs : s ≠ (0, 0) := hk p₀ hp₀ 0 (Nat.zero_le _)
    rw [it_succ, kernel_eval s hs]
    have key : ∀ a : ℕ, a ≤ 1 →
        ∑ p ∈ S with pbit (x p) = a,
          Real.sqrt (piN (m + 1) (x p) * piN (m + 1) (y p)) * G (st (m + 1) s (x p) (y p)) ≤
        (if next s a (pb s a) = (0, 0) then 0 else
          wt s a * it (Ek + RawContraction.lam • Dk) m G (next s a (pb s a))) := by
      intro a ha
      have hb : ∀ p ∈ S.filter (fun p => pbit (x p) = a), pbit (y p) = pb s a := by
        intro p hp
        rw [mem_filter] at hp
        have h1 := srel_parity (hrel p hp.1)
        rw [hp.2] at h1
        exact pb_spec ha (by rcases pbit_cases (y p) with h | h <;> omega) h1
      have hterm : ∀ p ∈ S.filter (fun p => pbit (x p) = a),
          Real.sqrt (piN (m + 1) (x p) * piN (m + 1) (y p)) * G (st (m + 1) s (x p) (y p)) =
            wt s a * (Real.sqrt (piN m (T (x p)) * piN m (T (y p))) *
              G (st m (next s a (pb s a)) (T (x p)) (T (y p)))) := by
        intro p hp
        have hxa := (mem_filter.mp hp).2
        have hyb := hb p hp
        rw [piN_succ, piN_succ, st_succ, hxa, hyb, wt,
          show bitMass a * piN m (T (x p)) * (bitMass (pb s a) * piN m (T (y p))) =
            (bitMass a * bitMass (pb s a)) * (piN m (T (x p)) * piN m (T (y p))) by ring,
          Real.sqrt_mul (mul_nonneg (bitMass_pos _).le (bitMass_pos _).le)]
        ring
      rw [sum_congr rfl hterm, ← mul_sum]
      rcases (S.filter fun p => pbit (x p) = a).eq_empty_or_nonempty with hS' | ⟨p₁, hp₁⟩
      · rw [hS', sum_empty, mul_zero]
        split_ifs
        · exact le_rfl
        · exact mul_nonneg (wt_nonneg _ _) (it_nonneg T_nonneg hG m _)
      have hne : next s a (pb s a) ≠ (0, 0) := by
        have h1 := hk p₁ (mem_filter.mp hp₁).1 1 (by omega)
        rwa [st_succ, st_zero, (mem_filter.mp hp₁).2, hb p₁ hp₁] at h1
      simp only [hne, ↓reduceIte]
      apply mul_le_mul_of_nonneg_left _ (wt_nonneg _ _)
      have h1 : ∀ p ∈ S.filter (fun p => pbit (x p) = a), SRel (next s a (pb s a)) (T (x p)) (T (y p)) := by
        intro p hp
        have h := srel_step (hrel p (mem_filter.mp hp).1)
        rwa [(mem_filter.mp hp).2, hb p hp] at h
      have h2 : ∀ p ∈ S.filter (fun p => pbit (x p) = a),
          ∀ q ∈ S.filter (fun p => pbit (x p) = a), 2 ^ m ∣ T (x p) - T (x q) → p = q := by
        intro p hp q hq hpq
        apply hx p (mem_filter.mp hp).1 q (mem_filter.mp hq).1
        have hb1 : 2 ^ 1 ∣ x p - x q := by
          rw [← bits_eq_iff]
          intro i hi
          have hi0 : i = 0 := by omega
          subst hi0
          simp only [Function.iterate_zero, id]
          rw [(mem_filter.mp hp).2, (mem_filter.mp hq).2]
        have hb2 := FixedCarry.dvd_of_iterate (n := m) hb1 (by simpa using hpq)
        rwa [add_comm] at hb2
      have h3 : ∀ p ∈ S.filter (fun p => pbit (x p) = a), ∀ i ≤ m,
          st i (next s a (pb s a)) (T (x p)) (T (y p)) ≠ (0, 0) := by
        intro p hp i hi
        have h := hk p (mem_filter.mp hp).1 (i + 1) (by omega)
        rwa [st_succ, (mem_filter.mp hp).2, hb p hp] at h
      exact ih (S.filter fun p => pbit (x p) = a) (fun p => T (x p)) (fun p => T (y p))
        (next s a (pb s a)) h1 h2 h3
    have hf : S.filter (fun p => ¬ pbit (x p) = 0) = S.filter (fun p => pbit (x p) = 1) :=
      filter_congr fun p _ => by rcases pbit_cases (x p) with h | h <;> simp [h]
    rw [← sum_filter_add_sum_filter_not S (fun p => pbit (x p) = 0), hf]
    exact add_le_add (key 0 (by norm_num)) (key 1 le_rfl)

/-! ### Iterating the block bound -/

theorem it_add {S : Type*} (P : S → S →₀ ℝ) (a b : ℕ) (f : S → ℝ) (x : S) :
    it P (a + b) f x = it P a (it P b f) x := by
  unfold it
  rw [Function.iterate_add_apply]

theorem it_smul {S : Type*} (P : S → S →₀ ℝ) (c : ℝ) (f : S → ℝ) (k : ℕ) (x : S) :
    it P k (fun y => c * f y) x = c * it P k f x := by
  have h := it_lin_const P c 0 f k x
  simp only [add_zero, zero_mul] at h
  exact h

/-- **Iterated blocks.** If `(E + λ D)^K G ≤ ρ G` and `(E + λ D)^r G ≤ 4^{θ r / K} G` for every
`r`, with `G > 0`, `K ≥ 1` and `θ ≥ 0`, then `(E + λ D)^m G ≤ 4^θ ρ^{⌊m/K⌋} G` for every `m`. -/
theorem kernel_iterate (K : ℕ) (hK : 1 ≤ K) {θ ρ : ℝ} (hθ : 0 ≤ θ) (G : State → ℝ)
    (hG : ∀ s, 0 < G s) (hblock : ∀ s, it (Ek + RawContraction.lam • Dk) K G s ≤ ρ * G s)
    (hstep : ∀ r s, it (Ek + RawContraction.lam • Dk) r G s ≤ (4 : ℝ) ^ (θ * r / K) * G s) :
    ∀ m s, it (Ek + RawContraction.lam • Dk) m G s ≤ (4 : ℝ) ^ θ * ρ ^ (m / K) * G s := by
  have hρ : 0 ≤ ρ := by
    have h1 := hblock (0, 0)
    have h2 := it_nonneg T_nonneg (fun s => (hG s).le) K (0, 0)
    by_contra hc
    push Not at hc
    nlinarith [hG (0, 0)]
  have hn : ∀ n r s, it (Ek + RawContraction.lam • Dk) (n * K + r) G s ≤
      ρ ^ n * ((4 : ℝ) ^ (θ * r / K) * G s) := by
    intro n r
    induction n with
    | zero => intro s; simpa using hstep r s
    | succ n ih =>
      intro s
      have e : (n + 1) * K + r = K + (n * K + r) := by ring
      rw [e, it_add]
      have h1 : it (Ek + RawContraction.lam • Dk) K (it (Ek + RawContraction.lam • Dk) (n * K + r) G) s ≤
          it (Ek + RawContraction.lam • Dk) K (fun y => (ρ ^ n * (4 : ℝ) ^ (θ * r / K)) * G y) s :=
        it_mono T_nonneg (fun y => by have := ih y; linarith) K s
      rw [it_smul] at h1
      have h2 := hblock s
      have hc : 0 ≤ ρ ^ n * (4 : ℝ) ^ (θ * r / K) := by positivity
      calc _ ≤ ρ ^ n * (4 : ℝ) ^ (θ * r / K) * it (Ek + RawContraction.lam • Dk) K G s := h1
        _ ≤ ρ ^ n * (4 : ℝ) ^ (θ * r / K) * (ρ * G s) := mul_le_mul_of_nonneg_left h2 hc
        _ = ρ ^ (n + 1) * ((4 : ℝ) ^ (θ * r / K) * G s) := by ring
  intro m s
  have hm : m = m / K * K + m % K := (Nat.div_add_mod' m K).symm
  have hle : (4 : ℝ) ^ (θ * ↑(m % K) / K) ≤ 4 ^ θ := by
    apply Real.rpow_le_rpow_of_exponent_le (by norm_num)
    have hK0 : (0 : ℝ) < K := by exact_mod_cast hK
    have hr : ((m % K : ℕ) : ℝ) ≤ K := by exact_mod_cast (Nat.mod_lt m (by omega)).le
    rw [div_le_iff₀ hK0]
    nlinarith
  calc it (Ek + RawContraction.lam • Dk) m G s
      = it (Ek + RawContraction.lam • Dk) (m / K * K + m % K) G s := by rw [← hm]
    _ ≤ ρ ^ (m / K) * ((4 : ℝ) ^ (θ * ↑(m % K) / K) * G s) := hn _ _ s
    _ ≤ ρ ^ (m / K) * ((4 : ℝ) ^ θ * G s) :=
        mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right hle (hG s).le) (pow_nonneg hρ _)
    _ = (4 : ℝ) ^ θ * ρ ^ (m / K) * G s := by ring

end PathBridge

end CollatzBasins
