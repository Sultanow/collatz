import CollatzBasins.OffsetSpacing
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Max
import Mathlib.Data.ZMod.Basic
import Mathlib.NumberTheory.ZetaValues

/-!
# The L² bound for families of words (tilted aggregation)

Formal counterpart of input (2) of Lemma 2.1 in Farrior–Sultanow, *Carry-Potential
Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a Critical
3-Adic Self-Similar Measure*, imported there from the companion preprint (Lemmas 4.1–4.3):
for every family `W` of words of length `k`,
`‖Σ_{w∈W} A_w 1_{I_w}‖₂^2 ≤ π^2 E_*[(1 + V_k^2) 1_W]`. The bound proved here is the sharper
`‖Σ_{w∈W} A_w 1_{I_w}‖₂^2 ≤ (π^2/2) E_*[(1 + V_k^2) 1_W]` (an improvement found by Farrior).

Words, `A_w = multiplier w`, `B_w = offset w` and `V_w = normOffset w` are those of
`CollatzBasins.OffsetSpacing`. The cylinder `I_w = B_w + 3^k ℤ₃` is the residue class of
`B_w = Γ_w / 2^{D_w}` modulo `3^k`, recorded here as `cylinder k w : ZMod (3^k)`. Each such
class has Haar measure `3^{-k}`, and cylinders of words of length `k` are equal or
disjoint, so `‖G_W‖₂^2 = 3^{-k} Σ_r (Σ_{cylinder k w = r} A_w)^2`; this is the left side of
`tilted_aggregation`. The tilted law is `P_*(a = j) = 3 · 4^{-j}`, so
`P_*(w) = Π 3 · 4^{-aᵢ} = 3^{-k} A_w^2` (`tiltedProb_eq`).

Formalized here:
* `card_cube_le`: `N` nonnegative reals at pairwise distance at least two satisfy
  `N^3 ≤ 2 Σ (1 + x^2)` (second half of Lemma 4.1), and the sharper
  `sum_sq_succ_le_spaced`: `Σ_{l=1}^{N} l^2 ≤ Σ (1 + x^2)`;
* `geometric_mult_pi`: `(Σ u_d N_d)^2 ≤ (π^2/2) Σ u_d^2 N_d^3` for `u_d = K 2^{-d}` with
  distinct indices `d ∈ ℕ` (Lemma 4.2; integer indices reduce to this by a shift), via the
  abstract `geometric_mult` and `hasSum_zeta_two`; its sharp form `geometric_mult_sq` keeps
  `Σ_{l=1}^{N_d} l^2` in place of `N_d^3`;
* `tilted_aggregation`: the bound with constant `π^2/2` for finite families (Lemma 4.3).

Not formalized: the identification of the left side with the `L²` norm for Haar measure on
`ℤ₃` described above, and the passage to infinite families by monotone convergence.
-/

namespace CollatzBasins

namespace TiltedAggregation

open Finset
open scoped Real

/-! ### Spaced offsets -/

/-- `Σ_{j<N} (1 + (2j)^2) ≥ N^3 / 2`. -/
theorem cube_le_two_mul_sum (N : ℕ) :
    (N : ℝ) ^ 3 ≤ 2 * ∑ j ∈ range N, (1 + (2 * (j : ℝ)) ^ 2) := by
  induction N with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ]
    push_cast
    nlinarith [sq_nonneg ((n : ℝ) - 1), (Nat.cast_nonneg n : (0 : ℝ) ≤ n)]

