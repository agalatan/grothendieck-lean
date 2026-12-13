import Grothe.LowerAnalytic.HalfTiltHolomorphicDeficit
import Grothe.LowerAnalytic.HalfTiltHolomorphicExtend
import Grothe.LowerAnalytic.RadialTail.Ratio
import Grothe.LowerAnalytic.RadialTail.Gaussian

/-!
# The rational test on the scalar cubic flow

The signed kernel is integrable against the same positive measure as the
visible modulus kernel. The powers of the standard deviation on the two
sides of the identity agree, even though the profiles have different signs.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Test

open MeasureTheory ProbabilityTheory MvPolynomial Real
open Grothe.LowerAnalytic.HalfTilt.Holomorphic

def profile {a : ℝ} (ha : 0 < a) : RightProfile where
  h := h a
  d := d a
  d₂ := d₂ a
  d₃ := d₃ a
  first _ hs := (dh ha hs).hasDerivWithinAt
  second _ hs := (dd ha hs).hasDerivWithinAt
  third _ hs := (dd₂ ha hs).hasDerivWithinAt
  cont := continuous ha
  bound := bound a
  b₀ _ hs := (bounded ha hs).1
  b₁ _ hs := (bounded ha hs).2.1
  b₂ _ hs := (bounded ha hs).2.2.1
  b₃ _ hs := (bounded ha hs).2.2.2

private theorem density {a : ℝ} (ha : 0 < a) (v : ℝ) (hv : 0 ≤ v) :
    (profile ha).extend.d v = -(π*kernel a v)/π := by
  have he : (profile ha).extend.d v = (profile ha).d v := ite_eq_left hv
  rw [he]
  change d a v = _
  rw [kernel_eq]
  field_simp

variable {n : ℕ} (F : MvPolynomial (Fin n) ℝ) (hF : ouL F = -(3*F))
  (hn : (∫ x, eval x F ^ 2 ∂stdGaussian n) = 1) {a c : ℝ}

include hn in
theorem identity (ha : 0 < a) (hc : 0 < c) :
    let r := reference F hF
    Integrable (fun z ↦ kernel a (r.argument c z)) r.sigma ∧
    (∫ x, Probe.ratio a (c*x) ∂gaussianReal 0 1) -
      (∫ x, Probe.ratio a (c*eval x F) ∂stdGaussian n) =
        c^4/3 * ∫ z, kernel a (r.argument c z) ∂r.sigma := by
  let r := reference F hF
  have h₂ (y : ℝ) :
      HasDerivAt (deriv a c) (-2*c*(profile ha).extend.h (c^2*y^2)) y := by
    rw [RightProfile.extend_h _ (by positivity)]
    exact second ha c y
  obtain ⟨hi,he⟩ := deficit_identity F hF hn (profile ha).extend c (potential a c)
    (deriv a c) (fun v ↦ π*kernel a v) (origin a c) (first ha hc) h₂ (density ha)
  have hp := Real.pi_ne_zero
  refine ⟨(hi.const_mul π⁻¹).congr ?_, ?_⟩
  · filter_upwards with z
    dsimp only [Function.comp_apply,r]
    field_simp
  · simp only [potential,integral_div,integral_neg,integral_const_mul] at he
    unfold Probe.ratio
    field_simp at he
    simp only [mul_pow]
    linarith only [he]

def reward (x : ℝ) : ℝ := 0.095*Probe.ratio 0.01 x + 0.895*Probe.ratio 0.126025 x

private theorem finite {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ] {X : Ω → ℝ} (hm : Measurable X) (ha : 0 < a) :
    Integrable (fun x ↦ Probe.ratio a (X x)) μ := by
  have hm' : Measurable (fun x ↦ Probe.ratio a (X x)) := by unfold Probe.ratio; fun_prop
  refine (integrable_const (1:ℝ)).mono' hm'.aestronglyMeasurable ?_
  filter_upwards with x
  rw [Probe.ratio,Real.norm_eq_abs,abs_of_nonneg (by positivity)]
  exact (div_le_one (by positivity)).mpr (by linarith)

private theorem expectation_eq (hc : 0 < c) :
    Probe.expectation (2*c^2) = 0.095*(∫ x, Probe.ratio 0.01 (c*x) ∂gaussianReal 0 1) +
      0.895*(∫ x, Probe.ratio 0.126025 (c*x) ∂gaussianReal 0 1) := by
  have he {a b : ℝ} (ha : 0 < a) (hb : b = 2*a) (x : ℝ) :
      Probe.ratio (b/(2*c^2)) x = Probe.ratio a (c*x) := by
    subst b
    unfold Probe.ratio
    have hu : 0 < 2*a/(2*c^2)+x^2 := by positivity
    have hv : 0 < a+(c*x)^2 := by positivity
    rw [div_eq_div_iff hu.ne' hv.ne']
    field_simp
  simp_rw [Probe.expectation,he (by norm_num : (0:ℝ) < 0.01)
    (by norm_num : (0.02:ℝ) = 2*0.01),he (by norm_num : (0:ℝ) < 0.126025)
    (by norm_num : (0.25205:ℝ) = 2*0.126025)]

include hn in
theorem combined_identity (hc : 0 < c) :
    let r := reference F hF
    Integrable (fun z ↦ combined (r.argument c z)) r.sigma ∧
    Probe.expectation (2*c^2) - (∫ x, reward (c*eval x F) ∂stdGaussian n) =
      c^4/3 * ∫ z, combined (r.argument c z) ∂r.sigma := by
  have ha : (0:ℝ) < 0.01 := by norm_num
  have hb : (0:ℝ) < 0.126025 := by norm_num
  obtain ⟨hi,he⟩ := identity F hF hn ha hc
  obtain ⟨hj,hf⟩ := identity F hF hn hb hc
  have hm : Measurable (fun x ↦ c*eval x F) :=
    measurable_const.mul (MvPolynomial.continuous_eval F).measurable
  refine ⟨(hi.const_mul 0.095).add (hj.const_mul 0.895), ?_⟩
  simp only [reward,combined]
  rw [expectation_eq hc,integral_add ((finite hm ha).const_mul _) ((finite hm hb).const_mul _),
    integral_add (hi.const_mul _) (hj.const_mul _)]
  simp only [integral_const_mul]
  linear_combination 0.095*he + 0.895*hf

end Grothe.LowerAnalytic.RadialTail.Test
