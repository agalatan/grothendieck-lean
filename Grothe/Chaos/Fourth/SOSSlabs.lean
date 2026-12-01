import Grothe.Chaos.Fourth.SOSSound
import Grothe.Chaos.Fourth.Rows.Row00
import Grothe.Chaos.Fourth.Rows.Row01
import Grothe.Chaos.Fourth.Rows.Row02
import Grothe.Chaos.Fourth.Rows.Row03
import Grothe.Chaos.Fourth.Rows.Row04
import Grothe.Chaos.Fourth.Rows.Row05
import Grothe.Chaos.Fourth.Rows.Row06
import Grothe.Chaos.Fourth.Rows.Row07
import Grothe.Chaos.Fourth.Rows.Row08
import Grothe.Chaos.Fourth.Rows.Row09
import Grothe.Chaos.Fourth.Rows.Row10
import Grothe.Chaos.Fourth.Rows.Row11
import Grothe.Chaos.Fourth.Rows.Row12
import Grothe.Chaos.Fourth.Rows.Row13
import Grothe.Chaos.Fourth.Rows.Row14
import Grothe.Chaos.Fourth.Rows.Row15

/-!
# 16-slab real fourth-chaos SOS assembly across `s ∈ [0, 636]`

This module combines `chaos4SOSRow_sound` with the 16 kernel-checked certificates
`Grothe/Chaos/Fourth/Rows/Row00.lean`..`Row15.lean` covering the entire fourth-cumulant range
`s = E[F^4] - 3 ∈ [0, 636]` of unit-variance `F ∈ V₄(ℝᵈ)`:

* **Global (`s ∈ [0, 636]`)**: `E|F| < (829 / 1000) ‖F‖₂`,
* **Low & moderate/high kurtosis (`s ∈ [0, 45] ∪ [146, 636]`)**: `E|F| < (√17 / 5) ‖F‖₂`,
* **High-kurtosis Gaussian regime (`s ∈ [330, 636]`)**: `E|F| < √(2 / π) ‖F‖₂`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open MeasureTheory MvPolynomial

namespace Grothe.Chaos.Fourth

noncomputable section

private lemma apply_row {r : Chaos4SOSRow} {d : ℕ} {F : MvPolynomial (Fin d) ℝ} {B : ℝ}
    (hok : checkChaos4SOSRow r = true)
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (r.sLo : ℝ) ≤ sParam F) (hsHi : sParam F ≤ (r.sHi : ℝ))
    (hB : (r.bound : ℝ) ≤ B) :
    ∫ x, |eval x F| ∂(stdGaussian d) < B :=
  (chaos4SOSRow_sound hok hF hunit hsLo hsHi).trans_le hB

private lemma rat_lt_sqrt17_div_5 {q : ℚ} (hq0 : 0 ≤ q) (hq : q ^ 2 < 17 / 25) :
    (q : ℝ) ≤ Real.sqrt 17 / 5 := by
  have hqR0 : (0 : ℝ) ≤ (q : ℝ) := by exact_mod_cast hq0
  have hsq : (q : ℝ) ^ 2 ≤ (Real.sqrt 17 / 5) ^ 2 := by
    rw [div_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 17)]
    have hqR : ((q ^ 2 : ℚ) : ℝ) < ((17 / 25 : ℚ) : ℝ) := Rat.cast_lt.2 hq
    push_cast at hqR
    linarith
  have hpos : (0 : ℝ) ≤ Real.sqrt 17 / 5 := by positivity
  rw [← Real.sqrt_sq hqR0, ← Real.sqrt_sq hpos]
  exact Real.sqrt_le_sqrt hsq

private lemma rat_lt_sqrt_two_div_pi {q : ℚ} (hq0 : 0 ≤ q) (hq : q ^ 2 * (31416 / 10000) < 2) :
    (q : ℝ) ≤ Real.sqrt (2 / Real.pi) := by
  have hqR0 : (0 : ℝ) ≤ (q : ℝ) := by exact_mod_cast hq0
  have hpi_pos : 0 < Real.pi := Real.pi_pos
  have hpi_lt : Real.pi < 31416 / 10000 := by
    have h := Real.pi_lt_d4
    norm_num at h ⊢
    exact h
  have hsq : (q : ℝ) ^ 2 ≤ (Real.sqrt (2 / Real.pi)) ^ 2 := by
    rw [Real.sq_sqrt (div_pos (by norm_num) hpi_pos).le, le_div_iff₀ hpi_pos]
    have h1 : (q : ℝ) ^ 2 * Real.pi ≤ (q : ℝ) ^ 2 * (31416 / 10000 : ℝ) :=
      mul_le_mul_of_nonneg_left hpi_lt.le (sq_nonneg _)
    have h2 : ((q ^ 2 * (31416 / 10000) : ℚ) : ℝ) < 2 := by exact_mod_cast hq
    push_cast at h2
    linarith
  have hpos : 0 ≤ Real.sqrt (2 / Real.pi) := Real.sqrt_nonneg _
  rw [← Real.sqrt_sq hqR0, ← Real.sqrt_sq hpos]
  exact Real.sqrt_le_sqrt hsq

