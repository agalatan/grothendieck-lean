import Grothe.LowerAnalytic.RadialTail.Circular
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# The reciprocal of the shifted cubic

The visible radial cubic expands every distance by a factor at least its
linear coefficient. It suffices to control reciprocal distances under the
original Gaussian, with no change of variables under the cubic map.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Real
open scoped ComplexConjugate

theorem field_onto (d : ℂ) : ∃ w, field w = -d := by
  let f (t : ℝ) := t*(0.5585678+0.1428161*t^2)
  have he : ‖d‖ ∈ Set.Icc (f 0) (f (2*‖d‖)) := by
    refine ⟨by simp [f], ?_⟩
    unfold f
    linarith only [norm_nonneg d,show 0 ≤ ‖d‖^3 by positivity]
  obtain ⟨r,_,hr⟩ := intermediate_value_Icc (by positivity : 0 ≤ 2*‖d‖)
    (show ContinuousOn f _ by unfold f; fun_prop) he
  let a := 0.5585678+0.1428161*r^2
  have ha : 0 < a := by unfold a; positivity
  have hn : ‖-d/(a:ℂ)‖ = r := by
    rw [norm_div,norm_neg,Complex.norm_real,Real.norm_eq_abs,abs_of_pos ha,div_eq_iff ha.ne']
    exact hr.symm
  refine ⟨-d/(a:ℂ), ?_⟩
  rw [field,hn]
  exact div_mul_cancel₀ _ (Complex.ofReal_ne_zero.mpr ha.ne')

theorem field_expands (z w : ℂ) : 0.5585678*‖z-w‖ ≤ ‖field z-field w‖ := by
  have he : (conj (z-w)*(field z-field w)).re =
      (0.5585678+0.1428161*(‖z‖^2+‖w‖^2)/2)*‖z-w‖^2 +
      0.1428161/2*(‖z‖^2-‖w‖^2)^2 := by
    simp only [field, Complex.sq_norm, Complex.normSq_apply, Complex.sub_re,Complex.sub_im,
      Complex.conj_re,Complex.conj_im,Complex.mul_re,Complex.mul_im,Complex.ofReal_re,Complex.ofReal_im]
    ring
  rcases eq_or_ne z w with rfl | hn
  · simp
  apply le_of_mul_le_mul_left _ (norm_sub_pos_iff.mpr hn)
  have hu := Complex.re_le_norm (conj (z-w)*(field z-field w))
  rw [he,norm_mul,Complex.norm_conj] at hu
  linarith only [hu,sq_nonneg (‖z‖^2-‖w‖^2),
    show 0 ≤ (‖z‖^2+‖w‖^2)*‖z-w‖^2 by positivity]

variable {μ : Measure ℂ}

theorem field_inverse (hne : ∀ w, ∀ᵐ z ∂μ, z ≠ w)
    (hi : ∀ w, Integrable (fun z ↦ ‖w-z‖⁻¹) μ ∧ (∫ z, ‖w-z‖⁻¹ ∂μ) ≤ √π) (d : ℂ) :
    (∀ᵐ z ∂μ, field z+d ≠ 0) ∧ Integrable (fun z ↦ ‖field z+d‖⁻¹) μ ∧
    (∫ z, ‖field z+d‖⁻¹ ∂μ) ≤ 3.18 := by
  obtain ⟨w, hw⟩ := field_onto d
  have hp : ∀ᵐ z ∂μ, 0.5585678*‖w-z‖ ≤ ‖field z+d‖ ∧ 0 < 0.5585678*‖w-z‖ := by
    filter_upwards [hne w] with z hz
    refine ⟨?_,mul_pos (by norm_num) (norm_sub_pos_iff.mpr hz.symm)⟩
    rw [norm_sub_rev]
    simpa only [hw,sub_neg_eq_add] using field_expands z w
  have hb : ∀ᵐ z ∂μ, ‖field z+d‖⁻¹ ≤ (0.5585678:ℝ)⁻¹ * ‖w-z‖⁻¹ := by
    filter_upwards [hp] with z hz
    simpa only [mul_inv] using inv_anti₀ hz.2 hz.1
  have hm : Measurable (fun z ↦ ‖field z+d‖⁻¹) := by unfold field; fun_prop
  have hj := (hi w).1.const_mul (0.5585678:ℝ)⁻¹
  have h : Integrable (fun z ↦ ‖field z+d‖⁻¹) μ := by
    refine hj.mono' hm.aestronglyMeasurable ?_
    filter_upwards [hb] with z hz
    rw [Real.norm_eq_abs,abs_of_nonneg (by positivity)]
    exact hz
  refine ⟨hp.mono fun _ hz ↦ norm_pos_iff.mp (hz.2.trans_le hz.1),h,?_⟩
  refine (integral_mono_ae h hj hb).trans ?_
  rw [integral_const_mul]
  have hs : √π ≤ 3.18*0.5585678 := by
    apply le_of_sq_le_sq _ (by norm_num)
    rw [sq_sqrt pi_pos.le]
    linarith only [pi_lt_d4]
  rw [inv_mul_le_iff₀ (by norm_num : (0:ℝ) < 0.5585678),mul_comm]
  exact (hi w).2.trans hs

end Grothe.LowerAnalytic.RadialTail.Angle
