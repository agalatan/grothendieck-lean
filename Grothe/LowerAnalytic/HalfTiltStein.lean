import Grothe.LowerAnalytic.Gaussian
import Grothe.LowerAnalytic.HalfTiltKnots

/-!
# Gaussian integration by parts across finitely many knots

Multiplication by the standard normal density turns the Stein expression
into the derivative of a continuous compactly supported function away
from the same exceptional set.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory ProbabilityTheory

theorem gaussian_finite_knots {F g : ℝ → ℝ} (hc : Continuous F)
    (hi : Integrable (fun x => g x - x * F x) (gaussianReal 0 1))
    (s : Set ℝ) (hs : s.Finite) (hd : ∀ x ∉ s, HasDerivAt F (g x) x)
    {R : ℝ} (hR : 0 < R) (hf : ∀ x : ℝ, R ≤ |x| → F x = 0)
    (hg : ∀ x : ℝ, R ≤ |x| → g x = 0) :
    (∫ x, g x - x * F x ∂gaussianReal 0 1) = 0 := by
  have hρ : Continuous (gaussianPDFReal 0 1) :=
    continuous_iff_continuousAt.mpr fun x => (hasDerivAt_gaussianPDFReal x).continuousAt
  rw [integral_gaussianReal_eq_integral_smul one_ne_zero]
  simp only [smul_eq_mul]
  refine integral_finite_knots (hρ.mul hc) ((integrable_gaussian_iff _).mp hi) s hs ?_ hR ?_ ?_
  · intro x hx
    convert (hasDerivAt_gaussianPDFReal x).mul (hd x hx) using 1
    ring
  · intro x hx
    rw [Pi.mul_apply, hf x hx, mul_zero]
  · intro x hx
    rw [hf x hx, hg x hx, mul_zero, sub_zero, mul_zero]

end Grothe.LowerAnalytic.HalfTilt
