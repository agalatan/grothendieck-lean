import Grothe.Chaos.Third.SOSSound
import Grothe.Chaos.Third.Rows.Row00
import Grothe.Chaos.Third.Rows.Row01
import Grothe.Chaos.Third.Rows.Row02
import Grothe.Chaos.Third.Rows.Row03
import Grothe.Chaos.Third.Rows.Row04
import Grothe.Chaos.Third.Rows.Row05
import Grothe.Chaos.Third.Rows.Row06
import Grothe.Chaos.Third.Rows.Row07
import Grothe.Chaos.Third.Rows.Row08
import Grothe.Chaos.Third.Rows.Row09
import Grothe.Chaos.Third.Rows.Row10
import Grothe.Chaos.Third.Rows.Row11
import Grothe.Chaos.Third.Rows.Row12
import Grothe.Chaos.Third.Rows.Row13
import Grothe.Chaos.Third.Rows.Row14
import Grothe.Chaos.Third.Rows.Row15
import Grothe.Chaos.Third.Rows.Row16
import Grothe.Chaos.Third.Rows.Row17
import Grothe.Chaos.Third.Rows.Row18
import Grothe.Chaos.Third.Rows.Row19
import Grothe.Chaos.Third.Rows.Row20
import Grothe.Chaos.Third.Rows.Row21
import Grothe.Chaos.Third.Rows.Row22
import Grothe.Chaos.Third.Rows.Row23
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Certified SOS slab assembly on `[1/2000, 90]` and `[0, 90]` for real third Wiener chaos

Chaining `chaos3SOSRow_sound` across the 24 kernel-certified slabs `Row00..Row23` establishes:

1. **Sharp Gaussian bound on the collar + bulk regime `s ≥ 1/2000`**
   (`chaos3_l1_lt_sqrt_two_div_pi_of_s_ge`): for every normalized `F ∈ V₃(ℝᵈ)` (`Chaos3 F`,
   `gaussE d (F * F) = 1`) whose fourth cumulant `s = gaussE d (F ^ 4) - 3` satisfies
   `1 / 2000 ≤ s`, `∫ x, |eval x F| ∂(stdGaussian d) < 1595769 / 2000000 < √(2 / π)`.
2. **Unconditional global `#458` bound on all of `V₃(ℝᵈ)`** (`chaos3_l1_le_399_div_500`,
   `chaos3_l1_le_sqrt17_div_5`): chaining `Row23` (`[0, 1/20]`) with `Row06..Row22` (`[1/20, 90]`)
   proves `∫ x, |eval x F| ∂(stdGaussian d) ≤ (399 / 500) * √(gaussE d (F * F))` and
   `≤ (√17 / 5) * √(gaussE d (F * F))` for all `d` and all `F ∈ V₃(ℝᵈ)` (strict whenever
   `0 < gaussE d (F * F)`).
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset MeasureTheory MvPolynomial

namespace Grothe.Chaos.Third


noncomputable section

/-- Every normalized `Chaos3 F` (`gaussE d (F * F) = 1`) has fourth cumulant
`s = gaussE d (F ^ 4) - 3 ∈ (0, 90]`. -/
lemma Chaos3.fourth_cumulant_mem {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) :
    0 < gaussE d (F ^ 4) - 3 ∧ gaussE d (F ^ 4) - 3 ≤ 90 := by
  have hE := gaussE_isGaussianExpectation d
  have hF2_sq : gaussE d (F ^ 2) = 1 := by rw [sq, hF2]
  have htrM : ∑ i, gramM F i i = 1 := by rw [hF.trace_gramM hE, hF2]
  have hm_pos : 0 < invM F := by
    rcases (invM_nonneg F).eq_or_lt with hm0 | hm_pos
    · exfalso
      have hsum0 : ∑ i : Fin d, ∑ j : Fin d, gramM F i j ^ 2 = 0 := by
        rw [← invM_eq_sum_sq]; exact hm0.symm
      have hdiag0 : ∀ i : Fin d, gramM F i i = 0 := fun i ↦ by
        have hi0 : ∑ j : Fin d, gramM F i j ^ 2 = 0 :=
          (Finset.sum_eq_zero_iff_of_nonneg fun k _ ↦
            Finset.sum_nonneg fun j _ ↦ sq_nonneg _).1 hsum0 i (Finset.mem_univ i)
        have hii : gramM F i i ^ 2 = 0 :=
          (Finset.sum_eq_zero_iff_of_nonneg fun j _ ↦ sq_nonneg _).1 hi0 i (Finset.mem_univ i)
        exact sq_eq_zero_iff.1 hii
      have h0 : (∑ i : Fin d, gramM F i i) = 0 := Finset.sum_eq_zero fun i _ ↦ hdiag0 i
      linarith only [htrM, h0]
    · exact hm_pos
  have hm_le : invM F ≤ 1 := by
    have h := invM_le_sq_trace F
    rwa [htrM, one_pow] at h
  have hu_nn : 0 ≤ invU F := invU_nonneg F
  have hu_le : invU F ≤ invM F := invU_le_invM F
  have hs_eq : gaussE d (F ^ 4) - 3 = 36 * invM F + 54 * invU F := by
    have hw := hF.wick4_inv hE
    rwa [hF2_sq, one_pow, mul_one] at hw
  exact ⟨by linarith, by linarith⟩

