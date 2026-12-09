import Grothe.LowerAnalytic.HalfTiltExp
import Mathlib.Tactic.GCongr

/-!
# Polynomial decay of the radial kernel

For t ≥ k ≥ 3 the exponential dominates its value at k times (t/k)³.
Use k = 7 on the unbounded radial cells and k = 24 at the far end of
the integration table.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real

private theorem cubic_decay {t k C : ℝ} (hk : 3 ≤ k) (ht : k ≤ t)
    (hc : 0 < C) (h : C*k^3 ≤ exp k) : exp (-t) * t^3 ≤ 1/C := by
  have hk0 : 0 < k := by linarith
  have ht0 : 0 < t := hk0.trans_le ht
  have he : t/k ≤ exp ((t-k)/3) := by
    refine le_trans ?_ (add_one_le_exp _)
    rw [div_le_iff₀ hk0]
    linarith only [mul_nonneg (sub_nonneg.mpr ht) (sub_nonneg.mpr hk)]
  have he3 := pow_le_pow_left₀ (by positivity) he 3
  rw [div_pow, ← exp_nat_mul, show ((3 : ℕ) : ℝ) * ((t-k)/3) = t-k by push_cast; ring,
    exp_sub, div_le_div_iff₀ (by positivity) (exp_pos k)] at he3
  have he' : C*t^3 ≤ exp t := by
    apply le_of_mul_le_mul_right _ (by positivity : 0 < k^3)
    linarith only [he3, mul_le_mul_of_nonneg_right h (by positivity : 0 ≤ t^3)]
  rw [exp_neg, inv_mul_eq_div, div_le_div_iff₀ (exp_pos t) hc]
  linarith only [he']

theorem cubic_decay_seven {t : ℝ} (ht : 7 ≤ t) : exp (-t) * t^3 ≤ 1/3 := by
  refine cubic_decay (by norm_num) ht (by norm_num) ?_
  have h := pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 2.7)
    (show 2.7 ≤ exp 1 by linarith only [exp_one_gt_d9]) 7
  rw [← exp_nat_mul] at h
  norm_num at h
  linarith only [h]

theorem cubic_decay_large {t : ℝ} (ht : 24 ≤ t) : exp (-t) * t^3 ≤ 1/1000 := by
  refine cubic_decay (by norm_num) ht (by norm_num) ?_
  have h := pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 2.7)
    (show 2.7 ≤ exp 1 by linarith only [exp_one_gt_d9]) 24
  rw [← exp_nat_mul] at h
  norm_num at h
  linarith only [h]

end Grothe.LowerAnalytic.HalfTilt
