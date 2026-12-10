import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# A paired support bound for a weighted Gram estimate

The extra price on the common perturbation and the saving on the alternating
perturbation involve only their components along a fixed unit vector.
See `research/higher-degree/sources/overlap-p14-codex-4db8/MIXED.md`, §2.

Agent-ID: codex-4db8. Refs #1273.
-/

namespace Grothe.Lower

private lemma radial_saving (a x y u v : ℝ) (ha : 0 ≤ a)
    (hu : x + y ≤ u) (hv : x - y ≤ v) :
    a / (1 + 2 * a) * y ^ 2 ≤ a * x ^ 2 + (u ^ 2 + v ^ 2) / 2 := by
  have h (w : ℝ) (hw : y ^ 2 ≤ (w - x) ^ 2) :
      a / (1 + 2 * a) * y ^ 2 ≤ a * x ^ 2 + w ^ 2 / 2 := by
    rw [div_mul_eq_mul_div, div_le_iff₀ (by positivity)]
    nlinarith only [mul_le_mul_of_nonneg_left hw ha, sq_nonneg (w + 2 * a * x)]
  rcases le_total 0 y with hy | hy
  · have hs := h u (pow_le_pow_left₀ hy (by linarith : y ≤ u - x) 2)
    linarith [sq_nonneg v]
  · have hw := pow_le_pow_left₀ (neg_nonneg.mpr hy) (by linarith : -y ≤ v - x) 2
    rw [neg_sq] at hw
    linarith [h v hw, sq_nonneg u]

/-- A common perturbation `X` of the two branches buys a saving on the radial
component of their difference `Y`. The two tangential prices stay equal to one. -/
theorem paired_support_le {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (e X Y : E) (he : ‖e‖ = 1) (r a : ℝ) (ha : 0 ≤ a) :
    r * (‖r • e + X + Y‖ + ‖r • e + X - Y‖) ≤
      2 * r ^ 2 + 2 * r * inner ℝ e X + ‖X‖ ^ 2 + ‖Y‖ ^ 2 +
        a * inner ℝ e X ^ 2 - a / (1 + 2 * a) * inner ℝ e Y ^ 2 := by
  have hp := real_inner_le_norm e (r • e + X + Y)
  have hm := real_inner_le_norm e (r • e + X - Y)
  simp only [inner_add_right, inner_sub_right, real_inner_smul_right,
    real_inner_self_eq_norm_sq, he, one_pow, mul_one, one_mul] at hp hm
  have hs := radial_saving a (inner ℝ e X) (inner ℝ e Y)
    (‖r • e + X + Y‖ - r) (‖r • e + X - Y‖ - r) ha (by linarith) (by linarith)
  have hbase : ‖r • e + X‖ ^ 2 = r ^ 2 + 2 * r * inner ℝ e X + ‖X‖ ^ 2 := by
    rw [norm_add_sq_real, norm_smul, he, mul_one, Real.norm_eq_abs, sq_abs,
      real_inner_smul_left, mul_assoc]
  nlinarith only [hs, hbase, norm_add_sq_real (r • e + X) Y, norm_sub_sq_real (r • e + X) Y]

end Grothe.Lower