/-- Unit-variance global bound `E|F| < 829 / 1000` on `Chaos4`. -/
theorem chaos4_unit_l1_lt_829_div_1000 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) :
    ∫ x, |eval x F| ∂(stdGaussian d) < 829 / 1000 := by
  have hE := gaussE_isGaussianExpectation d
  have hs0 : (0 : ℝ) ≤ sParam F := by
    obtain ⟨ha1, _, ha2, _, ha3, _⟩ := a_polytope_bounds hF hunit
    linarith [sParam_eq hF hunit]
  have hs636 : sParam F ≤ 636 := by
    have h := hF.fourth_cumulant_le_636 hE
    rw [hunit] at h
    unfold sParam; linarith
  by_cases h0 : sParam F ≤ 1 / 2
  · exact apply_row checkChaos4SOSRow00_ok hF hunit
      (by dsimp [chaos4SOSRow00]; norm_num; linarith)
      (by dsimp [chaos4SOSRow00]; norm_num; linarith)
      (by dsimp [chaos4SOSRow00]; norm_num)
  by_cases h1 : sParam F ≤ 2
  · exact apply_row checkChaos4SOSRow01_ok hF hunit
      (by dsimp [chaos4SOSRow01]; norm_num; linarith)
      (by dsimp [chaos4SOSRow01]; norm_num; linarith)
      (by dsimp [chaos4SOSRow01]; norm_num)
  by_cases h2 : sParam F ≤ 6
  · exact apply_row checkChaos4SOSRow02_ok hF hunit
      (by dsimp [chaos4SOSRow02]; norm_num; linarith)
      (by dsimp [chaos4SOSRow02]; norm_num; linarith)
      (by dsimp [chaos4SOSRow02]; norm_num)
  by_cases h3 : sParam F ≤ 20
  · exact apply_row checkChaos4SOSRow03_ok hF hunit
      (by dsimp [chaos4SOSRow03]; norm_num; linarith)
      (by dsimp [chaos4SOSRow03]; norm_num; linarith)
      (by dsimp [chaos4SOSRow03]; norm_num)
  by_cases h4 : sParam F ≤ 45
  · exact apply_row checkChaos4SOSRow04_ok hF hunit
      (by dsimp [chaos4SOSRow04]; norm_num; linarith)
      (by dsimp [chaos4SOSRow04]; norm_num; linarith)
      (by dsimp [chaos4SOSRow04]; norm_num)
  by_cases h5 : sParam F ≤ 68
  · exact apply_row checkChaos4SOSRow05_ok hF hunit
      (by dsimp [chaos4SOSRow05]; norm_num; linarith)
      (by dsimp [chaos4SOSRow05]; norm_num; linarith)
      (by dsimp [chaos4SOSRow05]; norm_num)
  by_cases h6 : sParam F ≤ 92
  · exact apply_row checkChaos4SOSRow06_ok hF hunit
      (by dsimp [chaos4SOSRow06]; norm_num; linarith)
      (by dsimp [chaos4SOSRow06]; norm_num; linarith)
      (by dsimp [chaos4SOSRow06]; norm_num)
  by_cases h7 : sParam F ≤ 118
  · exact apply_row checkChaos4SOSRow07_ok hF hunit
      (by dsimp [chaos4SOSRow07]; norm_num; linarith)
      (by dsimp [chaos4SOSRow07]; norm_num; linarith)
      (by dsimp [chaos4SOSRow07]; norm_num)
  by_cases h8 : sParam F ≤ 146
  · exact apply_row checkChaos4SOSRow08_ok hF hunit
      (by dsimp [chaos4SOSRow08]; norm_num; linarith)
      (by dsimp [chaos4SOSRow08]; norm_num; linarith)
      (by dsimp [chaos4SOSRow08]; norm_num)
  by_cases h9 : sParam F ≤ 195
  · exact apply_row checkChaos4SOSRow09_ok hF hunit
      (by dsimp [chaos4SOSRow09]; norm_num; linarith)
      (by dsimp [chaos4SOSRow09]; norm_num; linarith)
      (by dsimp [chaos4SOSRow09]; norm_num)
  by_cases h10 : sParam F ≤ 260
  · exact apply_row checkChaos4SOSRow10_ok hF hunit
      (by dsimp [chaos4SOSRow10]; norm_num; linarith)
      (by dsimp [chaos4SOSRow10]; norm_num; linarith)
      (by dsimp [chaos4SOSRow10]; norm_num)
  by_cases h11 : sParam F ≤ 330
  · exact apply_row checkChaos4SOSRow11_ok hF hunit
      (by dsimp [chaos4SOSRow11]; norm_num; linarith)
      (by dsimp [chaos4SOSRow11]; norm_num; linarith)
      (by dsimp [chaos4SOSRow11]; norm_num)
  by_cases h12 : sParam F ≤ 405
  · exact apply_row checkChaos4SOSRow12_ok hF hunit
      (by dsimp [chaos4SOSRow12]; norm_num; linarith)
      (by dsimp [chaos4SOSRow12]; norm_num; linarith)
      (by dsimp [chaos4SOSRow12]; norm_num)
  by_cases h13 : sParam F ≤ 480
  · exact apply_row checkChaos4SOSRow13_ok hF hunit
      (by dsimp [chaos4SOSRow13]; norm_num; linarith)
      (by dsimp [chaos4SOSRow13]; norm_num; linarith)
      (by dsimp [chaos4SOSRow13]; norm_num)
  by_cases h14 : sParam F ≤ 560
  · exact apply_row checkChaos4SOSRow14_ok hF hunit
      (by dsimp [chaos4SOSRow14]; norm_num; linarith)
      (by dsimp [chaos4SOSRow14]; norm_num; linarith)
      (by dsimp [chaos4SOSRow14]; norm_num)
  · exact apply_row checkChaos4SOSRow15_ok hF hunit
      (by dsimp [chaos4SOSRow15]; norm_num; linarith)
      (by dsimp [chaos4SOSRow15]; norm_num; linarith)
      (by dsimp [chaos4SOSRow15]; norm_num)

