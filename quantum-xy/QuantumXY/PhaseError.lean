import QuantumXY.GaussianRounding

/-! A small projected vector is charged through its inverse radius.
The expected inverse radius of one standard complex Gaussian is √π. -/
noncomputable section
namespace QuantumXY.Gaussian
open Real MeasureTheory Set

lemma radius_phase (z : ℂ) : ‖z‖ • direction z = z := by
  by_cases h : z = 0
  · simp [h]
  rw [direction,ite_eq_right h,smul_inv_smul₀ (norm_ne_zero_iff.mpr h)]

lemma phase_dist (x y : ℂ) :
    ‖x‖ * ‖direction x - direction y‖ ≤ 2*‖x-y‖ := by
  have he : ‖x‖ • (direction x - direction y) =
      (x-y) + (‖y‖-‖x‖) • direction y := by
    rw [smul_sub,radius_phase,sub_smul,radius_phase]
    abel
  have hn := norm_add_le (x-y) ((‖y‖-‖x‖) • direction y)
  rw [← he,norm_smul,Real.norm_eq_abs,abs_norm,norm_smul,direction_unit,mul_one,
    Real.norm_eq_abs,abs_sub_comm] at hn
  linarith only [hn,abs_norm_sub_norm_le x y]

lemma phase_stability {x : ℂ} (hx : x ≠ 0) (y : ℂ) {δ : ℝ} (hd : 0 < δ) :
    ‖direction x - direction y‖ ≤ 2*δ*‖x‖⁻¹ + 2/δ*‖x-y‖ := by
  have hp := norm_pos_iff.mpr hx
  rcases le_total ‖x‖ δ with h | h
  · have hn := norm_sub_le (direction x) (direction y)
    rw [direction_unit,direction_unit] at hn
    refine hn.trans (le_add_of_le_of_nonneg ?_ (by positivity))
    rw [← div_eq_mul_inv,le_div_iff₀ hp]
    linarith
  refine le_add_of_nonneg_of_le (by positivity) ?_
  rw [div_mul_eq_mul_div,le_div_iff₀ hd,mul_comm]
  exact (mul_le_mul_of_nonneg_right h (norm_nonneg _)).trans (phase_dist x y)

lemma inverse_mean : (∫ z, ‖z‖⁻¹ ∂gaussC) = √π := by
  rw [integral_gaussC_radial (fun r => r⁻¹) (by fun_prop)]
  have he : (∫ r in Ioi (0 : ℝ), r * Real.exp (-r^2) * r⁻¹) =
      ∫ r in Ioi (0 : ℝ), Real.exp (-1 * r^2) := by
    refine setIntegral_congr_fun measurableSet_Ioi fun r hr => ?_
    have h : 0 < r := hr
    rw [neg_one_mul]
    field_simp
  rw [he,integral_gaussian_Ioi,div_one]
  ring

variable {V : Type*} [Fintype V] {v : EuclideanSpace ℝ V}

lemma inverse_projection (hv : ‖v‖ = 1) :
    (∫ g, ‖project v g‖⁻¹ ∂source V) = √π := by
  have hm : Measurable (fun z : ℂ => ‖z‖⁻¹) := measurable_norm.inv
  rw [← integral_map (project v).continuous.measurable.aemeasurable hm.aestronglyMeasurable,
    project_map hv,inverse_mean]

lemma inverse_integrable (hv : ‖v‖ = 1) :
    Integrable (fun g => ‖project v g‖⁻¹) (source V) :=
  Integrable.of_integral_ne_zero (by rw [inverse_projection hv]; positivity)

end QuantumXY.Gaussian