/-- Rational enclosure `1595769 / 2000000 < √(2 / π)` (`0.7978845 < 0.7978845608…`). -/
lemma collar_claim_lt_sqrt_two_div_pi :
    (1595769 / 2000000 : ℝ) < √(2 / Real.pi) := by
  have hpi_pos : 0 < Real.pi := Real.pi_pos
  have hpi_lt := Real.pi_lt_d20
  have hsq : (1595769 / 2000000 : ℝ) ^ 2 < 2 / Real.pi := by
    rw [lt_div_iff₀ hpi_pos]
    nlinarith
  have hlhs_nn : (0 : ℝ) ≤ 1595769 / 2000000 := by norm_num
  rw [← Real.sqrt_sq hlhs_nn]
  exact Real.sqrt_lt_sqrt (sq_nonneg _) hsq

private lemma row_lt_of_bound_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ} {r : Chaos3SOSRow}
    (hok : checkChaos3SOSRow r = true) (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    (hsLo : (r.sLo : ℝ) ≤ gaussE d (F ^ 4) - 3) (hsHi : gaussE d (F ^ 4) - 3 ≤ (r.sHi : ℝ))
    {B : ℝ} (hB : (r.bound : ℝ) ≤ B) :
    ∫ x, |eval x F| ∂(stdGaussian d) < B :=
  (chaos3SOSRow_sound hok hF hF2 hsLo hsHi).trans_le hB

/-- Bulk slabs `Row06..Row22` certify `∫ |F| < 1595769 / 2000000` across `s ∈ [1/20, 90]`. -/
lemma chaos3_l1_lt_bulk_of_s_ge {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    (hs : (1 / 20 : ℝ) ≤ gaussE d (F ^ 4) - 3) :
    ∫ x, |eval x F| ∂(stdGaussian d) < 1595769 / 2000000 := by
  set s := gaussE d (F ^ 4) - 3
  have hs90 : s ≤ 90 := (hF.fourth_cumulant_mem hF2).2
  by_cases h06 : s ≤ 3 / 50
  · exact row_lt_of_bound_le chaos3SOSRow06_ok hF hF2
      (by dsimp only [chaos3SOSRow06]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow06]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow06]; norm_num)
  by_cases h07 : s ≤ 1 / 10
  · exact row_lt_of_bound_le chaos3SOSRow07_ok hF hF2
      (by dsimp only [chaos3SOSRow07]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow07]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow07]; norm_num)
  by_cases h08 : s ≤ 4 / 25
  · exact row_lt_of_bound_le chaos3SOSRow08_ok hF hF2
      (by dsimp only [chaos3SOSRow08]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow08]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow08]; norm_num)
  by_cases h09 : s ≤ 1 / 4
  · exact row_lt_of_bound_le chaos3SOSRow09_ok hF hF2
      (by dsimp only [chaos3SOSRow09]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow09]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow09]; norm_num)
  by_cases h10 : s ≤ 2 / 5
  · exact row_lt_of_bound_le chaos3SOSRow10_ok hF hF2
      (by dsimp only [chaos3SOSRow10]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow10]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow10]; norm_num)
  by_cases h11 : s ≤ 3 / 4
  · exact row_lt_of_bound_le chaos3SOSRow11_ok hF hF2
      (by dsimp only [chaos3SOSRow11]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow11]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow11]; norm_num)
  by_cases h12 : s ≤ 13 / 10
  · exact row_lt_of_bound_le chaos3SOSRow12_ok hF hF2
      (by dsimp only [chaos3SOSRow12]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow12]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow12]; norm_num)
  by_cases h13 : s ≤ 11 / 5
  · exact row_lt_of_bound_le chaos3SOSRow13_ok hF hF2
      (by dsimp only [chaos3SOSRow13]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow13]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow13]; norm_num)
  by_cases h14 : s ≤ 18 / 5
  · exact row_lt_of_bound_le chaos3SOSRow14_ok hF hF2
      (by dsimp only [chaos3SOSRow14]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow14]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow14]; norm_num)
  by_cases h15 : s ≤ 6
  · exact row_lt_of_bound_le chaos3SOSRow15_ok hF hF2
      (by dsimp only [chaos3SOSRow15]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow15]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow15]; norm_num)
  by_cases h16 : s ≤ 10
  · exact row_lt_of_bound_le chaos3SOSRow16_ok hF hF2
      (by dsimp only [chaos3SOSRow16]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow16]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow16]; norm_num)
  by_cases h17 : s ≤ 16
  · exact row_lt_of_bound_le chaos3SOSRow17_ok hF hF2
      (by dsimp only [chaos3SOSRow17]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow17]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow17]; norm_num)
  by_cases h18 : s ≤ 25
  · exact row_lt_of_bound_le chaos3SOSRow18_ok hF hF2
      (by dsimp only [chaos3SOSRow18]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow18]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow18]; norm_num)
  by_cases h19 : s ≤ 37
  · exact row_lt_of_bound_le chaos3SOSRow19_ok hF hF2
      (by dsimp only [chaos3SOSRow19]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow19]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow19]; norm_num)
  by_cases h20 : s ≤ 52
  · exact row_lt_of_bound_le chaos3SOSRow20_ok hF hF2
      (by dsimp only [chaos3SOSRow20]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow20]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow20]; norm_num)
  by_cases h21 : s ≤ 70
  · exact row_lt_of_bound_le chaos3SOSRow21_ok hF hF2
      (by dsimp only [chaos3SOSRow21]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow21]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow21]; norm_num)
  · exact row_lt_of_bound_le chaos3SOSRow22_ok hF hF2
      (by dsimp only [chaos3SOSRow22]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow22]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow22]; norm_num)

