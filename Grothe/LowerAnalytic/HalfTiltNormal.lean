import Grothe.LowerAnalytic.Gaussian

/-!
# Fourth and sixth moments of the standard real Gaussian

Apply the scalar Stein identity to a monomial to reduce its Gaussian
moment by two degrees.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory ProbabilityTheory

private theorem moment_step (k : ℕ) :
    (∫ x, x^(k+2) ∂gaussianReal 0 1) =
      ((k+1 : ℕ) : ℝ) * ∫ x, x^k ∂gaussianReal 0 1 := by
  have hi : Integrable (fun x : ℝ ↦ x * x^(k+1)) (gaussianReal 0 1) := by
    simpa only [pow_succ' _ (k+1)] using integrable_pow_gaussian (k+2)
  have h := stein_scalar (f := fun x ↦ x^(k+1))
    (f' := fun x ↦ ((k+1 : ℕ) : ℝ) * x^k)
    (fun x ↦ by simpa only [Nat.add_sub_cancel] using hasDerivAt_pow (k+1) x)
    (integrable_pow_gaussian (k+1)) ((integrable_pow_gaussian k).const_mul _) hi
  rw [integral_const_mul] at h
  simpa only [pow_succ' _ (k+1)] using h

theorem normal_four_int : Integrable (fun x : ℝ ↦ x^4) (gaussianReal 0 1) :=
  integrable_pow_gaussian 4

theorem normal_six_int : Integrable (fun x : ℝ ↦ x^6) (gaussianReal 0 1) :=
  integrable_pow_gaussian 6

theorem normal_four : (∫ x, x^4 ∂gaussianReal 0 1) = 3 := by
  rw [moment_step 2, moment_step 0]
  norm_num

theorem normal_six : (∫ x, x^6 ∂gaussianReal 0 1) = 15 := by
  rw [moment_step 4, normal_four]
  norm_num

end Grothe.LowerAnalytic.HalfTilt
