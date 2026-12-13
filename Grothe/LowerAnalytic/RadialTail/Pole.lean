import Grothe.LowerAnalytic.RadialTail.Expansion
import Grothe.LowerAnalytic.RadialTail.Reflection
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral

/-!
# An integrable reciprocal for every translated field

The planar density is radial and decreasing. Its unshifted inverse moment
is the one-dimensional Gaussian integral after cancelling the polar Jacobian.
Comparison by reflection gives the estimate uniformly in the location of the pole.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Real Set

def weight (r : ℝ) : ℝ := π⁻¹*exp (-r^2)

theorem inverse_origin : (∫ z : ℂ, weight ‖z‖ * ‖z‖⁻¹) = √π := by
  rw [← Complex.integral_comp_polarCoord_symm, polarCoord_target]
  have hpt : ∀ p ∈ Ioi (0:ℝ) ×ˢ Ioo (-π) π,
      p.1 • (weight ‖Complex.polarCoord.symm p‖ * ‖Complex.polarCoord.symm p‖⁻¹) =
        exp (-1*p.1^2) * π⁻¹ := by
    intro p hp
    have hr : 0 < p.1 := hp.1
    rw [smul_eq_mul,Complex.norm_polarCoord_symm,abs_of_pos hr,weight,neg_one_mul]
    field_simp
  rw [setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) hpt, Measure.volume_eq_prod,
    setIntegral_prod_mul (fun x : ℝ ↦ exp (-1*x^2)) (fun _ : ℝ ↦ π⁻¹),
    integral_gaussian_Ioi,setIntegral_const,Real.volume_real_Ioo_of_le
      (by linarith [Real.pi_pos] : -π ≤ π),smul_eq_mul,div_one]
  have hp := Real.pi_ne_zero
  field_simp
  ring

private theorem pole (w : ℂ) :
    0 < (∫ z : ℂ, weight ‖z‖ * ‖w-z‖⁻¹) ∧ (∫ z : ℂ, weight ‖z‖ * ‖w-z‖⁻¹) ≤ √π := by
  have ha : AntitoneOn weight (Ici 0) := by
    intro x hx y _ h
    have hx' : 0 ≤ x := hx
    unfold weight
    gcongr
  have hp (s : ℝ) : 0 < weight s := by unfold weight; positivity
  have hi : Integrable (fun z : ℂ ↦ weight ‖z‖ * ‖z‖⁻¹) volume :=
    Integrable.of_integral_ne_zero (by rw [inverse_origin]; positivity)
  obtain ⟨hj,hb⟩ := inverse_moment ha (by unfold weight; fun_prop) (fun s _ ↦ (hp s).le) hi w
  refine ⟨?_, hb.trans_eq inverse_origin⟩
  rw [integral_pos_iff_support_of_nonneg (fun z ↦ mul_nonneg (hp _).le (by positivity)) hj]
  have he : Function.support (fun z : ℂ ↦ weight ‖z‖ * ‖w-z‖⁻¹) =ᵐ[volume] univ := by
    filter_upwards [volume.ae_ne w] with z hz
    refine ⟨fun _ ↦ mem_univ _, fun _ ↦ ?_⟩
    exact (mul_pos (hp _) (inv_pos.mpr (norm_sub_pos_iff.mpr hz.symm))).ne'
  rw [measure_congr he]
  exact isOpen_univ.measure_pos volume Set.univ_nonempty

theorem inverse_bound {μ : Measure ℂ} (hn : ∀ w, ∀ᵐ z ∂μ, z ≠ w)
    (hd : ∀ f : ℂ → ℝ, Measurable f → (∫ z, f z ∂μ) = ∫ z : ℂ, weight ‖z‖ * f z)
    (d : ℂ) :
    (∀ᵐ z ∂μ, field z+d ≠ 0) ∧ Integrable (fun z ↦ ‖field z+d‖⁻¹) μ ∧
    (∫ z, ‖field z+d‖⁻¹ ∂μ) ≤ 3.18 := by
  refine field_inverse hn (fun w ↦ ?_) d
  have he := hd (fun z ↦ ‖w-z‖⁻¹) (by fun_prop)
  exact ⟨Integrable.of_integral_ne_zero (by rw [he]; exact (pole w).1.ne'),he.trans_le (pole w).2⟩

end Grothe.LowerAnalytic.RadialTail.Angle
