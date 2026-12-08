import Chaos.GaussianHilbertCompat.HermitePolynomials
import Mathlib.Basic.Real.Sign

/-!
# Signed Gaussian integration by parts

Integrating the derivative of a polynomial times the Gaussian density on each half-line
leaves twice its value at zero. This computes the pairing of a raised Hermite polynomial
with the sign of a standard normal.

Agent-ID: codex-8dc2 · #1062
-/

open Chaos.GaussianHilbertCompat MeasureTheory ProbabilityTheory Polynomial

namespace Chaos.Core.Hermite

private lemma sign_integral {f g : ℝ → ℝ} (hd : ∀ x, HasDerivAt f (g x) x)
    (hf : Integrable f) (hg : Integrable g) :
    (∫ x, Real.sign x * -g x) = 2 * f 0 := by
  have hleft := integral_Iic_of_hasDerivAt_of_tendsto' (a := 0) (fun x _ ↦ hd x)
    hg.integrableOn (tendsto_zero_of_hasDerivAt_of_integrableOn_Iic (a := 0)
      (fun x _ ↦ hd x) hg.integrableOn hf.integrableOn)
  have hright := integral_Ioi_of_hasDerivAt_of_tendsto' (a := 0) (fun x _ ↦ hd x)
    hg.integrableOn (tendsto_zero_of_hasDerivAt_of_integrableOn_Ioi (a := 0)
      (fun x _ ↦ hd x) hg.integrableOn hf.integrableOn)
  have he (x : ℝ) : Real.sign x * -g x =
      (Set.Iio 0).indicator g x - (Set.Ioi 0).indicator g x := by
    rcases lt_trichotomy x 0 with hx | rfl | hx
    · simp [Real.sign_of_neg hx, Set.indicator, hx, hx.not_gt]
    · simp [Set.indicator]
    · simp [Real.sign_of_pos hx, Set.indicator, hx, hx.not_gt]
  simp_rw [he]
  rw [integral_sub (hg.indicator measurableSet_Iio) (hg.indicator measurableSet_Ioi),
    integral_indicator measurableSet_Iio, integral_indicator measurableSet_Ioi,
    ← integral_Iic_eq_integral_Iio, hleft, hright]
  ring

private lemma integrable_weighted (p : Polynomial ℝ) :
    Integrable (fun x ↦ gaussianPDFReal 0 1 x * p.eval x) := by
  have h := integrable_poly_eval_gaussianReal p
  rw [gaussianReal_of_var_ne_zero 0 one_ne_zero,
    integrable_withDensity_iff (measurable_gaussianPDF 0 1)
      (Filter.Eventually.of_forall fun x ↦ gaussianPDF_lt_top (μ := 0) (v := 1) (x := x))] at h
  simpa only [toReal_gaussianPDF, mul_comm] using h

/-- Pair the Gaussian raising operator with the sign function. -/
theorem boundary (p : Polynomial ℝ) :
    (∫ x : ℝ, Real.sign x * (x * p.eval x - (derivative p).eval x) ∂gaussianReal 0 1) =
      √(2 / Real.pi) * p.eval 0 := by
  have hd (x : ℝ) : HasDerivAt (fun t ↦ gaussianPDFReal 0 1 t * p.eval t)
      (gaussianPDFReal 0 1 x * (derivative p - X * p).eval x) x := by
    have hp : HasDerivAt (fun t ↦ p.eval t) ((derivative p).eval x) x := by
      simpa [aeval_def] using p.hasDerivAt x
    simp only [gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero, eval_sub, eval_mul, eval_X]
    refine (((((hasDerivAt_pow 2 x).neg).div_const 2).exp.const_mul
      (Real.sqrt (2 * Real.pi))⁻¹).mul hp).congr_deriv ?_
    norm_num
    ring
  have h0 : 2 * gaussianPDFReal 0 1 0 = √(2 / Real.pi) := by
    simp [gaussianPDFReal_def, Real.sqrt_div (by norm_num : (0 : ℝ) ≤ 2),
      Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 2)]
    field_simp
    exact (Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)).symm
  rw [integral_gaussianReal_eq_integral_smul one_ne_zero, ← h0, mul_assoc]
  refine Eq.trans ?_ (sign_integral hd (integrable_weighted p) (integrable_weighted _))
  apply integral_congr_ae
  filter_upwards with x
  simp only [smul_eq_mul, eval_sub, eval_mul, eval_X]
  ring

/-- The first absolute moment of a standard normal. -/
theorem abs_normal : (∫ x : ℝ, |x| ∂gaussianReal 0 1) = √(2 / Real.pi) := by
  have hs (x : ℝ) : Real.sign x * x = |x| := by
    rcases lt_trichotomy x 0 with hx | rfl | hx
    · simp [Real.sign_of_neg hx, abs_of_neg hx]
    · simp
    · simp [Real.sign_of_pos hx, abs_of_pos hx]
  simpa [hs] using boundary 1

end Chaos.Core.Hermite
