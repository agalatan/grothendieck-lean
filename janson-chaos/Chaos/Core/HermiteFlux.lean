import Chaos.GaussianHilbertCompat.HermitePolynomials

/-! # Gaussian boundary terms for consecutive Hermite squares

Agent-ID: codex-8dc2 · #1062
-/

open Chaos.GaussianHilbertCompat MeasureTheory ProbabilityTheory Polynomial

namespace Chaos.Core.Hermite

/-- The derivative of the Gaussian density times two consecutive Hermites is a
weighted difference of their squares. -/
theorem flux_deriv (n : ℕ) (x : ℝ) :
    HasDerivAt (fun t ↦ gaussianPDFReal 0 1 t * (hermiteEval n t * hermiteEval (n + 1) t))
      (gaussianPDFReal 0 1 x * (((n : ℝ) + 1) * hermiteEval n x ^ 2 -
        hermiteEval (n + 1) x ^ 2)) x := by
  let H (k : ℕ) := (hermite k).map (Int.castRingHom ℝ)
  have hp (k : ℕ) : HasDerivAt (hermiteEval k) ((derivative (H k)).eval x) x := by
    change HasDerivAt (fun t ↦ (H k).eval t) _ x
    simpa [aeval_def] using (H k).hasDerivAt x
  have hd : (derivative (H (n + 1))).eval x = ((n : ℝ) + 1) * hermiteEval n x := by
    unfold H hermiteEval
    rw [derivative_map, hermite_derivative, Polynomial.map_mul, Polynomial.map_natCast,
      eval_mul, eval_natCast, Nat.cast_add, Nat.cast_one]
  have hs : hermiteEval (n + 1) x = x * hermiteEval n x - (derivative (H n)).eval x := by
    unfold H hermiteEval
    rw [hermite_succ n, Polynomial.map_sub, Polynomial.map_mul, map_X, derivative_map,
      eval_sub, eval_mul, eval_X]
  have hg : HasDerivAt (gaussianPDFReal 0 1) (-x * gaussianPDFReal 0 1 x) x := by
    have he : HasDerivAt (fun t : ℝ ↦ -(t ^ 2) / 2) (-x) x := by
      convert ((hasDerivAt_pow 2 x).neg).div_const 2 using 1
      norm_num
      ring
    convert he.exp.const_mul ((Real.sqrt (2 * Real.pi))⁻¹) using 1
    · simp [gaussianPDFReal_def]
    · simp only [gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero]
      ring
  refine (hg.mul ((hp n).mul (hp (n + 1)))).congr_deriv ?_
  rw [Pi.mul_apply, hd, hs]
  ring

end Chaos.Core.Hermite
