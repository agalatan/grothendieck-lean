import Grothe.LowerAnalytic.HalfTiltSpline

/-!
# Integrable correction terms for arbitrary nonnegative shifts

Where the correction is active, the square of the auxiliary normal is
at most `64/u`. A bounded derivative and continuity on the compact
interval `[0,32]` therefore suffice for both integrals.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory ProbabilityTheory Set

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsFiniteMeasure μ]

theorem Correction.integrable_pair (j : Correction) {u : ℝ} (hu : 0 < u) {t : Ω → ℝ}
    (ht : ∀ x, 0 ≤ t x) (hmt : Measurable t) (hj : Measurable j.J')
    (hjb : ∃ K : ℝ, ∀ v, 0 ≤ v → |j.J' v| ≤ K) :
    Integrable (fun p => p.2^2 * (j.J (noiseArg u t p) - u * j.J' (noiseArg u t p)))
      (μ.prod (gaussianReal 0 1)) ∧
    Integrable (fun p => j.J (noiseArg u t p)) (μ.prod (gaussianReal 0 1)) := by
  obtain ⟨K, hK⟩ := hjb
  have hK₀ := (abs_nonneg _).trans (hK 0 le_rfl)
  obtain ⟨C, hC⟩ := (isCompact_Icc : IsCompact (Icc (0 : ℝ) 32)).exists_bound_of_continuousOn
    j.continuous.continuousOn
  have hC₀ := (norm_nonneg _).trans (hC 0 ⟨le_rfl, by norm_num⟩)
  have hm : Measurable (noiseArg u t) := by unfold noiseArg radialArg; fun_prop
  have hmJ : Measurable (fun p => j.J (noiseArg u t p)) := j.continuous.measurable.comp hm
  have hn (p : Ω × ℝ) : 0 ≤ noiseArg u t p :=
    add_nonneg (ht p.1) (mul_nonneg (by positivity : 0 ≤ u/2) (sq_nonneg p.2))
  constructor
  · have hmN : Measurable (fun p => p.2^2 *
        (j.J (noiseArg u t p) - u * j.J' (noiseArg u t p))) :=
      (measurable_snd.pow_const 2).mul (hmJ.sub (measurable_const.mul (hj.comp hm)))
    refine Integrable.of_bound hmN.aestronglyMeasurable (64/u * (C + u*K))
      (Filter.Eventually.of_forall fun p => ?_)
    rcases le_total (noiseArg u t p) 32 with hv | hv
    · have hN : p.2^2 ≤ 64/u := by
        rw [le_div_iff₀ hu]
        unfold noiseArg radialArg at hv
        linarith only [hv, ht p.1]
      rw [norm_mul, Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      refine mul_le_mul hN ((norm_sub_le _ _).trans ?_) (norm_nonneg _) (by positivity)
      rw [norm_mul, Real.norm_eq_abs u, abs_of_pos hu, Real.norm_eq_abs (j.J' _)]
      exact add_le_add (hC _ ⟨hn p, hv⟩) (mul_le_mul_of_nonneg_left (hK _ (hn p)) hu.le)
    · obtain ⟨h₁, h₂⟩ := j.cutoff _ hv
      rw [h₁, h₂, mul_zero, sub_zero, mul_zero, norm_zero]
      positivity
  · refine Integrable.of_bound hmJ.aestronglyMeasurable C
      (Filter.Eventually.of_forall fun p => ?_)
    rcases le_total (noiseArg u t p) 32 with hv | hv
    · exact hC _ ⟨hn p, hv⟩
    · rw [(j.cutoff _ hv).1, norm_zero]
      exact hC₀

end Grothe.LowerAnalytic.HalfTilt