/-- Collar + bulk slabs `Row00..Row22` certify `∫ |F| < 1595769 / 2000000` across
`s ∈ [1/2000, 90]`. -/
theorem chaos3_l1_lt_collar_of_s_ge {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    (hs : (1 / 2000 : ℝ) ≤ gaussE d (F ^ 4) - 3) :
    ∫ x, |eval x F| ∂(stdGaussian d) < 1595769 / 2000000 := by
  set s := gaussE d (F ^ 4) - 3
  by_cases h00 : s ≤ 1 / 1200
  · exact row_lt_of_bound_le chaos3SOSRow00_ok hF hF2
      (by dsimp only [chaos3SOSRow00]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow00]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow00]; norm_num)
  by_cases h01 : s ≤ 1 / 700
  · exact row_lt_of_bound_le chaos3SOSRow01_ok hF hF2
      (by dsimp only [chaos3SOSRow01]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow01]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow01]; norm_num)
  by_cases h02 : s ≤ 1 / 350
  · exact row_lt_of_bound_le chaos3SOSRow02_ok hF hF2
      (by dsimp only [chaos3SOSRow02]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow02]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow02]; norm_num)
  by_cases h03 : s ≤ 1 / 150
  · exact row_lt_of_bound_le chaos3SOSRow03_ok hF hF2
      (by dsimp only [chaos3SOSRow03]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow03]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow03]; norm_num)
  by_cases h04 : s ≤ 1 / 50
  · exact row_lt_of_bound_le chaos3SOSRow04_ok hF hF2
      (by dsimp only [chaos3SOSRow04]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow04]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow04]; norm_num)
  by_cases h05 : s ≤ 1 / 20
  · exact row_lt_of_bound_le chaos3SOSRow05_ok hF hF2
      (by dsimp only [chaos3SOSRow05]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow05]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow05]; norm_num)
  · exact chaos3_l1_lt_bulk_of_s_ge hF hF2 (by linarith)

