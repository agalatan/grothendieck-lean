import Grothe.Lower.Basic
import Mathlib.Analysis.Real.Sqrt

/-!
# Interpolation of the radial test

A chord of the comparison function on [l,1.05 l] loses at most 0.000075.
The proof factors the tangent error using the two square roots. The same
estimate works on every positive mesh interval.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open Real

def point (r s : ℝ) : ℝ := 1-r/√(r^2+s)
def model (s : ℝ) : ℝ := 0.095*point 0.1 s + 0.895*point 0.355 s
def slope (r s : ℝ) : ℝ := r/(2*√(r^2+s)^3)

private lemma curvature {l r z : ℝ} (hl : 0 < l) (hz : 0 < z) (he : z^2 = r^2+l) :
    3*r/(8*z^5) ≤ 0.12/l^2 := by
  have ha : 0 ≤ 7*z^2-5*r^2 := by nlinarith
  have hb : 0 ≤ 5*r^2+z^2-4*r*z := by linarith only [sq_nonneg (2*r-z), sq_nonneg r]
  have hc : 4*r*z*l^2 ≤ 1.28*z^6 := by
    have hh := add_nonneg (mul_nonneg hb (sq_nonneg l))
      (mul_nonneg (sq_nonneg (r^2-0.2*z^2)) ha)
    rw [show l = z^2-r^2 by linarith only [he]] at hh ⊢
    linarith only [hh]
  rw [div_le_div_iff₀ (by positivity) (by positivity)]
  apply le_of_mul_le_mul_left _ hz
  linarith only [hc]

private lemma tangent_aux {x y z r l : ℝ} (hl : 0 < l) (hr : 0 < r)
    (hz : 0 < z) (hz' : z^2 = r^2+l) (hx : z ≤ x) (hy : z ≤ y) :
    1-r/x + r/(2*x^3)*(y^2-x^2) - (1-r/y) ≤ 0.12/l^2 * (y^2-x^2)^2 := by
  have hx' := hz.trans_le hx
  have hy' := hz.trans_le hy
  have ha : 1/x^3 + 2/(x^2*y) ≤ 1/z^3 + 2/(z^2*z) := by gcongr
  have hb : (y-x)^2*(2*z)^2 ≤ (y^2-x^2)^2 := by
    rw [sq_sub_sq y x, mul_pow (y+x), mul_comm ((y+x)^2)]
    exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) (by linarith) 2)
      (sq_nonneg _)
  calc
    _ = r/2*(y-x)^2*(1/x^3+2/(x^2*y)) := by field_simp; ring
    _ ≤ r/2*(y-x)^2*(1/z^3+2/(z^2*z)) := mul_le_mul_of_nonneg_left ha (by positivity)
    _ = 3*r/(8*z^5)*((y-x)^2*(2*z)^2) := by field_simp; ring
    _ ≤ 3*r/(8*z^5)*(y^2-x^2)^2 := mul_le_mul_of_nonneg_left hb (by positivity)
    _ ≤ _ := mul_le_mul_of_nonneg_right (curvature hl hz hz') (sq_nonneg _)

lemma tangent {l s t r : ℝ} (hl : 0 < l) (hs : l ≤ s) (ht : l ≤ t) (hr : 0 < r) :
    point r s + slope r s*(t-s) - point r t ≤ 0.12/l^2*(t-s)^2 := by
  have hs' := hl.trans_le hs
  have ht' := hl.trans_le ht
  have h := tangent_aux (z := √(r^2+l)) (x := √(r^2+s)) (y := √(r^2+t))
    hl hr (by positivity) (sq_sqrt (by positivity))
    (sqrt_le_sqrt (by linarith)) (sqrt_le_sqrt (by linarith))
  rw [sq_sqrt (by positivity), sq_sqrt (by positivity), add_sub_add_left_eq_sub] at h
  exact h

theorem chord {l s u r w : ℝ} (hl : 0 < l) (hs : l ≤ s) (hu : s ≤ u)
    (hu' : u ≤ 1.05*l) (hr : 0 < r) (hw : 0 ≤ w) (hw' : w ≤ 1)
    (he : s = w*l+(1-w)*u) :
    point r s ≤ w*point r l+(1-w)*point r u + 0.000075 := by
  have h₁ := mul_le_mul_of_nonneg_left (tangent hl hs le_rfl hr) hw
  have h₂ := mul_le_mul_of_nonneg_left (tangent hl hs (hs.trans hu) hr) (sub_nonneg.mpr hw')
  have hh : w*(l-s)^2+(1-w)*(u-s)^2 ≤ (0.025*l)^2 := by
    have hh := pow_le_pow_left₀ (sub_nonneg.mpr (hs.trans hu))
      (show u-l ≤ 0.05*l by linarith only [hu']) 2
    rw [he]
    linarith only [hh, sq_nonneg ((2*w-1)*(u-l))]
  have hc : 0.12/l^2*(w*(l-s)^2+(1-w)*(u-s)^2) ≤ 0.000075 := by
    refine (mul_le_mul_of_nonneg_left hh (by positivity : 0 ≤ 0.12/l^2)).trans_eq ?_
    field_simp
    ring
  have he' := congrArg (fun x ↦ slope r s*x) he
  linarith only [h₁,h₂,hc,he']

theorem interpolate {l s u w : ℝ} {K : ℝ → ℝ} (hl : 0 < l) (hs : l ≤ s) (hu : s ≤ u)
    (hu' : u ≤ 1.05*l) (hw : 0 ≤ w) (hw' : w ≤ 1) (he : s = w*l+(1-w)*u)
    (hk : w*K l + (1-w)*K u ≤ K s)
    (h₁ : model l - 0.000025 ≤ K l) (h₂ : model u - 0.000025 ≤ K u) :
    model s - 0.0001 ≤ K s := by
  have h₃ := chord hl hs hu hu' (r := 0.1) (by norm_num) hw hw' he
  have h₄ := chord hl hs hu hu' (r := 0.355) (by norm_num) hw hw' he
  unfold model at h₁ h₂ ⊢
  linarith only [hk, h₃, h₄, mul_le_mul_of_nonneg_left h₁ hw,
    mul_le_mul_of_nonneg_left h₂ (sub_nonneg.mpr hw')]

end Grothe.LowerAnalytic.RadialTail.Angle
