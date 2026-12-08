import Chaos.Core.HermiteRecurrence
import Chaos.Core.HermiteTilt
import Chaos.Core.HermiteTwo
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# The maximum first absolute moment of a normalized Hermite polynomial

For orders at least three, dilate the Gaussian by the square root of 9/14.
The three-term recurrence shows that the normalized second moment after this
dilation decreases in the order. The exact degree-two value is strictly larger.

Agent-ID: codex-8dc2 · #1062
-/

open Chaos.GaussianHilbertCompat MeasureTheory ProbabilityTheory

namespace Chaos.Core.Hermite

/-- After division by the factorial, the dilated squared norm decreases in the order. -/
theorem square_step {r : ℝ} (hl : 1 / 2 ≤ r ^ 2) (hu : r ^ 2 ≤ 1) (n : ℕ) :
    square r (n+1) ≤ ((n : ℝ)+1) * square r n := by
  induction n with
  | zero => simpa [square_one, square_zero] using hu
  | succ n ih =>
    rw [square_succ]
    push_cast
    have hn : 0 ≤ square r (n+1) := integral_nonneg fun _ ↦ sq_nonneg _
    have hc : 0 ≤ ((n : ℝ)+1) * (2*r^2-1) :=
      mul_nonneg (by positivity) (by linarith only [hl])
    linarith only [mul_le_mul_of_nonneg_left ih hc, mul_le_mul_of_nonneg_right hu hn]

/-- Propagate any bound on the factorial-normalized square from an initial order. -/
lemma square_bound {r C : ℝ} (hr : r ^ 2 = 9/14) {k n : ℕ} (hn : k ≤ n)
    (hk : square r k ≤ C * (k.factorial : ℝ)) : square r n ≤ C * (n.factorial : ℝ) := by
  induction n, hn using Nat.le_induction with
  | base => exact hk
  | succ n _ ih =>
    refine (square_step (r := r) (by rw [hr]; norm_num) (by rw [hr]; norm_num) n).trans ?_
    rw [Nat.factorial_succ, Nat.cast_mul, Nat.cast_add, Nat.cast_one, mul_left_comm]
    exact mul_le_mul_of_nonneg_left ih (by positivity)

private lemma square_from_three {r : ℝ} (hr : r ^ 2 = 9/14) {n : ℕ} (hn : 3 ≤ n) :
    square r n ≤ 2133 / 5488 * (n.factorial : ℝ) := by
  apply square_bound hr hn
  rw [square_succ r 1, square_succ r 0, square_one, square_zero, hr]
  norm_num [Nat.factorial]

private lemma threshold : 9 / (2 * √14) * (2133 / 5488) < 4 / (Real.pi * Real.exp 1) := by
  have hr : (3.741 : ℝ) < √14 := by
    exact (Real.lt_sqrt (by norm_num)).mpr (by norm_num)
  have he : Real.exp 1 < 2.72 := by linarith only [Real.exp_one_lt_d9]
  have hp : Real.pi * Real.exp 1 < 3.142 * 2.72 :=
    mul_lt_mul (by linarith only [Real.pi_lt_d4]) he.le (Real.exp_pos _) (by norm_num)
  rw [div_mul_eq_mul_div, div_lt_div_iff₀ (by positivity) (by positivity)]
  linarith only [hp, hr]

/-- Uniform squared norm bound from order three, with no exponential in the constant. -/
theorem abs_sq_le_of_three_le {n : ℕ} (hn : 3 ≤ n) :
    (∫ x : ℝ, |hermiteEval n x| ∂gaussianReal 0 1) ^ 2 ≤
      19197 / (10976 * √14) * (n.factorial : ℝ) := by
  let r := √(9/14 : ℝ)
  have hr : r ^ 2 = 9/14 := Real.sq_sqrt (by norm_num)
  refine (tilt r hr (by unfold r; positivity) n).trans ?_
  refine (mul_le_mul_of_nonneg_left (square_from_three hr hn) (by positivity)).trans_eq ?_
  ring

/-- Every order from three onwards lies strictly below the degree-two value. -/
theorem abs_lt_of_three_le {n : ℕ} (hn : 3 ≤ n) :
    (∫ x : ℝ, |hermiteEval n x| ∂gaussianReal 0 1) <
      2 / √(Real.pi * Real.exp 1) * √(n.factorial : ℝ) := by
  have hf : 0 < (n.factorial : ℝ) := by positivity
  apply lt_of_pow_lt_pow_left₀ 2 (by positivity)
  rw [mul_pow, div_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt hf.le]
  refine (abs_sq_le_of_three_le hn).trans_lt ?_
  rw [show (2 : ℝ) ^ 2 = 4 by norm_num]
  exact mul_lt_mul_of_pos_right (by convert threshold using 1; ring) hf

/-- Sharp one-dimensional comparison, including the equality case. -/
theorem abs_le_of_two_le {n : ℕ} (hn : 2 ≤ n) :
    (∫ x : ℝ, |hermiteEval n x| ∂gaussianReal 0 1) ≤
      2 / √(Real.pi * Real.exp 1) * √(n.factorial : ℝ) := by
  rcases hn.eq_or_lt with h | h
  · subst n
    rw [abs_two, div_mul_eq_mul_div]
    norm_num [Nat.factorial]
  exact (abs_lt_of_three_le h).le

/-- The optimal univariate constant lies below the Gaussian comparison constant. -/
theorem constant_lt : 2 / √(Real.pi * Real.exp 1) < √(2 / Real.pi) := by
  apply lt_of_pow_lt_pow_left₀ 2 (by positivity)
  rw [div_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt (by positivity),
    div_lt_div_iff₀ (by positivity) (by positivity)]
  linarith only [mul_lt_mul_of_pos_left Real.exp_one_gt_two Real.pi_pos]

end Chaos.Core.Hermite
