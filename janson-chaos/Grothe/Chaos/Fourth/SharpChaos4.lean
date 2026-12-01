import Grothe.Chaos.Fourth.NearGauss
import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpSOSSlabs

/-!
# Global sharp Gaussian `L¹`–`L²` inequality on real fourth Wiener chaos `V₄(ℝᵈ)`

This module glues the two certified regimes on unit-variance `Chaos4 F`:
1. **Regime I (near-Gaussian, `sParam F ≤ 1 / 66500`)**:
   `chaos4_l1_lt_sqrt_two_div_pi_of_s_le` from `NearGauss.lean`.
2. **Regime II (signed `10 × 10` SOS cover, `3 / 200000 ≤ sParam F ≤ 636`)**:
   `sharpMasterTree_box_ok` and `sharpMasterTree_allBoxes_valid` from `SharpSOSSlabs.lean`,
   discharged by `sharpSOSSlab_sound` and `sharpSOSCell_sound` from `SharpSOSSound.lean`
   (strictly overlapping Regime I since `3 / 200000 < 1 / 66500`).

Homogeneous scaling and zero-variance handling then yield the unconditional sharp inequalities
`chaos4_l1_lt_sqrt_two_div_pi_sharp` (`<` when `0 < gaussE d (F ^ 2)`) and
`chaos4_l1_le_sqrt_two_div_pi_sharp` (`≤` for all `Chaos4 F`).
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Filter MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

noncomputable section

/-- **Unit-variance sharp `L¹`–`L²` inequality on `Chaos4`**: every unit-variance fourth Wiener
chaos polynomial `F` satisfies `∫ x, |eval x F| ∂(stdGaussian d) < √(2 / π)`. -/
theorem chaos4_l1_lt_sqrt_two_div_pi_of_unit {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) := by
  rcases le_total (sParam F) (1 / 66500 : ℝ) with hs_lo | hs_hi
  · exact chaos4_l1_lt_sqrt_two_div_pi_of_s_le hF hunit hs_lo
  · have hs0_le : (sharpS0 : ℝ) ≤ sParam F := by
      have hcmp : (sharpS0 : ℝ) ≤ (1 / 66500 : ℝ) := by unfold sharpS0; norm_num
      exact hcmp.trans hs_hi
    have hs636 : sParam F ≤ (636 : ℚ) := by
      have h636 := hF.fourth_cumulant_le_636 (gaussE_isGaussianExpectation d)
      rw [hunit] at h636
      unfold sParam
      push_cast
      linarith
    exact sharpSOSSlab_sound sharpMasterTree_box_ok sharpMasterTree_allBoxes_valid
      hF hunit hs0_le hs636

/-- **Strict global sharp Gaussian `L¹`–`L²` inequality on `Chaos4`**: whenever
`0 < gaussE d (F ^ 2)`, `∫ x, |eval x F| ∂(stdGaussian d) < √(2 / π) · √(gaussE d (F ^ 2))`. -/
theorem chaos4_l1_lt_sqrt_two_div_pi_sharp {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hpos : 0 < gaussE d (F ^ 2)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) * √(gaussE d (F ^ 2)) := by
  set S := gaussE d (F ^ 2)
  set σ := √S
  have hσ_pos : 0 < σ := Real.sqrt_pos.2 hpos
  have hσ_ne : σ ≠ 0 := hσ_pos.ne'
  have hσ_sq : σ ^ 2 = S := Real.sq_sqrt hpos.le
  set F0 := C (1 / σ) * F
  have hF0 : Chaos4 F0 := hF.const_mul (1 / σ)
  have hunit : gaussE d (F0 ^ 2) = 1 := by
    have heq : F0 ^ 2 = C (1 / σ ^ 2) * F ^ 2 := by
      simp only [F0, mul_pow, ← map_pow, div_pow, one_pow]
    rw [heq, C_mul_apply, hσ_sq]
    exact one_div_mul_cancel hpos.ne'
  have hint : ∫ x, |eval x F| ∂(stdGaussian d) = σ * ∫ x, |eval x F0| ∂(stdGaussian d) := by
    rw [← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
    simp only [F0, map_mul, eval_C, abs_mul, abs_of_pos (one_div_pos.2 hσ_pos)]
    field_simp [hσ_ne]
  have hu := chaos4_l1_lt_sqrt_two_div_pi_of_unit hF0 hunit
  rw [hint, mul_comm]
  exact mul_lt_mul_of_pos_right hu hσ_pos

/-- **Unconditional global sharp Gaussian `L¹`–`L²` inequality on `Chaos4`**:
`∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / π) · √(gaussE d (F ^ 2))`. -/
theorem chaos4_l1_le_sqrt_two_div_pi_sharp {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) :
    ∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / Real.pi) * √(gaussE d (F ^ 2)) := by
  rcases (gaussE_sq_nonneg F).eq_or_lt with h0 | hpos
  · have hzero_sq : ∫ x, (eval x F) ^ 2 ∂(stdGaussian d) = 0 := by
      simpa [gaussE_apply, map_pow] using h0.symm
    have hae := (integral_eq_zero_iff_of_nonneg (fun _ ↦ sq_nonneg _)
      (integrable_eval (F ^ 2) |>.congr (Eventually.of_forall fun x ↦ by simp))).1 hzero_sq
    have habs0 : ∫ x, |eval x F| ∂(stdGaussian d) = 0 := by
      refine integral_eq_zero_of_ae (hae.mono fun x hx ↦ ?_)
      dsimp only [Pi.zero_apply] at hx ⊢
      simp [sq_eq_zero_iff.1 hx]
    rw [habs0, ← h0, Real.sqrt_zero, mul_zero]
  · exact (chaos4_l1_lt_sqrt_two_div_pi_sharp hF hpos).le

end

end Grothe.Chaos.Fourth