/-- Nonnegative reals at pairwise distance at least two: the `j`-th smallest is at least
`2j`, so `Σ (1 + x^2) ≥ Σ_{j<N} (1 + (2j)^2)`; the second part records that every number
lying at least two above all of them is at least `2N`. -/
theorem spaced_sum_aux (s : Finset ℝ) :
    (∀ x ∈ s, 0 ≤ x) → (∀ x ∈ s, ∀ y ∈ s, x ≠ y → 2 ≤ |x - y|) →
      (∑ j ∈ range s.card, (1 + (2 * (j : ℝ)) ^ 2) ≤ ∑ x ∈ s, (1 + x ^ 2)) ∧
      ∀ y : ℝ, 0 ≤ y → (∀ x ∈ s, x + 2 ≤ y) → 2 * (s.card : ℝ) ≤ y := by
  induction s using Finset.induction_on_max with
  | empty =>
    intro _ _
    exact ⟨by simp, fun y hy _ => by simpa using hy⟩
  | insert a s hlt ih =>
    intro hnn hsep
    have has : a ∉ s := fun h => lt_irrefl a (hlt a h)
    have hnn' : ∀ x ∈ s, 0 ≤ x := fun x hx => hnn x (mem_insert_of_mem hx)
    have hsep' : ∀ x ∈ s, ∀ y ∈ s, x ≠ y → 2 ≤ |x - y| :=
      fun x hx y hy hxy => hsep x (mem_insert_of_mem hx) y (mem_insert_of_mem hy) hxy
    obtain ⟨ih1, ih2⟩ := ih hnn' hsep'
    have ha0 : 0 ≤ a := hnn a (mem_insert_self a s)
    have hgap : ∀ x ∈ s, x + 2 ≤ a := by
      intro x hx
      have hxa := hlt x hx
      have h2 := hsep a (mem_insert_self a s) x (mem_insert_of_mem hx) (ne_of_gt hxa)
      rw [abs_of_pos (by linarith)] at h2
      linarith
    have hca : 2 * (s.card : ℝ) ≤ a := ih2 a ha0 hgap
    rw [card_insert_of_notMem has, sum_range_succ, sum_insert has]
    refine ⟨?_, ?_⟩
    · have hc0 : (0 : ℝ) ≤ 2 * (s.card : ℝ) := by positivity
      have : (2 * (s.card : ℝ)) ^ 2 ≤ a ^ 2 := by nlinarith
      linarith
    · intro y hy hall
      have hay := hall a (mem_insert_self a s)
      push_cast
      linarith

/-- **Counting bound** (second half of Lemma 4.1 of the companion preprint): `N` nonnegative
reals at pairwise distance at least two satisfy `N^3 ≤ 2 Σ (1 + x^2)`. -/
theorem card_cube_le (s : Finset ℝ) (hnn : ∀ x ∈ s, 0 ≤ x)
    (hsep : ∀ x ∈ s, ∀ y ∈ s, x ≠ y → 2 ≤ |x - y|) :
    (s.card : ℝ) ^ 3 ≤ 2 * ∑ x ∈ s, (1 + x ^ 2) := by
  have h1 := (spaced_sum_aux s hnn hsep).1
  have h2 := cube_le_two_mul_sum s.card
  linarith

/-! ### Geometric multiplicities -/

