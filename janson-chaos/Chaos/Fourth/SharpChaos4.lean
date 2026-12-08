import Chaos.Fourth.NearGauss
import Chaos.Fourth.SOSSound
import Chaos.Fourth.SOSSlabs

/-!
# Global sharp Gaussian `L¹`–`L²` inequality on real fourth Wiener chaos `V₄(ℝᵈ)`

Glues the two certified regimes on unit-variance `Chaos4 F`:
1. **Regime I (near-Gaussian, `sParam F ≤ 1 / 66500`)**:
   `chaos4_l1_lt_sqrt_two_div_pi_of_s_le` from `NearGauss.lean`.
2. **Regime II (Zero-Gram Schur–Sylvester–Bernstein SOS cover, `3 / 200000 ≤ sParam F ≤ 636`)**:
   `fourthMasterTree_box_ok` and `fourthMasterTree_allBoxes_certified` from `SOSSlabs.lean`,
   discharged by `fourthSOSSlab_sound` and `fourthSOSCell_sound` from `SOSSound.lean`
   (strictly overlapping Regime I since `3 / 200000 < 1 / 66500`).

Homogeneous scaling and zero-variance handling yield the unconditional sharp inequalities
`chaos4_l1_lt_sqrt_two_div_pi_sharp` (`<` when `0 < gaussE d (F ^ 2)`) and
`chaos4_l1_le_sqrt_two_div_pi_sharp` (`≤` for all `Chaos4 F`), together with short corollaries
for the historical rational thresholds (`829 / 1000`, `√17 / 5`).
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Filter MeasureTheory MvPolynomial Real

namespace Chaos.Fourth

noncomputable section

/-- Unit fourth chaos in the entire SOS range satisfies the rational certificate target. -/
theorem chaos4_l1_lt_fourthBoundQ_of_s_ge {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hs : 3 / 200000 ≤ sParam F) :
    ∫ x, |eval x F| ∂(stdGaussian d) < (fourthBoundQ : ℝ) := by
  have hs0 : (fourthS0 : ℝ) ≤ sParam F := by
    unfold fourthS0
    push_cast
    exact hs
  have hs636 : sParam F ≤ (636 : ℚ) := by
    have h636 := hF.fourth_cumulant_le_636 (gaussE_isGaussianExpectation d)
    rw [hunit] at h636
    unfold sParam
    push_cast
    linarith
  exact fourthSOSSlab_lt_bound fourthMasterTree_box_ok fourthMasterTree_allBoxes_certified
    hF hunit hs0 hs636

/-- **Unit-variance sharp `L¹`–`L²` inequality on `Chaos4`**: every unit-variance fourth Wiener
chaos polynomial `F` satisfies `∫ x, |eval x F| ∂(stdGaussian d) < √(2 / π)`. -/
theorem chaos4_l1_lt_sqrt_two_div_pi_of_unit {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) := by
  rcases le_total (sParam F) (1 / 66500 : ℝ) with hs_lo | hs_hi
  · exact chaos4_l1_lt_sqrt_two_div_pi_of_s_le hF hunit hs_lo
  · have hs : 3 / 200000 ≤ sParam F := (by norm_num : (3 : ℝ) / 200000 ≤ 1 / 66500).trans hs_hi
    exact (chaos4_l1_lt_fourthBoundQ_of_s_ge hF hunit hs).trans fourthBound_lt_sqrt_two_div_pi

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

private lemma sqrt_two_div_pi_le_829_div_1000 : √(2 / Real.pi) ≤ 829 / 1000 := by
  have hpi : 31415 / 10000 < Real.pi := by have := Real.pi_gt_d4; linarith
  have hsq : 2 / Real.pi ≤ (829 / 1000 : ℝ) ^ 2 := by
    rw [div_le_iff₀ Real.pi_pos]
    nlinarith
  exact Real.sqrt_le_iff.2 ⟨by norm_num, hsq⟩

private lemma sqrt_two_div_pi_le_sqrt17_div_5 : √(2 / Real.pi) ≤ √17 / 5 := by
  have hpi : 31415 / 10000 < Real.pi := by have := Real.pi_gt_d4; linarith
  have hsq : 2 / Real.pi ≤ (√17 / 5) ^ 2 := by
    rw [div_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 17), div_le_iff₀ Real.pi_pos]
    nlinarith
  exact Real.sqrt_le_iff.2 ⟨by positivity, hsq⟩

theorem chaos4_l1_lt_829_div_1000 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hpos : 0 < gaussE d (F ^ 2)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < (829 / 1000 : ℝ) * Real.sqrt (gaussE d (F ^ 2)) :=
  (chaos4_l1_lt_sqrt_two_div_pi_sharp hF hpos).trans_le
    (mul_le_mul_of_nonneg_right sqrt_two_div_pi_le_829_div_1000 (Real.sqrt_nonneg _))

theorem chaos4_l1_le_829_div_1000 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    ∫ x, |eval x F| ∂(stdGaussian d) ≤ (829 / 1000 : ℝ) * Real.sqrt (gaussE d (F ^ 2)) :=
  (chaos4_l1_le_sqrt_two_div_pi_sharp hF).trans
    (mul_le_mul_of_nonneg_right sqrt_two_div_pi_le_829_div_1000 (Real.sqrt_nonneg _))

theorem chaos4_l1_lt_sqrt17_div_5 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hpos : 0 < gaussE d (F ^ 2))
    (_hs : gaussE d (F ^ 4) - 3 * (gaussE d (F ^ 2)) ^ 2 ≤ 45 * (gaussE d (F ^ 2)) ^ 2
        ∨ 146 * (gaussE d (F ^ 2)) ^ 2 ≤ gaussE d (F ^ 4) - 3 * (gaussE d (F ^ 2)) ^ 2) :
    ∫ x, |eval x F| ∂(stdGaussian d) < (Real.sqrt 17 / 5) * Real.sqrt (gaussE d (F ^ 2)) :=
  (chaos4_l1_lt_sqrt_two_div_pi_sharp hF hpos).trans_le
    (mul_le_mul_of_nonneg_right sqrt_two_div_pi_le_sqrt17_div_5 (Real.sqrt_nonneg _))

theorem chaos4_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hpos : 0 < gaussE d (F ^ 2))
    (_hs : 330 * (gaussE d (F ^ 2)) ^ 2 ≤ gaussE d (F ^ 4) - 3 * (gaussE d (F ^ 2)) ^ 2) :
    ∫ x, |eval x F| ∂(stdGaussian d) < Real.sqrt (2 / Real.pi) * Real.sqrt (gaussE d (F ^ 2)) :=
  chaos4_l1_lt_sqrt_two_div_pi_sharp hF hpos

end

end Chaos.Fourth
