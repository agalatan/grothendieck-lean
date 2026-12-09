import Grothe.LowerAnalytic.HalfTiltSlicePrimitives
import Grothe.LowerAnalytic.HalfTiltSlicePlane

/-!
# From planar weights to the two scalar laws

The second harmonic is the difference of the two squared Cartesian
coordinates. Its projection therefore needs the transverse moment and
the radial moment already used for the first weight.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic Set MeasureTheory Real Filter

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

def weight₁ (t _ : ℝ) : ℝ := t - 1/2
def weight₂ (P : SliceParam) (t y : ℝ) : ℝ :=
  (t - 2*y*P.invSq t)/√2 + P.rho/2

theorem Good.weight₁_eq (h : P.Good) (hv : 0 ≤ v) :
    h.weighted weight₁ v = h.law₁ v := by
  have he (y : ℝ) : h.eval P.jac v y * weight₁ (h.radius v y) (y^2) =
      h.eval P.radialWeight v y - h.eval P.jac v y / 2 := by
    unfold eval weight₁ radialWeight
    ring
  unfold weighted law₁
  simp_rw [he]
  rw [integral_sub (h.eval_integrable P.radial_raw hv) ((h.eval_integrable .jac hv).div_const 2),
    integral_div]
  unfold project
  ring

theorem Good.weight₂_eq (h : P.Good) (hv : 0 ≤ v) :
    h.weighted P.weight₂ v = h.law₂ v := by
  have he (y : ℝ) : h.eval P.jac v y * P.weight₂ (h.radius v y) (y^2) =
      (h.eval P.radialWeight v y - 2 * (y^2 * h.eval P.widthWeight v y))/√2 +
      ((P.rho : ℝ)/2) * h.eval P.jac v y := by
    unfold eval weight₂ radialWeight widthWeight
    ring
  have ha := h.eval_integrable P.radial_raw hv
  have hb := (h.transverse_int P.width_raw hv).const_mul 2
  have hc := (h.eval_integrable .jac hv).const_mul ((P.rho : ℝ)/2)
  unfold weighted law₂
  simp_rw [he]
  rw [integral_add ((ha.sub' hb).div_const (√2)) hc, integral_div, integral_sub ha hb,
    integral_const_mul, integral_const_mul]
  unfold project transverse
  ring

theorem Good.inverse_weight₂ (h : P.Good) (w : ℂ) :
    ((w / (P.A (h.order.symm (Complex.normSq w)) : ℂ))^2).re / √2 + P.rho/2 =
      P.weight₂ (h.order.symm (Complex.normSq w)) (w.im^2) := by
  have he (z : ℂ) : (z^2).re = Complex.normSq z - 2*z.im^2 := by
    rw [sq, Complex.mul_re, Complex.normSq_apply]
    ring
  rw [he, h.inverse_normSq, Complex.div_ofReal_im, weight₂, invSq]
  simp only [div_eq_mul_inv]
  ring

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