/-- Unit-variance bound `E|F| < √17 / 5` on `s ∈ [0, 45] ∪ [146, 636]`. -/
theorem chaos4_unit_l1_lt_sqrt17_div_5 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hs : sParam F ≤ 45 ∨ 146 ≤ sParam F) :
    ∫ x, |eval x F| ∂(stdGaussian d) < Real.sqrt 17 / 5 := by
  have hE := gaussE_isGaussianExpectation d
  have hs0 : (0 : ℝ) ≤ sParam F := by
    obtain ⟨ha1, _, ha2, _, ha3, _⟩ := a_polytope_bounds hF hunit
    linarith [sParam_eq hF hunit]
  have hs636 : sParam F ≤ 636 := by
    have h := hF.fourth_cumulant_le_636 hE
    rw [hunit] at h
    unfold sParam; linarith
  rcases hs with hle45 | hge146
  · by_cases h0 : sParam F ≤ 1 / 2
    · exact apply_row checkChaos4SOSRow00_ok hF hunit
        (by dsimp [chaos4SOSRow00]; norm_num; linarith)
        (by dsimp [chaos4SOSRow00]; norm_num; linarith)
        (by dsimp [chaos4SOSRow00]; exact rat_lt_sqrt17_div_5 (by norm_num) (by norm_num))
    by_cases h1 : sParam F ≤ 2
    · exact apply_row checkChaos4SOSRow01_ok hF hunit
        (by dsimp [chaos4SOSRow01]; norm_num; linarith)
        (by dsimp [chaos4SOSRow01]; norm_num; linarith)
        (by dsimp [chaos4SOSRow01]; exact rat_lt_sqrt17_div_5 (by norm_num) (by norm_num))
    by_cases h2 : sParam F ≤ 6
    · exact apply_row checkChaos4SOSRow02_ok hF hunit
        (by dsimp [chaos4SOSRow02]; norm_num; linarith)
        (by dsimp [chaos4SOSRow02]; norm_num; linarith)
        (by dsimp [chaos4SOSRow02]; exact rat_lt_sqrt17_div_5 (by norm_num) (by norm_num))
    by_cases h3 : sParam F ≤ 20
    · exact apply_row checkChaos4SOSRow03_ok hF hunit
        (by dsimp [chaos4SOSRow03]; norm_num; linarith)
        (by dsimp [chaos4SOSRow03]; norm_num; linarith)
        (by dsimp [chaos4SOSRow03]; exact rat_lt_sqrt17_div_5 (by norm_num) (by norm_num))
    · exact apply_row checkChaos4SOSRow04_ok hF hunit
        (by dsimp [chaos4SOSRow04]; norm_num; linarith)
        (by dsimp [chaos4SOSRow04]; norm_num; linarith)
        (by dsimp [chaos4SOSRow04]; exact rat_lt_sqrt17_div_5 (by norm_num) (by norm_num))
  · by_cases h9 : sParam F ≤ 195
    · exact apply_row checkChaos4SOSRow09_ok hF hunit
        (by dsimp [chaos4SOSRow09]; norm_num; linarith)
        (by dsimp [chaos4SOSRow09]; norm_num; linarith)
        (by dsimp [chaos4SOSRow09]; exact rat_lt_sqrt17_div_5 (by norm_num) (by norm_num))
    by_cases h10 : sParam F ≤ 260
    · exact apply_row checkChaos4SOSRow10_ok hF hunit
        (by dsimp [chaos4SOSRow10]; norm_num; linarith)
        (by dsimp [chaos4SOSRow10]; norm_num; linarith)
        (by dsimp [chaos4SOSRow10]; exact rat_lt_sqrt17_div_5 (by norm_num) (by norm_num))
    by_cases h11 : sParam F ≤ 330
    · exact apply_row checkChaos4SOSRow11_ok hF hunit
        (by dsimp [chaos4SOSRow11]; norm_num; linarith)
        (by dsimp [chaos4SOSRow11]; norm_num; linarith)
        (by dsimp [chaos4SOSRow11]; exact rat_lt_sqrt17_div_5 (by norm_num) (by norm_num))
    by_cases h12 : sParam F ≤ 405
    · exact apply_row checkChaos4SOSRow12_ok hF hunit
        (by dsimp [chaos4SOSRow12]; norm_num; linarith)
        (by dsimp [chaos4SOSRow12]; norm_num; linarith)
        (by dsimp [chaos4SOSRow12]; exact rat_lt_sqrt17_div_5 (by norm_num) (by norm_num))
    by_cases h13 : sParam F ≤ 480
    · exact apply_row checkChaos4SOSRow13_ok hF hunit
        (by dsimp [chaos4SOSRow13]; norm_num; linarith)
        (by dsimp [chaos4SOSRow13]; norm_num; linarith)
        (by dsimp [chaos4SOSRow13]; exact rat_lt_sqrt17_div_5 (by norm_num) (by norm_num))
    by_cases h14 : sParam F ≤ 560
    · exact apply_row checkChaos4SOSRow14_ok hF hunit
        (by dsimp [chaos4SOSRow14]; norm_num; linarith)
        (by dsimp [chaos4SOSRow14]; norm_num; linarith)
        (by dsimp [chaos4SOSRow14]; exact rat_lt_sqrt17_div_5 (by norm_num) (by norm_num))
    · exact apply_row checkChaos4SOSRow15_ok hF hunit
        (by dsimp [chaos4SOSRow15]; norm_num; linarith)
        (by dsimp [chaos4SOSRow15]; norm_num; linarith)
        (by dsimp [chaos4SOSRow15]; exact rat_lt_sqrt17_div_5 (by norm_num) (by norm_num))

