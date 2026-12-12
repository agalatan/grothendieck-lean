import Grothe.LowerAnalytic.HalfTiltTensor
import Grothe.LowerAnalytic.HalfTiltSquare
import Grothe.LowerAnalytic.HalfTiltRescale

/-!
# A uniform finite approximation to the Rice benchmark

The square contributes four identical quadrants of area 36. Restoring
the density normalization multiplies the quadrature error by 144/√π.
The tail estimate already includes its normalization.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real

private theorem square_mean (a b v : ℝ) :
    √π * (∫ z in square, flatScore a b v z ∂gaussC) =
      144 / √π * ((∫ x in (0 : ℝ)..6, ∫ y in (0 : ℝ)..6, densityKernel a b v x y) / 36) := by
  have hm : Measurable (flatScore a b v) := by unfold flatScore; fun_prop
  have hc : Continuous (densityKernel a b v).uncurry := by
    unfold Function.uncurry densityKernel
    fun_prop
  have he (x y : ℝ) :
      exp (-Complex.normSq ⟨x,y⟩) * flatScore a b v ⟨x,y⟩ = densityKernel a b v x y := by
    simp only [flatScore, densityKernel, Complex.normSq_apply]
    rw [mul_left_comm, ← Real.exp_add]
    congr 2
    ring
  rw [square_integral hm hc (fun x y ↦ by simp only [densityKernel, neg_sq])
    (fun x y ↦ by simp only [densityKernel, neg_sq]) he]
  ring

private theorem scale_error {x y : ℝ} (h : |x - y| ≤ 352 / 10^14) :
    |144 / √π * x - 144 / √π * y| ≤ 82 * (352 / 10^14) := by
  have hp : 44 / 25 ≤ √π := (Real.le_sqrt (by norm_num) pi_pos.le).mpr
    (by linarith only [Real.pi_gt_d20])
  have hc : 144 / √π ≤ 82 := (div_le_iff₀ (by positivity)).mpr (by linarith only [hp])
  rw [← mul_sub, abs_mul, abs_of_nonneg (by positivity : 0 ≤ 144 / √π)]
  exact mul_le_mul hc h (abs_nonneg _) (by norm_num)

/-- Absolute error of the finite two-dimensional rule throughout the parameter window. -/
theorem rice_approx {l b v : ℝ} (h : Window (l - 2 * b) b v) :
    |rice l b v - 144 / √π * rule 10 (fun y ↦ rule 20 (fun x ↦
      densityKernel (l - 2 * b) b v x y))| ≤ 295 / 10^12 := by
  have hs := square_error (flatScore_int h.ha h.ha' h.hb h.hb' h.hv.le h.hv')
    (flatScore_nonneg (by linarith only [h.ha]) h.hb h.hv.le)
    (flatScore_le h.ha h.ha' h.hb h.hb' h.hv.le h.hv')
  rw [square_mean] at hs
  rw [rice_flat h.ha h.ha' h.hb h.hb' h.hv h.hv']
  exact (abs_sub_le _ _ _).trans
    ((add_le_add hs (scale_error (tensor_error h))).trans (by norm_num))

end Grothe.LowerAnalytic.HalfTilt
