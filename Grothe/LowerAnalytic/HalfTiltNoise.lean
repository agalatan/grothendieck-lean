import Grothe.LowerAnalytic.HalfTiltAngular
import Grothe.LowerAnalytic.CapPolar
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals

/-!
# Integrating out the Gaussian noise in the angular formula

The real Gaussian integral splits at the threshold `|x| / r`. Below it the
maximum is constant, and above it the integrand is a Gaussian derivative.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set Filter
open scoped Topology

/-- Odd primitive of the unnormalized real Gaussian density. -/
noncomputable def primitive (x : ℝ) : ℝ := ∫ t : ℝ in (0 : ℝ)..x, exp (-t^2)

theorem primitive_deriv (x : ℝ) : HasDerivAt primitive (exp (-x^2)) x := by
  have hc : Continuous (fun t : ℝ ↦ exp (-t^2)) := by fun_prop
  exact intervalIntegral.integral_hasDerivAt_right (hc.intervalIntegrable 0 x)
    (hc.stronglyMeasurableAtFilter _ _) hc.continuousAt

theorem primitive_bound (x : ℝ) : |primitive x| ≤ √π := by
  have hi : Integrable (fun t : ℝ ↦ exp (-t^2)) := by
    simpa using integrable_exp_neg_mul_sq (by norm_num : (0 : ℝ) < 1)
  rw [← Real.norm_eq_abs, primitive]
  refine intervalIntegral.norm_integral_le_integral_norm_uIoc.trans ?_
  simp only [Real.norm_eq_abs, abs_of_pos (exp_pos _)]
  exact (setIntegral_le_integral hi (Eventually.of_forall fun _ ↦ (exp_pos _).le)).trans_eq
    (by simpa using integral_gaussian 1)

theorem primitive_neg (x : ℝ) : primitive (-x) = -primitive x := by
  have h := intervalIntegral.integral_comp_neg (fun t : ℝ ↦ exp (-t^2)) (a := 0) (b := x)
  simp only [neg_sq, neg_zero] at h
  rw [primitive, intervalIntegral.integral_symm, ← h]
  rfl

/-- The real part of a proper complex Gaussian has density exp(-x²)/√π. -/
private theorem integral_re (f : ℝ → ℝ) (hf : Measurable f) :
    (∫ z, f z.re ∂gaussC) = (√π)⁻¹ * ∫ x : ℝ, exp (-x^2)*f x := by
  rw [integral_gaussC_eq_volume (fun z ↦ f z.re) (hf.comp Complex.measurable_re),
    ← (Complex.volume_preserving_equiv_real_prod.symm).integral_comp
      Complex.measurableEquivRealProd.symm.measurableEmbedding]
  have prod := integral_prod_mul (μ := (volume : Measure ℝ)) (ν := (volume : Measure ℝ))
    (fun x : ℝ ↦ exp (-x^2)*f x) (fun y : ℝ ↦ exp (-y^2))
  beta_reduce at prod
  have hpoint (p : ℝ × ℝ) :
      π⁻¹ * exp (-Complex.normSq (Complex.measurableEquivRealProd.symm p)) *
        f (Complex.measurableEquivRealProd.symm p).re =
      π⁻¹ * ((exp (-p.1^2)*f p.1)*exp (-p.2^2)) := by
    change π⁻¹ * exp (-(p.1 * p.1 + p.2*p.2)) * f p.1 = _
    rw [neg_add, exp_add]; ring_nf
  simp_rw [hpoint]
  rw [integral_const_mul, Measure.volume_eq_prod, prod,
    show (∫ y : ℝ, exp (-y^2)) = √π by simpa using integral_gaussian 1]
  have hpi : 0 < √π := by positivity
  have hk : π⁻¹ * √π = (√π)⁻¹ := by
    field_simp
    nlinarith [Real.sq_sqrt Real.pi_pos.le]
  rw [← hk]
  ring

