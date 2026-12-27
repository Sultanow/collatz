import CollatzBasins.BitSums
import Mathlib.Algebra.Order.Archimedean.Basic

/-!
# The uniform small-ball bound (Lemma 6.2, block L2)

Second building block of the block drift (Lemma 6.2) in Farrior–Sultanow, *Carry-Potential
Contraction and Superpolynomial Convergence of Primitive Fourier Energy for a Critical 3-Adic
Self-Similar Measure*: the mass of `Y_K` in a small ball is small, uniformly in the centre and in
all large `K`,

  `∀ ε > 0, ∃ d > 0, ∃ K₀, ∀ K ≥ K₀, ∀ s, P(|Y_K - s| ≤ d) ≤ ε`   (`uniform_small_ball`).

The paper derives this from the non-atomic limit law of `Y`; here it is proved directly for the
finite sums of `BitSums`, without limits. Let `α` be the supremum of the masses that persist at
every scale and for arbitrarily large `K`. If `α > 0`, take a centre with mass close to `α` at a
very small scale. The first-bit identity `smallBall_succ` writes this mass as an average of the
masses at `s/2` and at `T s = 3(s-1)/2`, both below `α + η` (`ball_child`), so both stay close to
`α`. The map `T` moves points away from its fixed point `3` by the factor `3/2` (`ball_chain`);
after one halving if `|s - 3| < 1`, a fixed number of steps carries the centre below `0`, where
there is no mass (`smallBall_neg`), or beyond the tail bound (`smallBall_tail`) (`ball_escape`).
-/

namespace CollatzBasins

namespace SmallBall

open BitSums

