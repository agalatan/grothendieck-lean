import Chaos.GaussianHilbertCompat.HermitePolynomials

/-!
# Hermite values at the origin

At zero the three-term recurrence skips one degree. On the even subsequence
the normalized square decreases by the factor `(n + 1) / (n + 2)` at each step.

Agent-ID: codex-8dc2 · #1062
-/

open Chaos.GaussianHilbertCompat Polynomial

namespace Chaos.Core.Hermite

private lemma origin_step (n : ℕ) :
    hermiteEval (n + 2) 0 = -(((n + 1 : ℕ) : ℝ) * hermiteEval n 0) := by
  unfold hermiteEval
  rw [hermite_succ (n + 1), hermite_derivative, Polynomial.map_sub, Polynomial.map_mul,
    Polynomial.map_mul, Polynomial.map_natCast, map_X, eval_sub, eval_mul, eval_X, zero_mul,
    zero_sub, eval_mul, eval_natCast]

/-- Every odd Hermite polynomial vanishes at zero. -/
theorem odd_origin_eq (n : ℕ) (hn : Odd n) : hermiteEval n 0 = 0 := by
  obtain ⟨k, rfl⟩ := hn
  induction k with
  | zero => simp [hermiteEval, hermite_one]
  | succ k ih =>
    rw [show 2 * k.succ + 1 = 2 * k + 1 + 2 by omega, origin_step, ih, mul_zero, neg_zero]

/-- Every even Hermite polynomial is nonzero at zero. -/
theorem even_origin_ne (n : ℕ) (hn : Even n) : hermiteEval n 0 ≠ 0 := by
  obtain ⟨k, rfl⟩ := hn
  induction k with
  | zero => simp [hermiteEval]
  | succ k ih =>
    rw [show k.succ + k.succ = k + k + 2 by omega, origin_step]
    exact neg_ne_zero.mpr (mul_ne_zero (by positivity) ih)

/-- The largest normalized square at zero among positive even orders occurs at order two. -/
theorem even_origin_sq_le (n : ℕ) (hn : Even n) (hp : 0 < n) :
    hermiteEval n 0 ^ 2 ≤ 1 / 2 * (n.factorial : ℝ) := by
  obtain ⟨k, rfl⟩ := hn
  induction k with
  | zero => omega
  | succ k ih =>
    rw [show k.succ + k.succ = k + k + 2 by omega, origin_step, neg_sq, mul_pow,
      Nat.factorial_succ, Nat.factorial_succ, Nat.cast_mul, Nat.cast_mul]
    by_cases hk : k = 0
    · subst k
      norm_num [hermiteEval]
    refine (mul_le_mul_of_nonneg_left (ih (by omega)) (sq_nonneg _)).trans ?_
    rw [sq, mul_assoc, mul_left_comm _ (1 / 2 : ℝ), mul_left_comm _ (1 / 2 : ℝ)]
    exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right
      (Nat.cast_le.mpr (Nat.le_succ _)) (by positivity)) (by norm_num)

end Chaos.Core.Hermite
