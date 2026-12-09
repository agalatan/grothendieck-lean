import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# A cubic upper bound with a movable tangent point

The reciprocal in the arithmetic-geometric mean bound is interpolated
at a double node h and at the endpoints of the interval c² ≤ V. The
identity below also allows an upward rounding of the remainder constant
K. Its additional error term has the sign of a fourth power.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

noncomputable section

def shiftPoly (L g V h K c : ℝ) : ℝ :=
  let A := L+K*V*h^2
  let B := g*A-2*K*V*h
  let C := g*B+K*(V-h^2)
  let D := g*C+2*K*h
  A+B*c+C*c^2+D*c^3

def shiftK (L g V h : ℝ) : ℝ := L*g^4 / ((1-g^2*V)*(1-g*h)^2)

def shiftCubic (L g V h c : ℝ) : ℝ := shiftPoly L g V h (shiftK L g V h) c

theorem shift_residual (L g V h K c : ℝ) :
    (1-g*c)*shiftPoly L g V h K c =
      L + K*(V-c^2)*(c-h)^2 + (K*((1-g^2*V)*(1-g*h)^2)-L*g^4)*c^4 := by
  unfold shiftPoly
  ring

variable {L g V h K c : ℝ}

private theorem shiftK_mul (L : ℝ) (hV : g^2*V < 1) (hh : g*h ≠ 1) :
    shiftK L g V h * ((1-g^2*V)*(1-g*h)^2) = L*g^4 :=
  div_mul_cancel₀ _ (mul_ne_zero (sub_ne_zero.mpr hV.ne')
    (pow_ne_zero _ (sub_ne_zero.mpr hh.symm)))

theorem shift_identity (L c : ℝ) (hV : g^2*V < 1) (hh : g*h ≠ 1) :
    (1-g*c)*shiftCubic L g V h c = L + shiftK L g V h*(V-c^2)*(c-h)^2 := by
  rw [shiftCubic, shift_residual, shiftK_mul L hV hh, sub_self, zero_mul, add_zero]

/-- The multiplier may be rounded upward, so a certificate only needs
to verify polynomial inequalities. The tangent may lie outside c² ≤ V. -/
theorem shiftPoly_bound (hL : 0 < L) (hc : c^2 ≤ V) (hV : g^2*V < 1)
    (hK : 0 ≤ K) (hk : L*g^4 ≤ K*((1-g^2*V)*(1-g*h)^2)) (y : ℝ) :
    2*y ≤ (1-g*c)*y^2/L + shiftPoly L g V h K c := by
  have hp : (g*c)^2 < 1 := by
    rw [mul_pow]
    exact (mul_le_mul_of_nonneg_left hc (sq_nonneg g)).trans_lt hV
  have hu : 0 < 1-g*c := by linarith only [hp, sq_nonneg (1-g*c)]
  have hm : L ≤ (1-g*c)*shiftPoly L g V h K c := by
    rw [shift_residual]
    exact (le_add_of_nonneg_right
      (mul_nonneg (mul_nonneg hK (sub_nonneg.mpr hc)) (sq_nonneg _))).trans
      (le_add_of_nonneg_right (mul_nonneg (sub_nonneg.mpr hk) (Even.pow_nonneg (by decide : Even 4) _)))
  apply le_of_mul_le_mul_left _ hu
  rw [mul_add, ← mul_div_assoc]
  refine le_trans ?_ (add_le_add le_rfl hm)
  rw [← sub_le_iff_le_add, le_div_iff₀ hL]
  linarith only [sq_nonneg ((1-g*c)*y-L)]

theorem shift_bound (hL : 0 < L) (hc : c^2 ≤ V) (hV : g^2*V < 1)
    (hh : g*h ≠ 1) (y : ℝ) : 2*y ≤ (1-g*c)*y^2/L + shiftCubic L g V h c := by
  exact shiftPoly_bound hL hc hV
    (div_nonneg (mul_nonneg hL.le (Even.pow_nonneg (by decide : Even 4) _))
      (mul_nonneg (sub_nonneg.mpr hV.le) (sq_nonneg _))) (shiftK_mul L hV hh).ge y

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
