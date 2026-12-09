import Grothe.LowerAnalytic.CapPolar
import Grothe.LowerAnalytic.HalfTiltSliceChangeCore

/-!
# Transport of the complex Gaussian by the visible cubic

The density of the image is the original Gaussian density at the inverse point
times the reciprocal real Jacobian. The change of variables applies to arbitrary
measurable integrands integrable against the original Gaussian.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open MeasureTheory Real

private theorem weighted_integrable {F : ℂ → ℝ} (hm : Measurable F) (hi : Integrable F gaussC) :
    Integrable (fun z : ℂ ↦ π⁻¹ * exp (-Complex.normSq z) * F z) := by
  -- Adding one also certifies integrability when the Gaussian integral of |F| vanishes.
  have h : Integrable (fun z : ℂ ↦ π⁻¹ * exp (-Complex.normSq z) * (|F z| + 1)) := by
    apply Integrable.of_integral_ne_zero
    rw [← integral_gaussC_eq_volume (fun z ↦ |F z| + 1) (hm.abs.add measurable_const),
      integral_add hi.abs (integrable_const 1), integral_const, probReal_univ, one_smul]
    exact (add_pos_of_nonneg_of_pos (integral_nonneg fun _ ↦ abs_nonneg _) zero_lt_one).ne'
  refine h.mono' (by fun_prop) (Filter.Eventually.of_forall fun z ↦ ?_)
  rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (by positivity : 0 ≤ π⁻¹ * exp (-Complex.normSq z))]
  exact mul_le_mul_of_nonneg_left (le_add_of_nonneg_right zero_le_one) (by positivity)

/-- Radial substitution by the visible cubic, including integrability of the pullback. -/
theorem Good.integral_change {P : SliceParam} (h : P.Good) {F : ℂ → ℝ}
    (hm : Measurable F) (hi : Integrable F gaussC) :
    let T := fun w : ℂ ↦
      let t := h.order.symm (Complex.normSq w)
      π⁻¹ * exp (-t) * P.jac t * F (w / (P.A t : ℂ))
    Integrable T ∧ (∫ z, F z ∂gaussC) = ∫ w, T w := by
  intro T
  have he : (fun w : ℂ ↦
      let t := h.order.symm (Complex.normSq w)
      P.jac t * (π⁻¹ * exp (-Complex.normSq (w / (P.A t : ℂ))) * F (w / (P.A t : ℂ)))) = T := by
    funext w
    dsimp only [T]
    rw [h.inverse_normSq]
    ring
  have hw := h.volume_change (weighted_integrable hm hi)
  dsimp only at hw
  rw [he] at hw
  rw [integral_gaussC_eq_volume F hm]
  exact hw

end Grothe.LowerAnalytic.HalfTilt.SliceParam
