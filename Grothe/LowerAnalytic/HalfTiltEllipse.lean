import Grothe.LowerAnalytic.FibreSup

/-!
# An upper bound for the sum of the two focal distances

Writing `S` and `D` for the half-sum and half-difference of the
distances exposes the projection term as `S D`. The reverse triangle
inequality bounds `|D|` by the focal radius.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

/-- A quadratic majorant retaining a discount in the focal direction. -/
theorem ellipse (x y : ℂ) {m : ℝ} (hm : 0 < m) :
    ‖x+y‖ + ‖x-y‖ ≤ m + ‖x‖^2 / m + (‖y‖^2 - hre x y ^ 2 / (m^2 + ‖x‖^2)) / m := by
  let S := (‖x+y‖ + ‖x-y‖) / 2
  let D := (‖x+y‖ - ‖x-y‖) / 2
  have hd : D^2 ≤ ‖x‖^2 := by
    have h := abs_norm_sub_norm_le (x+y) (y-x)
    rw [norm_sub_rev y x, show x+y-(y-x) = x+x by ring] at h
    have h' : |D| ≤ ‖x‖ := by
      rw [show D = (‖x+y‖ - ‖x-y‖) / 2 from rfl, abs_div, abs_of_pos (by norm_num : (0:ℝ) < 2)]
      linarith only [h, norm_add_le x x]
    simpa only [sq_abs] using pow_le_pow_left₀ (abs_nonneg _) h' 2
  have ha : ‖x+y‖^2 = ‖x‖^2 + 2 * hre x y + ‖y‖^2 := by
    simp only [Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im, hre_eq]
    ring
  have hb : ‖x-y‖^2 = ‖x‖^2 - 2 * hre x y + ‖y‖^2 := by
    simp only [Complex.sq_norm, Complex.normSq_apply, Complex.sub_re, Complex.sub_im, hre_eq]
    ring
  have hsum : S^2 + D^2 = ‖x‖^2 + ‖y‖^2 := by unfold S D; linarith only [ha, hb]
  have hprod : S * D = hre x y := by unfold S D; linarith only [ha, hb]
  have hdisc : hre x y ^ 2 / (m^2 + ‖x‖^2) ≤ (S-m)^2 + D^2 := by
    rw [← hprod, div_le_iff₀ (by positivity)]
    linarith only [sq_nonneg (m * (S-m) - D^2),
      mul_nonneg (sub_nonneg.mpr hd) (add_nonneg (sq_nonneg (S-m)) (sq_nonneg D))]
  rw [show ‖x+y‖ + ‖x-y‖ = 2*S by unfold S; ring, add_assoc, ← add_div,
    ← sub_le_iff_le_add', le_div_iff₀ hm]
  linarith only [hdisc, hsum]

end Grothe.LowerAnalytic.HalfTilt
