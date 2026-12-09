import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.Tactic.Ring

/-!
# A Gaussian integration by parts for the visible cubic

If `P(x) = x(A + b x²)`, the Gaussian antiderivative of `−2 P(x)`
has polynomial factor `A + b(x² + 1)`. Pairing it with a bounded
primitive of the Gaussian at `P(x)/r` removes that primitive from the
integral. Both integrands and the boundary product are integrable.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

open MeasureTheory Real

namespace Grothe.LowerAnalytic.HalfTilt

private theorem gauss_power (n : ℕ) :
    Integrable (fun x : ℝ ↦ x ^ n * exp (-(x ^ 2))) := by
  have hn : (-1 : ℝ) < n := lt_of_lt_of_le neg_one_lt_zero (Nat.cast_nonneg _)
  simpa only [Real.rpow_natCast, neg_one_mul] using
    integrable_rpow_mul_exp_neg_mul_sq (b := 1) one_pos hn

private theorem mul_primitive {g f : ℝ → ℝ} (hg : Integrable g) (A b r : ℝ)
    (hf : ∀ t, HasDerivAt f (exp (-(t ^ 2))) t) (hb : ∀ t, |f t| ≤ √π) :
    Integrable (fun x : ℝ ↦ g x * f (x * (A + b * x ^ 2) / r)) := by
  have hc : Continuous f := continuous_iff_continuousAt.mpr fun t ↦ (hf t).continuousAt
  refine hg.mul_bdd (c := √π) (by fun_prop) (Filter.Eventually.of_forall fun x ↦ ?_)
  rw [Real.norm_eq_abs]
  exact hb _

/-- Integrability of the original expression with a bounded Gaussian primitive. -/
theorem cubic_ibp_left_integrable (A b r : ℝ) {f : ℝ → ℝ}
    (hf : ∀ t, HasDerivAt f (exp (-(t ^ 2))) t) (hb : ∀ t, |f t| ≤ √π) :
    Integrable (fun x : ℝ ↦ exp (-(x ^ 2)) *
      (2 * (x * (A + b * x ^ 2)) * f (x * (A + b * x ^ 2) / r))) := by
  have hg := ((gauss_power 1).const_mul (2 * A)).add ((gauss_power 3).const_mul (2 * b))
  refine (mul_primitive hg A b r hf hb).congr (Filter.Eventually.of_forall fun x ↦ ?_)
  simp only [Pi.add_apply]
  ring

/-- The transformed integrand is a Gaussian times a quartic and a factor in [0,1]. -/
theorem cubic_ibp_right_integrable (A b r : ℝ) :
    Integrable (fun x : ℝ ↦ exp (-(x ^ 2)) *
      ((A + b * (x ^ 2 + 1)) * (A + 3 * b * x ^ 2) / r *
        exp (-((x * (A + b * x ^ 2) / r) ^ 2)))) := by
  have hg := (((gauss_power 0).const_mul ((A + b) * A / r)).add
    ((gauss_power 2).const_mul ((4 * A * b + 3 * b ^ 2) / r))).add
    ((gauss_power 4).const_mul (3 * b ^ 2 / r))
  have he := hg.mul_bdd (g := fun x ↦ exp (-((x * (A + b * x ^ 2) / r) ^ 2)))
    (c := 1) (by fun_prop) (Filter.Eventually.of_forall fun x ↦ by
      rw [Real.norm_eq_abs, abs_of_pos (exp_pos _), Real.exp_le_one_iff]
      exact neg_nonpos.mpr (sq_nonneg _))
  refine he.congr (Filter.Eventually.of_forall fun x ↦ ?_)
  simp only [Pi.add_apply]
  ring

private theorem gauss_cubic_deriv (A b x : ℝ) :
    HasDerivAt (fun t : ℝ ↦ (A + b * (t ^ 2 + 1)) * exp (-(t ^ 2)))
      (-(exp (-(x ^ 2)) * (2 * (x * (A + b * x ^ 2))))) x := by
  have h := (((hasDerivAt_pow 2 x).add_const 1).const_mul b).const_add A
  convert h.mul (hasDerivAt_pow 2 x).neg.exp using 1
  norm_num
  ring

private theorem scaled_cubic_deriv (A b r x : ℝ) :
    HasDerivAt (fun t : ℝ ↦ t * (A + b * t ^ 2) / r) ((A + 3 * b * x ^ 2) / r) x := by
  have h := ((hasDerivAt_pow 2 x).const_mul b).const_add A
  convert ((hasDerivAt_id' x).mul h).div_const r using 1
  norm_num
  ring

/-- Integration by parts removes the primitive. No sign hypothesis on the
coefficients is needed for the identity or for absolute integrability. -/
theorem cubic_ibp_of_deriv (A b r : ℝ) {f : ℝ → ℝ}
    (hf : ∀ t, HasDerivAt f (exp (-(t ^ 2))) t) (hb : ∀ t, |f t| ≤ √π) :
    (∫ x : ℝ, exp (-(x ^ 2)) * (2 * (x * (A + b * x ^ 2)) * f (x * (A + b * x ^ 2) / r))) =
      ∫ x : ℝ, exp (-(x ^ 2)) * ((A + b * (x ^ 2 + 1)) * (A + 3 * b * x ^ 2) / r *
        exp (-((x * (A + b * x ^ 2) / r) ^ 2))) := by
  let u := fun x : ℝ ↦ (A + b * (x ^ 2 + 1)) * exp (-(x ^ 2))
  let u' := fun x : ℝ ↦ -(exp (-(x ^ 2)) * (2 * (x * (A + b * x ^ 2))))
  let v := fun x : ℝ ↦ f (x * (A + b * x ^ 2) / r)
  let v' := fun x : ℝ ↦ exp (-((x * (A + b * x ^ 2) / r) ^ 2)) * ((A + 3 * b * x ^ 2) / r)
  have hu : Integrable u := by
    have h := ((gauss_power 0).const_mul (A + b)).add ((gauss_power 2).const_mul b)
    refine h.congr (Filter.Eventually.of_forall fun x ↦ ?_)
    simp only [Pi.add_apply, u]
    ring
  have hu'v : Integrable (u' * v) := by
    refine (cubic_ibp_left_integrable A b r hf hb).neg.congr
      (Filter.Eventually.of_forall fun x ↦ ?_)
    simp only [Pi.neg_apply, Pi.mul_apply, u', v]
    ring
  have huv' : Integrable (u * v') := by
    refine (cubic_ibp_right_integrable A b r).congr (Filter.Eventually.of_forall fun x ↦ ?_)
    simp only [Pi.mul_apply, u, v']
    ring
  have h := integral_mul_deriv_eq_deriv_mul_of_integrable (u := u) (v := v) (u' := u') (v' := v')
    (fun x _ ↦ gauss_cubic_deriv A b x)
    (fun x _ ↦ (hf _).comp x (scaled_cubic_deriv A b r x))
    huv' hu'v (mul_primitive hu A b r hf hb)
  rw [← integral_neg] at h
  refine Eq.trans ?_ (h.symm.trans ?_)
  · refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
    dsimp [u', v]
    ring
  · refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
    dsimp [u, v']
    ring

end Grothe.LowerAnalytic.HalfTilt
