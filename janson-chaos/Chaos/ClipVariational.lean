import Mathlib

/-!
# From one-dimensional clipping to radial clipping

Testing the scalar variational identity with the product of a radial and an
angular weight works for any angular law. The scale is chosen to match both
the linear term and the quadratic cost.

Agent-ID: codex-a6e3 · #1251
-/

open MeasureTheory

noncomputable section

namespace Chaos.AngularClip

/-- Unit-threshold clipped quadratic on nonnegative arguments. -/
def clip (x : ℝ) : ℝ := x ^ 2 - max (x - 1) 0 ^ 2

@[fun_prop] theorem continuous_clip : Continuous clip := by
  unfold clip
  fun_prop

theorem clip_nonneg (x : ℝ) : 0 ≤ clip x := by
  unfold clip
  rcases le_total (x - 1) 0 with h | h
  · rw [max_eq_right h]
    nlinarith
  · rw [max_eq_left h]
    nlinarith

theorem clip_le_sq (x : ℝ) : clip x ≤ x ^ 2 := sub_le_self _ (sq_nonneg _)

/-- Test the clipped quadratic at any admissible weight. -/
theorem test_le_clip {w : ℝ} (hw : w ≤ 1) (x : ℝ) : 2 * x * w - w ^ 2 ≤ clip x := by
  unfold clip
  rcases le_total (x - 1) 0 with h | h
  · rw [max_eq_right h]
    nlinarith [sq_nonneg (x - w)]
  · rw [max_eq_left h]
    nlinarith [mul_nonneg h (sub_nonneg.mpr hw), sq_nonneg (1 - w)]

/-- A measurable angular test with mixed moment `a` and second moment `b`
turns an average of scalar clips into a radial majorant. -/
theorem angular_clipping {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    {p w : Ω → ℝ} {a b x : ℝ} (ha : 0 < a) (hx : 0 ≤ x)
    (hw : ∀ t, w t ∈ Set.Icc (0 : ℝ) 1)
    (hpw : Integrable (fun t ↦ p t * w t) μ)
    (hww : Integrable (fun t ↦ w t ^ 2) μ)
    (hc : Integrable (fun t ↦ clip (b / a * x * p t)) μ)
    (hA : (∫ t, p t * w t ∂μ) = a) (hB : (∫ t, w t ^ 2 ∂μ) = b) :
    b * clip x ≤ ∫ t, clip (b / a * x * p t) ∂μ := by
  let y := min 1 x
  have hy : 0 ≤ y := le_min zero_le_one hx
  have he : clip x = 2 * x * y - y ^ 2 := by
    unfold clip y
    rcases le_total x 1 with h | h
    · rw [min_eq_right h, max_eq_right (sub_nonpos.mpr h)]
      ring
    · rw [min_eq_left h, max_eq_left (sub_nonneg.mpr h)]
      ring
  have hi := hpw.const_mul (2 * (b / a) * x * y)
  have hj := hww.const_mul (y ^ 2)
  calc
    b * clip x = ∫ t, 2 * (b / a) * x * y * (p t * w t) - y ^ 2 * w t ^ 2 ∂μ := by
      rw [integral_sub hi hj, integral_const_mul, integral_const_mul, hA, hB, he]
      field_simp
    _ ≤ _ := by
      apply integral_mono (hi.sub' hj) hc
      intro t
      have ht : y * w t ≤ 1 :=
        (mul_le_of_le_one_right hy (hw t).2).trans (min_le_left _ _)
      exact le_trans (le_of_eq (by ring)) (test_le_clip ht (b / a * x * p t))

end Chaos.AngularClip