/-- Squared sum against dominated tails: if every tail sum beyond an index is at most the
amplitude at that index, then `(Σ u)^2 ≤ 3 Σ u^2`. -/
theorem sq_sum_le_three_mul (u : ℕ → ℝ) (hu : ∀ d, 0 ≤ u d)
    (htail : ∀ d (J : Finset ℕ), (∀ e ∈ J, d < e) → ∑ e ∈ J, u e ≤ u d) (J : Finset ℕ) :
    (∑ d ∈ J, u d) ^ 2 ≤ 3 * ∑ d ∈ J, u d ^ 2 := by
  induction J using Finset.strongInduction with
  | H J ih =>
    rcases J.eq_empty_or_nonempty with rfl | hne
    · simp
    · have ha : J.min' hne ∈ J := J.min'_mem hne
      have hlt : ∀ e ∈ J.erase (J.min' hne), J.min' hne < e := fun e he =>
        lt_of_le_of_ne (J.min'_le e (mem_of_mem_erase he)) (ne_of_mem_erase he).symm
      have h1 := ih _ (erase_ssubset ha)
      have h2 := htail _ _ hlt
      have h3 : 0 ≤ ∑ e ∈ J.erase (J.min' hne), u e := sum_nonneg fun e _ => hu e
      have h4 := hu (J.min' hne)
      rw [← insert_erase ha, sum_insert (notMem_erase _ J), sum_insert (notMem_erase _ J)]
      nlinarith

/-- Tails of `K 2^{-d}` are dominated. -/
theorem geometric_tail (K : ℝ) (hK : 0 ≤ K) (d : ℕ) (J : Finset ℕ) (hJ : ∀ e ∈ J, d < e) :
    ∑ e ∈ J, K * (1 / 2 : ℝ) ^ e ≤ K * (1 / 2 : ℝ) ^ d := by
  induction J using Finset.strongInduction generalizing d with
  | H J ih =>
    rcases J.eq_empty_or_nonempty with rfl | hne
    · simp only [sum_empty]; positivity
    · have ha : J.min' hne ∈ J := J.min'_mem hne
      have hlt : ∀ e ∈ J.erase (J.min' hne), J.min' hne < e := fun e he =>
        lt_of_le_of_ne (J.min'_le e (mem_of_mem_erase he)) (ne_of_mem_erase he).symm
      have h1 := ih _ (erase_ssubset ha) (J.min' hne) hlt
      have hda : d + 1 ≤ J.min' hne := hJ _ ha
      have h2 : (1 / 2 : ℝ) ^ J.min' hne ≤ (1 / 2 : ℝ) ^ (d + 1) :=
        pow_le_pow_of_le_one (by norm_num) (by norm_num) hda
      rw [← insert_erase ha, sum_insert (notMem_erase _ J)]
      rw [pow_succ] at h2
      nlinarith

/-- `Σ_{l<n} (l+1)^2 ≤ n^3`. -/
theorem sum_sq_succ_le_cube (n : ℕ) : ∑ l ∈ range n, ((l : ℝ) + 1) ^ 2 ≤ (n : ℝ) ^ 3 := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ]
    push_cast
    nlinarith [(Nat.cast_nonneg n : (0 : ℝ) ≤ n)]

/-- Counting a multiplicity in layers: `Σ_{l<L} [l < n] = n` for `n ≤ L`. -/
theorem sum_range_ite_lt {L n : ℕ} (h : n ≤ L) (f : ℕ → ℝ) :
    ∑ l ∈ range L, (if l < n then f l else 0) = ∑ l ∈ range n, f l := by
  rw [← sum_filter]
  congr 1
  ext l
  simp only [mem_filter, mem_range]
  omega

/-- **Geometric multiplicities**, sharp form: for amplitudes with dominated tails,
multiplicities `N d` and any bound `c` for the partial sums of `Σ 1/l^2`,
`(Σ u_d N_d)^2 ≤ 3c Σ_d u_d^2 Σ_{l=1}^{N_d} l^2`. -/
theorem geometric_mult_sq (u : ℕ → ℝ) (hu : ∀ d, 0 ≤ u d)
    (htail : ∀ d (J : Finset ℕ), (∀ e ∈ J, d < e) → ∑ e ∈ J, u e ≤ u d)
    (c : ℝ) (hc : ∀ L, ∑ l ∈ range L, 1 / ((l : ℝ) + 1) ^ 2 ≤ c)
    (J : Finset ℕ) (N : ℕ → ℕ) :
    (∑ d ∈ J, u d * N d) ^ 2 ≤
      3 * c * ∑ d ∈ J, u d ^ 2 * ∑ l ∈ range (N d), ((l : ℝ) + 1) ^ 2 := by
  set L := ∑ d ∈ J, N d with hL
  have hNL : ∀ d ∈ J, N d ≤ L := fun d hd => single_le_sum (fun _ _ => Nat.zero_le _) hd
  -- the layer sums `z l = Σ_{N d > l} u d`
  set z : ℕ → ℝ := fun l => ∑ d ∈ J, if l < N d then u d else 0 with hz
  have hlayer : ∑ d ∈ J, u d * N d = ∑ l ∈ range L, z l := by
    simp only [hz]
    rw [sum_comm]
    refine sum_congr rfl fun d hd => ?_
    rw [sum_range_ite_lt (hNL d hd) (fun _ => u d), sum_const, card_range, nsmul_eq_mul]
    ring
  -- weighted Cauchy-Schwarz
  have hcs : (∑ l ∈ range L, z l) ^ 2 ≤
      (∑ l ∈ range L, (1 / ((l : ℝ) + 1)) ^ 2) *
        ∑ l ∈ range L, (((l : ℝ) + 1) * z l) ^ 2 := by
    have := sum_mul_sq_le_sq_mul_sq (range L) (fun l => 1 / ((l : ℝ) + 1))
      (fun l => ((l : ℝ) + 1) * z l)
    convert this using 3 with l _
    field_simp
  -- each layer obeys the squared-sum bound
  have hlay : ∀ l, z l ^ 2 ≤ 3 * ∑ d ∈ J, if l < N d then u d ^ 2 else 0 := by
    intro l
    have := sq_sum_le_three_mul u hu htail (J.filter fun d => l < N d)
    simpa only [hz, sum_filter] using this
  have hc0 : 0 ≤ c := le_trans (by positivity) (hc 1)
  have hsq : ∑ l ∈ range L, (((l : ℝ) + 1) * z l) ^ 2 ≤
      3 * ∑ d ∈ J, u d ^ 2 * ∑ l ∈ range (N d), ((l : ℝ) + 1) ^ 2 := by
    calc ∑ l ∈ range L, (((l : ℝ) + 1) * z l) ^ 2
        ≤ ∑ l ∈ range L, ((l : ℝ) + 1) ^ 2 *
            (3 * ∑ d ∈ J, if l < N d then u d ^ 2 else 0) := by
          refine sum_le_sum fun l _ => ?_
          rw [mul_pow]
          exact mul_le_mul_of_nonneg_left (hlay l) (by positivity)
      _ = 3 * ∑ d ∈ J, u d ^ 2 *
            ∑ l ∈ range L, (if l < N d then ((l : ℝ) + 1) ^ 2 else 0) := by
          simp only [mul_sum]
          rw [sum_comm]
          refine sum_congr rfl fun d _ => sum_congr rfl fun l _ => ?_
          split_ifs <;> ring
      _ = 3 * ∑ d ∈ J, u d ^ 2 * ∑ l ∈ range (N d), ((l : ℝ) + 1) ^ 2 := by
          congr 1
          refine sum_congr rfl fun d hd => ?_
          rw [sum_range_ite_lt (hNL d hd) (fun l => ((l : ℝ) + 1) ^ 2)]
  have hw : ∑ l ∈ range L, (1 / ((l : ℝ) + 1)) ^ 2 ≤ c := by
    simpa only [div_pow, one_pow] using hc L
  have hnn : 0 ≤ ∑ l ∈ range L, (((l : ℝ) + 1) * z l) ^ 2 := sum_nonneg fun _ _ => sq_nonneg _
  rw [hlayer]
  calc (∑ l ∈ range L, z l) ^ 2
      ≤ (∑ l ∈ range L, (1 / ((l : ℝ) + 1)) ^ 2) *
          ∑ l ∈ range L, (((l : ℝ) + 1) * z l) ^ 2 := hcs
    _ ≤ c * ∑ l ∈ range L, (((l : ℝ) + 1) * z l) ^ 2 := mul_le_mul_of_nonneg_right hw hnn
    _ ≤ c * (3 * ∑ d ∈ J, u d ^ 2 * ∑ l ∈ range (N d), ((l : ℝ) + 1) ^ 2) :=
        mul_le_mul_of_nonneg_left hsq hc0
    _ = 3 * c * ∑ d ∈ J, u d ^ 2 * ∑ l ∈ range (N d), ((l : ℝ) + 1) ^ 2 := by ring

/-- **Geometric multiplicities**, abstract form (Lemma 4.2 of the companion preprint):
`(Σ u_d N_d)^2 ≤ 3c Σ u_d^2 N_d^3`. -/
theorem geometric_mult (u : ℕ → ℝ) (hu : ∀ d, 0 ≤ u d)
    (htail : ∀ d (J : Finset ℕ), (∀ e ∈ J, d < e) → ∑ e ∈ J, u e ≤ u d)
    (c : ℝ) (hc : ∀ L, ∑ l ∈ range L, 1 / ((l : ℝ) + 1) ^ 2 ≤ c)
    (J : Finset ℕ) (N : ℕ → ℕ) :
    (∑ d ∈ J, u d * N d) ^ 2 ≤ 3 * c * ∑ d ∈ J, u d ^ 2 * (N d : ℝ) ^ 3 := by
  have hc0 : 0 ≤ c := le_trans (by positivity) (hc 1)
  refine (geometric_mult_sq u hu htail c hc J N).trans ?_
  gcongr with d _
  exact sum_sq_succ_le_cube (N d)

/-- **Counting, sharp form**: for `N` nonnegative reals at pairwise distance at least two,
`Σ_{l=1}^{N} l^2 ≤ Σ (1 + x^2)`, because the `l`-th smallest is at least `2(l-1)`. -/
theorem sum_sq_succ_le_spaced (s : Finset ℝ) (hnn : ∀ x ∈ s, 0 ≤ x)
    (hsep : ∀ x ∈ s, ∀ y ∈ s, x ≠ y → 2 ≤ |x - y|) :
    ∑ l ∈ range s.card, ((l : ℝ) + 1) ^ 2 ≤ ∑ x ∈ s, (1 + x ^ 2) := by
  refine le_trans (sum_le_sum fun l _ => ?_) (spaced_sum_aux s hnn hsep).1
  rcases Nat.eq_zero_or_pos l with rfl | hl
  · norm_num
  · have : (1 : ℝ) ≤ l := by exact_mod_cast hl
    nlinarith

/-! ### Words, cylinders and the tilted law -/

open OffsetSpacing

/-- The residue of the offset `B_w = Γ_w / 2^{D_w}` modulo `3^k`. Two words of length `k`
have the same cylinder `B_w + 3^k ℤ₃` exactly when these residues agree. -/
def cylinder (k : ℕ) (w : List ℕ) : ZMod (3 ^ k) :=
  (numer w : ZMod (3 ^ k)) * ((2 : ZMod (3 ^ k)) ^ w.sum)⁻¹

theorem rat_cast_pow (q : ℚ) (n : ℕ) : ((q ^ n : ℚ) : ℝ) = (q : ℝ) ^ n :=
  map_pow (Rat.castHom ℝ) q n

/-- The tilted word probability `P_*(w) = Π 3 · 4^{-aᵢ}`. -/
noncomputable def tiltedProb (w : List ℕ) : ℝ := (w.map fun a => 3 * (1 / 4 : ℝ) ^ a).prod

/-- `P_*(w) = 3^{-k} A_w^2`. -/
theorem tiltedProb_eq (w : List ℕ) :
    tiltedProb w = (multiplier w : ℝ) ^ 2 / 3 ^ w.length := by
  induction w with
  | nil => simp [tiltedProb, multiplier]
  | cons a w ih =>
    have h4 : (1 / 4 : ℝ) ^ a = 1 / ((2 : ℝ) ^ a) ^ 2 := by
      rw [one_div_pow, sq, ← mul_pow]; norm_num
    simp only [tiltedProb, List.map_cons, List.prod_cons] at ih ⊢
    rw [ih, h4, multiplier, List.length_cons]
    simp only [Rat.cast_div, Rat.cast_mul, rat_cast_pow, Rat.cast_ofNat]
    field_simp
    ring

theorem isUnit_two_pow (k D : ℕ) : IsUnit ((2 : ZMod (3 ^ k)) ^ D) := by
  apply IsUnit.pow
  have h : Nat.Coprime 2 (3 ^ k) := Nat.Coprime.pow_right _ (by decide)
  simpa using (ZMod.isUnit_iff_coprime 2 (3 ^ k)).mpr h

/-- Equal cylinder and equal division total force `3^k ∣ Γ_w - Γ_v`. -/
theorem dvd_of_cylinder_eq {k : ℕ} {w v : List ℕ} (hsum : w.sum = v.sum)
    (h : cylinder k w = cylinder k v) : (3 : ℤ) ^ k ∣ (numer w : ℤ) - numer v := by
  unfold cylinder at h
  rw [hsum] at h
  have hu := isUnit_two_pow k v.sum
  have h' : (numer w : ZMod (3 ^ k)) = numer v := by
    have := congrArg (· * (2 : ZMod (3 ^ k)) ^ v.sum) h
    simpa only [mul_assoc, ZMod.inv_mul_of_unit _ hu, mul_one] using this
  have h'' : ((numer v : ℤ) : ZMod (3 ^ k)) = ((numer w : ℤ) : ZMod (3 ^ k)) := by
    exact_mod_cast h'.symm
  have := (ZMod.intCast_eq_intCast_iff_dvd_sub (numer v : ℤ) (numer w : ℤ) (3 ^ k)).mp h''
  exact_mod_cast this

/-- Offset spacing inside one cylinder class (Lemma 4.1 of the companion preprint, in the
form used here). -/
theorem spacing_of_cylinder_eq {k : ℕ} {w v : List ℕ} (pw : ∀ a ∈ w, 1 ≤ a)
    (pv : ∀ a ∈ v, 1 ≤ a) (hw : w.length = k) (hv : v.length = k) (hsum : w.sum = v.sum)
    (h : cylinder k w = cylinder k v) (hne : w ≠ v) :
    2 ≤ |(normOffset w : ℝ) - normOffset v| := by
  obtain ⟨m, hm⟩ := dvd_of_cylinder_eq hsum h
  have hcyl : ∃ (m : ℤ) (e : ℕ), offset w - offset v = (3 : ℚ) ^ w.length * m / 2 ^ e := by
    refine ⟨m, w.sum, ?_⟩
    rw [offset_eq, offset_eq, ← hsum, div_sub_div_same, hw]
    congr 1
    exact_mod_cast hm
  have hq := offset_spacing pw pv (hw.trans hv.symm) hsum hcyl hne
  have : ((|normOffset w - normOffset v| : ℚ) : ℝ) = |(normOffset w : ℝ) - normOffset v| := by
    push_cast; rfl
  rw [← this]
  exact_mod_cast hq

theorem normOffset_nonneg (w : List ℕ) : 0 ≤ normOffset w := by
  rw [normOffset_eq]; positivity

/-! ### The tilted aggregation bound -/

/-- **Tilted aggregation** (Lemma 4.3 of the companion preprint), with the constant left as
`3c` for any bound `c` on the partial sums of `Σ 1/l^2`. The left side is `‖G_W‖₂^2` for
`G_W = Σ_{w∈W} A_w 1_{I_w}`: the cylinders `I_w` are the residue classes `cylinder k w`
modulo `3^k`, each of Haar measure `3^{-k}`. The right side is `3c E_*[(1 + V_k^2) 1_W]`. -/
theorem tilted_aggregation_of_bound (c : ℝ)
    (hc : ∀ L, ∑ l ∈ range L, 1 / ((l : ℝ) + 1) ^ 2 ≤ c)
    (k : ℕ) (W : Finset (List ℕ)) (hlen : ∀ w ∈ W, w.length = k)
    (hpos : ∀ w ∈ W, ∀ a ∈ w, 1 ≤ a) :
    1 / (3 : ℝ) ^ k * ∑ r ∈ W.image (cylinder k),
        (∑ w ∈ W with cylinder k w = r, (multiplier w : ℝ)) ^ 2 ≤
      3 * c * ∑ w ∈ W, tiltedProb w * (1 + (normOffset w : ℝ) ^ 2) := by
  have hc0 : 0 ≤ c := le_trans (by positivity) (hc 1)
  set K : ℝ := (3 : ℝ) ^ k with hK
  have hK0 : 0 ≤ K := by positivity
  set u : ℕ → ℝ := fun d => K * (1 / 2 : ℝ) ^ d with hu
  have hu0 : ∀ d, 0 ≤ u d := fun d => by simp only [hu]; positivity
  have hmult : ∀ w ∈ W, (multiplier w : ℝ) = u w.sum := by
    intro w hw
    rw [multiplier_eq, hlen w hw]
    simp only [hu, hK, one_div_pow, mul_one_div, Rat.cast_div, rat_cast_pow, Rat.cast_ofNat]
  -- the bound inside one cylinder class
  have hclass : ∀ r, (∑ w ∈ W with cylinder k w = r, (multiplier w : ℝ)) ^ 2 ≤
      3 * c * ∑ w ∈ W with cylinder k w = r,
        (multiplier w : ℝ) ^ 2 * (1 + (normOffset w : ℝ) ^ 2) := by
    intro r
    set Wr := W.filter fun w => cylinder k w = r with hWr
    have hWrW : ∀ w ∈ Wr, w ∈ W := fun w hw => (mem_filter.1 hw).1
    have hWrr : ∀ w ∈ Wr, cylinder k w = r := fun w hw => (mem_filter.1 hw).2
    set J := Wr.image List.sum with hJ
    set N : ℕ → ℕ := fun d => (Wr.filter fun w => w.sum = d).card with hN
    -- (a) group by division total
    have hA : ∑ w ∈ Wr, (multiplier w : ℝ) = ∑ d ∈ J, u d * N d := by
      rw [sum_congr rfl fun w hw => hmult w (hWrW w hw), sum_comp]
      refine sum_congr rfl fun d _ => ?_
      rw [nsmul_eq_mul, mul_comm]
    -- (b) geometric multiplicities
    have hG := geometric_mult_sq u hu0
      (fun d J hJ => geometric_tail K hK0 d J hJ) c hc J N
    -- (c) counting inside one class and one total
    have hN3 : ∀ d ∈ J, ∑ l ∈ range (N d), ((l : ℝ) + 1) ^ 2 ≤
        ∑ w ∈ Wr with w.sum = d, (1 + (normOffset w : ℝ) ^ 2) := by
      intro d _
      set F := Wr.filter fun w => w.sum = d with hF
      have hinj : Set.InjOn (fun w => (normOffset w : ℝ)) F := by
        intro w hw v hv hwv
        by_contra hne
        have hwF := mem_filter.1 hw
        have hvF := mem_filter.1 hv
        have := spacing_of_cylinder_eq (hpos w (hWrW w hwF.1)) (hpos v (hWrW v hvF.1))
          (hlen w (hWrW w hwF.1)) (hlen v (hWrW v hvF.1)) (hwF.2.trans hvF.2.symm)
          ((hWrr w hwF.1).trans (hWrr v hvF.1).symm) hne
        simp only at hwv
        rw [hwv, sub_self, abs_zero] at this
        norm_num at this
      have hcard : (F.image fun w => (normOffset w : ℝ)).card = N d := card_image_of_injOn hinj
      have hcube := sum_sq_succ_le_spaced (F.image fun w => (normOffset w : ℝ))
        (by
          intro x hx
          obtain ⟨w, _, rfl⟩ := mem_image.1 hx
          exact_mod_cast normOffset_nonneg w)
        (by
          intro x hx y hy hxy
          obtain ⟨w, hw, rfl⟩ := mem_image.1 hx
          obtain ⟨v, hv, rfl⟩ := mem_image.1 hy
          have hne : w ≠ v := fun h => hxy (by rw [h])
          have hwF := mem_filter.1 hw
          have hvF := mem_filter.1 hv
          exact spacing_of_cylinder_eq (hpos w (hWrW w hwF.1)) (hpos v (hWrW v hvF.1))
            (hlen w (hWrW w hwF.1)) (hlen v (hWrW v hvF.1)) (hwF.2.trans hvF.2.symm)
            ((hWrr w hwF.1).trans (hWrr v hvF.1).symm) hne)
      rw [hcard, sum_image hinj] at hcube
      exact hcube
    -- (d) assemble
    have hfib : ∑ d ∈ J, u d ^ 2 * ∑ w ∈ Wr with w.sum = d, (1 + (normOffset w : ℝ) ^ 2) =
        ∑ w ∈ Wr, (multiplier w : ℝ) ^ 2 * (1 + (normOffset w : ℝ) ^ 2) := by
      rw [← sum_fiberwise_of_maps_to (s := Wr) (t := J) (g := List.sum)
        (fun w hw => mem_image_of_mem _ hw)]
      refine sum_congr rfl fun d _ => ?_
      rw [mul_sum]
      refine sum_congr rfl fun w hw => ?_
      rw [hmult w (hWrW w (mem_filter.1 hw).1), (mem_filter.1 hw).2]
    calc (∑ w ∈ Wr, (multiplier w : ℝ)) ^ 2
        = (∑ d ∈ J, u d * N d) ^ 2 := by rw [hA]
      _ ≤ 3 * c * ∑ d ∈ J, u d ^ 2 * ∑ l ∈ range (N d), ((l : ℝ) + 1) ^ 2 := hG
      _ ≤ 3 * c * ∑ d ∈ J, u d ^ 2 *
            ∑ w ∈ Wr with w.sum = d, (1 + (normOffset w : ℝ) ^ 2) := by
          gcongr with d hd
          exact hN3 d hd
      _ = 3 * c * ∑ w ∈ Wr, (multiplier w : ℝ) ^ 2 * (1 + (normOffset w : ℝ) ^ 2) := by
          rw [hfib]
  -- sum over the cylinder classes
  have htot : ∑ r ∈ W.image (cylinder k), ∑ w ∈ W with cylinder k w = r,
      (multiplier w : ℝ) ^ 2 * (1 + (normOffset w : ℝ) ^ 2) =
      ∑ w ∈ W, (multiplier w : ℝ) ^ 2 * (1 + (normOffset w : ℝ) ^ 2) :=
    sum_fiberwise_of_maps_to (fun w hw => mem_image_of_mem _ hw) _
  have hprob : ∑ w ∈ W, tiltedProb w * (1 + (normOffset w : ℝ) ^ 2) =
      1 / (3 : ℝ) ^ k * ∑ w ∈ W, (multiplier w : ℝ) ^ 2 * (1 + (normOffset w : ℝ) ^ 2) := by
    rw [mul_sum]
    refine sum_congr rfl fun w hw => ?_
    rw [tiltedProb_eq, hlen w hw]
    ring
  rw [hprob, ← htot, mul_sum, mul_sum, mul_sum]
  refine sum_le_sum fun r _ => ?_
  have := hclass r
  have h3 : (0 : ℝ) ≤ 1 / 3 ^ k := by positivity
  calc 1 / (3 : ℝ) ^ k * (∑ w ∈ W with cylinder k w = r, (multiplier w : ℝ)) ^ 2
      ≤ 1 / (3 : ℝ) ^ k * (3 * c * ∑ w ∈ W with cylinder k w = r,
          (multiplier w : ℝ) ^ 2 * (1 + (normOffset w : ℝ) ^ 2)) :=
        mul_le_mul_of_nonneg_left this h3
    _ = 3 * c * (1 / (3 : ℝ) ^ k * ∑ w ∈ W with cylinder k w = r,
          (multiplier w : ℝ) ^ 2 * (1 + (normOffset w : ℝ) ^ 2)) := by ring

/-! ### The constant `π^2` -/

/-- Partial sums of `Σ 1/l^2` are at most `π^2/6`. -/
theorem partial_basel_le (L : ℕ) : ∑ l ∈ range L, 1 / ((l : ℝ) + 1) ^ 2 ≤ π ^ 2 / 6 := by
  have h := sum_le_hasSum (range (L + 1)) (fun i _ => by positivity) hasSum_zeta_two
  rw [sum_range_succ'] at h
  simpa using h

/-- **Geometric multiplicities** (Lemma 4.2 of the companion preprint): for `K ≥ 0`,
amplitudes `u_d = K 2^{-d}` over distinct indices `d` and multiplicities `N_d`,
`(Σ u_d N_d)^2 ≤ (π^2/2) Σ u_d^2 N_d^3`. -/
theorem geometric_mult_pi (K : ℝ) (hK : 0 ≤ K) (J : Finset ℕ) (N : ℕ → ℕ) :
    (∑ d ∈ J, K * (1 / 2 : ℝ) ^ d * N d) ^ 2 ≤
      π ^ 2 / 2 * ∑ d ∈ J, (K * (1 / 2 : ℝ) ^ d) ^ 2 * (N d : ℝ) ^ 3 := by
  have h := geometric_mult (fun d => K * (1 / 2 : ℝ) ^ d) (fun d => by positivity)
    (fun d J hJ => geometric_tail K hK d J hJ) (π ^ 2 / 6) partial_basel_le J N
  calc _ ≤ 3 * (π ^ 2 / 6) * ∑ d ∈ J, (K * (1 / 2 : ℝ) ^ d) ^ 2 * (N d : ℝ) ^ 3 := h
    _ = _ := by ring

/-- **Tilted aggregation** (Lemma 4.3 of the companion preprint; Lemma 2.1(2) of the
carry-potential paper) for a finite family `W` of words of length `k`:
`‖G_W‖₂^2 ≤ (π^2/2) E_*[(1 + V_k^2) 1_W]`, with `‖G_W‖₂^2` written as the sum over cylinders
explained in the module docstring. -/
theorem tilted_aggregation (k : ℕ) (W : Finset (List ℕ)) (hlen : ∀ w ∈ W, w.length = k)
    (hpos : ∀ w ∈ W, ∀ a ∈ w, 1 ≤ a) :
    1 / (3 : ℝ) ^ k * ∑ r ∈ W.image (cylinder k),
        (∑ w ∈ W with cylinder k w = r, (multiplier w : ℝ)) ^ 2 ≤
      π ^ 2 / 2 * ∑ w ∈ W, tiltedProb w * (1 + (normOffset w : ℝ) ^ 2) := by
  have h := tilted_aggregation_of_bound (π ^ 2 / 6) partial_basel_le k W hlen hpos
  calc _ ≤ 3 * (π ^ 2 / 6) * ∑ w ∈ W, tiltedProb w * (1 + (normOffset w : ℝ) ^ 2) := h
    _ = _ := by ring

end TiltedAggregation

end CollatzBasins
