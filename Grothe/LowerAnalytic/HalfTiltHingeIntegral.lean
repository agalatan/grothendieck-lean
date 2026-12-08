import Grothe.LowerAnalytic.HalfTiltHinge
import Mathlib.MeasureTheory.Integral.Prod

/-!
# The first two moments of the squared positive-part transform

The transform in the cubic interpolation is a function of the squared
threshold. Tonelli and the exact inner integral give integrability,
so the difference of the two tail functions can be integrated termwise.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set

noncomputable section

variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [SFinite μ]

def hingeProfile (μ : Measure X) (F : X → ℝ) (z : ℝ) : ℝ :=
  ∫ x, (max (|F x| - √z) 0)^2 ∂μ

private theorem hinge_swap {k m : ℕ} {a : ℝ}
    (hint : ∀ t : ℝ, IntegrableOn (fun z => z ^ k * (max (|t| - √z) 0)^2) (Ioi 0))
    (formula : ∀ t : ℝ, (∫ z in Ioi (0 : ℝ), z ^ k * (max (|t| - √z) 0)^2) = t^m / a)
    {F : X → ℝ} (hF : Measurable F) (hi : Integrable (fun x => F x ^ m) μ) :
    IntegrableOn (fun z => z ^ k * hingeProfile μ F z) (Ioi 0) ∧
    (∫ z in Ioi (0 : ℝ), z ^ k * hingeProfile μ F z) = (∫ x, F x ^ m ∂μ) / a := by
  let f (z : X × ℝ) := z.2 ^ k * (max (|F z.1| - √z.2) 0)^2
  have hmeas : Measurable f := by unfold f; fun_prop
  have hpair : Integrable f (μ.prod (volume.restrict (Ioi 0))) := by
    refine (integrable_prod_iff hmeas.aestronglyMeasurable).mpr ⟨?_, ?_⟩
    · exact Filter.Eventually.of_forall fun x => hint (F x)
    · refine (hi.div_const a).congr (Filter.Eventually.of_forall fun x => ?_)
      change F x ^ m / a = ∫ y in Ioi (0 : ℝ), ‖f (x,y)‖
      rw [← formula]
      refine integral_congr_ae ?_
      filter_upwards [ae_restrict_mem (measurableSet_Ioi (a := (0 : ℝ)))] with y hy
      have hy' : 0 < y := hy
      unfold f
      exact (Real.norm_of_nonneg (by positivity)).symm
  have eq : (fun z => z ^ k * hingeProfile μ F z) = fun z => ∫ x, f (x,z) ∂μ := by
    funext z
    unfold hingeProfile f
    rw [← integral_const_mul]
  rw [eq]
  refine ⟨hpair.integral_prod_right, ?_⟩
  rw [← integral_prod_symm f hpair, integral_prod f hpair, ← integral_div]
  exact integral_congr_ae (Filter.Eventually.of_forall fun x => formula (F x))

theorem hingeProfile_mass {F : X → ℝ} (hF : Measurable F)
    (hi : Integrable (fun x => F x ^ 4) μ) :
    IntegrableOn (hingeProfile μ F) (Ioi 0) ∧
    (∫ z in Ioi (0 : ℝ), hingeProfile μ F z) = (∫ x, F x ^ 4 ∂μ) / 6 := by
  simpa only [pow_zero, one_mul] using hinge_swap (k := 0) (a := 6) (m := 4)
    (by simpa only [pow_zero, one_mul] using hinge_mass_integrable)
    (by simpa only [pow_zero, one_mul] using hinge_mass) hF hi

theorem hingeProfile_first {F : X → ℝ} (hF : Measurable F)
    (hi : Integrable (fun x => F x ^ 6) μ) :
    IntegrableOn (fun z => z * hingeProfile μ F z) (Ioi 0) ∧
    (∫ z in Ioi (0 : ℝ), z * hingeProfile μ F z) = (∫ x, F x ^ 6 ∂μ) / 30 := by
  simpa only [pow_one] using hinge_swap (k := 1) (a := 30) (m := 6)
    (by simpa only [pow_one] using hinge_first_integrable)
    (by simpa only [pow_one] using hinge_first) hF hi

end

end Grothe.LowerAnalytic.HalfTilt
