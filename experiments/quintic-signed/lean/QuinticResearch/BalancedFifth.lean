import Mathlib.Analysis.Normed.Group.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

/-! Balanced transport of a difference of two squared projection norms.
Agent-ID: codex-a7c4 -/

namespace Grothe.LowerAnalytic.ShiftedFifth

private theorem weighted_sum_sq (x y : ℝ) {s t : ℝ} (hs : 0 < s) (ht : 0 < t) :
    (x+y)^2/(s+t) ≤ x^2/s+y^2/t := by
  calc
    (x+y)^2/(s+t) ≤ (x^2*t+y^2*s)/(s*t) := by
      rw [div_le_div_iff₀ (add_pos hs ht) (mul_pos hs ht)]
      nlinarith only [sq_nonneg (t*x-s*y)]
    _ = x^2/s+y^2/t := by field_simp

/-- The two projection errors spend a common squared-norm budget. This works
in any normed additive group and applies to the fifth projections of the
half-sum and half-difference of a phase pair. -/
theorem balanced_projection_difference {E : Type*} [NormedAddCommGroup E]
    (h k h₀ k₀ : E) {η e : ℝ} (hη₀ : 0 < η) (hη₁ : η < 1)
    (herr : ‖h-h₀‖^2 + ‖k-k₀‖^2 ≤ e) :
    ‖k‖^2-‖h‖^2 ≤ ‖k₀‖^2/(1-η) - ‖h₀‖^2/(1+η) + e/η := by
  have hs := weighted_sum_sq ‖k₀‖ ‖k-k₀‖ (sub_pos.mpr hη₁) hη₀
  rw [sub_add_cancel, div_one] at hs
  have hkn : ‖k‖ ≤ ‖k₀‖+‖k-k₀‖ := by
    calc ‖k‖ = ‖k₀+(k-k₀)‖ := by rw [add_comm, sub_add_cancel]
         _ ≤ _ := norm_add_le _ _
  have hh₀ : ‖h₀‖ ≤ ‖h‖+‖h-h₀‖ := by
    calc ‖h₀‖ = ‖h-(h-h₀)‖ := by rw [sub_sub_cancel]
         _ ≤ _ := norm_sub_le _ _
  have hk := (pow_le_pow_left₀ (norm_nonneg _) hkn 2).trans hs
  have hh := (div_le_div_of_nonneg_right
    (pow_le_pow_left₀ (norm_nonneg _) hh₀ 2) (add_pos zero_lt_one hη₀).le).trans
    (weighted_sum_sq ‖h‖ ‖h-h₀‖ zero_lt_one hη₀)
  rw [div_one] at hh
  have he := div_le_div_of_nonneg_right herr hη₀.le
  rw [add_div] at he
  linarith only [hk, hh, he]

end Grothe.LowerAnalytic.ShiftedFifth
#print axioms Grothe.LowerAnalytic.ShiftedFifth.balanced_projection_difference
