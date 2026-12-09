import Grothe.LowerAnalytic.HalfTiltProjection
import Grothe.LowerAnalytic.HalfTiltProjectionCoord
import Grothe.LowerAnalytic.HalfTiltReflect
import Grothe.LowerAnalytic.HalfTiltHolomorphicSmooth

/-!
# Angular formulas for the three reference terms

The real sign projection is taken after a common rotation of the
two fields. At a real translation the sine terms then cancel between
complementary angles. Only the two real coefficients contribute.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open MeasureTheory Grothe.Lower Real
open scoped ComplexConjugate

noncomputable section

open Set

private def phase (x : ℝ) : ℂ := Complex.exp (x * Complex.I)
private theorem unit (x : ℝ) : ‖phase x‖ = 1 := Complex.norm_exp_ofReal_mul_I x

private theorem argument (a : TiltRow) (w x : ℝ) (z : ℂ) :
    (phase x * translated a w z).re = (Lf a.l a.β (phase x * z)).re + w*cos x := by
  rw [translated, mul_add, Lf_rot (unit x), Complex.add_re, Complex.re_mul_ofReal,
    phase, Complex.exp_ofReal_mul_I_re, mul_comm (cos x)]

theorem reference_angle (a : TiltRow) (w : ℝ) :
    reference a w = ∫ x in Ioc (0 : ℝ) π, ∫ z, |a.params.coord z + w*cos x| ∂gaussC := by
  have hm : Measurable (translated a w) :=
    ((continuous_Lf _ _).add continuous_const).measurable
  have h := (angular_projection hm hm (translated_int a w)).2
  have hh (z : ℂ) : (conj z * z).re / ‖z‖ = ‖z‖ := by
    rw [Complex.conj_mul', ← Complex.ofReal_pow, Complex.ofReal_re, sq]
    by_cases hz : z = 0
    · simp [hz]
    exact mul_div_cancel_right₀ _ (norm_ne_zero_iff.mpr hz)
  have he (t : ℝ) : t*Real.sign t = |t| := by
    rcases lt_trichotomy t 0 with ht|ht|ht
    · rw [Real.sign_of_neg ht, mul_neg_one, abs_of_neg ht]
    · simp [ht]
    rw [Real.sign_of_pos ht, mul_one, abs_of_pos ht]
  simp_rw [hh, he] at h
  refine h.trans (integral_congr_ae (Filter.Eventually.of_forall fun x => ?_))
  dsimp only
  rw [← integral_rot_gaussC (phase x) (unit x) (fun z => |a.params.coord z + w*cos x|)]
  apply integral_congr_ae
  filter_upwards with z
  change |(phase x * translated a w z).re| = |a.params.coord (phase x * z) + w*cos x|
  rw [a.coord_eq, argument]

private theorem variation_phase (a : TiltRow) (w x : ℝ) (u v : ℂ) :
    (∫ z, (phase x * projectionField a u v z).re *
      Real.sign (phase x * translated a w z).re ∂gaussC) =
    (phase x*u).re * projectionOne a (w*cos x) + (conj (phase x)*v).re * projectionTwo a (w*cos x) := by
  rw [← projection_reflection, ← integral_rot_gaussC (phase x) (unit x)
    (fun z => (projectionField a (phase x*u) (conj (phase x)*v) z).re *
      Real.sign ((Lf a.l a.β z).re + w*cos x))]
  apply integral_congr_ae
  filter_upwards with z
  rw [field_turn a (unit x), argument]

theorem variation_angle (a : TiltRow) (w : ℝ) (u v : ℂ)
    (p q : Holomorphic.Profile)
    (hp : ∀ t, projectionOne a t = -2*t*p.h (t^2))
    (hq : ∀ t, projectionTwo a t = -2*t*q.h (t^2)) :
    2 * variation a w u v =
      ∫ x in Ioc (0 : ℝ) π, cos x * (u.re * projectionOne a (w*cos x) +
        v.re * projectionTwo a (w*cos x)) := by
  have hm : Measurable (translated a w) :=
    ((continuous_Lf _ _).add continuous_const).measurable
  have hz : Measurable (projectionField a u v) := by unfold projectionField fB1 fB2; fun_prop
  have hi : Integrable (projectionField a u v) gaussC :=
    ((integrable_fB1.const_mul u).add (integrable_fB2.const_mul v)).add (integrable_const _)
  let G (x : ℝ) := (phase x*u).re * projectionOne a (w*cos x) +
    (conj (phase x)*v).re * projectionTwo a (w*cos x)
  have h : 2 * variation a w u v = ∫ x in Ioc (0 : ℝ) π, G x := by
    refine (angular_projection hm hz hi).2.trans ?_
    exact integral_congr_ae (Filter.Eventually.of_forall fun x => variation_phase a w x u v)
  have h₁ : Continuous p.h := continuous_iff_continuousAt.mpr fun t => (p.first t).continuousAt
  have h₂ : Continuous q.h := continuous_iff_continuousAt.mpr fun t => (q.first t).continuousAt
  have hc : Continuous G := by
    unfold G phase
    simp_rw [hp, hq]
    fun_prop
  have he : (∫ x in Ioc (0 : ℝ) π, G (π-x)) = ∫ x in Ioc (0 : ℝ) π, G x := by
    rw [← intervalIntegral.integral_of_le pi_pos.le, ← intervalIntegral.integral_of_le pi_pos.le,
      intervalIntegral.integral_comp_sub_left, sub_self, sub_zero]
  have hc' : Continuous (fun x => G (π-x)) := by fun_prop
  rw [h]
  apply mul_left_cancel₀ (by norm_num : (2 : ℝ) ≠ 0)
  rw [two_mul]
  nth_rw 2 [← he]
  rw [← integral_add (hc.integrableOn_Icc.mono_set Ioc_subset_Icc_self)
    (hc'.integrableOn_Icc.mono_set Ioc_subset_Icc_self), ← integral_const_mul]
  apply integral_congr_ae
  filter_upwards with x
  simp only [G, phase, Complex.mul_re, Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im,
    Complex.conj_re, Complex.conj_im, cos_pi_sub, sin_pi_sub, hp, hq, mul_neg, neg_sq]
  ring

end

end Grothe.LowerAnalytic.HalfTilt.Sector
