import Grothe.LowerAnalytic.HalfTiltProbe
import Grothe.LowerAnalytic.HalfTiltCompact
import Grothe.LowerAnalytic.HalfTiltMesh
import Grothe.LowerAnalytic.HalfTiltFlow

/-!
# The two probes on the product with the auxiliary normal

The base measure ν includes the interpolation weight r. Its tilt μ by
‖A‖² acts only on the first coordinate, so both measures have the same
independent standard normal on the second coordinate. The proof uses
the two one-variable tests (A3) away from the finite set of knots.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory ProbabilityTheory Real Grothe.Lower
open scoped ENNReal

noncomputable section

variable {Ω : Type*} [MeasurableSpace Ω] {ν μ : Measure Ω} [IsFiniteMeasure μ]

/-- Joint Row 6 bound from signed kernel enclosures and flow moment data for
energies from .064 through .098. Both kernels are affine in the energy.
The two polynomial tests of the flow suffice to obtain the moment budget
for the actual remote cubic. -/
theorem RadialEnclosures.joint {f g : ℝ → ℝ → ℝ} {p : ℝ → ℝ}
    (h : RadialEnclosures f g p) {c : ℝ} (hmin : 0.064 ≤ 2 * c ^ 2)
    (hu : 2 * c ^ 2 ≤ Budget.extended.limit)
    {A P : Ω → ℂ} (ha : Measurable A) (hP : Measurable P)
    (hμ : μ = ν.withDensity (fun x => ENNReal.ofReal (‖A x‖ ^ 2)))
    {n : ℕ} (hn : 0 < n) {q : L2G n} (hq : q ∈ H21 n)
    (hc : 0 < c) (hqc : ‖q‖^2 = 2*c^2) :
    let k₁ := fun v => f v (2 * c ^ 2)
    let k₂ := fun v => g v (2 * c ^ 2)
    let t := fun x => c ^ 2 * ‖P x‖ ^ 2
    let v := noiseArg (2 * c ^ 2) t
    let γ := gaussianReal 0 1
    let σ := μ.prod γ
    ∀ (h₁ : Direction Budget.extended (ν.prod γ) c (A ∘ Prod.fst) (P ∘ Prod.fst) v (k₁ ∘ v))
      (h₂ : Direction Budget.extended (ν.prod γ) c (A ∘ Prod.fst) (P ∘ Prod.fst) v (k₂ ∘ v)),
    Integrable (fun z => t z.1 * extendedKernel (v z) (k₁ (v z)) (k₂ (v z))) σ →
    Integrable (p ∘ v) σ → Integrable v σ →
    TailIdentity σ v q c →
    π ^ 2 * c ^ 4 / 8 * (h₁.response ^ 2 + h₂.response ^ 2) ≤
      0.274 * (c ^ 4 / 3 * ∫ z, p (v z) ∂σ) := by
  intro k₁ k₂ t v γ σ h₁ h₂ hF hp hi hflow
  obtain ⟨_, _, hlo, hhi, h₆, hmass, hmoment⟩ := hflow.moments hn hq hc hqc
  have hpos : 0 < 2 * c ^ 2 := lt_of_lt_of_le (by norm_num) hmin
  obtain ⟨j, hj, hjb, hbnd⟩ := h.correction hmin hu
  have ht (x : Ω) : 0 ≤ t x := by unfold t; positivity
  have htv (z : Ω × ℝ) : t z.1 ≤ v z :=
    le_add_of_nonneg_right (mul_nonneg (by positivity) (sq_nonneg _))
  have hv (z : Ω × ℝ) := (ht z.1).trans (htv z)
  have hmt : Measurable t := by unfold t; fun_prop
  obtain ⟨hN,hH⟩ := j.integrable_pair (μ := μ) hpos ht hmt hj hjb
  have hk := j.avoid (μ := μ) hpos hmt
  have hb := extended_integral_bound (μ := σ) (v₀ := t ∘ Prod.fst) (v := v)
    (N := Prod.snd) (H := j.J ∘ v) (H' := j.J' ∘ v)
    (k₁ := k₁ ∘ v) (k₂ := k₂ ∘ v) (p := p ∘ v) hpos.le hu
    (Filter.Eventually.of_forall fun _ => rfl)
    (hk.mono fun z hz => (hbnd _ (hv z) hz).1) (hk.mono fun z hz => (hbnd _ (hv z) hz).2)
    hF hN hH hp hi (j.average hpos ht hN hH) hlo hhi h₆ hmass hmoment
  have hd : Measurable (fun x => ENNReal.ofReal (‖A x‖ ^ 2)) := by fun_prop
  have hd' : Measurable (fun z : Ω × ℝ => ENNReal.ofReal (‖A z.1‖ ^ 2)) :=
    hd.comp measurable_fst
  have hfin : ∀ᵐ z ∂ν.prod γ, ENNReal.ofReal (‖A z.1‖ ^ 2) < ∞ :=
    Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top
  have hs : σ = (ν.prod γ).withDensity (fun z => ENNReal.ofReal (‖A z.1‖ ^ 2)) := by
    unfold σ
    rw [hμ, prod_withDensity_left hd]
  rw [hs, integrable_withDensity_iff_integrable_smul' hd' hfin] at hF
  rw [hs, integral_withDensity_eq_integral_toReal_smul hd' hfin,
    integral_withDensity_eq_integral_toReal_smul hd' hfin] at hb
  rw [hs, integral_withDensity_eq_integral_toReal_smul hd' hfin]
  simp only [ENNReal.toReal_ofReal (sq_nonneg _), smul_eq_mul, Function.comp_apply] at hF hb ⊢
  exact joint_extended (p := p ∘ v) h₁ h₂ hu (Filter.Eventually.of_forall htv) hF hb

end

end Grothe.LowerAnalytic.HalfTilt
