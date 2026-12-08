import Chaos.GaussianHilbertCompat.HermitePolynomials

/-!
# Absolute first moment of the second Hermite polynomial

The polynomial `He₂(x) = x² - 1` is centered. Its absolute moment is twice the integral
of its negative part, which reduces to the endpoint values of `x φ(x)` for the
standard Gaussian density `φ`.
-/

open Chaos.GaussianHilbertCompat MeasureTheory ProbabilityTheory
open scoped NNReal

namespace Chaos.Core.Hermite

private lemma eval_two (x : ℝ) : hermiteEval 2 x = x ^ 2 - 1 := by
  rw [hermiteEval, show Polynomial.hermite 2 = _ from Polynomial.hermite_succ 1,
    Polynomial.hermite_one]
  simp [sq]

private lemma negative_part_two :
    (∫ x : ℝ, (Set.Ioc (-1) 1).indicator (fun t ↦ -hermiteEval 2 t) x ∂(gaussianReal 0 1)) =
      2 * gaussianPDFReal 0 1 1 := by
  have hd (x : ℝ) : HasDerivAt (fun t ↦ t * gaussianPDFReal 0 1 t)
      (gaussianPDFReal 0 1 x * -hermiteEval 2 x) x := by
    simp only [gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero, eval_two]
    refine ((hasDerivAt_id' x).mul ((((hasDerivAt_pow 2 x).neg).div_const 2).exp.const_mul
      (Real.sqrt (2 * Real.pi))⁻¹)).congr_deriv ?_
    norm_num
    ring
  have hc : Continuous (fun x ↦ gaussianPDFReal 0 1 x * -hermiteEval 2 x) := by
    simp only [gaussianPDFReal_def, eval_two]
    fun_prop
  rw [integral_gaussianReal_eq_integral_smul (by norm_num : (1 : ℝ≥0) ≠ 0)]
  simp_rw [smul_eq_mul, ← Set.indicator_mul_right]
  rw [integral_indicator measurableSet_Ioc, ← intervalIntegral.integral_of_le (by norm_num),
    intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ ↦ hd x) (hc.intervalIntegrable _ _)]
  simp [gaussianPDFReal_def, two_mul]

/-- Exact absolute first moment of the probabilists' second Hermite polynomial. -/
theorem abs_two : (∫ x : ℝ, |hermiteEval 2 x| ∂(gaussianReal 0 1)) =
    2 * √2 / √(Real.pi * Real.exp 1) := by
  have h0 : (∫ x : ℝ, hermiteEval 2 x ∂(gaussianReal 0 1)) = 0 := by
    simpa [hermiteEval] using hermiteEval_inner_gaussianReal 2 0
  have hi : Integrable (hermiteEval 2) (gaussianReal 0 1) :=
    integrable_poly_eval_gaussianReal ((Polynomial.hermite 2).map (Int.castRingHom ℝ))
  have hn : Integrable (fun x ↦ -hermiteEval 2 x) (gaussianReal 0 1) := hi.neg
  have hsign (x : ℝ) : |hermiteEval 2 x| = hermiteEval 2 x +
      2 * (Set.Ioc (-1) 1).indicator (fun t ↦ -hermiteEval 2 t) x := by
    by_cases hx : x ∈ Set.Ioc (-1 : ℝ) 1
    · rw [Set.indicator_of_mem hx, abs_of_nonpos (by
        rw [eval_two]
        nlinarith [hx.1, hx.2])]
      ring
    · rw [Set.indicator_of_notMem hx, mul_zero, add_zero, abs_of_nonneg]
      rw [eval_two]
      simp only [Set.mem_Ioc, not_and_or, not_lt, not_le] at hx
      rcases hx with hx | hx <;> nlinarith
  simp_rw [hsign]
  rw [integral_add hi ((hn.indicator measurableSet_Ioc).const_mul 2), h0, zero_add,
    integral_const_mul, negative_part_two]
  simp only [gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero, one_pow, neg_div,
    Real.exp_neg, Real.exp_half, Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 2),
    Real.sqrt_mul Real.pi_pos.le]
  field_simp
  nlinarith [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]

end Chaos.Core.Hermite
