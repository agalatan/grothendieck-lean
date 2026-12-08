import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.Linarith

/-!
# The scalar response intervals for the clipped cubic

The radius and the three trial estimates are hypotheses. The two ordinary row
estimates use the suprema of the Gaussian benchmarks. The clipped trial uses
only the value at energy 8/125 and pays the exact squared error in radius.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real

/-- Here `t` is the visible first-chaos amplitude and `r` is the norm of the
remote cubic divided by `√(8/125)`. The visible quadratic has been left expanded
so the two profile parameters are visible in each row. -/
structure Trials (t r value : ℝ) : Prop where
  radius : 0.064 * r ^ 2 ≤ 0.752 ^ 2 * (π / 4 - t ^ 2)
  row6 : r ≤ 1 → value ≤ t ^ 2 - 2 * 0.8129036 * t + 2 * (125 / 94) * 0.1346442 ^ 2
    + 1.325096
  row7 : r ≤ 1 → value ≤ t ^ 2 - 2 * 0.8305981 * t + 2 * (125 / 94) * 0.1395547 ^ 2
    + 1.3510832
  clipped : 1 ≤ r → value ≤ t ^ 2 - 2 * 0.8129036 * t + 2 * (125 / 94) * 0.1346442 ^ 2
    + 1.324964581 + (125 / 94) * 0.064 * (r - 1) ^ 2

variable {t r value : ℝ}

private theorem Trials.rad_le (h : Trials t r value) {l R : ℝ}
    (hl : 0 ≤ l) (ht : l ≤ t) (hR : 0 ≤ R)
    (hcheck : 0.752 ^ 2 * (3.14159265358979323847 / 4 - l ^ 2) ≤ 0.064 * R ^ 2) :
    r ≤ R := by
  by_contra! hgt
  have hsq := pow_le_pow_left₀ hl ht 2
  have hrsq := pow_lt_pow_left₀ hgt hR (by decide : (2 : ℕ) ≠ 0)
  linarith only [hsq, hrsq, pi_lt_d20, h.radius, hcheck]

private theorem Trials.interval (h : Trials t r value) {l R cap : ℝ}
    (hl : 0.80553 ≤ l) (ht : l ≤ t) (ht' : t ≤ 0.840)
    (hR : 1 ≤ R) (hc : 0.713074973 ≤ cap)
    (hcheck : 0.752 ^ 2 * (3.14159265358979323847 / 4 - l ^ 2) ≤ 0.064 * R ^ 2)
    (hleft : l ^ 2 - 2 * 0.8129036 * l + 2 * (125 / 94) * 0.1346442 ^ 2
      + 1.324964581 + (125 / 94) * 0.064 * (R - 1) ^ 2 < cap) :
    value < cap := by
  have hlo : 0.80553 ≤ t := hl.trans ht
  rcases le_or_gt r 1 with hr | hr
  · rcases le_total t 0.831 with ht₆ | ht₇
    · nlinarith only [h.row6 hr, hc, mul_nonneg (sub_nonneg.mpr hlo) (sub_nonneg.mpr ht₆),
        hlo, ht₆]
    · nlinarith only [h.row7 hr, hc, mul_nonneg (sub_nonneg.mpr ht₇) (sub_nonneg.mpr ht'),
        ht₇, ht']
  have hu : t < 0.820 := by
    by_contra! ht₈
    exact hr.not_ge (h.rad_le (by norm_num) ht₈ (by norm_num) (by norm_num))
  rcases le_total t 0.8129036 with h₁ | h₂
  · have hr' := h.rad_le (by linarith only [hl]) ht (by linarith only [hR]) hcheck
    have hs := pow_le_pow_left₀ (sub_nonneg.mpr hr.le) (sub_le_sub hr' (le_refl 1)) 2
    have hv := pow_le_pow_left₀ (sub_nonneg.mpr h₁) (sub_le_sub (le_refl 0.8129036) ht) 2
    linarith only [h.clipped hr.le, hleft, hs, hv]
  · have hr' : r ≤ 1.04921 := h.rad_le (by norm_num) h₂ (by norm_num) (by norm_num)
    have hs := pow_le_pow_left₀ (sub_nonneg.mpr hr.le) (sub_le_sub hr' (le_refl 1)) 2
    have hv := pow_le_pow_left₀ (sub_nonneg.mpr h₂) (sub_le_sub hu.le (le_refl 0.8129036)) 2
    linarith only [h.clipped hr.le, hc, hs, hv]

/-- Three uniform upper bounds, including the clearances in the rational replay. -/
theorem Trials.response_caps (h : Trials t r value) (ht : t ≤ 0.840) :
    (0.80553 ≤ t → value < 0.713245 - 167 / 10 ^ 9) ∧
    (0.8063 ≤ t → value < 0.71316 - 7531 / 10 ^ 9) ∧
    (0.807 ≤ t → value < 0.71308 - 5027 / 10 ^ 9) := by
  refine ⟨fun hl ↦ ?_, fun hl ↦ ?_, fun hl ↦ ?_⟩
  · apply h.interval (l := _) (R := 1.098310990088) _ hl ht <;> norm_num
  · apply h.interval (l := _) (R := 1.093307180504) _ hl ht <;> norm_num
  · apply h.interval (l := _) (R := 1.088734130897) _ hl ht <;> norm_num

end Grothe.LowerAnalytic.HalfTilt
