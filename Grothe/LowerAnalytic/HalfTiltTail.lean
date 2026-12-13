import Grothe.LowerAnalytic.CapTables
import Mathlib.Analysis.Complex.ExponentialBounds

/-!
# A uniform truncation error for the rescaled Rice integrals

The omitted part of the square lies beyond radius six. There the
quartic dominates the lower powers, so a single radial moment suffices.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set

noncomputable section

def square : Set ℂ := {z | |z.re| ≤ 6 ∧ |z.im| ≤ 6}

theorem measurable_square : MeasurableSet square :=
  (measurableSet_le Complex.continuous_re.abs.measurable measurable_const).inter
    (measurableSet_le Complex.continuous_im.abs.measurable measurable_const)

private theorem fourth_tail :
    (∫ z, tailInd 6 z * ‖z‖^4 ∂gaussC) = 1370 * exp (-36) := by
  have h := integral_tail (fun _ => 1) measurable_const 4 (show (0 : ℝ) < 6 by norm_num)
  simp only [mul_one, intervalIntegral.integral_const, smul_eq_mul] at h
  rw [h, show π⁻¹ * (∫ r in Ioi (6 : ℝ), r ^ (4+1 : ℕ) * exp (-r^2)) * (π - -π) =
      tailI 6 4 by rw [tailI_eq]; field_simp; ring]
  change CapTab.tailJ 6 (3+2) = _
  rw [CapTab.tailJ_rec (by norm_num) 3, CapTab.tailJ_rec (by norm_num) 1,
    CapTab.tailJ_one (by norm_num)]
  norm_num
  ring

private theorem exp_bound : exp (-36 : ℝ) ≤ 1 / 4000000000000000 := by
  rw [exp_neg, inv_eq_one_div, show (36 : ℝ) = (36 : ℕ) * (1 : ℝ) by norm_num,
    exp_nat_mul]
  apply one_div_le_one_div_of_le (by norm_num)
  exact le_trans (by norm_num) (pow_le_pow_left₀ (by norm_num) Real.exp_one_gt_d9.le 36)

/-- The normalized error is at most 10⁻¹³, including the √π factor. -/
theorem square_error {F : ℂ → ℝ} (hi : Integrable F gaussC)
    (hn : ∀ z, 0 ≤ F z) (hu : ∀ z, F z ≤
      2 * (1 / 10 + (3 / 4 + 3 / 20 * Complex.normSq z) * (3 / 5 + 27 / 100 * Complex.normSq z))) :
    |√π * (∫ z, F z ∂gaussC) - √π * (∫ z in square, F z ∂gaussC)| ≤
      1 / 10^13 := by
  have hm : Integrable (fun z => tailInd 6 z * ‖z‖^4) gaussC := by
    apply Integrable.of_integral_ne_zero
    rw [fourth_tail]
    positivity
  have ht : (∫ z in squareᶜ, F z ∂gaussC) ≤ ∫ z, 1 / 8 * (tailInd 6 z * ‖z‖^4) ∂gaussC := by
    rw [← integral_indicator measurable_square.compl]
    apply integral_mono (hi.indicator measurable_square.compl) (hm.const_mul (1 / 8))
    intro z
    change (squareᶜ).indicator F z ≤ 1 / 8 * (tailInd 6 z * ‖z‖^4)
    by_cases hz : z ∈ squareᶜ
    · have h : 6 ≤ ‖z‖ := by
        by_contra! h
        exact hz ⟨(Complex.abs_re_le_norm z).trans h.le, (Complex.abs_im_le_norm z).trans h.le⟩
      rw [indicator_of_mem hz, tailInd, ite_eq_left h, one_mul]
      apply (hu z).trans
      rw [Complex.normSq_eq_norm_sq]
      have h₂ : 36 ≤ ‖z‖^2 := by nlinarith
      nlinarith only [h₂, mul_nonneg (sub_nonneg.mpr h₂) (sq_nonneg ‖z‖)]
    · rw [indicator_of_notMem hz]
      unfold tailInd
      split <;> positivity
  rw [integral_const_mul, fourth_tail] at ht
  have hn' : 0 ≤ ∫ z in squareᶜ, F z ∂gaussC := integral_nonneg hn
  have hp : √π ≤ 2 := Real.sqrt_le_iff.mpr ⟨by norm_num, by linarith [Real.pi_lt_four]⟩
  rw [← integral_add_compl measurable_square hi, mul_add, add_sub_cancel_left,
    abs_of_nonneg (mul_nonneg (Real.sqrt_nonneg _) hn')]
  exact (mul_le_mul hp ht hn' (by norm_num)).trans (by linarith only [exp_bound])

end

end Grothe.LowerAnalytic.HalfTilt