private theorem weighted_int : Integrable (fun t : ℝ ↦ t * exp (-t^2)) := by
  simpa using integrable_mul_exp_neg_mul_sq (by norm_num : (0 : ℝ) < 1)

private theorem tail (a : ℝ) :
    (∫ t in Ioi a, t * exp (-t^2)) = exp (-a^2) / 2 := by
  have ht : Tendsto (fun t : ℝ ↦ exp (-t^2)) atTop (𝓝 0) :=
    tendsto_exp_atBot.comp (tendsto_neg_atTop_atBot.comp (tendsto_pow_atTop two_ne_zero))
  have hd (t : ℝ) : HasDerivAt (fun s : ℝ ↦ -exp (-s^2)/2) (t * exp (-t^2)) t := by
    convert ((hasDerivAt_pow 2 t).neg.exp.neg.div_const (2 : ℝ)) using 1
    simp only [Pi.neg_apply]
    ring
  have h := integral_Ioi_of_hasDerivAt_of_tendsto' (a := a) (m := (0 : ℝ))
    (fun t _ ↦ hd t) weighted_int.integrableOn (by simpa using ht.neg.div_const 2)
  simpa only [zero_sub, neg_div, neg_neg] using h

private theorem real_max (x : ℝ) (hx : 0 ≤ x) {r : ℝ} (hr : 0 < r) :
    (∫ t : ℝ, exp (-t^2) * max x (r * |t|)) =
      r * exp (-(x/r)^2) + 2 * x * primitive (x/r) := by
  let F (t : ℝ) := exp (-t^2) * max x (r*t)
  have he : (∫ t : ℝ, exp (-t^2) * max x (r * |t|)) = 2 * ∫ t in Ioi (0 : ℝ), F t := by
    simpa only [F, sq_abs] using integral_comp_abs (f := F)
  have ha := div_nonneg hx hr.le
  have heq : EqOn F (fun t ↦ r * (t * exp (-t^2))) (Ioi (x/r)) := by
    intro t ht
    have hrt : x < t*r := (div_lt_iff₀ hr).mp ht
    dsimp only [F]
    rw [max_eq_right (by linarith : x ≤ r*t)]
    ring
  have hfi : IntegrableOn F (Ioi (x/r)) :=
    (weighted_int.const_mul r).integrableOn.congr_fun heq.symm measurableSet_Ioi
  have hc : Continuous F := by unfold F; fun_prop
  have hsmall : (∫ t in (0 : ℝ)..x/r, F t) = x * primitive (x/r) := by
    rw [primitive, ← intervalIntegral.integral_const_mul]
    apply intervalIntegral.integral_congr
    intro t ht
    rw [uIcc_of_le ha] at ht
    have ht' := (le_div_iff₀ hr).mp ht.2
    dsimp only [F]
    rw [max_eq_left (by linarith : r*t ≤ x), mul_comm]
  rw [he, ← intervalIntegral.integral_interval_add_Ioi' (hc.intervalIntegrable 0 (x/r)) hfi,
    hsmall, setIntegral_congr_fun measurableSet_Ioi heq, integral_const_mul, tail]
  ring

/-- Closed formula for the real projection of the circular Gaussian noise. -/
theorem noise_max (x : ℝ) {r : ℝ} (hr : 0 < r) :
    (∫ w : ℂ, max |x| (r * |w.re|) ∂gaussC) =
      (√π)⁻¹ * (r * exp (-(x/r)^2) + 2 * x * primitive (x/r)) := by
  rw [integral_re (fun t : ℝ ↦ max |x| (r * |t|)) (by fun_prop),
    real_max |x| (abs_nonneg _) hr]
  rcases le_total 0 x with hx | hx
  · rw [abs_of_nonneg hx]
  · rw [abs_of_nonpos hx, neg_div, neg_sq, primitive_neg]
    ring

end Grothe.LowerAnalytic.HalfTilt
