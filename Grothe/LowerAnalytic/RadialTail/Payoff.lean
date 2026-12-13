import Grothe.LowerAnalytic.RadialTail.Assembly
import Grothe.LowerAnalytic.RadialTail.Gaussian
import Grothe.LowerAnalytic.RadialTail.Integral
import Grothe.LowerAnalytic.RadialTail.Kernel

/-!
# From the integrated phase comparison to a central interval

For both scalar tests the Gaussian integration by parts formula uses the same
positive measure and argument. Their kernels can therefore be compared before
eliminating the actual variance.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail

open MeasureTheory
open scoped ComplexConjugate

/-- Subtract the rational test from the modulus deficit on its reference measure.
Here r z is the inverse squared-radius map in the visible marginal at S z. -/
theorem law {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    {S : Ω → ℝ} {r : Ω → ℝ → ℝ} {c D G L J : ℝ}
    (hS : ∀ z, 0 ≤ S z) (hr : ∀ z, Density.Radius (S z) (r z))
    (hf : Integrable (fun z ↦ Density.tail (r z) 0) μ)
    (hg : Integrable (fun z ↦ combined (S z)) μ)
    (hm : D = c^4/3 * ∫ z, Density.tail (r z) 0 ∂μ)
    (ht : G-J = c^4/3 * ∫ z, combined (S z) ∂μ)
    (hl : J-0.0001 ≤ L) :
    0 ≤ D ∧ G-0.0001-690*D ≤ L := by
  have hc : 0 ≤ c^4/3 := by positivity
  have hu := integral_mono hg (hf.const_mul 690)
    (fun z ↦ Density.bound (hS z) (hr z))
  rw [integral_const_mul] at hu
  refine ⟨?_, ?_⟩
  · rw [hm]
    apply mul_nonneg hc
    exact integral_nonneg (fun z ↦ setIntegral_nonneg measurableSet_Ioi
      (fun y _ ↦ Density.nonneg ((hr z).pos y)))
  rw [hm]
  linarith only [ht, hl, mul_le_mul_of_nonneg_left hu hc]

/-- At variance zero the normal test is zero. Its reciprocal-parameter
expression is only used for positive variances. -/
def benchmark (v : ℝ) : ℝ := if v = 0 then 0 else Probe.expectation v

theorem benchmark_low {v : ℝ} (hv : 0.04 ≤ v) : 0.14487 ≤ benchmark v := by
  rw [benchmark, ite_eq_right (by linarith)]
  exact Probe.gaussian_bounds.1.trans (Probe.expectation_mono (by norm_num) hv)

theorem benchmark_high {v : ℝ} (hv : 0.0406 ≤ v) : 0.14623 ≤ benchmark v := by
  rw [benchmark, ite_eq_right (by linarith)]
  exact Probe.gaussian_bounds.2.trans (Probe.expectation_mono (by norm_num) hv)

/-- The remote test is shifted by e R/m. Varying the test on the nonremote
orthogonal complement costs H/e. The original signed estimate is retained. -/
theorem central_supports {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ] {a b f g : Ω → ℂ}
    {i : Central} (hi : i ∈ central) {t q z H k y v Y p : ℝ}
    (hp : 0 ≤ p) (h₀ : priceAt i.b v Y) (h₁ : priceAt inside v Y)
    (h₂ : priceAt outer v Y) (h₃ : y ≤ raw i t q z v Y + i.b.residual*H)
    (ha : TrialField μ a) (hb : TrialField μ b)
    (hf : Measurable f) (hg : Measurable g)
    (hu : ∀ᵐ x ∂μ, ‖f x‖ = 1) (hw : ∀ᵐ x ∂μ, ‖g x‖ = 1)
    (hk : k = ∫ x, separation (f x) (g x) ∂μ)
    (he : y = base i.b t q z +
      i.b.scale*((∫ x, (conj (a x)*f x).re + (conj (b x)*g x).re ∂μ) -
        (i.b.scale : ℝ)/e*v) + H/e - p)
    (hy : 0 ≤ Y - ∫ x, ‖a x‖ + ‖b x‖ ∂μ)
    (hl : benchmark v - 0.0001 - 690*(Y - ∫ x, ‖a x‖ + ‖b x‖ ∂μ) ≤
      ∫ x, separation (ph (a x)) (ph (b x)) ∂μ) :
    supports i t q z H k y := by
  obtain ⟨_,_,hm,_,_,hc,hc',_⟩ := of_decide_eq_true (List.all_eq_true.mp arithmetic.1 i hi)
  have hc₁ : (0 : ℝ) ≤ i.alpha := by exact_mod_cast hc
  have hc₂ : (i.alpha : ℝ) ≤ 0.00144 := by
    have := (Rat.cast_le (K := ℝ)).mpr hc'
    push_cast at this
    exact this
  have hm' : (0 : ℝ) ≤ i.b.scale := by exact_mod_cast (zero_le_one.trans hm)
  have hs := integral_support ha hb hf hg hu hw hc₁ hc₂ (sub_nonneg.mp hy) hl
  refine ⟨v,Y,benchmark v,h₀,h₁,h₂,benchmark_low,benchmark_high,h₃,?_⟩
  rw [hk, raw]
  linarith only [hp, he, mul_le_mul_of_nonneg_left hs hm']

end Grothe.LowerAnalytic.RadialTail
