import Grothe.LowerAnalytic.HalfTiltHolomorphicResponse

/-!
# Physical dilation of the inserted response

Replacing h(s) by c h(c²s) extracts precisely c³ from the radial kernel.
The coefficient of ℓ″ in the physical variable is u = 2c².

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory ProbabilityTheory
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Profile

variable (p : Profile)

private lemma scale_bound {u : ℝ → ℝ} (hu : ∀ t, |u t| ≤ p.bound)
    {a b : ℝ} (ha : |a| ≤ b) (t : ℝ) : |a * u t| ≤ b * p.bound := by
  rw [abs_mul]
  exact mul_le_mul ha (hu _) (abs_nonneg _) ((abs_nonneg _).trans ha)

private def scaleSum (c : ℝ) := |c| + |c^3| + |c^5| + |c^7|

def dilate (c : ℝ) : Profile where
  h s := c * p.h (c^2 * s)
  d s := c^3 * p.d (c^2 * s)
  d₂ s := c^5 * p.d₂ (c^2 * s)
  d₃ s := c^7 * p.d₃ (c^2 * s)
  first s := by
    refine (((p.first _).comp s ((hasDerivAt_id' s).const_mul (c^2))).const_mul c).congr_deriv ?_
    ring
  second s := by
    refine (((p.second _).comp s ((hasDerivAt_id' s).const_mul (c^2))).const_mul
      (c^3)).congr_deriv ?_
    ring
  third s := by
    refine (((p.third _).comp s ((hasDerivAt_id' s).const_mul (c^2))).const_mul
      (c^5)).congr_deriv ?_
    ring
  cont := by have := p.cont; fun_prop
  bound := scaleSum c * p.bound
  b₀ s := p.scale_bound p.b₀ (a := c) (by unfold scaleSum; linarith [abs_nonneg (c^3), abs_nonneg (c^5), abs_nonneg (c^7)]) _
  b₁ s := p.scale_bound p.b₁ (a := c^3) (by unfold scaleSum; linarith [abs_nonneg c, abs_nonneg (c^5), abs_nonneg (c^7)]) _
  b₂ s := p.scale_bound p.b₂ (a := c^5) (by unfold scaleSum; linarith [abs_nonneg c, abs_nonneg (c^3), abs_nonneg (c^7)]) _
  b₃ s := p.scale_bound p.b₃ (a := c^7) (by unfold scaleSum; linarith [abs_nonneg c, abs_nonneg (c^3), abs_nonneg (c^5)]) _

/-- Kernel in the physical argument v, at energy u. -/
def physical (v u : ℝ) := p.ell' v - u * p.ell'' v - p.d v

theorem dilate_kernel (c s : ℝ) :
    (p.dilate c).kernel s = c^3 * p.physical (c^2 * s) (2*c^2) := by
  simp only [kernel, physical, ell', ell'', dilate]
  ring

theorem smooth_dilate (c s : ℝ) :
    smooth (p.dilate c).kernel s =
      c^3 * ∫ z, p.physical (c^2 * (s + z^2)) (2*c^2) ∂gaussianReal 0 1 := by
  simp only [smooth, p.dilate_kernel, integral_const_mul]

/-- The polarized identity with the physical kernel and the exact c³
normalization. H need only have weighted degree at most one. -/
theorem inserted {n : ℕ} (f : Flow (n+1)) (c : ℝ) (F H : (Fin n → ℝ) → ℝ)
    {j : Fin (n+1)} (hs : f.RealSection F H j)
    (ht : f.test = (p.dilate c).test) (hd : WDeg f.w 1 f.H) :
    (∫ x, H x * F x * (-2 * (c * p.h (c^2 * F x ^ 2))) ∂stdGaussian n) =
      ((c : ℂ)^3 * ∫ r in (0 : ℝ)..1, (r : ℂ) * ∫ x,
        f.liftedH r x * conj (f.liftedA r x) * f.liftedP r x *
          ((∫ z, p.physical (c^2 * (‖f.liftedP r x‖^2 + z^2)) (2*c^2)
            ∂gaussianReal 0 1 : ℝ) : ℂ) ∂law (n+1)).re := by
  refine (f.response (p.dilate c) F H hs ht hd).trans ?_
  rw [← intervalIntegral.integral_const_mul]
  refine congrArg Complex.re (intervalIntegral.integral_congr fun r _ ↦ ?_)
  rw [mul_left_comm ((c : ℂ)^3) (r : ℂ), ← integral_const_mul ((c : ℂ)^3)]
  refine congrArg ((r : ℂ) * ·) (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_))
  dsimp only
  rw [p.smooth_dilate, Complex.ofReal_mul, Complex.ofReal_pow]
  ring

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Profile
