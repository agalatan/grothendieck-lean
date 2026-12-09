import Grothe.LowerAnalytic.HalfTiltFamily
import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic

/-!
# An angular formula for the Rice benchmark

Averaging a real projection over a half-turn recovers twice the modulus.
The two Gaussian coordinates can be rotated together. Reflecting the
visible coordinate then turns the absolute value of a sum into a maximum.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set

private theorem abs_cos_shift (t : ℝ) :
    (∫ x in Ioc (0 : ℝ) π, |cos (x + t)|) = 2 := by
  have hp : Function.Periodic (fun x ↦ |cos x|) π := fun x ↦ by
    simp only [cos_add_pi, abs_neg]
  rw [← intervalIntegral.integral_of_le pi_pos.le,
    intervalIntegral.integral_comp_add_right (fun x ↦ |cos x|), zero_add, add_comm π t,
    hp.intervalIntegral_add_eq t (-(π / 2)), show -(π / 2) + π = π / 2 by ring]
  have h : (∫ x in -(π / 2)..π / 2, |cos x|) = ∫ x in -(π / 2)..π / 2, cos x := by
    refine intervalIntegral.integral_congr fun x hx ↦ abs_of_nonneg (cos_nonneg_of_mem_Icc ?_)
    rw [uIcc_of_le (by linarith [pi_pos] : -(π / 2) ≤ π / 2)] at hx
    simpa only [neg_div] using hx
  rw [h, integral_cos, sin_neg, sin_pi_div_two]
  norm_num

private theorem angular_projection (z : ℂ) :
    (∫ x in Ioc (0 : ℝ) π, |(Complex.exp (x * Complex.I) * z).re|) = 2 * ‖z‖ := by
  have h (x : ℝ) : |(Complex.exp (x * Complex.I) * z).re| = ‖z‖ * |cos (x + z.arg)| := by
    have he : Complex.exp (x * Complex.I) * z =
        (‖z‖ : ℂ) * Complex.exp (((x + z.arg : ℝ) : ℂ) * Complex.I) := by
      rw [Complex.ofReal_add, add_mul, Complex.exp_add, mul_left_comm,
        Complex.norm_mul_exp_arg_mul_I]
    rw [he, Complex.re_ofReal_mul, Complex.exp_ofReal_mul_I_re, abs_mul, abs_norm]
  simp_rw [h]
  rw [integral_const_mul, abs_cos_shift, mul_comm]

