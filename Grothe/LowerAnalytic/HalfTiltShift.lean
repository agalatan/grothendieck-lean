import Mathlib.Analysis.Convex.Mul
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Shift bounds for the Gaussian integration exponent

The horizontal shift is controlled separately in degrees two, four and six.
For the vertical shift, the coefficient inside the square grows by at most
a factor of `7/5`.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

/-- The nonnegative polynomial in the negative exponential. -/
noncomputable def exponent (a b v x y : ℝ) : ℝ :=
  y^2 + 4*x^2*(v + (a + b*(y^2 + 4*v*x^2))^2)

private theorem fourth_shift {x : ℝ} (hx : 0 ≤ x) :
    (x+3/10)^4 - 2*x^4 ≤ 1 := by
  have hc := (convexOn_pow (𝕜 := ℝ) 4).2
    (Set.mem_Ici.mpr (by positivity : (0 : ℝ) ≤ 1000/797*x))
    (Set.mem_Ici.mpr (by norm_num : (0 : ℝ) ≤ 300/203))
    (by norm_num : (0 : ℝ) ≤ 797/1000) (by norm_num : (0 : ℝ) ≤ 203/1000) (by norm_num)
  simp only [smul_eq_mul] at hc
  linarith only [hc, pow_nonneg hx 4]

private theorem sixth_shift {x : ℝ} (hx : 0 ≤ x) :
    (x+3/10)^6 - 2*x^6 ≤ 21 := by
  have hc := (convexOn_pow (𝕜 := ℝ) 6).2
    (Set.mem_Ici.mpr (by positivity : (0 : ℝ) ≤ 1000/871*x))
    (Set.mem_Ici.mpr (by norm_num : (0 : ℝ) ≤ 300/129))
    (by norm_num : (0 : ℝ) ≤ 871/1000) (by norm_num : (0 : ℝ) ≤ 129/1000) (by norm_num)
  simp only [smul_eq_mul] at hc
  linarith only [hc, pow_nonneg hx 6]

private theorem horizontal_price {a b v y : ℝ}
    (ha : 1/2 ≤ a) (ha' : a ≤ 3/5) (hb : 0 ≤ b) (hb' : b ≤ 3/20)
    (hv : 0 ≤ v) (hv' : v ≤ 1/10) (hy : 0 ≤ y) (hy' : y ≤ 6) :
    18/25*(v+(a + b*y^2)^2) + 32*b*v*(a + b*y^2) + 1344*b^2*v^2 - y^2 ≤ 1 := by
  have ha₀ : 0 ≤ a := by linarith only [ha]
  calc
    _ ≤ 18/25*(1/10+(3/5 + 3/20*y^2)^2) +
        32*(3/20)*(1/10)*(3/5 + 3/20*y^2) + 1344*(3/20)^2*(1/10)^2 - y^2 := by
      gcongr
    _ ≤ 1 := by
      have hy₂ : y^2 ≤ 36 := by nlinarith only [hy, hy']
      linarith only [mul_le_mul_of_nonneg_right hy₂ (sq_nonneg y), sq_nonneg y]

/-- The horizontal shift costs at most one unit after doubling the exponent. -/
theorem shift_x {a b v x y : ℝ}
    (ha : 1/2 ≤ a) (ha' : a ≤ 3/5) (hb : 0 ≤ b) (hb' : b ≤ 3/20)
    (hv : 0 ≤ v) (hv' : v ≤ 1/10) (hx : 0 ≤ x) (_hx' : x ≤ 6)
    (hy : 0 ≤ y) (hy' : y ≤ 6) :
    exponent a b v (x+3/10) y - 2*exponent a b v x y ≤ 1 := by
  have ha₀ : 0 ≤ a := by linarith only [ha]
  have h₂ : (x+3/10)^2 - 2*x^2 ≤ 9/50 := by linarith only [sq_nonneg (x-3/10)]
  have he₂ := mul_le_mul_of_nonneg_left h₂
    (by positivity : 0 ≤ 4*(v+(a+b*y^2)^2))
  have he₄ := mul_le_mul_of_nonneg_left (fourth_shift hx)
    (by positivity : 0 ≤ 32*b*v*(a+b*y^2))
  have he₆ := mul_le_mul_of_nonneg_left (sixth_shift hx)
    (by positivity : 0 ≤ 64*b^2*v^2)
  unfold exponent
  linarith only [he₂, he₄, he₆, horizontal_price ha ha' hb hb' hv hv' hy hy']

/-- The vertical shift costs at most one unit after doubling the exponent. -/
theorem shift_y {a b v x y : ℝ}
    (ha : 1/2 ≤ a) (_ha' : a ≤ 3/5) (hb : 0 ≤ b) (hb' : b ≤ 3/20)
    (hv : 0 ≤ v) (_hv' : v ≤ 1/10) (_hx : 0 ≤ x) (_hx' : x ≤ 6)
    (_hy : 0 ≤ y) (_hy' : y ≤ 6) :
    exponent a b v x (y+3/5) - 2*exponent a b v x y ≤ 1 := by
  have ha₀ : 0 ≤ a := by linarith only [ha]
  have hs : a+b*((y+3/5)^2+4*v*x^2) ≤ 7/5*(a+b*(y^2+4*v*x^2)) := by
    linarith only [ha, hb', mul_nonneg hb (sq_nonneg (y-3/2)),
      mul_nonneg (mul_nonneg hb hv) (sq_nonneg x)]
  have ht := pow_le_pow_left₀ (by positivity) hs 2
  have ht' : v+(a+b*((y+3/5)^2+4*v*x^2))^2 ≤ 2*(v+(a+b*(y^2+4*v*x^2))^2) := by
    linarith only [ht, hv, sq_nonneg (a+b*(y^2+4*v*x^2))]
  unfold exponent
  linarith only [mul_le_mul_of_nonneg_left ht' (sq_nonneg x), sq_nonneg (y-3/5)]

end Grothe.LowerAnalytic.HalfTilt
