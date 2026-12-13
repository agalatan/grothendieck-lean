import Grothe.LowerAnalytic.RadialTail.Circular

/-!
# Integrable trials on the product measure

The inverse moment is uniform over all remote shifts. Fubini's theorem
therefore gives both integrability and the required bound on the product.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Real

variable {μ : Measure ℂ} [IsProbabilityMeasure μ] {Ω : Type*} [MeasurableSpace Ω]
  {ν : Measure Ω} [IsProbabilityMeasure ν] {U : Ω → ℂ}

omit [IsProbabilityMeasure μ] in
theorem field_integrable_of_fourth (hi : Integrable (fun z ↦ 1+(Complex.normSq z)^2) μ) :
    Integrable field μ := by
  refine hi.mono' (by unfold field; fun_prop) ?_
  filter_upwards with z
  rw [field,norm_mul,Complex.norm_real,Real.norm_eq_abs,abs_of_nonneg (by positivity),
    Complex.normSq_eq_norm_sq,← pow_mul]
  rw [show ‖z‖*(0.5585678+0.1428161*‖z‖^2) = 0.5585678*‖z‖+0.1428161*‖z‖^3 by ring,
    show 2*2 = (4:ℕ) by decide]
  have hz := norm_nonneg z
  rcases le_total ‖z‖ 1 with h | h
  · have hc := pow_le_pow_left₀ hz h 3
    rw [one_pow] at hc
    exact (add_le_add (mul_le_mul_of_nonneg_left h (by norm_num : (0:ℝ) ≤ 0.5585678))
      (mul_le_mul_of_nonneg_left hc (by norm_num : (0:ℝ) ≤ 0.1428161))).trans
      ((by norm_num : (0.5585678:ℝ)*1+0.1428161*1 ≤ 1).trans
        (le_add_of_nonneg_right (by positivity)))
  · have hc := pow_le_pow_right₀ h (by decide : 3 ≤ 4)
    have hu := pow_le_pow_right₀ h (by decide : 1 ≤ 4)
    rw [pow_one] at hu
    exact (add_le_add (mul_le_mul_of_nonneg_left hu (by norm_num : (0:ℝ) ≤ 0.5585678))
      (mul_le_mul_of_nonneg_left hc (by norm_num : (0:ℝ) ≤ 0.1428161))).trans (by
        rw [← add_mul]
        exact (mul_le_of_le_one_left (by positivity) (by norm_num)).trans
          (le_add_of_nonneg_left zero_le_one))

theorem product_trial (hf : Integrable field μ)
    (hi : ∀ d : ℂ, (∀ᵐ z ∂μ, field z+d ≠ 0) ∧ Integrable (fun z ↦ ‖field z+d‖⁻¹) μ ∧
      (∫ z, ‖field z+d‖⁻¹ ∂μ) ≤ 3.18)
    (hm : Measurable U) (hu : Integrable U ν) :
    TrialField (ν.prod μ) (fun p ↦ field p.2+U p.1) := by
  let f (p : Ω × ℂ) := field p.2+U p.1
  let g (p : Ω × ℂ) := ‖f p‖⁻¹
  have hf' : Measurable f := by unfold f field; fun_prop
  have hg : Measurable g := by unfold g; fun_prop
  have hn : ∀ᵐ p ∂ν.prod μ, f p ≠ 0 := by
    refine (Measure.ae_prod_iff_ae_ae (show MeasurableSet {p | f p ≠ 0} from
      (measurableSet_eq_fun hf' measurable_const).compl)).mpr ?_
    exact Filter.Eventually.of_forall fun x ↦ (hi (U x)).1
  have hgi : Integrable g (ν.prod μ) := by
    refine (integrable_prod_iff hg.aestronglyMeasurable).mpr
      ⟨Filter.Eventually.of_forall fun y ↦ (hi (U y)).2.1, ?_⟩
    refine (integrable_const (3.18:ℝ)).mono'
      hg.norm.stronglyMeasurable.integral_prod_right'.aestronglyMeasurable ?_
    filter_upwards with y
    have he (z : ℂ) : ‖g (y,z)‖ = g (y,z) :=
      by rw [Real.norm_eq_abs,abs_of_nonneg (by unfold g; positivity)]
    simp_rw [he]
    rw [Real.norm_eq_abs,abs_of_nonneg (integral_nonneg (fun _ ↦ by unfold g; positivity))]
    exact (hi (U y)).2.2
  refine ⟨hf', hn, (hf.comp_snd ν).add (hu.comp_fst μ), hgi, ?_⟩
  change (∫ p, g p ∂ν.prod μ) ≤ _
  rw [integral_prod g hgi]
  have h := integral_mono hgi.integral_prod_left (integrable_const (3.18:ℝ))
    (fun y ↦ (hi (U y)).2.2)
  simpa using h

end Grothe.LowerAnalytic.RadialTail.Angle
