import Grothe.LowerAnalytic.HalfTiltTail

/-!
# Integrating an even kernel on the bounded square

We retain only the positive quadrant. Its area is 36 and the factor
four accounts for the two reflections.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set

private lemma twice {f : ℝ → ℝ} (hi : IntegrableOn f (Icc (-6) 6))
    (he : ∀ x, f (-x) = f x) :
    (∫ x in Icc (-6 : ℝ) 6, f x) = 2 * ∫ x in (0 : ℝ)..6, f x := by
  have hl : IntervalIntegrable f volume (-6) 0 :=
    (intervalIntegrable_iff_integrableOn_Icc_of_le (by norm_num)).mpr
      (hi.mono_set (Icc_subset_Icc le_rfl (by norm_num)))
  have hr : IntervalIntegrable f volume 0 6 :=
    (intervalIntegrable_iff_integrableOn_Icc_of_le (by norm_num)).mpr
      (hi.mono_set (Icc_subset_Icc (by norm_num) le_rfl))
  have h := intervalIntegral.integral_comp_neg (a := 0) (b := 6) f
  simp only [he, neg_zero] at h
  rw [integral_Icc_eq_integral_Ioc, ← intervalIntegral.integral_of_le (by norm_num),
    ← intervalIntegral.integral_add_adjacent_intervals hl hr, ← h, two_mul]

private lemma quadrant {G : ℝ → ℝ → ℝ} (hc : Continuous (Function.uncurry G))
    (hx : ∀ x y, G (-x) y = G x y) (hy : ∀ x y, G x (-y) = G x y) :
    (∫ p in Icc (-6 : ℝ) 6 ×ˢ Icc (-6 : ℝ) 6, G p.1 p.2) =
      4 * ∫ x in (0 : ℝ)..6, ∫ y in (0 : ℝ)..6, G x y := by
  have hi : IntegrableOn (Function.uncurry G) (Icc (-6) 6 ×ˢ Icc (-6) 6)
      (volume.prod volume) :=
    hc.continuousOn.integrableOn_compact (isCompact_Icc.prod isCompact_Icc)
  have ho := hi
  rw [IntegrableOn, ← Measure.prod_restrict] at ho
  have hin (x : ℝ) : IntegrableOn (G x) (Icc (-6) 6) :=
    (hc.comp (continuous_const.prodMk continuous_id)).continuousOn.integrableOn_compact
      isCompact_Icc
  change (∫ p in Icc (-6 : ℝ) 6 ×ˢ Icc (-6 : ℝ) 6, Function.uncurry G p) = _
  rw [Measure.volume_eq_prod, setIntegral_prod _ hi,
    twice ho.integral_prod_left (by intro x; simp only [Function.uncurry, hx])]
  simp only [Function.uncurry, twice (hin _) (hy _)]
  rw [intervalIntegral.integral_const_mul]
  ring

/-- Conversion from the standard complex Gaussian to a density on [0,6]². -/
theorem square_integral {F : ℂ → ℝ} (hf : Measurable F) {G : ℝ → ℝ → ℝ}
    (hc : Continuous (Function.uncurry G)) (hx : ∀ x y, G (-x) y = G x y)
    (hy : ∀ x y, G x (-y) = G x y)
    (h : ∀ x y : ℝ, exp (-Complex.normSq ⟨x,y⟩) * F ⟨x,y⟩ = G x y) :
    √π * (∫ z in square, F z ∂gaussC) =
      4 / √π * ∫ x in (0 : ℝ)..6, ∫ y in (0 : ℝ)..6, G x y := by
  have hp := Complex.volume_preserving_equiv_real_prod.symm
  have he := Complex.measurableEquivRealProd.symm.measurableEmbedding
  rw [← integral_indicator measurable_square,
    integral_gaussC_eq_volume _ (hf.indicator measurable_square), ← hp.integral_comp he]
  let S := Icc (-6 : ℝ) 6 ×ˢ Icc (-6 : ℝ) 6
  have e (p : ℝ × ℝ) :
      π⁻¹ * exp (-Complex.normSq ⟨p.1,p.2⟩) * square.indicator F ⟨p.1,p.2⟩ =
        π⁻¹ * S.indicator (fun p => G p.1 p.2) p := by
    have hm : (⟨p.1,p.2⟩ : ℂ) ∈ square ↔ p ∈ S := and_congr abs_le abs_le
    simp only [indicator, hm, mul_assoc]
    split
    · rw [h]
    · simp
  change √π * (∫ p : ℝ × ℝ, π⁻¹ * exp (-Complex.normSq ⟨p.1,p.2⟩) *
    square.indicator F ⟨p.1,p.2⟩) = _
  simp_rw [e]
  rw [integral_const_mul, integral_indicator (measurableSet_Icc.prod measurableSet_Icc),
    quadrant hc hx hy]
  have hs := Real.sq_sqrt pi_pos.le
  have hn := Real.sqrt_pos.mpr pi_pos
  field_simp
  ring_nf
  rw [hs, mul_comm]

end Grothe.LowerAnalytic.HalfTilt