/-- One step down: if every ball of radius at most `d₀` at level `K` has mass below `α + η`,
both children of a ball with mass at least `α - δ` at level `K + 1` keep mass at least `α - 7δ`. -/
theorem ball_child {α η δ d₀ s d : ℝ} {K : ℕ}
    (H : ∀ s' d', d' ≤ d₀ → smallBall K s' d' < α + η) (hηδ : η ≤ δ)
    (hd : 0 ≤ d) (hd₀ : 3 * d / 2 ≤ d₀) (hm : α - δ ≤ smallBall (K + 1) s d) :
    α - 7 * δ ≤ smallBall K (s / 2) (d / 2) ∧
      α - 7 * δ ≤ smallBall K (3 * (s - 1) / 2) (3 * d / 2) := by
  rw [smallBall_succ] at hm
  have hA := H (s / 2) (d / 2) (by linarith)
  have hB := H (3 * (s - 1) / 2) (3 * d / 2) hd₀
  constructor <;> linarith

/-- `n` steps of `T s = 3(s-1)/2`: `T^n s = 3 + (3/2)^n (s - 3)`, with the radius growing by
`(3/2)^n` and the deficit by at most `7^n`. -/
theorem ball_chain {α η d₀ : ℝ} {K₁ : ℕ}
    (H : ∀ K, K₁ ≤ K → ∀ s' d', d' ≤ d₀ → smallBall K s' d' < α + η) (hη : 0 ≤ η) :
    ∀ (n K : ℕ) (s d δ : ℝ), K₁ ≤ K → 0 ≤ d → d * (3 / 2) ^ n ≤ d₀ → η ≤ δ →
      α - δ ≤ smallBall (K + n) s d →
      α - 7 ^ n * δ ≤ smallBall K (3 + (3 / 2) ^ n * (s - 3)) (d * (3 / 2) ^ n)
  | 0, K, s, d, δ, _, _, _, _, hm => by
    have e1 : (3 : ℝ) + (3 / 2) ^ 0 * (s - 3) = s := by ring
    have e2 : d * (3 / 2 : ℝ) ^ 0 = d := by ring
    rw [e1, e2, pow_zero, one_mul]
    exact hm
  | n + 1, K, s, d, δ, hK, hd, hd₀, hηδ, hm => by
    have hp : (1 : ℝ) ≤ (3 / 2) ^ n := one_le_pow₀ (by norm_num)
    have hscale : 3 * d / 2 * (3 / 2) ^ n ≤ d₀ := by
      have : d * (3 / 2) ^ (n + 1) = 3 * d / 2 * (3 / 2) ^ n := by ring
      linarith
    have hstep : 3 * d / 2 ≤ d₀ := by nlinarith
    have hm' : α - δ ≤ smallBall ((K + n) + 1) s d := hm
    have hc := (ball_child (H (K + n) (by omega)) hηδ hd hstep hm').2
    have hδ : 0 ≤ δ := hη.trans hηδ
    have ih := ball_chain H hη n K (3 * (s - 1) / 2) (3 * d / 2) (7 * δ) hK (by positivity)
      hscale (by linarith) hc
    have e1 : (3 : ℝ) + (3 / 2) ^ (n + 1) * (s - 3) = 3 + (3 / 2) ^ n * (3 * (s - 1) / 2 - 3) := by
      ring
    have e2 : d * (3 / 2 : ℝ) ^ (n + 1) = 3 * d / 2 * (3 / 2) ^ n := by ring
    have e3 : (7 : ℝ) ^ (n + 1) * δ = 7 ^ n * (7 * δ) := by ring
    rw [e1, e2, e3]
    exact ih

/-- After `m` steps away from `3`, with `(3/2)^m` beyond `4` and beyond the tail radius
`(100/α)²`, the ball of radius at most `1/2` has mass below `α/2`. -/
theorem ball_escape {α u d : ℝ} {m K : ℕ} (hα : 0 < α) (hu : 1 ≤ |u - 3|)
    (hm : max 4 ((100 / α) ^ 2) < (3 / 2) ^ m) (hd1 : d ≤ 1 / 2) :
    smallBall K (3 + (3 / 2) ^ m * (u - 3)) d < α / 2 := by
  set q : ℝ := (3 / 2) ^ m with hq
  have h4 : 4 < q := lt_of_le_of_lt (le_max_left _ _) hm
  have hR : (100 / α) ^ 2 < q := lt_of_le_of_lt (le_max_right _ _) hm
  rcases le_abs'.mp hu with h | h
  · -- `u ≤ 2`: the ball lies left of `0`
    rw [smallBall_neg K (by nlinarith)]
    linarith
  · -- `u ≥ 4`: the ball lies beyond the tail radius
    have hR0 : 0 < (100 / α) ^ 2 := by positivity
    have ht := smallBall_tail K hR0 (s := 3 + q * (u - 3)) (d := d) (by nlinarith)
    have hs : Real.sqrt ((100 / α) ^ 2) = 100 / α := Real.sqrt_sq (by positivity)
    rw [hs] at ht
    have : 25 / (100 / α) = α / 4 := by field_simp; ring
    linarith

/-- **Uniform small-ball bound.** For every `ε > 0` there are a radius `d > 0` and a level `K₀`
such that `P(|Y_K - s| ≤ d) ≤ ε` for all `K ≥ K₀` and all centres `s`. -/
theorem uniform_small_ball {ε : ℝ} (hε : 0 < ε) :
    ∃ d > 0, ∃ K₀ : ℕ, ∀ K ≥ K₀, ∀ s, smallBall K s d ≤ ε := by
  by_contra hcon
  push Not at hcon
  let S : Set ℝ := {a | ∀ d > 0, ∀ K₀ : ℕ, ∃ K ≥ K₀, ∃ s, a ≤ smallBall K s d}
  have hεS : ε ∈ S := fun d hd K₀ => by
    obtain ⟨K, hK, s, hs⟩ := hcon d hd K₀
    exact ⟨K, hK, s, hs.le⟩
  have hbdd : BddAbove S := ⟨1, fun a ha => by
    obtain ⟨K, -, s, hs⟩ := ha 1 one_pos 0
    exact hs.trans (smallBall_le_one K s 1)⟩
  set α := sSup S with hαdef
  have hεα : ε ≤ α := le_csSup hbdd hεS
  have hα : 0 < α := lt_of_lt_of_le hε hεα
  -- the number of steps and the deficit
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (max 4 ((100 / α) ^ 2)) (by norm_num : (1 : ℝ) < 3 / 2)
  set η : ℝ := α / (2 * 7 ^ (n + 1)) with hηdef
  have hη : 0 < η := by positivity
  have h7η : (7 : ℝ) ^ (n + 1) * η = α / 2 := by
    rw [hηdef]; field_simp
  -- `α + η ∉ S`: a scale and a level where every mass is below `α + η`
  have hnot : α + η ∉ S := fun h => by
    have := le_csSup hbdd h
    linarith
  simp only [S, Set.mem_ofPred_eq, not_forall, not_exists, not_and, not_le] at hnot
  obtain ⟨d₀, hd₀, K₁, hK₁⟩ := hnot
  set d₁ := min d₀ (1 / 2) with hd₁def
  have hd₁ : 0 < d₁ := lt_min hd₀ (by norm_num)
  have hd₁h : d₁ ≤ 1 / 2 := min_le_right _ _
  have H : ∀ K, K₁ ≤ K → ∀ s' d', d' ≤ d₁ → smallBall K s' d' < α + η :=
    fun K hK s' d' hd' =>
      (smallBall_mono K s' (hd'.trans (min_le_left _ _))).trans_lt (hK₁ K hK s')
  -- `α - η ∈ S`: a centre with mass at least `α - η` at a tiny scale and a large level
  have hin : α - η ∈ S := by
    obtain ⟨a, haS, ha⟩ := exists_lt_of_lt_csSup ⟨ε, hεS⟩ (by linarith : α - η < sSup S)
    intro d hd K₀
    obtain ⟨K, hK, s, hs⟩ := haS d hd K₀
    exact ⟨K, hK, s, by linarith⟩
  set d : ℝ := d₁ * (2 / 3) ^ (n + 1) with hddef
  have hd : 0 < d := by positivity
  obtain ⟨K, hK, s, hs⟩ := hin d hd (K₁ + (n + 1))
  obtain ⟨K', rfl⟩ : ∃ K', K = K' + (n + 1) := ⟨K - (n + 1), by omega⟩
  have hK' : K₁ ≤ K' := by omega
  have hpow : (2 / 3 : ℝ) ^ n * (3 / 2) ^ n = 1 := by rw [← mul_pow]; norm_num
  by_cases hs3 : 1 ≤ |s - 3|
  · -- far from `3`: `n + 1` steps of `T`
    have hsc : d * (3 / 2) ^ (n + 1) = d₁ := by
      rw [hddef, mul_assoc, ← mul_pow]; norm_num
    have hc := ball_chain H hη.le (n + 1) K' s d η hK' hd.le hsc.le le_rfl hs
    rw [hsc, h7η] at hc
    have hm : max 4 ((100 / α) ^ 2) < (3 / 2) ^ (n + 1) := by
      have : (3 / 2 : ℝ) ^ n ≤ (3 / 2) ^ (n + 1) := by
        rw [pow_succ]; nlinarith [one_le_pow₀ (n := n) (by norm_num : (1 : ℝ) ≤ 3 / 2)]
      linarith
    have := ball_escape (K := K') hα hs3 hm hd₁h
    linarith
  · -- near `3`: one halving, then `n` steps of `T`
    push Not at hs3
    have hsc : d / 2 * (3 / 2) ^ n = d₁ / 3 := by
      calc d / 2 * (3 / 2) ^ n = d₁ / 3 * ((2 / 3) ^ n * (3 / 2) ^ n) := by
            rw [hddef]; ring
        _ = d₁ / 3 := by rw [hpow, mul_one]
    have hstep : 3 * d / 2 ≤ d₁ := by
      have : (2 / 3 : ℝ) ^ (n + 1) ≤ 2 / 3 := by
        rw [pow_succ]
        nlinarith [pow_le_one₀ (n := n) (by norm_num : (0 : ℝ) ≤ 2 / 3) (by norm_num),
          pow_nonneg (by norm_num : (0 : ℝ) ≤ 2 / 3) n]
      rw [hddef]; nlinarith
    have hs' : α - η ≤ smallBall ((K' + n) + 1) s d := hs
    have hh := (ball_child (H (K' + n) (by omega)) le_rfl hd.le hstep hs').1
    have hc := ball_chain H hη.le n K' (s / 2) (d / 2) (7 * η) hK' (by positivity)
      (by rw [hsc]; linarith) (by linarith) hh
    have e : (7 : ℝ) ^ n * (7 * η) = α / 2 := by rw [← h7η]; ring
    rw [hsc, e] at hc
    have hu : 1 ≤ |s / 2 - 3| := by
      have := (abs_lt.mp hs3).2
      exact le_abs.mpr (Or.inr (by linarith))
    have := ball_escape (K := K') (d := d₁ / 3) hα hu hn (by linarith)
    linarith

end SmallBall

end CollatzBasins
