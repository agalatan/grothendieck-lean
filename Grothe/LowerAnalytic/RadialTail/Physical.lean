import Grothe.LowerAnalytic.RadialTail.Circular
import Grothe.LowerAnalytic.RadialTail.RadiusLaw
import Grothe.LowerAnalytic.RadialTail.Trial
import Grothe.LowerAnalytic.RadialTail.Pole
import Grothe.LowerAnalytic.RadialTail.Payoff

/-!
# Phase separation for the visible Gaussian cubic

The visible coordinate has the repository's standard complex Gaussian law.
The independent remote input can be any circular random variable, with no
moment assumptions. The comparison is uniform in its distribution.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory

theorem circular_gaussC : Circular gaussC where
  ne := by
    filter_upwards [energy_ne 0] with z hz
    exact fun h ↦ hz (by simp [energy,h])
  rot := fun c hc f ↦ integral_rot_gaussC c hc f
  rotC := fun c hc f ↦ integral_rot_gaussC c hc f

theorem fixed_shift (d : ℂ) :
    model (‖d‖^2) - 0.0001 ≤ ∫ z, cost (field z) d ∂gaussC := by
  rw [← score_mean circular_gaussC.uniform d]
  exact circular_gaussC.comparison energy_mass energy_ne d

theorem gaussian_separation {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω}
    [IsProbabilityMeasure ν] {U : Ω → ℂ} (hm : Measurable U)
    (hr : ∀ c : ℂ, ‖c‖ = 1 → ν.map (fun y ↦ U y*c) = ν.map U) :
    (∫ y, score (U y).re ∂ν) - 0.0001 ≤
      ∫ y, ∫ z, cost (field z) (U y) ∂gaussC ∂ν := by
  refine circular_gaussC.remote energy_mass energy_ne hm ?_
  intro c hc
  have hs : Measurable (fun z : ℂ ↦ score z.re) := by unfold score fraction; fun_prop
  have he := congrArg (fun m ↦ ∫ z, score z.re ∂m) (hr c hc)
  have hc' : Measurable (fun y ↦ U y*c) := hm.mul measurable_const
  rw [integral_map hc'.aemeasurable hs.aestronglyMeasurable,
    integral_map hm.aemeasurable hs.aestronglyMeasurable] at he
  exact he

theorem gaussian_inverse (d : ℂ) :
    (∀ᵐ z ∂gaussC, field z+d ≠ 0) ∧ Integrable (fun z ↦ ‖field z+d‖⁻¹) gaussC ∧
    (∫ z, ‖field z+d‖⁻¹ ∂gaussC) ≤ 3.18 := by
  refine inverse_bound (fun w ↦ ?_) (fun f hm ↦ ?_) d
  · filter_upwards [energy_ne (energy w)] with z hz
    exact fun h ↦ hz (congrArg energy h)
  · simpa only [weight,Complex.normSq_eq_norm_sq] using integral_gaussC_eq_volume f hm

theorem field_integrable : Integrable field gaussC := by
  have hi : Integrable (fun z ↦ 1+(Complex.normSq z)^2) gaussC := by
    refine (integrable_gaussC_iff _ (by fun_prop)).mpr ?_
    have h := integrable_eval (1+Pn^2)
    simpa only [map_add,map_one,map_pow,eval_Pn] using h
  exact field_integrable_of_fourth hi

theorem gaussian_trial {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω}
    [IsProbabilityMeasure ν] {U : Ω → ℂ} (hm : Measurable U) (hu : Integrable U ν) :
    TrialField (ν.prod gaussC) (fun p ↦ field p.2+U p.1) :=
  product_trial field_integrable gaussian_inverse hm hu

/-- Compare the two test kernels on a common positive measure. The separation
on the right is the actual one on the product space of the trial fields. -/
theorem separation_of_deficits {Ω Ξ : Type*} [MeasurableSpace Ω] [MeasurableSpace Ξ]
    {ν : Measure Ω} [IsProbabilityMeasure ν] {σ : Measure Ξ} {U : Ω → ℂ}
    (hm : Measurable U) (hr : ∀ c : ℂ, ‖c‖ = 1 → ν.map (fun y ↦ U y*c) = ν.map U)
    {S : Ξ → ℝ} {r : Ξ → ℝ → ℝ} {c D v : ℝ} (hS : ∀ z, 0 ≤ S z)
    (hra : ∀ z, Density.Radius (S z) (r z))
    (hf : Integrable (fun z ↦ Density.tail (r z) 0) σ)
    (hg : Integrable (fun z ↦ combined (S z)) σ)
    (hD : D = c^4/3 * ∫ z, Density.tail (r z) 0 ∂σ)
    (hG : benchmark v - (∫ y, score (U y).re ∂ν) = c^4/3 * ∫ z, combined (S z) ∂σ) :
    0 ≤ D ∧ benchmark v - 0.0001 - 690*D ≤
      ∫ p, separation (ph (field p.2+U p.1)) (ph (field p.2-U p.1)) ∂ν.prod gaussC := by
  let f (p : Ω × ℂ) := cost (field p.2) (U p.1)
  have hmf : Measurable f := by unfold f cost field ph separation; fun_prop
  have hi : Integrable f (ν.prod gaussC) := by
    refine (integrable_const (1:ℝ)).mono' hmf.aestronglyMeasurable ?_
    filter_upwards with p
    have hh : f p ∈ Set.Icc (0:ℝ) 1 := cost_range _ _
    rw [Real.norm_eq_abs,abs_of_nonneg hh.1]
    exact hh.2
  change 0 ≤ D ∧ benchmark v - 0.0001 - 690*D ≤ ∫ p, f p ∂ν.prod gaussC
  rw [integral_prod f hi]
  exact law hS hra hf hg hD hG (gaussian_separation hm hr)

end Grothe.LowerAnalytic.RadialTail.Angle
