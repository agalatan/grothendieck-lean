import Grothe.LowerAnalytic.HalfTiltExtended
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# The unbounded radial cell for the extended Row 6 estimate

When both signed kernels have modulus at most .006, the linear moment
correction alone pays the entire cost on [32,∞). The projected density
term is used only through its sign.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real

theorem extended_tail {v k₁ k₂ p : ℝ} (hv : 32 ≤ v)
    (h₁ : |k₁| ≤ 0.006) (h₂ : |k₂| ≤ 0.006) (hp : 0 ≤ p) :
    0 ≤ extendedKernel v k₁ k₂ ∧ v * extendedKernel v k₁ k₂ ≤
      0.274 * p + 0.000035 * π * (v - 4.459) := by
  have hv' : 0 ≤ v := by linarith
  have hw : 6 ≤ Budget.extended.weight v := by
    unfold Budget.weight Budget.extended
    dsimp
    linarith
  have hw' : 0 < Budget.extended.weight v := Budget.extended.weight_pos hv'
  have bound (k : ℝ) (hk : |k| ≤ 0.006) : (π * k) ^ 2 ≤ π * 0.000144 := by
    rw [mul_pow]
    have h := pow_le_pow_left₀ (abs_nonneg k) hk 2
    rw [sq_abs] at h
    calc
      _ ≤ π ^ 2 * (0.006 : ℝ) ^ 2 := mul_le_mul_of_nonneg_left h (sq_nonneg _)
      _ ≤ _ := by nlinarith only [mul_le_mul_of_nonneg_left pi_lt_four.le pi_pos.le]
  have hF : extendedKernel v k₁ k₂ ≤ 0.000028 * π := by
    unfold extendedKernel
    rw [div_le_iff₀ (by positivity)]
    linarith only [bound _ h₁, bound _ h₂, mul_le_mul_of_nonneg_left hw pi_pos.le, pi_pos]
  refine ⟨by unfold extendedKernel; positivity, ?_⟩
  apply (mul_le_mul_of_nonneg_left hF hv').trans
  linarith only [mul_le_mul_of_nonneg_left hv pi_pos.le, hp, pi_pos]

end Grothe.LowerAnalytic.HalfTilt
