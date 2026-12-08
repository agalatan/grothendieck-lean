import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Tactic.Linarith

/-!
# Fixed-point exponential for the Gaussian quadrature

Start at the linear approximation to `exp (−t / 2^64)` on a grid with
denominator `2^128`. Each squaring doubles the accumulated error at most
and loses at most one grid unit to rounding. Arguments beyond 40 may be
dropped within the same absolute tolerance.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real

private def squareLoop : ℕ → ℕ → ℕ
  | 0, x => x
  | n + 1, x => squareLoop n ((x * x) >>> 128)

/-- Numerator of the approximation to `exp (−p/q)` with denominator `2^128`. -/
def expNum (p q : ℕ) : ℕ :=
  if 40 * q ≤ p then 0 else squareLoop 64 (2^128 - 2^64 * p / q)

private noncomputable def value (x : ℕ) : ℝ := (x : ℝ) / 2^128

private theorem floor_bounds (p q : ℕ) (hq : 0 < q) :
    ((p / q : ℕ) : ℝ) ≤ (p : ℝ) / q ∧ (p : ℝ) / q ≤ ((p / q : ℕ) : ℝ) + 1 := by
  have hq' : 0 < (q : ℝ) := by exact_mod_cast hq
  rw [le_div_iff₀ hq', div_le_iff₀ hq', mul_comm _ (q : ℝ)]
  constructor
  · exact_mod_cast Nat.mul_div_le p q
  · rw [mul_comm]
    exact_mod_cast (Nat.lt_mul_div_succ p hq).le

private theorem square_round (x : ℕ) :
    value x ^ 2 - 1 / 2^128 ≤ value ((x*x) >>> 128) ∧
      value ((x*x) >>> 128) ≤ value x ^ 2 := by
  have h := floor_bounds (x*x) (2^128) (by positivity)
  rw [Nat.shiftRight_eq_div_pow]
  unfold value
  push_cast at h
  constructor <;> linarith only [h.1, h.2]

private theorem loop_error (n x : ℕ) (hx : value x ≤ 1) (y : ℝ) (hy : 0 ≤ y) (hy' : y ≤ 1) :
    |value (squareLoop n x) - y ^ (2^n)| + 1 / 2^128 ≤
      2^n * (|value x - y| + 1 / 2^128) := by
  induction n generalizing x y with
  | zero => simp [squareLoop]
  | succ n ih =>
    have hx0 : 0 ≤ value x := by unfold value; positivity
    obtain ⟨hl, hu⟩ := square_round x
    have he : |value x ^ 2 - y ^ 2| ≤ 2 * |value x - y| := by
      rw [sq_sub_sq, abs_mul, abs_of_nonneg (add_nonneg hx0 hy)]
      exact mul_le_mul_of_nonneg_right (by linarith) (abs_nonneg _)
    have hstep : |value ((x*x) >>> 128) - y^2| ≤ 2 * |value x - y| + 1 / 2^128 := by
      rw [abs_le] at he ⊢
      constructor <;> linarith
    have h := ih _ (hu.trans (pow_le_one₀ hx0 hx)) (y^2) (sq_nonneg _) (pow_le_one₀ hy hy')
    rw [squareLoop, pow_succ' (2 : ℕ) n, pow_mul, pow_succ (2 : ℝ) n, mul_assoc]
    refine h.trans (mul_le_mul_of_nonneg_left ?_ (by positivity))
    linarith only [hstep]

private theorem linear_exp {s : ℝ} (hs : 0 ≤ s) :
    1 - s ≤ exp (-s) ∧ exp (-s) ≤ 1 - s + s^2 := by
  refine ⟨by linarith [Real.add_one_le_exp (-s)], ?_⟩
  rw [exp_neg, inv_eq_one_div]
  refine (one_div_le_one_div_of_le (by positivity) (Real.add_one_le_exp s)).trans ?_
  rw [div_le_iff₀ (by positivity : 0 < s + 1)]
  linarith [pow_nonneg hs 3]

private theorem start_error (p q : ℕ) (hq : 0 < q) (ht : (p : ℝ)/q ≤ 40) :
    value (2^128 - 2^64 * p / q) ≤ 1 ∧
    |value (2^128 - 2^64 * p / q) - exp (-((p : ℝ)/q / 2^64))| ≤ 1601 / 2^128 := by
  obtain ⟨hl, hu⟩ := floor_bounds (2^64 * p) q hq
  push_cast at hl hu
  rw [mul_div_assoc] at hl hu
  have hm : (2^64 * p / q : ℕ) ≤ 2^128 := by
    have : ((2^64 * p / q : ℕ) : ℝ) ≤ 2^128 := by linarith
    exact_mod_cast this
  have hs : 0 ≤ (p : ℝ)/q / 2^64 := by positivity
  have hsq : ((p : ℝ)/q / 2^64)^2 ≤ (40 / 2^64 : ℝ)^2 :=
    pow_le_pow_left₀ hs (by gcongr) _
  obtain ⟨he, he'⟩ := linear_exp hs
  unfold value
  rw [Nat.cast_sub hm, Nat.cast_pow, Nat.cast_ofNat, abs_le]
  have hn : (0 : ℝ) ≤ ((2^64 * p / q : ℕ) : ℝ) := by positivity
  refine ⟨by linarith only [hn], ?_, ?_⟩ <;> linarith only [hl, hu, he, he', hsq]

private theorem exp_cutoff : exp (-40 : ℝ) ≤ 1 / 10^16 := by
  rw [exp_neg, inv_eq_one_div, show (40 : ℝ) = (40 : ℕ) * (1 : ℝ) by norm_num,
    exp_nat_mul]
  exact one_div_le_one_div_of_le (by norm_num)
    (le_trans (by norm_num) (pow_le_pow_left₀ (by norm_num) Real.exp_one_gt_d9.le 40))

/-- Uniform absolute error of the integer exponential, including the cutoff. -/
theorem expNum_error (p q : ℕ) (hq : 0 < q) :
    |(expNum p q : ℝ) / 2^128 - Real.exp (-((p : ℝ)/q))| ≤ 1 / 10^16 := by
  have hq' : 0 < (q : ℝ) := by exact_mod_cast hq
  unfold expNum
  split
  next h =>
    rw [Nat.cast_zero, zero_div, zero_sub, abs_neg, abs_of_pos (exp_pos _)]
    refine (exp_le_exp.mpr (neg_le_neg ?_)).trans exp_cutoff
    rw [le_div_iff₀ hq']
    exact_mod_cast h
  next h =>
    have ht : (p : ℝ)/q ≤ 40 := (div_le_iff₀ hq').mpr (by exact_mod_cast (lt_of_not_ge h).le)
    obtain ⟨hx, he⟩ := start_error p q hq ht
    have hloop := loop_error 64 _ hx _ (exp_pos (-((p : ℝ)/q / 2^64))).le
      (exp_le_one_iff.mpr (by simp only [neg_nonpos]; positivity))
    rw [← exp_nat_mul, show ((2^64 : ℕ) : ℝ) * -((p : ℝ)/q / 2^64) = -((p : ℝ)/q) by
      push_cast; ring] at hloop
    change |value _ - _| ≤ _
    linarith only [hloop, he]

end Grothe.LowerAnalytic.HalfTilt
