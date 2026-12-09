import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Basic.Real.Sign

/-!
# Averaging the real signed projection

Rotate both arguments through half a turn. On the interval centered on the
argument of the reference direction the sign is positive almost everywhere,
and only the cosine part of the test direction survives integration.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set
open scoped ComplexConjugate

theorem projection_sign_measurable : Measurable Real.sign := by
  unfold Real.sign
  exact measurable_const.ite (measurableSet_lt measurable_id measurable_const)
    (measurable_const.ite (measurableSet_lt measurable_const measurable_id) measurable_const)

theorem projection_sign_bound (x : ℝ) : |Real.sign x| ≤ 1 := by
  rcases Real.sign_apply_eq x with h | h | h <;> simp [h]

private noncomputable def spin (x : ℝ) := Complex.exp (x * Complex.I)

private theorem spin_add (x y : ℝ) : spin (x+y) = spin x * spin y := by
  rw [spin, Complex.ofReal_add, add_mul, Complex.exp_add]
  rfl

theorem angle_signed (w z : ℂ) :
    (∫ x in Ioc (0 : ℝ) π, (Complex.exp (x * Complex.I) * z).re *
      Real.sign (Complex.exp (x * Complex.I) * w).re) =
      2 * ((conj w * z).re / ‖w‖) := by
  by_cases hw : w = 0
  · simp [hw]
  let f (x : ℝ) := (spin x * z).re * Real.sign (spin x * w).re
  have hp : Function.Periodic f π := by
    intro x
    have hπ : spin π = -1 := Complex.exp_pi_mul_I
    simp only [f, spin_add, hπ, mul_one, neg_mul, Complex.neg_re, Real.sign_neg,
      mul_neg, neg_neg]
  let d := -w.arg
  have hd : (‖w‖ : ℂ) * spin d = conj w := by
    have h := congrArg (starRingEnd ℂ) (Complex.norm_mul_exp_arg_mul_I w)
    simpa only [spin, d, map_mul, Complex.conj_ofReal, ← Complex.exp_conj,
      Complex.conj_I, Complex.ofReal_neg, mul_neg, neg_mul] using h
  have hw' : spin d * w = (‖w‖ : ℂ) := by
    apply mul_left_cancel₀ (by exact_mod_cast (norm_ne_zero_iff.mpr hw) : (‖w‖ : ℂ) ≠ 0)
    rw [← mul_assoc, hd, Complex.conj_mul', sq]
  have hz : (spin d * z).re = (conj w * z).re / ‖w‖ := by
    rw [eq_div_iff (norm_ne_zero_iff.mpr hw), mul_comm, ← Complex.re_ofReal_mul, ← mul_assoc, hd]
  have ht : -(π / 2) ≤ π / 2 := by linarith only [pi_pos]
  change (∫ x in Ioc (0 : ℝ) π, f x) = _
  calc
    _ = ∫ x in -(π/2)..π/2, f (x+d) := by
      rw [← intervalIntegral.integral_of_le pi_pos.le, intervalIntegral.integral_comp_add_right,
        show π / 2 + d = -(π / 2) + d + π by ring]
      simpa only [zero_add] using hp.intervalIntegral_add_eq 0 (-(π/2)+d)
    _ = ∫ x in -(π/2)..π/2, cos x * (spin d * z).re - sin x * (spin d * z).im := by
      rw [intervalIntegral.integral_of_le ht, intervalIntegral.integral_of_le ht,
        integral_Ioc_eq_integral_Ioo, integral_Ioc_eq_integral_Ioo]
      refine setIntegral_congr_fun measurableSet_Ioo (fun x hx ↦ ?_)
      have hp' : 0 < (spin (x+d) * w).re := by
        rw [spin_add, mul_assoc, hw', Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
          mul_zero, sub_zero, spin, Complex.exp_ofReal_mul_I_re]
        exact mul_pos (cos_pos_of_mem_Ioo hx) (norm_pos_iff.mpr hw)
      dsimp only [f]
      rw [Real.sign_of_pos hp', mul_one, spin_add, mul_assoc, Complex.mul_re, spin,
        Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im]
    _ = _ := by
      rw [intervalIntegral.integral_sub (by apply Continuous.intervalIntegrable; fun_prop)
          (by apply Continuous.intervalIntegrable; fun_prop),
        intervalIntegral.integral_mul_const, intervalIntegral.integral_mul_const,
        integral_cos, integral_sin, sin_neg, cos_neg, sin_pi_div_two, hz]
      ring

/-- Angular averaging before any symmetry assumption on the two fields. -/
theorem angular_projection {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsFiniteMeasure μ]
    {W Z : Ω → ℂ} (hw : Measurable W) (hz : Measurable Z) (hi : Integrable Z μ) :
    let G (p : Ω) (x : ℝ) := (Complex.exp (x * Complex.I) * Z p).re *
      Real.sign (Complex.exp (x * Complex.I) * W p).re
    IntegrableOn (fun x => ∫ p, G p x ∂μ) (Ioc (0 : ℝ) π) ∧
    2 * (∫ p, (conj (W p) * Z p).re / ‖W p‖ ∂μ) =
      ∫ x in Ioc (0 : ℝ) π, ∫ p, G p x ∂μ := by
  dsimp only
  let G (p : Ω) (x : ℝ) := (spin x * Z p).re * Real.sign (spin x * W p).re
  have hg : Integrable (Function.uncurry G) (μ.prod (volume.restrict (Ioc (0 : ℝ) π))) := by
    have hs : Measurable spin := by unfold spin; fun_prop
    refine (hi.norm.comp_fst _).mono' ?_ ?_
    · exact ((Complex.continuous_re.measurable.comp
        ((hs.comp measurable_snd).mul (hz.comp measurable_fst))).mul
        (projection_sign_measurable.comp (Complex.continuous_re.measurable.comp
          ((hs.comp measurable_snd).mul (hw.comp measurable_fst))))).aestronglyMeasurable
    filter_upwards with p
    simp only [G, Function.uncurry, Real.norm_eq_abs, abs_mul]
    refine (mul_le_of_le_one_right (abs_nonneg _) (projection_sign_bound _)).trans ?_
    simpa only [spin, norm_mul, Complex.norm_exp_ofReal_mul_I, one_mul] using
      Complex.abs_re_le_norm (spin p.2 * Z p.1)
  have he := integral_integral_swap hg
  have hleft (p : Ω) : (∫ x in Ioc (0 : ℝ) π, G p x) =
      2 * ((conj (W p) * Z p).re / ‖W p‖) := angle_signed _ _
  simp_rw [hleft] at he
  rw [integral_const_mul] at he
  exact ⟨hg.integral_prod_right, he⟩

/-- Only joint circularity of the two arguments is needed. -/
theorem signed_projection {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsFiniteMeasure μ]
    {W Z : Ω → ℂ} (hw : Measurable W) (hz : Measurable Z) (hi : Integrable Z μ)
    (hr : ∀ c : ℂ, ‖c‖ = 1 →
      (∫ p, (c * Z p).re * Real.sign (c * W p).re ∂μ) =
      ∫ p, (Z p).re * Real.sign (W p).re ∂μ) :
    (∫ p, (conj (W p) * Z p).re / ‖W p‖ ∂μ) =
      π/2 * ∫ p, (Z p).re * Real.sign (W p).re ∂μ := by
  let G (p : Ω) (x : ℝ) := (spin x * Z p).re * Real.sign (spin x * W p).re
  have he : 2 * (∫ p, (conj (W p) * Z p).re / ‖W p‖ ∂μ) =
      ∫ x in Ioc (0 : ℝ) π, ∫ p, G p x ∂μ := (angular_projection hw hz hi).2
  have hright (x : ℝ) : (∫ p, G p x ∂μ) =
      ∫ p, (Z p).re * Real.sign (W p).re ∂μ :=
    hr _ (Complex.norm_exp_ofReal_mul_I x)
  simp_rw [hright] at he
  rw [setIntegral_const, Real.volume_real_Ioc_of_le pi_pos.le, sub_zero,
    smul_eq_mul] at he
  linarith only [he]

end Grothe.LowerAnalytic.HalfTilt
