import Chaos.Core.HermiteBoundary
import Chaos.Core.HermiteOddOrigin

/-! # Squared odd Hermites with reciprocal absolute weight

The two-step recurrence adds the Gaussian boundary term of a square.
The identity before integration holds even at zero with Lean's division convention.

Agent-ID: codex-8dc2 · #1062
-/

open Chaos.GaussianHilbertCompat MeasureTheory ProbabilityTheory Polynomial

namespace Chaos.Core.Hermite

/-- Gaussian second moment weighted by the reciprocal absolute coordinate. -/
noncomputable def oddMoment (n : ℕ) :=
  ∫ x : ℝ, hermiteEval n x ^ 2 / |x| ∂gaussianReal 0 1

private noncomputable def nextH (n : ℕ) := (hermite (n + 1)).map (Int.castRingHom ℝ)

private noncomputable def correction (n : ℕ) (x : ℝ) :=
  Real.sign x * (x * (nextH n ^ 2).eval x - (derivative (nextH n ^ 2)).eval x)

private lemma correction_integral (n : ℕ) :
    (∫ x, correction n x ∂gaussianReal 0 1) = √(2 / Real.pi) * hermiteEval (n + 1) 0 ^ 2 := by
  exact (boundary (nextH n ^ 2)).trans (congrArg (√(2 / Real.pi) * ·) (eval_pow 2))

private lemma correction_integrable (n : ℕ) (hn : Odd n) :
    Integrable (correction n) (gaussianReal 0 1) := by
  apply Integrable.of_integral_ne_zero
  rw [correction_integral]
  exact mul_ne_zero (by positivity) (pow_ne_zero _ (even_origin_ne _ hn.add_one))

private lemma integrand_step (n : ℕ) (x : ℝ) :
    hermiteEval (n + 2) x ^ 2 / |x| =
      ((n : ℝ) + 1) ^ 2 * (hermiteEval n x ^ 2 / |x|) + correction n x := by
  have hs : Real.sign x = x / |x| := by
    rcases lt_trichotomy x 0 with hx | rfl | hx
    · rw [Real.sign_of_neg hx, abs_of_neg hx, div_neg, div_self hx.ne]
    · simp
    · rw [Real.sign_of_pos hx, abs_of_pos hx, div_self hx.ne']
  have h : hermiteEval (n + 2) x = x * (nextH n).eval x - (derivative (nextH n)).eval x := by
    unfold hermiteEval nextH
    rw [hermite_succ (n + 1), Polynomial.map_sub, Polynomial.map_mul, map_X, derivative_map,
      eval_sub, eval_mul, eval_X]
  have hd : (derivative (nextH n)).eval x = ((n : ℝ) + 1) * hermiteEval n x := by
    unfold nextH hermiteEval
    rw [derivative_map, hermite_derivative, Polynomial.map_mul, Polynomial.map_natCast,
      eval_mul, eval_natCast, Nat.cast_add, Nat.cast_one]
  simp only [h, correction, hs, sq (nextH n), derivative_mul, eval_add, eval_mul, hd]
  ring

private lemma integrand_one (x : ℝ) : hermiteEval 1 x ^ 2 / |x| = |x| := by
  rw [show hermiteEval 1 x = x by simp [hermiteEval], ← sq_abs x, sq, mul_self_div_self]

/-- The first weighted moment is the ordinary absolute Gaussian moment. -/
theorem oddMoment_one : oddMoment 1 = √(2 / Real.pi) := by
  simpa only [oddMoment, integrand_one] using abs_normal

/-- The reciprocal weight is integrable against the square of every odd Hermite. -/
theorem integrable_oddMoment (n : ℕ) (hn : Odd n) :
    Integrable (fun x : ℝ ↦ hermiteEval n x ^ 2 / |x|) (gaussianReal 0 1) := by
  induction n using Nat.twoStepInduction with
  | zero => simp at hn
  | one =>
    apply Integrable.of_integral_ne_zero
    exact oddMoment_one.trans_ne (by positivity)
  | more n ih _ =>
    have hn' : Odd n := by rw [Nat.odd_iff] at hn ⊢; omega
    simp_rw [integrand_step n]
    exact ((ih hn').const_mul _).add (correction_integrable n hn')

/-- The two-step recurrence for the weighted moments of odd Hermites. -/
theorem oddMoment_step (n : ℕ) (hn : Odd n) :
    oddMoment (n + 2) = ((n : ℝ) + 1) ^ 2 * oddMoment n +
      √(2 / Real.pi) * hermiteEval (n + 1) 0 ^ 2 := by
  unfold oddMoment
  simp_rw [integrand_step n]
  rw [integral_add ((integrable_oddMoment n hn).const_mul _) (correction_integrable n hn),
    integral_const_mul, correction_integral]

end Chaos.Core.Hermite
