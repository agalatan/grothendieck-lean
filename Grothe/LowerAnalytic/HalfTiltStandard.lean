import Grothe.LowerAnalytic.HalfTilt
import Grothe.LowerAnalytic.HalfTiltSpline
import Grothe.LowerAnalytic.HalfTiltFlow

/-!
# Standard two-probe estimate on the product with the auxiliary normal

The radial certificate uses the density derivative without π. The flow
uses the scaled derivative p, so the factor π from the two-probe bound
cancels the divisor in the certificate. The mass and moment come from
the same two polynomial tests as in the extended estimate.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory ProbabilityTheory Real Grothe.Lower
open scoped ENNReal

variable {Ω : Type*} [MeasurableSpace Ω] {ν μ : Measure Ω} [IsFiniteMeasure μ]

/-- Joint bound for energy up to .064, using the pointwise radial
certificate and the polynomial tests of the cubic interpolation. -/
theorem standard_joint {f g p : ℝ → ℝ}
    (h : ∀ s, 0 ≤ s → KernelBound Budget.standard s (f s) (g s) (p s / π))
    {c : ℝ} (hu : 2 * c ^ 2 ≤ Budget.standard.limit)
    {A P : Ω → ℂ} (ha : Measurable A) (_hP : Measurable P)
    (hμ : μ = ν.withDensity (fun x => ENNReal.ofReal (‖A x‖ ^ 2)))
    {n : ℕ} (hn : 0 < n) {q : L2G n} (hq : q ∈ H21 n)
    (hc : 0 < c) (hqc : ‖q‖^2 = 2*c^2) :
    let t := fun x => c ^ 2 * ‖P x‖ ^ 2
    let v := noiseArg (2 * c ^ 2) t
    let γ := gaussianReal 0 1
    let σ := μ.prod γ
    ∀ (h₁ : Direction Budget.standard (ν.prod γ) c (A ∘ Prod.fst) (P ∘ Prod.fst) v (f ∘ v))
      (h₂ : Direction Budget.standard (ν.prod γ) c (A ∘ Prod.fst) (P ∘ Prod.fst) v (g ∘ v)),
    Integrable (p ∘ v) σ → Integrable v σ →
    TailIdentity σ v q c →
    π ^ 2 * c ^ 4 / 8 * (h₁.response ^ 2 + h₂.response ^ 2) ≤
      0.26 * (c ^ 4 / 3 * ∫ z, p (v z) ∂σ) := by
  intro t v γ σ h₁ h₂ hp hi hflow
  obtain ⟨_, _, hlo, hhi, h₆, hmass, hmoment⟩ := hflow.moments hn hq hc hqc
  have hd : Measurable (fun x => ENNReal.ofReal (‖A x‖ ^ 2)) := by fun_prop
  have hd' : Measurable (fun z : Ω × ℝ => ENNReal.ofReal (‖A z.1‖ ^ 2)) :=
    hd.comp measurable_fst
  have hfin : ∀ᵐ z ∂ν.prod γ, ENNReal.ofReal (‖A z.1‖ ^ 2) < ∞ :=
    Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top
  have hs : σ = (ν.prod γ).withDensity (fun z => ENNReal.ofReal (‖A z.1‖ ^ 2)) := by
    unfold σ
    rw [hμ, prod_withDensity_left hd]
  have lift {F : Ω × ℝ → ℝ} (hF : Integrable F σ) :
      Integrable (fun z => ‖A z.1‖ ^ 2 * F z) (ν.prod γ) := by
    rw [hs, integrable_withDensity_iff_integrable_smul' hd' hfin] at hF
    simpa only [ENNReal.toReal_ofReal (sq_nonneg _), smul_eq_mul] using hF
  have tilt (F : Ω × ℝ → ℝ) :
      (∫ z, ‖A z.1‖ ^ 2 * F z ∂ν.prod γ) = ∫ z, F z ∂σ := by
    rw [hs, integral_withDensity_eq_integral_toReal_smul hd' hfin]
    simp only [ENNReal.toReal_ofReal (sq_nonneg _), smul_eq_mul]
  have htv (z : Ω × ℝ) : t z.1 ≤ v z :=
    le_add_of_nonneg_right (mul_nonneg (by positivity) (sq_nonneg _))
  have hv (z : Ω × ℝ) : 0 ≤ v z := le_trans (by unfold t; positivity) (htv z)
  have imass := lift (integrable_const (1 : ℝ))
  have emass := tilt (fun _ => 1)
  simp only [integral_const, smul_eq_mul, mul_one] at imass emass
  rw [show 2 * c ^ 2 / 2 = c ^ 2 by ring] at hmoment
  have hb := joint_bound (p := fun z => p (v z) / π) h₁ h₂ hu
    (Filter.Eventually.of_forall htv) (Filter.Eventually.of_forall fun z => h _ (hv z))
    imass (lift hi) (lift (hp.div_const π)) hlo hhi h₆ (emass.trans hmass)
    ((tilt v).trans hmoment)
  simp only [Function.comp_apply] at hb
  rw [tilt (fun z => p (v z) / π), integral_div] at hb
  refine hb.trans_eq ?_
  change 0.26 * _ = _
  field_simp

end Grothe.LowerAnalytic.HalfTilt
