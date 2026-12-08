import Grothe.LowerAnalytic.HalfTilt
import Grothe.LowerAnalytic.HalfTiltExtended

/-!
# Joint Cauchy estimate for the extended Row 6 comparison

The weight and the two kernels use the full radial variable `v`, while
the probe contributes only `c²‖P‖²` in the numerator. The integrated
estimate of Appendix A can therefore be used after the Gaussian integration
by parts. The density derivative `p` here includes the factor π.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

open MeasureTheory Real

namespace Grothe.LowerAnalytic.HalfTilt

/-- Only the combined kernel with the smaller numerator needs to be integrable.
The individual responses can depend on the same Gaussian coordinates. -/
theorem joint_extended {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω}
    {c : ℝ} {A P : Ω → ℂ} {v k₁ k₂ p : Ω → ℝ}
    (h₁ : Direction Budget.extended ν c A P v k₁)
    (h₂ : Direction Budget.extended ν c A P v k₂)
    (hu : 2 * c ^ 2 ≤ Budget.extended.limit) (hv : ∀ᵐ x ∂ν, c ^ 2 * ‖P x‖ ^ 2 ≤ v x)
    (hi : Integrable (fun x ↦ ‖A x‖ ^ 2 *
      (c ^ 2 * ‖P x‖ ^ 2 * extendedKernel (v x) (k₁ x) (k₂ x))) ν)
    (hk : (∫ x, ‖A x‖ ^ 2 * (c ^ 2 * ‖P x‖ ^ 2 *
      extendedKernel (v x) (k₁ x) (k₂ x)) ∂ν) ≤ 0.274 * ∫ x, ‖A x‖ ^ 2 * p x ∂ν) :
    π ^ 2 * c ^ 4 / 8 * (h₁.response ^ 2 + h₂.response ^ 2) ≤
      0.274 * (c ^ 4 / 3 * ∫ x, ‖A x‖ ^ 2 * p x ∂ν) := by
  obtain ⟨g₁, hi₁, hr₁, hg₁⟩ := h₁.exists_minorant hu hv
  obtain ⟨g₂, hi₂, hr₂, hg₂⟩ := h₂.exists_minorant hu hv
  have hs : 0 ≤ 3 * π ^ 2 / 16 := by positivity
  have h := integral_mono_ae ((hi₁.add hi₂).const_mul (3 * π ^ 2 / 16)) hi (by
    filter_upwards [hg₁, hg₂] with x hx hy
    simp only [Pi.add_apply, extendedKernel]
    rw [← div_div]
    convert mul_le_mul_of_nonneg_left (add_le_add hx hy) hs using 1
    ring)
  rw [integral_const_mul, integral_add' hi₁ hi₂] at h
  have hj := (mul_le_mul_of_nonneg_left (add_le_add hr₁ hr₂) hs).trans (h.trans hk)
  convert mul_le_mul_of_nonneg_left hj (by positivity : 0 ≤ c ^ 4 / 3) using 1 <;> ring

end Grothe.LowerAnalytic.HalfTilt
