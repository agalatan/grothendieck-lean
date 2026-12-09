import Grothe.LowerAnalytic.HalfTiltODEAngle

/-!
# Rational coordinates for the angular moments

The substitution `w = 4r/(1-r²)` puts the square root in the first
angular moment into rational form. The inverse coordinate is monotone,
so rational outer endpoints certify an entire interval of shifts.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Real Set

noncomputable section

def param (w : ℝ) : ℝ := w / (2 + √(4+w^2))
def shift (r : ℝ) : ℝ := 4*r / (1-r^2)

theorem param_mem {w : ℝ} (hw : 0 ≤ w) : param w ∈ Ico (0 : ℝ) 1 := by
  refine ⟨by unfold param; positivity, ?_⟩
  rw [param, div_lt_one (by positivity)]
  nlinarith [sq_sqrt (by positivity : 0 ≤ 4+w^2), sqrt_nonneg (4+w^2)]

theorem shift_pos {r : ℝ} (hr : r ∈ Ico (0 : ℝ) 1) : 0 < 1-r^2 := by
  nlinarith [hr.1, hr.2]

theorem shift_strict : StrictMonoOn shift (Ico (0 : ℝ) 1) := by
  intro r hr s hs h
  rw [shift, shift, div_lt_div_iff₀ (shift_pos hr) (shift_pos hs)]
  have he : 4*s*(1-r^2) - 4*r*(1-s^2) = 4*(s-r)*(1+r*s) := by ring
  rw [← sub_pos, he]
  exact mul_pos (mul_pos (by norm_num) (sub_pos.mpr h))
    (add_pos_of_pos_of_nonneg one_pos (mul_nonneg hr.1 hs.1))

theorem shift_param {w : ℝ} (hw : 0 ≤ w) : shift (param w) = w := by
  have hp : 0 < 2+√(4+w^2) := by positivity
  have he : param w * (2+√(4+w^2)) = w := div_mul_cancel₀ _ hp.ne'
  rw [shift, div_eq_iff (shift_pos (param_mem hw)).ne']
  apply mul_right_cancel₀ hp.ne'
  linear_combination (2+√(4+w^2)+w*param w) * he -
    param w * sq_sqrt (by positivity : 0 ≤ 4+w^2)

theorem param_panel {w l h a b : ℝ} (hw : 0 ≤ w)
    (hl : l ∈ Ico (0 : ℝ) 1) (hh : h ∈ Ico (0 : ℝ) 1)
    (ha : shift l ≤ a) (hb : b ≤ shift h) (hx : w ∈ Icc a b) :
    param w ∈ Icc l h := by
  rw [mem_Icc, ← shift_strict.le_iff_le hl (param_mem hw),
    ← shift_strict.le_iff_le (param_mem hw) hh, shift_param hw]
  exact ⟨ha.trans hx.1, hx.2.trans hb⟩

theorem ratio_shift {r : ℝ} (hr : r ∈ Ico (0 : ℝ) 1) :
    ratio (shift r ^ 2) = ((1-r^2)/(1+r^2))^2 := by
  have hp := shift_pos hr
  rw [ratio, shift, div_pow]
  field_simp
  ring

theorem ratio_shift_compl {r : ℝ} (hr : r ∈ Ico (0 : ℝ) 1) :
    1-ratio (shift r ^ 2) = 4*r^2/(1+r^2)^2 := by
  rw [ratio_shift hr]
  field_simp
  ring

theorem C_shift {r : ℝ} (hr : r ∈ Ico (0 : ℝ) 1) :
    C (shift r) 0 = (1-r^2)/(1+r^2) := by
  rw [C_zero, ratio_shift hr, Real.sqrt_sq (div_nonneg (shift_pos hr).le (by positivity))]

theorem S_shift {r : ℝ} (hr : r ∈ Ico (0 : ℝ) 1) :
    S (shift r) 0 = (1-r^2)/2 := by
  have hp := shift_pos hr
  rw [S_zero, ratio_shift hr, Real.sqrt_sq (div_nonneg hp.le (by positivity))]
  field_simp
  ring

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