/-- Unit-variance bound `E|F| < √(2 / π)` on the high-kurtosis regime `s ∈ [330, 636]`. -/
theorem chaos4_unit_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hs : 330 ≤ sParam F) :
    ∫ x, |eval x F| ∂(stdGaussian d) < Real.sqrt (2 / Real.pi) := by
  have hE := gaussE_isGaussianExpectation d
  have hs636 : sParam F ≤ 636 := by
    have h := hF.fourth_cumulant_le_636 hE
    rw [hunit] at h
    unfold sParam; linarith
  by_cases h12 : sParam F ≤ 405
  · exact apply_row checkChaos4SOSRow12_ok hF hunit
      (by dsimp [chaos4SOSRow12]; norm_num; linarith)
      (by dsimp [chaos4SOSRow12]; norm_num; linarith)
      (by dsimp [chaos4SOSRow12]; exact rat_lt_sqrt_two_div_pi (by norm_num) (by norm_num))
  by_cases h13 : sParam F ≤ 480
  · exact apply_row checkChaos4SOSRow13_ok hF hunit
      (by dsimp [chaos4SOSRow13]; norm_num; linarith)
      (by dsimp [chaos4SOSRow13]; norm_num; linarith)
      (by dsimp [chaos4SOSRow13]; exact rat_lt_sqrt_two_div_pi (by norm_num) (by norm_num))
  by_cases h14 : sParam F ≤ 560
  · exact apply_row checkChaos4SOSRow14_ok hF hunit
      (by dsimp [chaos4SOSRow14]; norm_num; linarith)
      (by dsimp [chaos4SOSRow14]; norm_num; linarith)
      (by dsimp [chaos4SOSRow14]; exact rat_lt_sqrt_two_div_pi (by norm_num) (by norm_num))
  · exact apply_row checkChaos4SOSRow15_ok hF hunit
      (by dsimp [chaos4SOSRow15]; norm_num; linarith)
      (by dsimp [chaos4SOSRow15]; norm_num; linarith)
      (by dsimp [chaos4SOSRow15]; exact rat_lt_sqrt_two_div_pi (by norm_num) (by norm_num))