/-- Strict sharp Gaussian `L¹` bound `< √(2 / π)` across `s ≥ 1/2000`. -/
theorem chaos3_l1_lt_sqrt_two_div_pi_of_s_ge {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    (hs : (1 / 2000 : ℝ) ≤ gaussE d (F ^ 4) - 3) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  (chaos3_l1_lt_collar_of_s_ge hF hF2 hs).trans collar_claim_lt_sqrt_two_div_pi

/-- Unconditional `#458` bound `< 399 / 500` for every normalized `Chaos3 F` (`s ∈ (0, 90]`). -/
theorem chaos3_l1_lt_399_div_500_unit {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) :
    ∫ x, |eval x F| ∂(stdGaussian d) < 399 / 500 := by
  have hs0 : 0 < gaussE d (F ^ 4) - 3 := (hF.fourth_cumulant_mem hF2).1
  by_cases hs : gaussE d (F ^ 4) - 3 ≤ 1 / 20
  · exact row_lt_of_bound_le chaos3SOSRow23_ok hF hF2
      (by dsimp only [chaos3SOSRow23]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow23]; norm_num; linarith)
      (by dsimp only [chaos3SOSRow23]; norm_num)
  · exact (chaos3_l1_lt_bulk_of_s_ge hF hF2 (by linarith)).trans (by norm_num)

/-! ### Homogeneous `L¹`–`L²` rescaling -/

lemma sq_integral_abs_eval_le_gaussE {d : ℕ} (P : MvPolynomial (Fin d) ℝ) :
    (∫ x, |eval x P| ∂(stdGaussian d)) ^ 2 ≤ gaussE d (P * P) := by
  set a := ∫ x, |eval x P| ∂(stdGaussian d)
  have hnn : 0 ≤ ∫ x, (|eval x P| - a) ^ 2 ∂(stdGaussian d) :=
    integral_nonneg fun _ ↦ sq_nonneg _
  have hi_sq : Integrable (fun x ↦ (eval x P) ^ 2) (stdGaussian d) :=
    (integrable_eval (P * P)).congr (Filter.Eventually.of_forall fun x ↦ by simp [sq])
  have hi_abs : Integrable (fun x ↦ |eval x P|) (stdGaussian d) := (integrable_eval P).norm
  have hexp : ∫ x, (|eval x P| - a) ^ 2 ∂(stdGaussian d) = gaussE d (P * P) - a ^ 2 := by
    have hcongr : ∀ x, (|eval x P| - a) ^ 2 = (eval x P) ^ 2 - 2 * a * |eval x P| + a ^ 2 :=
      fun x ↦ by
        calc (|eval x P| - a) ^ 2 = |eval x P| ^ 2 - 2 * a * |eval x P| + a ^ 2 := by ring
          _ = (eval x P) ^ 2 - 2 * a * |eval x P| + a ^ 2 := by rw [sq_abs]
    simp_rw [hcongr]
    have hadd := integral_add (μ := stdGaussian d)
      (hi_sq.sub (hi_abs.const_mul (2 * a))) (integrable_const (a ^ 2))
    have hsub := integral_sub (μ := stdGaussian d) hi_sq (hi_abs.const_mul (2 * a))
    simp only [Pi.sub_apply] at hadd
    rw [hadd, hsub, integral_const_mul, integral_const]
    simp only [probReal_univ, one_smul]
    have hP2 : ∫ x, (eval x P) ^ 2 ∂(stdGaussian d) = gaussE d (P * P) := by
      rw [gaussE_apply]
      exact integral_congr_ae (Filter.Eventually.of_forall fun x ↦ by simp [sq])
    rw [hP2]; ring
  linarith only [hnn, hexp]