private theorem abs_re_int {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    {F : Ω → ℂ} (hi : Integrable F μ) : Integrable (fun p ↦ |(F p).re|) μ :=
  hi.re.abs

private theorem circular_projection (F : ℂ × ℂ → ℂ) (hc : Continuous F)
    (hi : Integrable F (gaussC.prod gaussC))
    (hr : ∀ c : ℂ, ‖c‖ = 1 → ∀ z w, F (c * z, c * w) = c * F (z, w)) :
    2 * (∫ p, ‖F p‖ ∂gaussC.prod gaussC) = π * ∫ p, |(F p).re| ∂gaussC.prod gaussC := by
  have hrot (c : ℂ) (h : ‖c‖ = 1) :
      (∫ p, |(c * F p).re| ∂gaussC.prod gaussC) = ∫ p, |(F p).re| ∂gaussC.prod gaussC := by
    rw [integral_prod _ (abs_re_int (hi.const_mul c)), integral_prod _ (abs_re_int hi),
      ← integral_rot_gaussC c h (fun z ↦ ∫ w, |(F (z, w)).re| ∂gaussC)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only
    rw [← integral_rot_gaussC c h (fun w ↦ |(F (c * z, w)).re|)]
    simp_rw [hr c h]
  let G (p : ℂ × ℂ) (x : ℝ) := |(Complex.exp (x * Complex.I) * F p).re|
  have hg : Integrable (Function.uncurry G)
      ((gaussC.prod gaussC).prod (volume.restrict (Ioc (0 : ℝ) π))) := by
    refine (hi.norm.comp_fst _).mono' (by unfold G Function.uncurry; fun_prop) ?_
    filter_upwards with p
    simpa only [G, Function.uncurry, Real.norm_eq_abs, abs_abs, norm_mul,
      Complex.norm_exp_ofReal_mul_I, one_mul] using
      Complex.abs_re_le_norm (Complex.exp (p.2 * Complex.I) * F p.1)
  have he := integral_integral_swap hg
  have hleft (p : ℂ × ℂ) : (∫ x in Ioc (0 : ℝ) π, G p x) = 2 * ‖F p‖ :=
    angular_projection _
  have hright (x : ℝ) : (∫ p, G p x ∂gaussC.prod gaussC) =
      ∫ p, |(F p).re| ∂gaussC.prod gaussC :=
    hrot _ (Complex.norm_exp_ofReal_mul_I x)
  simp_rw [hleft, hright] at he
  rwa [integral_const_mul, setIntegral_const, Real.volume_real_Ioc_of_le pi_pos.le, sub_zero,
    smul_eq_mul] at he

private theorem abs_pair (x y : ℝ) : |x + y| + |x - y| = 2 * max |x| |y| := by
  simp only [abs_eq_max_neg, max_def]
  split_ifs <;> linarith

private theorem reflected (l b v : ℝ) (w : ℂ) :
    (∫ z, |(Lf l b z + (√v : ℂ) * w).re| ∂gaussC) =
      ∫ z, max |(Lf l b z).re| (√v * |w.re|) ∂gaussC := by
  let y := √v * w.re
  have ha : Integrable (fun z ↦ |(Lf l b z).re + y|) gaussC :=
    ((integrable_Lf l b).re.add (integrable_const y)).abs
  have hb : Integrable (fun z ↦ |(Lf l b z).re - y|) gaussC :=
    ((integrable_Lf l b).re.sub (integrable_const y)).abs
  have he : (∫ z, |(Lf l b z).re - y| ∂gaussC) = ∫ z, |(Lf l b z).re + y| ∂gaussC := by
    rw [← integral_rot_gaussC (-1) (by simp) (fun z ↦ |(Lf l b z).re + y|)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only
    rw [Lf_rot (by simp : ‖(-1 : ℂ)‖ = 1), neg_one_mul, Complex.neg_re,
      show -(Lf l b z).re + y = -((Lf l b z).re - y) by ring, abs_neg]
  simp only [Complex.add_re, Complex.re_ofReal_mul]
  apply mul_left_cancel₀ (by norm_num : (2 : ℝ) ≠ 0)
  rw [two_mul]
  change (∫ z, |(Lf l b z).re + y| ∂gaussC) + (∫ z, |(Lf l b z).re + y| ∂gaussC) = _
  nth_rw 2 [← he]
  rw [← integral_add ha hb, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
  dsimp only
  rw [abs_pair, show |y| = √v * |w.re| by rw [show y = √v * w.re from rfl, abs_mul,
    abs_of_nonneg (sqrt_nonneg _)]]

private theorem rice_sum_int (l b v : ℝ) :
    Integrable (fun p : ℂ × ℂ ↦ Lf l b p.1 + (√v : ℂ) * p.2) (gaussC.prod gaussC) :=
  ((integrable_Lf l b).comp_fst gaussC).add ((integrable_id.const_mul (√v : ℂ)).comp_snd gaussC)

/-- The projected visible profile has a finite absolute first moment. -/
theorem lf_re_int (l b : ℝ) : Integrable (fun z : ℂ ↦ |(Lf l b z).re|) gaussC :=
  (integrable_Lf l b).re.abs

/-- The maximum on each visible section is integrable in the remote variable. -/
theorem rice_angular_integrable (l b v : ℝ) :
    Integrable (fun w : ℂ ↦ ∫ z, max |(Lf l b z).re| (√v * |w.re|) ∂gaussC) gaussC := by
  simp_rw [← reflected]
  exact (rice_sum_int l b v).re.abs.integral_prod_right

/-- The two-dimensional Rice benchmark as a mean of one-dimensional maxima. -/
theorem rice_angular (l b v : ℝ) :
    rice l b v = π * ∫ w, ∫ z, max |(Lf l b z).re| (√v * |w.re|) ∂gaussC ∂gaussC := by
  have hi := rice_sum_int l b v
  have h := circular_projection _ (by have := continuous_Lf l b; fun_prop) hi (by
    intro c hc z w
    rw [Lf_rot hc]
    ring)
  rw [integral_prod _ hi.norm, integral_prod_symm _ (abs_re_int hi)] at h
  simp_rw [← reflected]
  exact h

end Grothe.LowerAnalytic.HalfTilt
