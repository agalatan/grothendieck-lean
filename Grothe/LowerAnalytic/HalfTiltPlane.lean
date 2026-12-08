import Grothe.LowerAnalytic.CapPolar

/-!
# Replacing horizontal sections of a complex Gaussian integral

The density identity on measurable indicators identifies the measures.
This lets Fubini use Gaussian integrability alone, including for functions
specified only almost everywhere.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set
open scoped ENNReal

noncomputable section

private def density (z : ℂ) : ℝ := π⁻¹ * exp (-Complex.normSq z)

private lemma density_nonneg (z : ℂ) : 0 ≤ density z := by
  unfold density
  positivity

private theorem gaussC_density :
    gaussC = volume.withDensity (fun z => ENNReal.ofReal (density z)) := by
  have hd : Integrable density := by
    apply Integrable.of_integral_ne_zero
    have h := integral_gaussC_eq_volume (fun _ => 1) measurable_const
    simp only [integral_const, probReal_univ, one_smul, mul_one] at h
    unfold density
    rw [← h]
    exact one_ne_zero
  ext S hS
  have hm : Measurable (S.indicator (1 : ℂ → ℝ)) := measurable_const.indicator hS
  have h : gaussC.real S = ∫ z in S, density z := by
    rw [← integral_indicator_one hS, integral_gaussC_eq_volume _ hm, ← integral_indicator hS]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z => ?_)
    by_cases hz : z ∈ S <;> simp [hz, density]
  rw [← ofReal_measureReal (μ := gaussC) (s := S), h, withDensity_apply _ hS]
  exact ofReal_integral_eq_lintegral_ofReal hd.restrict (Filter.Eventually.of_forall density_nonneg)

private theorem plane_sections {F : ℂ → ℝ} (hF : Integrable F gaussC) :
    (∫ z, F z ∂gaussC) =
      ∫ y : ℝ, (π⁻¹ * exp (-y^2)) * (∫ x : ℝ, exp (-x^2) * F ⟨x,y⟩) := by
  have hm : Measurable (fun z => ENNReal.ofReal (density z)) := by
    unfold density
    fun_prop
  have ht : ∀ᵐ z ∂(volume : Measure ℂ), ENNReal.ofReal (density z) < ∞ :=
    Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top
  rw [gaussC_density] at hF ⊢
  rw [integrable_withDensity_iff_integrable_smul' hm ht] at hF
  rw [integral_withDensity_eq_integral_toReal_smul hm ht]
  simp only [ENNReal.toReal_ofReal (density_nonneg _), smul_eq_mul] at hF ⊢
  have hp := Complex.volume_preserving_equiv_real_prod.symm
  have he := Complex.measurableEquivRealProd.symm.measurableEmbedding
  have hi := (hp.integrable_comp_emb he).mpr hF
  rw [← hp.integral_comp he, Measure.volume_eq_prod]
  rw [Measure.volume_eq_prod] at hi
  refine (integral_prod_symm _ hi).trans ?_
  refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
  change (∫ x : ℝ, density ⟨x,y⟩ * F ⟨x,y⟩) =
    π⁻¹ * exp (-y^2) * (∫ x : ℝ, exp (-x^2) * F ⟨x,y⟩)
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  change π⁻¹ * exp (-(x*x + y*y)) * F ⟨x,y⟩ =
    π⁻¹ * exp (-y^2) * (exp (-x^2) * F ⟨x,y⟩)
  rw [neg_add, exp_add]
  ring_nf

/-- Two integrable functions with equal Gaussian integrals on each horizontal
line have the same integral for the standard complex Gaussian law. -/
theorem plane_replace {F G : ℂ → ℝ} (hF : Integrable F gaussC) (hG : Integrable G gaussC)
    (h : ∀ y : ℝ, (∫ x : ℝ, exp (-x^2) * F ⟨x,y⟩) = ∫ x : ℝ, exp (-x^2) * G ⟨x,y⟩) :
    (∫ z, F z ∂gaussC) = ∫ z, G z ∂gaussC := by
  rw [plane_sections hF, plane_sections hG]
  simp_rw [h]

end

end Grothe.LowerAnalytic.HalfTilt
