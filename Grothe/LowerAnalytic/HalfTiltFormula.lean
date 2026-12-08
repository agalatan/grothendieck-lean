import Grothe.LowerAnalytic.HalfTiltIBP
import Grothe.LowerAnalytic.HalfTiltNoise
import Grothe.LowerAnalytic.HalfTiltPlane
import Grothe.LowerAnalytic.HalfTiltPositive

/-!
# An elementary two-real-variable integral for the Rice benchmark

Integrate out the noise, then integrate by parts in the real component
of the visible Gaussian. The factor a + b(t+1) is the antiderivative
multiplier for x(a+bt) against exp(−x²), with t=x²+y².
Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real

noncomputable section

private def smoothAbs (r s : ℝ) : ℝ :=
  r * exp (-((s/r)^2)) + 2*s*primitive (s/r)

private theorem smooth_int (l b : ℝ) {r : ℝ} (hr : 0 < r) :
    Integrable (fun z => smoothAbs r (Lf l b z).re) gaussC := by
  have hp : Continuous primitive := continuous_iff_continuousAt.mpr fun x =>
    (primitive_deriv x).continuousAt
  have hl := (Complex.continuous_re.comp (continuous_Lf l b))
  have hi := (integrable_const (μ := gaussC) r).add
    (((lf_re_int l b).const_mul 2).mul_const (√π))
  refine hi.mono' (by unfold smoothAbs; fun_prop) (Filter.Eventually.of_forall fun z => ?_)
  let s := (Lf l b z).re
  change ‖smoothAbs r s‖ ≤ r + 2 * |s| * √π
  unfold smoothAbs
  refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
  · rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos hr, abs_of_pos (exp_pos _)]
    exact mul_le_of_le_one_right hr.le (Real.exp_le_one_iff.mpr (neg_nonpos.mpr (sq_nonneg _)))
  · rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
    exact mul_le_mul_of_nonneg_left (primitive_bound _) (by positivity)

private theorem real_part (l b x y : ℝ) :
    (Lf l b ⟨x,y⟩).re = x * ((l-2*b + b*y^2) + b*x^2) := by
  simp only [Lf, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, Complex.normSq_apply]
  ring

private theorem fixed_y (l b y : ℝ) {r : ℝ} (hr : 0 < r) :
    (∫ x : ℝ, exp (-(x^2)) * smoothAbs r (Lf l b ⟨x,y⟩).re) =
      ∫ x : ℝ, exp (-(x^2)) * planeScore (l-2*b) b r ⟨x,y⟩ := by
  let A := l-2*b + b*y^2
  let s := fun x : ℝ => x * (A + b*x^2)
  have he (x : ℝ) : planeScore (l-2*b) b r ⟨x,y⟩ =
      (r + (A + b*(x^2+1))*(A + 3*b*x^2)/r) * exp (-((s x / r)^2)) := by
    simp only [planeScore, Complex.normSq_apply, s, A]
    ring_nf
  have hi : Integrable (fun x : ℝ => exp (-(x^2)) * (r * exp (-((s x / r)^2)))) := by
    refine ((integrable_exp_neg_mul_sq (by norm_num : (0 : ℝ) < 1)).mul_const r).mono'
      (by unfold s; fun_prop) (Filter.Eventually.of_forall fun x => ?_)
    simp only [one_mul, neg_mul, Real.norm_eq_abs, abs_mul, abs_of_pos hr,
      abs_of_pos (exp_pos _)]
    exact mul_le_mul_of_nonneg_left
      (mul_le_of_le_one_right hr.le (Real.exp_le_one_iff.mpr (neg_nonpos.mpr (sq_nonneg _))))
      (exp_pos _).le
  have ha := cubic_ibp_left_integrable A b r primitive_deriv primitive_bound
  have hb := cubic_ibp_right_integrable A b r
  have hid := cubic_ibp_of_deriv A b r primitive_deriv primitive_bound
  have hd (p q : ℝ) : (r + p) * q = r*q + p*q := add_mul _ _ _
  have hs (p q t : ℝ) : p * (r*q + t) = p * (r*q) + p*t := mul_add _ _ _
  simp only [real_part, he, smoothAbs, hd, hs]
  rw [integral_add hi ha, integral_add hi hb, hid]

/-- A positive integrand in the two real coordinates of one Gaussian. -/
theorem rice_plane {l b v : ℝ} (hl : 0 ≤ l - 2*b) (hb : 0 ≤ b) (hv : 0 < v) :
    rice l b v = √π * ∫ z, planeScore (l-2*b) b (√v) z ∂gaussC := by
  have hr := Real.sqrt_pos.mpr hv
  have he := plane_replace (smooth_int l b hr) (planeScore_int hl hb hr) (fun y => fixed_y l b y hr)
  rw [noise_first]
  simp_rw [fun z : ℂ => noise_max (Lf l b z).re hr]
  change π * (∫ z, (√π)⁻¹ * smoothAbs (√v) (Lf l b z).re ∂gaussC) = _
  rw [integral_const_mul, he, ← mul_assoc, ← div_eq_mul_inv, Real.div_sqrt]

end

end Grothe.LowerAnalytic.HalfTilt