/-- Homogeneous strict rescaling from unit-variance `Chaos3` to arbitrary `0 < gaussE d (F * F)`. -/
lemma chaos3_l1_lt_of_unit_lt {d : ℕ} {B : ℝ}
    (hunit : ∀ G : MvPolynomial (Fin d) ℝ, Chaos3 G → gaussE d (G * G) = 1 →
      ∫ x, |eval x G| ∂(stdGaussian d) < B)
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) (hpos : 0 < gaussE d (F * F)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < B * √(gaussE d (F * F)) := by
  set σ := √(gaussE d (F * F))
  have hσ_pos : 0 < σ := Real.sqrt_pos.2 hpos
  set G := C (1 / σ) * F
  have hG : Chaos3 G := hF.const_mul (1 / σ)
  have hG2 : gaussE d (G * G) = 1 := by
    have hmul : G * G = C (1 / σ ^ 2) * (F * F) := by
      dsimp only [G]
      rw [mul_mul_mul_comm, ← C_mul]
      congr 1; congr 1; ring
    rw [hmul, C_mul_apply, Real.sq_sqrt hpos.le]
    exact one_div_mul_cancel hpos.ne'
  have hlt := hunit G hG hG2
  have hscale : ∫ x, |eval x F| ∂(stdGaussian d) = σ * ∫ x, |eval x G| ∂(stdGaussian d) := by
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
    dsimp only [G]
    rw [map_mul, eval_C, abs_mul, abs_of_pos (one_div_pos.2 hσ_pos), ← mul_assoc,
        mul_one_div_cancel hσ_pos.ne', one_mul]
  rw [hscale, mul_comm]
  exact mul_lt_mul_of_pos_right hlt hσ_pos

/-- Homogeneous non-strict rescaling from unit-variance `Chaos3` to all `Chaos3 F`. -/
lemma chaos3_l1_le_of_unit_lt {d : ℕ} {B : ℝ}
    (hunit : ∀ G : MvPolynomial (Fin d) ℝ, Chaos3 G → gaussE d (G * G) = 1 →
      ∫ x, |eval x G| ∂(stdGaussian d) < B)
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    ∫ x, |eval x F| ∂(stdGaussian d) ≤ B * √(gaussE d (F * F)) := by
  rcases (gaussE_mul_self_nonneg F).eq_or_lt with h0 | hpos
  · have hsq : (∫ x, |eval x F| ∂(stdGaussian d)) ^ 2 ≤ 0 := by
      rw [h0]; exact sq_integral_abs_eval_le_gaussE F
    have habs_nn : 0 ≤ ∫ x, |eval x F| ∂(stdGaussian d) := integral_nonneg fun _ ↦ abs_nonneg _
    have habs0 : ∫ x, |eval x F| ∂(stdGaussian d) = 0 := by nlinarith
    rw [habs0, ← h0, Real.sqrt_zero, mul_zero]
  · exact (chaos3_l1_lt_of_unit_lt hunit hF hpos).le

/-- Unconditional global `L¹`–`L²` bound `E|F| ≤ (399 / 500) ‖F‖₂` on `V₃(ℝᵈ)`. -/
theorem chaos3_l1_le_399_div_500 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    ∫ x, |eval x F| ∂(stdGaussian d) ≤ (399 / 500 : ℝ) * √(gaussE d (F * F)) :=
  chaos3_l1_le_of_unit_lt (fun _ hG hG2 ↦ chaos3_l1_lt_399_div_500_unit hG hG2) hF

/-- Closes `#458`: `E|F| ≤ (√17 / 5) ‖F‖₂` for all `d` and all `F ∈ V₃(ℝᵈ)`. -/
theorem chaos3_l1_le_sqrt17_div_5 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    ∫ x, |eval x F| ∂(stdGaussian d) ≤ (√17 / 5 : ℝ) * √(gaussE d (F * F)) := by
  have h1 : (399 / 500 : ℝ) ≤ √17 / 5 := by
    have hsq : (399 / 500 : ℝ) ^ 2 ≤ (√17 / 5 : ℝ) ^ 2 := by
      rw [div_pow, div_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 17)]; norm_num
    have hnn : (0 : ℝ) ≤ √17 / 5 := by positivity
    nlinarith [sq_nonneg (√17 / 5 + 399 / 500)]
  exact (chaos3_l1_le_399_div_500 hF).trans
    (mul_le_mul_of_nonneg_right h1 (Real.sqrt_nonneg _))

end

end Grothe.Chaos.Third