/-! ### Homogeneous `L¹`–`L²` scaling to arbitrary variance on `Chaos4` -/

lemma Chaos4.C_mul {ι : Type*} [Fintype ι] {F : MvPolynomial ι ℝ} (hF : Chaos4 F) (c : ℝ) :
    Chaos4 (C c * F) where
  eig := by rw [ouL_C_mul, hF.eig]; ring
  quartic i j k l := by
    obtain ⟨v, hv⟩ := hF.quartic i j k l
    refine ⟨c * v, ?_⟩
    rw [pderiv_C_mul, pderiv_C_mul, pderiv_C_mul, pderiv_C_mul, hv, ← map_mul]

private lemma chaos4_scale_to_unit {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hpos : 0 < gaussE d (F ^ 2)) :
    let σ := Real.sqrt (gaussE d (F ^ 2))
    let F0 := C (1 / σ) * F
    0 < σ ∧ Chaos4 F0 ∧ gaussE d (F0 ^ 2) = 1 ∧
      sParam F0 = (gaussE d (F ^ 4) - 3 * (gaussE d (F ^ 2)) ^ 2) / (gaussE d (F ^ 2)) ^ 2 ∧
      ∫ x, |eval x F| ∂(stdGaussian d) = σ * ∫ x, |eval x F0| ∂(stdGaussian d) := by
  set S := gaussE d (F ^ 2)
  set σ := Real.sqrt S
  have hσ_pos : 0 < σ := Real.sqrt_pos.2 hpos
  have hσ_ne : σ ≠ 0 := hσ_pos.ne'
  have hσ_sq : σ ^ 2 = S := Real.sq_sqrt hpos.le
  set F0 := C (1 / σ) * F
  have hF0 : Chaos4 F0 := hF.C_mul (1 / σ)
  have hunit : gaussE d (F0 ^ 2) = 1 := by
    have heq : F0 ^ 2 = C (1 / σ ^ 2) * F ^ 2 := by
      simp only [F0, mul_pow, ← map_pow, div_pow, one_pow]
    rw [heq, C_mul_apply, hσ_sq]
    exact one_div_mul_cancel hpos.ne'
  have hs0 : sParam F0 = (gaussE d (F ^ 4) - 3 * S ^ 2) / S ^ 2 := by
    have heq4 : F0 ^ 4 = C (1 / σ ^ 4) * F ^ 4 := by
      simp only [F0, mul_pow, ← map_pow, div_pow, one_pow]
    have hσ4 : σ ^ 4 = S ^ 2 := by
      rw [show (4 : ℕ) = 2 * 2 from rfl, pow_mul, hσ_sq]
    unfold sParam
    rw [heq4, C_mul_apply, hσ4]
    field_simp [hpos.ne']
  have hint : ∫ x, |eval x F| ∂(stdGaussian d) = σ * ∫ x, |eval x F0| ∂(stdGaussian d) := by
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
    simp only [F0, map_mul, eval_C, abs_mul, abs_of_pos (one_div_pos.2 hσ_pos)]
    field_simp [hσ_ne]
  exact ⟨hσ_pos, hF0, hunit, hs0, hint⟩

theorem chaos4_l1_lt_829_div_1000 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hpos : 0 < gaussE d (F ^ 2)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < (829 / 1000 : ℝ) * Real.sqrt (gaussE d (F ^ 2)) := by
  obtain ⟨hσ, hF0, hunit, _, hint⟩ := chaos4_scale_to_unit hF hpos
  have hu := chaos4_unit_l1_lt_829_div_1000 hF0 hunit
  rw [hint, mul_comm]
  exact mul_lt_mul_of_pos_right hu hσ

theorem chaos4_l1_le_829_div_1000 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    ∫ x, |eval x F| ∂(stdGaussian d) ≤ (829 / 1000 : ℝ) * Real.sqrt (gaussE d (F ^ 2)) := by
  have hnn : 0 ≤ gaussE d (F ^ 2) := gaussE_sq_nonneg F
  rcases hnn.eq_or_lt with h0 | hpos
  · have hzero_sq : ∫ x, (eval x F) ^ 2 ∂(stdGaussian d) = 0 := by
      simpa [gaussE_apply, map_pow] using h0.symm
    have hae := (integral_eq_zero_iff_of_nonneg (fun _ ↦ sq_nonneg _)
      (integrable_eval (F ^ 2) |>.congr (Filter.Eventually.of_forall fun x ↦ by simp))).1 hzero_sq
    have habs0 : ∫ x, |eval x F| ∂(stdGaussian d) = 0 := by
      refine integral_eq_zero_of_ae (hae.mono fun x hx ↦ ?_)
      dsimp only [Pi.zero_apply] at hx ⊢
      have : eval x F = 0 := sq_eq_zero_iff.1 hx
      simp [this]
    rw [habs0, ← h0, Real.sqrt_zero, mul_zero]
  · exact (chaos4_l1_lt_829_div_1000 hF hpos).le

theorem chaos4_l1_lt_sqrt17_div_5 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hpos : 0 < gaussE d (F ^ 2))
    (hs : gaussE d (F ^ 4) - 3 * (gaussE d (F ^ 2)) ^ 2 ≤ 45 * (gaussE d (F ^ 2)) ^ 2
        ∨ 146 * (gaussE d (F ^ 2)) ^ 2 ≤ gaussE d (F ^ 4) - 3 * (gaussE d (F ^ 2)) ^ 2) :
    ∫ x, |eval x F| ∂(stdGaussian d) < (Real.sqrt 17 / 5) * Real.sqrt (gaussE d (F ^ 2)) := by
  obtain ⟨hσ, hF0, hunit, hs0, hint⟩ := chaos4_scale_to_unit hF hpos
  have hS2 : 0 < (gaussE d (F ^ 2)) ^ 2 := sq_pos_of_pos hpos
  have hs0_cond : sParam (C (1 / Real.sqrt (gaussE d (F ^ 2))) * F) ≤ 45
      ∨ 146 ≤ sParam (C (1 / Real.sqrt (gaussE d (F ^ 2))) * F) := by
    rw [hs0]
    rcases hs with hle | hge
    · left; exact (div_le_iff₀ hS2).2 hle
    · right; exact (le_div_iff₀ hS2).2 hge
  have hu := chaos4_unit_l1_lt_sqrt17_div_5 hF0 hunit hs0_cond
  rw [hint, mul_comm]
  exact mul_lt_mul_of_pos_right hu hσ

theorem chaos4_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hpos : 0 < gaussE d (F ^ 2))
    (hs : 330 * (gaussE d (F ^ 2)) ^ 2 ≤ gaussE d (F ^ 4) - 3 * (gaussE d (F ^ 2)) ^ 2) :
    ∫ x, |eval x F| ∂(stdGaussian d) < Real.sqrt (2 / Real.pi) * Real.sqrt (gaussE d (F ^ 2)) := by
  obtain ⟨hσ, hF0, hunit, hs0, hint⟩ := chaos4_scale_to_unit hF hpos
  have hS2 : 0 < (gaussE d (F ^ 2)) ^ 2 := sq_pos_of_pos hpos
  have hs0_cond : 330 ≤ sParam (C (1 / Real.sqrt (gaussE d (F ^ 2))) * F) := by
    rw [hs0]; exact (le_div_iff₀ hS2).2 hs
  have hu := chaos4_unit_l1_lt_sqrt_two_div_pi hF0 hunit hs0_cond
  rw [hint, mul_comm]
  exact mul_lt_mul_of_pos_right hu hσ

end

end Grothe.Chaos.Fourth
