import Grothe.LowerAnalytic.HalfTiltTrial
import Grothe.LowerAnalytic.HalfTiltGlobal

/-!
# Rescaling the Gaussian trial and its remote energy

A trial on the unscaled cubic is evaluated before minimizing the linear cost.
The signed residual measures how much the linear cost changes under dilation.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory

variable {n : ℕ}

private theorem integral_norm_smul (z : ℂ) (u : L2G n) :
    (∫ x, ‖(z • u) x‖ ∂(stdGaussian (n + n))) = ‖z‖ * ∫ x, ‖u x‖ ∂(stdGaussian (n + n)) := by
  rw [← integral_const_mul]
  apply integral_congr_ae
  filter_upwards [Lp.coeFn_smul z u] with x hx
  rw [hx, Pi.smul_apply, norm_smul]

/-- Joint homogeneity of both expected moduli. -/
theorem trialModuli_smul (z : ℂ) (L D : L2G n) :
    trialModuli (z • L) (z • D) = ‖z‖ * trialModuli L D := by
  rw [trialModuli, ← smul_add, ← smul_sub, integral_norm_smul, integral_norm_smul, ← mul_add]
  rfl

/-- Dilate an admissible trial from the comparison profile to the physical cubic.
The remote energy in the benchmark is evaluated at the original scale. -/
theorem scale_trial (R : Submodule ℂ (L2G n)) [R.HasOrthogonalProjection]
    {e m p₀ δ : ℝ} (he : 0 < e) (hm : 0 < m)
    (hprice : 0.315 * max (m - 1) 0 ≤ m / e - p₀ + m*δ)
    (L G : L2G n) (hG : G ∈ H21 n) {B : ℝ}
    (hbase : ∀ g ∈ H21 n, ‖R.starProjection g‖ = ‖R.starProjection G‖ / m →
      ∃ ξ ∈ H10 n, ‖ξ‖ ^ 2 ≤ 0.315 * (‖g‖ ^ 2 - ‖R.starProjection g‖ ^ 2) ∧
        ‖ξ‖ ^ 2 + trialModuli L (g - ξ) - p₀ * ‖g‖ ^ 2 ≤ B - p₀ * ‖R.starProjection g‖ ^ 2) :
    ∃ ξ ∈ H10 n, ‖ξ‖ ^ 2 + trialModuli ((m : ℂ) • L) (G - ξ) - ‖G‖ ^ 2 / e ≤
      m * (B - m / e * (‖R.starProjection G‖ / m) ^ 2) +
        δ * (‖G‖^2 - ‖R.starProjection G‖^2) := by
  let g := (m : ℂ)⁻¹ • G
  have hnm : ‖(m : ℂ)‖ = m := by rw [Complex.norm_real, Real.norm_eq_abs, abs_of_pos hm]
  have hmg : (m : ℂ) • g = G :=
    smul_inv_smul₀ (by exact_mod_cast hm.ne' : (m : ℂ) ≠ 0) G
  have hr : ‖R.starProjection g‖ = ‖R.starProjection G‖ / m := by
    unfold g
    rw [map_smul, norm_smul, norm_inv, hnm, div_eq_mul_inv, mul_comm]
  obtain ⟨ξ, hξ, hcost, htrial⟩ := hbase g ((H21 n).smul_mem _ hG) hr
  have hs : 0 ≤ ‖g‖ ^ 2 - ‖R.starProjection g‖ ^ 2 :=
    sub_nonneg.mpr (pow_le_pow_left₀ (norm_nonneg _) (Submodule.norm_starProjection_apply_le R g) 2)
  have hsum : ‖R.starProjection g‖ ^ 2 + (‖g‖ ^ 2 - ‖R.starProjection g‖ ^ 2) = ‖g‖ ^ 2 := by
    ring
  have h := dilate_trial (v := ‖R.starProjection g‖ ^ 2) (moduli := trialModuli L (g - ξ))
    (benchmark := B) hm.le hs (sq_nonneg _) hcost hprice (by rw [hsum]; exact htrial)
  rw [hsum, hr] at h
  have hnorm : ‖G‖ = m * ‖g‖ := by rw [← hmg, norm_smul, hnm]
  have hval : ‖G‖ ^ 2 / e = m * (m / e) * ‖g‖ ^ 2 := by
    rw [hnorm]
    field_simp
  refine ⟨(m : ℂ) • ξ, (H10 n).smul_mem _ hξ, ?_⟩
  rw [show G - (m : ℂ) • ξ = (m : ℂ) • (g - ξ) by rw [smul_sub, hmg],
    trialModuli_smul, norm_smul, hnm, mul_pow, hval]
  have hscaled : ‖G‖^2 - ‖R.starProjection G‖^2 =
      m^2 * (‖g‖^2 - (‖R.starProjection G‖ / m)^2) := by
    rw [hnorm]
    field_simp
  rw [hscaled]
  exact h

end Grothe.LowerAnalytic.HalfTilt
