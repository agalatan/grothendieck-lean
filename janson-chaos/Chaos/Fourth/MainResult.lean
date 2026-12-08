-- Chaos/Fourth/MainResult.lean
import Chaos.Fourth.Statement
import Chaos.Fourth.ComplexTransfer

/-!
# Main standalone results: fourth Wiener chaos `V₄(ℝ^d)`, `H_{3,1}(ℂ^n)`, and `H_{2,2}(ℂ^n)`

This module proves the standalone theorems stated solely in terms of the `Mathlib`-only definitions
of `Chaos/Fourth/Statement.lean`:

1. **Sharp cumulant, skewness–kurtosis, and sixth-moment inequalities on `V₄(ℝ^d)`**:
   * `real_fourth_chaos_cumulant_le_636`, `real_fourth_chaos_cumulant_pos`,
     `real_fourth_chaos_cumulant_ge_div_d`, `real_fourth_chaos_cumulant_bounds`:
     `0 < E[F⁴] - 3 (E[F²])² ≤ 636 (E[F²])²` for `E[F²] > 0`, and
     `(72 / d) (E[F²])² ≤ E[F⁴] - 3 (E[F²])²` for `d ≥ 1`;
   * `real_fourth_chaos_skewness_kurtosis_le` and `real_fourth_chaos_skewness_kurtosis_lt`:
     `(E[F³])² ≤ (2 / 3) (E[F⁴] - 3 (E[F²])²) E[F²]`, with strict `<` when `E[F²] > 0`;
   * `real_fourth_chaos_sixth_moment_le`:
     `E[F⁶] ≤ 4,464,675 (E[F²])³` (attained at `He₄(X₁) / √24`).
2. **Sharp dimension-free `L¹`–`L²` inequalities on real fourth chaos `V₄(ℝ^d)`**
   (`IsRealFourthChaos` and `wickQuartic`):
   * `real_fourth_chaos_l1_le_sqrt_two_div_pi`, `real_fourth_chaos_l1_lt_sqrt_two_div_pi`,
     `wickQuartic_l1_le_sqrt_two_div_pi`, and `wickQuartic_l1_lt_sqrt_two_div_pi`:
     `E|F| ≤ √(2 / π) √(E[F²])` globally across all `d : ℕ` and all `s ∈ [0, 636]`, with strict
     `<` whenever `E[F²] > 0`;
   * Legacy rational / regime corollaries (`real_fourth_chaos_l1_le_829_div_1000`,
     `real_fourth_chaos_l1_lt_829_div_1000`, `real_fourth_chaos_l1_lt_83_div_100`,
     `real_fourth_chaos_l1_lt_sqrt17_div_5`, `wickQuartic_l1_le_829_div_1000`,
     `wickQuartic_l1_lt_829_div_1000`).
3. **Sharp dimension-free `L¹`–`L²` and cumulant inequalities on complex quartic chaoses
   `H_{3,1}(ℂ^n)` (`complexWick31`) and `H_{2,2}(ℂ^n)` (`complexWick22`)**:
   * `complex_wick31_l1_le_sqrt_pi_div_two`, `complex_wick31_l1_lt_sqrt_pi_div_two`,
     `complex_wick22_l1_le_sqrt_pi_div_two`, and `complex_wick22_l1_lt_sqrt_pi_div_two`:
     `E‖Q‖ ≤ (√π / 2) √(E[‖Q‖²])` globally on both `H_{3,1}(ℂ^n)` and `H_{2,2}(ℂ^n)`, with strict
     `<` whenever `E[‖Q‖²] > 0`;
   * `complex_wick31_fourth_moment_bounds`:
     `0 < E[‖q‖⁴] - 2 (E[‖q‖²])² ≤ 424 (E[‖q‖²])²` for nonzero `q ∈ H_{3,1}(ℂ^n)`;
   * Legacy rational / regime corollaries (`complex_wick31_l1_le`, `complex_wick31_l1_lt`,
     `complex_wick31_l1_lt_461_div_500`, `complex_wick22_l1_le`, `complex_wick22_l1_lt`,
     `complex_wick22_l1_lt_461_div_500`, `complex_wick31_l1_lt_sqrt17_regime`,
     `complex_wick31_l1_lt_916_div_1000_regime`).
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

namespace Chaos.Fourth.Statement

open Filter MeasureTheory MvPolynomial Chaos.Fourth
open scoped ComplexConjugate

noncomputable section

/-! ### Section 1: Bridges from `Statement.lean` to `Chaos4` -/

private lemma gaussianMeasure_eq_stdGaussian (d : ℕ) :
    gaussianMeasure d = stdGaussian d := rfl

private lemma ornsteinUhlenbeck_eq_ouL {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    ornsteinUhlenbeck F = ouL F := rfl

private lemma totalDegree_finset_sum {ι α : Type*} (s : Finset α)
    (f : α → MvPolynomial ι ℝ) :
    (∑ a ∈ s, f a).totalDegree ≤ s.sup fun a ↦ (f a).totalDegree := by
  classical
  induction s using Finset.induction with
  | empty => simp
  | insert a s ha ih =>
    rw [Finset.sum_insert ha, Finset.sup_insert]
    exact (totalDegree_add _ _).trans (max_le_max le_rfl ih)

private lemma totalDegree_pderiv_le {d : ℕ} (i : Fin d) (P : MvPolynomial (Fin d) ℝ) :
    (pderiv i P).totalDegree ≤ P.totalDegree - 1 := by
  conv_lhs => rw [P.as_sum, map_sum]
  refine (totalDegree_finset_sum P.support _).trans ?_
  refine Finset.sup_le fun s hs ↦ ?_
  have hs_le : (s.sum fun _ ↦ id) ≤ P.totalDegree := by
    rw [totalDegree]
    exact Finset.le_sup (f := fun v : Fin d →₀ ℕ ↦ v.sum fun _ ↦ id) hs
  rw [MvPolynomial.pderiv_monomial]
  rcases Nat.eq_zero_or_pos (s i) with h0 | hpos
  · rw [h0, Nat.cast_zero, mul_zero, monomial_zero, totalDegree_zero]
    exact Nat.zero_le _
  · refine (MvPolynomial.totalDegree_monomial_le _ _).trans ?_
    have hsum_s : (s.sum fun _ ↦ id) = ∑ m : Fin d, s m :=
      Finsupp.sum_fintype _ _ fun _ ↦ rfl
    have hsum_sub : ((s - Finsupp.single i 1).sum fun _ ↦ id)
        = ∑ m : Fin d, (s - Finsupp.single i 1 : Fin d →₀ ℕ) m :=
      Finsupp.sum_fintype _ _ fun _ ↦ rfl
    have hle_single : ∀ m : Fin d, (Finsupp.single i 1 : Fin d →₀ ℕ) m ≤ s m := fun m ↦ by
      by_cases hm : m = i
      · subst hm; simp; omega
      · simp [Finsupp.single_eq_of_ne hm]
    have h1 : ∑ m : Fin d, (Finsupp.single i 1 : Fin d →₀ ℕ) m = 1 := by
      rw [Finset.sum_eq_single i]
      · simp
      · intro m _ hmi; simp [Finsupp.single_eq_of_ne hmi]
      · simp
    have hadd_one : (∑ m : Fin d, (s - Finsupp.single i 1 : Fin d →₀ ℕ) m) + 1
        = ∑ m : Fin d, s m := by
      calc (∑ m : Fin d, (s - Finsupp.single i 1 : Fin d →₀ ℕ) m) + 1
          = (∑ m : Fin d, (s - Finsupp.single i 1 : Fin d →₀ ℕ) m)
              + ∑ m : Fin d, (Finsupp.single i 1 : Fin d →₀ ℕ) m := by rw [h1]
        _ = ∑ m : Fin d, s m := by
          rw [← Finset.sum_add_distrib]
          refine Finset.sum_congr rfl fun m _ ↦ ?_
          rw [Finsupp.tsub_apply]
          exact Nat.sub_add_cancel (hle_single m)
    rw [hsum_sub]
    rw [hsum_s] at hs_le
    omega

private lemma eq_C_of_totalDegree_le_zero {d : ℕ} {Q : MvPolynomial (Fin d) ℝ}
    (hQ : Q.totalDegree ≤ 0) : Q = C (Q.coeff 0) := by
  ext m
  by_cases hm : m = 0
  · subst hm; simp
  · simp only [coeff_C, Ne.symm hm, ↓reduceIte]
    by_contra hne
    have hmem : m ∈ Q.support := mem_support_iff.2 hne
    have hdeg : (m.sum fun _ e ↦ e) ≤ 0 := (Finset.le_sup hmem).trans hQ
    have hsum0 : ∑ i : Fin d, m i = 0 := by
      have hs : (m.sum fun _ e ↦ e) = ∑ i : Fin d, m i := Finsupp.sum_fintype _ _ fun _ ↦ rfl
      omega
    have hall0 : ∀ i : Fin d, m i = 0 := fun i ↦
      Nat.eq_zero_of_le_zero ((Finset.single_le_sum (fun _ _ ↦ Nat.zero_le _)
        (Finset.mem_univ i)).trans hsum0.le)
    exact hm (Finsupp.ext hall0)

private lemma isRealFourthChaos_toChaos4 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F) : Chaos4 F where
  eig := by rw [← ornsteinUhlenbeck_eq_ouL]; exact hF.2
  quartic i j k l := by
    have hd1 : (pderiv l F).totalDegree ≤ 3 := by
      have h := totalDegree_pderiv_le l F; have hf := hF.1; omega
    have hd2 : (pderiv k (pderiv l F)).totalDegree ≤ 2 := by
      have h := totalDegree_pderiv_le k (pderiv l F); omega
    have hd3 : (pderiv j (pderiv k (pderiv l F))).totalDegree ≤ 1 := by
      have h := totalDegree_pderiv_le j (pderiv k (pderiv l F)); omega
    have hd4 : (pderiv i (pderiv j (pderiv k (pderiv l F)))).totalDegree ≤ 0 := by
      have h := totalDegree_pderiv_le i (pderiv j (pderiv k (pderiv l F))); omega
    exact ⟨(pderiv i (pderiv j (pderiv k (pderiv l F)))).coeff 0,
      eq_C_of_totalDegree_le_zero hd4⟩

private lemma gaussE_pow_eq_integral {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (m : ℕ) :
    gaussE d (F ^ m) = ∫ x, (eval x F) ^ m ∂(gaussianMeasure d) := by
  rw [gaussianMeasure_eq_stdGaussian, gaussE_apply]
  exact integral_congr_ae (Eventually.of_forall fun x ↦ by simp)

/-! ### Section 2: Cumulant, skewness–kurtosis, and sixth-moment bounds on `IsRealFourthChaos` -/

/-- **Sharp fourth-cumulant upper bound on `V₄(ℝ^d)`**: for every `d : ℕ` and every
`IsRealFourthChaos F`,
`E[F⁴] - 3 (E[F²])² ≤ 636 (E[F²])²` (attained at `He₄(X₁) / √24`). -/
theorem real_fourth_chaos_cumulant_le_636 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F) :
    (∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d))
        - 3 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2
      ≤ 636 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2 := by
  rw [← gaussE_pow_eq_integral F 4, ← gaussE_pow_eq_integral F 2]
  exact (isRealFourthChaos_toChaos4 hF).fourth_cumulant_le_636 (gaussE_isGaussianExpectation d)

/-- **Strict positivity of the fourth cumulant on `V₄(ℝ^d)`**: every nonzero real fourth-chaos
polynomial is strictly leptokurtic (`E[F⁴] > 3 (E[F²])²`). -/
theorem real_fourth_chaos_cumulant_pos {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F)
    (hpos : 0 < ∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) :
    0 < (∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d))
        - 3 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2 := by
  rw [← gaussE_pow_eq_integral F 2] at hpos
  rw [← gaussE_pow_eq_integral F 4, ← gaussE_pow_eq_integral F 2]
  exact (isRealFourthChaos_toChaos4 hF).fourth_cumulant_pos hpos

/-- **Dimensional fourth-cumulant lower bound on `V₄(ℝ^d)`**: for `0 < d`,
`(72 / d) (E[F²])² ≤ E[F⁴] - 3 (E[F²])²`. -/
theorem real_fourth_chaos_cumulant_ge_div_d {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F) (hd : 0 < d) :
    (72 / (d : ℝ)) * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2
      ≤ (∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d))
          - 3 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2 := by
  rw [← gaussE_pow_eq_integral F 4, ← gaussE_pow_eq_integral F 2]
  exact (isRealFourthChaos_toChaos4 hF).fourth_cumulant_ge_div_d hd

/-- **Combined fourth-cumulant range `(0, 636]`** for nonzero `IsRealFourthChaos F`. -/
theorem real_fourth_chaos_cumulant_bounds {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F)
    (hpos : 0 < ∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) :
    0 < (∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d))
          - 3 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2 ∧
      (∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d))
          - 3 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2
        ≤ 636 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2 :=
  ⟨real_fourth_chaos_cumulant_pos hF hpos, real_fourth_chaos_cumulant_le_636 hF⟩

/-- **Sharp skewness–kurtosis inequality (`≤`) on `V₄(ℝ^d)`**:
`(E[F³])² ≤ (2 / 3) (E[F⁴] - 3 (E[F²])²) E[F²]`. -/
theorem real_fourth_chaos_skewness_kurtosis_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F) :
    (∫ x, (eval x F) ^ 3 ∂(gaussianMeasure d)) ^ 2
      ≤ (2 / 3 : ℝ)
        * ((∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d))
            - 3 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2)
        * ∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d) := by
  rw [← gaussE_pow_eq_integral F 3, ← gaussE_pow_eq_integral F 4, ← gaussE_pow_eq_integral F 2]
  exact (isRealFourthChaos_toChaos4 hF).skewness_sq_le

/-- **Strict skewness–kurtosis inequality (`<`) on `V₄(ℝ^d)`**: whenever `0 < E[F²]`,
`(E[F³])² < (2 / 3) (E[F⁴] - 3 (E[F²])²) E[F²]` (the constant `2 / 3` is sharp as `d → ∞`). -/
theorem real_fourth_chaos_skewness_kurtosis_lt {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F)
    (hpos : 0 < ∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) :
    (∫ x, (eval x F) ^ 3 ∂(gaussianMeasure d)) ^ 2
      < (2 / 3 : ℝ)
        * ((∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d))
            - 3 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2)
        * ∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d) := by
  rw [← gaussE_pow_eq_integral F 2] at hpos
  rw [← gaussE_pow_eq_integral F 3, ← gaussE_pow_eq_integral F 4, ← gaussE_pow_eq_integral F 2]
  exact (isRealFourthChaos_toChaos4 hF).skewness_sq_lt hpos

/-- **Sharp sixth-moment inequality on `V₄(ℝ^d)`**: for every `d : ℕ` and `IsRealFourthChaos F`,
`E[F⁶] ≤ 4,464,675 (E[F²])³` (attained at `He₄(X₁) / √24`). -/
theorem real_fourth_chaos_sixth_moment_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F) :
    ∫ x, (eval x F) ^ 6 ∂(gaussianMeasure d)
      ≤ 4464675 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 3 := by
  rw [← gaussE_pow_eq_integral F 6, ← gaussE_pow_eq_integral F 2]
  exact (isRealFourthChaos_toChaos4 hF).sixth_moment_le_4464675
    (gaussE_isGaussianExpectation d) (gaussE_sq_nonneg F)

/-! ### Section 3: Dimension-free `L¹`–`L²` inequalities on `IsRealFourthChaos` -/

/-- **Unconditional dimension-free `L¹`–`L²` inequality on `V₄(ℝ^d)`**:
`∫ x, |eval x F| ∂(gaussianMeasure d) ≤ (829 / 1000) * √(∫ x, (eval x F)² ∂(gaussianMeasure d))`. -/
theorem real_fourth_chaos_l1_le_829_div_1000 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F) :
    ∫ x, |eval x F| ∂(gaussianMeasure d)
      ≤ (829 / 1000 : ℝ) * √(∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) := by
  rw [← gaussE_pow_eq_integral F 2, gaussianMeasure_eq_stdGaussian]
  exact chaos4_l1_le_829_div_1000 (isRealFourthChaos_toChaos4 hF)

/-- **Strict unconditional `L¹`–`L²` inequality on `V₄(ℝ^d)`**: whenever `0 < ∫ (eval x F)²`,
`∫ x, |eval x F| ∂(gaussianMeasure d) < (829 / 1000) * √(∫ x, (eval x F)² ∂(gaussianMeasure d))`. -/
theorem real_fourth_chaos_l1_lt_829_div_1000 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F)
    (hpos : 0 < ∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) :
    ∫ x, |eval x F| ∂(gaussianMeasure d)
      < (829 / 1000 : ℝ) * √(∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) := by
  rw [← gaussE_pow_eq_integral F 2] at hpos ⊢
  rw [gaussianMeasure_eq_stdGaussian]
  exact chaos4_l1_lt_829_div_1000 (isRealFourthChaos_toChaos4 hF) hpos

/-- Rounded global corollary `E|F| < (83 / 100) ‖F‖₂` for nonzero `IsRealFourthChaos F`. -/
theorem real_fourth_chaos_l1_lt_83_div_100 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F)
    (hpos : 0 < ∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) :
    ∫ x, |eval x F| ∂(gaussianMeasure d)
      < (83 / 100 : ℝ) * √(∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) :=
  (real_fourth_chaos_l1_lt_829_div_1000 hF hpos).trans
    (mul_lt_mul_of_pos_right (by norm_num) (Real.sqrt_pos.2 hpos))

/-- **Regime `L¹`–`L²` bound `E|F| < (√17 / 5) ‖F‖₂` on `V₄(ℝ^d)`** across
`s ∈ [0, 45] ∪ [146, 636]`. -/
theorem real_fourth_chaos_l1_lt_sqrt17_div_5 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F)
    (hpos : 0 < ∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d))
    (hs : (∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d))
          - 3 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2
        ≤ 45 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2
      ∨ 146 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2
        ≤ (∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d))
          - 3 * (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) ^ 2) :
    ∫ x, |eval x F| ∂(gaussianMeasure d)
      < (√17 / 5) * √(∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) := by
  rw [← gaussE_pow_eq_integral F 2] at hpos hs ⊢
  rw [← gaussE_pow_eq_integral F 4] at hs
  rw [gaussianMeasure_eq_stdGaussian]
  exact chaos4_l1_lt_sqrt17_div_5 (isRealFourthChaos_toChaos4 hF) hpos hs

/-- **Sharp Gaussian `L¹`–`L²` inequality (`≤`) on `V₄(ℝ^d)`**: for every `d : ℕ` and every
`IsRealFourthChaos F`,
`∫ x, |eval x F| ∂(gaussianMeasure d) ≤ √(2 / π) * √(∫ x, (eval x F)² ∂(gaussianMeasure d))`. -/
theorem real_fourth_chaos_l1_le_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F) :
    ∫ x, |eval x F| ∂(gaussianMeasure d)
      ≤ √(2 / Real.pi) * √(∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) := by
  rw [← gaussE_pow_eq_integral F 2, gaussianMeasure_eq_stdGaussian]
  exact chaos4_l1_le_sqrt_two_div_pi_sharp (isRealFourthChaos_toChaos4 hF)

/-- **Strict sharp Gaussian `L¹`–`L²` inequality (`<`) on `V₄(ℝ^d)`**: for every `d : ℕ` and every
`IsRealFourthChaos F` with `0 < ∫ x, (eval x F)² ∂(gaussianMeasure d)`,
`∫ x, |eval x F| ∂(gaussianMeasure d) < √(2 / π) * √(∫ x, (eval x F)² ∂(gaussianMeasure d))`. -/
theorem real_fourth_chaos_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F)
    (hpos : 0 < ∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) :
    ∫ x, |eval x F| ∂(gaussianMeasure d)
      < √(2 / Real.pi) * √(∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) := by
  rw [← gaussE_pow_eq_integral F 2] at hpos ⊢
  rw [gaussianMeasure_eq_stdGaussian]
  exact chaos4_l1_lt_sqrt_two_div_pi_sharp (isRealFourthChaos_toChaos4 hF) hpos

/-- For unit fourth chaos with fourth cumulant at least `3 / 200000`, the absolute first
moment falls strictly more than `8 · 10⁻¹⁰` below the Gaussian value. -/
theorem real_fourth_chaos_l1_gap_of_cumulant_ge {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealFourthChaos F)
    (hunit : (∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) = 1)
    (hs : 3 / 200000 ≤ (∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d)) - 3) :
    8 / 10000000000 < √(2 / Real.pi) - ∫ x, |eval x F| ∂(gaussianMeasure d) := by
  rw [← gaussE_pow_eq_integral F 2] at hunit
  rw [← gaussE_pow_eq_integral F 4] at hs
  rw [gaussianMeasure_eq_stdGaussian]
  have h := chaos4_l1_lt_fourthBoundQ_of_s_ge (isRealFourthChaos_toChaos4 hF) hunit hs
  linarith only [h, fourthBound_add_margin_lt_sqrt_two_div_pi]

/-! ### Section 4: Public theorems on `wickQuartic T` -/

private lemma pderiv_X_fin {d : ℕ} (i j : Fin d) :
    pderiv i (X j : MvPolynomial (Fin d) ℝ) = C (if j = i then 1 else 0) := by
  rw [pderiv_X, Pi.single_apply]; split_ifs <;> simp

private lemma gam_X_fin {d : ℕ} (i j : Fin d) :
    gam (X i : MvPolynomial (Fin d) ℝ) (X j) = C (if i = j then 1 else 0) := by
  simp only [gam, pderiv_X_fin]
  split_ifs with h
  · subst h; simp
  · rw [map_zero]; apply Finset.sum_eq_zero; intro k _
    split_ifs with h1 h2 <;> simp_all

private lemma ouL_X_fin {d : ℕ} (i : Fin d) :
    ouL (X i : MvPolynomial (Fin d) ℝ) = -X i := by
  simp only [ouL_apply, pderiv_X_fin, pderiv_C, zero_sub, Finset.sum_neg_distrib]
  rw [Finset.sum_eq_single i]
  · simp
  · intro j _ hj; simp [Ne.symm hj]
  · simp

private lemma ouL_XX_fin {d : ℕ} (i j : Fin d) :
    ouL (X i * X j : MvPolynomial (Fin d) ℝ)
      = -(2 * (X i * X j)) + C 2 * C (if i = j then 1 else 0) := by
  rw [ouL_mul, ouL_X_fin, ouL_X_fin, gam_X_fin, map_ofNat]
  ring

private def wickQuarticTerm {d : ℕ} (i j k l : Fin d) : MvPolynomial (Fin d) ℝ :=
  (X i * X j) * (X k * X l)
    - C (if i = j then 1 else 0) * (X k * X l)
    - C (if i = k then 1 else 0) * (X j * X l)
    - C (if i = l then 1 else 0) * (X j * X k)
    - C (if j = k then 1 else 0) * (X i * X l)
    - C (if j = l then 1 else 0) * (X i * X k)
    - C (if k = l then 1 else 0) * (X i * X j)
    + C (if i = j ∧ k = l then 1 else 0)
    + C (if i = k ∧ j = l then 1 else 0)
    + C (if i = l ∧ j = k then 1 else 0)

private def wickQuarticPoly {d : ℕ} (T : Fin d → Fin d → Fin d → Fin d → ℝ) :
    MvPolynomial (Fin d) ℝ :=
  ∑ i : Fin d, ∑ j : Fin d, ∑ k : Fin d, ∑ l : Fin d, C (T i j k l) * wickQuarticTerm i j k l

private lemma eval_wickQuarticTerm {d : ℕ} (i j k l : Fin d) (x : Fin d → ℝ) :
    eval x (wickQuarticTerm i j k l)
      = x i * x j * x k * x l
        - (if i = j then x k * x l else 0)
        - (if i = k then x j * x l else 0)
        - (if i = l then x j * x k else 0)
        - (if j = k then x i * x l else 0)
        - (if j = l then x i * x k else 0)
        - (if k = l then x i * x j else 0)
        + (if i = j ∧ k = l then 1 else 0)
        + (if i = k ∧ j = l then 1 else 0)
        + (if i = l ∧ j = k then 1 else 0) := by
  have hm : ∀ (P : Prop) [Decidable P] (u : ℝ),
      (if P then (1 : ℝ) else 0) * u = if P then u else 0 := fun P _ u ↦ by
    split_ifs <;> ring
  unfold wickQuarticTerm
  simp only [map_add, map_sub, map_mul, eval_C, eval_X, hm]
  ring

private lemma eval_wickQuarticPoly {d : ℕ} (T : Fin d → Fin d → Fin d → Fin d → ℝ)
    (x : Fin d → ℝ) :
    eval x (wickQuarticPoly T) = wickQuartic T x := by
  unfold wickQuarticPoly wickQuartic
  simp only [map_sum, map_mul, eval_C, eval_wickQuarticTerm]

private lemma isRealFourthChaos_wickQuarticTerm {d : ℕ} (i j k l : Fin d) :
    IsRealFourthChaos (wickQuarticTerm i j k l) := by
  refine ⟨?_, ?_⟩
  · unfold wickQuarticTerm
    have hX : ∀ m : Fin d, (X m : MvPolynomial (Fin d) ℝ).totalDegree ≤ 1 := fun m ↦ by
      rw [X]; exact (totalDegree_monomial_le _ _).trans (by simp)
    have hXX : ∀ a b : Fin d, (X a * X b : MvPolynomial (Fin d) ℝ).totalDegree ≤ 2 := fun a b ↦
      (totalDegree_mul _ _).trans (Nat.add_le_add (hX a) (hX b))
    have hXXXX : ((X i * X j) * (X k * X l) : MvPolynomial (Fin d) ℝ).totalDegree ≤ 4 :=
      (totalDegree_mul _ _).trans (Nat.add_le_add (hXX i j) (hXX k l))
    have hCXX : ∀ (r : ℝ) (a b : Fin d),
        (C r * (X a * X b) : MvPolynomial (Fin d) ℝ).totalDegree ≤ 4 := fun r a b ↦
      (totalDegree_mul _ _).trans
        (by rw [totalDegree_C, zero_add]; exact (hXX a b).trans (by decide))
    have hC4 : ∀ r : ℝ, (C r : MvPolynomial (Fin d) ℝ).totalDegree ≤ 4 := fun r ↦ by
      simp [totalDegree_C]
    refine (totalDegree_add _ _).trans (max_le ?_ (hC4 _))
    refine (totalDegree_add _ _).trans (max_le ?_ (hC4 _))
    refine (totalDegree_add _ _).trans (max_le ?_ (hC4 _))
    refine (totalDegree_sub _ _).trans (max_le ?_ (hCXX _ _ _))
    refine (totalDegree_sub _ _).trans (max_le ?_ (hCXX _ _ _))
    refine (totalDegree_sub _ _).trans (max_le ?_ (hCXX _ _ _))
    refine (totalDegree_sub _ _).trans (max_le ?_ (hCXX _ _ _))
    refine (totalDegree_sub _ _).trans (max_le ?_ (hCXX _ _ _))
    exact (totalDegree_sub _ _).trans (max_le hXXXX (hCXX _ _ _))
  · rw [ornsteinUhlenbeck_eq_ouL]
    unfold wickQuarticTerm
    have hg : gam (X i * X j : MvPolynomial (Fin d) ℝ) (X k * X l)
        = C (if i = k then 1 else 0) * (X j * X l)
          + C (if i = l then 1 else 0) * (X j * X k)
          + C (if j = k then 1 else 0) * (X i * X l)
          + C (if j = l then 1 else 0) * (X i * X k) := by
      rw [gam_mul_left, gam_comm (X j), gam_comm (X i), gam_mul_left, gam_mul_left,
        gam_comm (X k), gam_comm (X l), gam_comm (X k), gam_comm (X l),
        gam_X_fin, gam_X_fin, gam_X_fin, gam_X_fin]
      ring
    have hand : ∀ (P Q : Prop) [Decidable P] [Decidable Q],
        (C (if P ∧ Q then (1 : ℝ) else 0) : MvPolynomial (Fin d) ℝ)
          = C (if P then 1 else 0) * C (if Q then 1 else 0) := fun P Q _ _ ↦ by
      by_cases hP : P <;> by_cases hQ : Q <;> simp [hP, hQ]
    simp only [map_add, map_sub, ouL_C, ouL_C_mul, ouL_XX_fin]
    rw [ouL_mul, ouL_XX_fin, ouL_XX_fin, hg, hand, hand, hand]
    simp only [map_ofNat]
    ring

private lemma chaos4_wickQuarticPoly {d : ℕ} (T : Fin d → Fin d → Fin d → Fin d → ℝ) :
    Chaos4 (wickQuarticPoly T) :=
  Chaos4.finset_sum _ fun i _ ↦ Chaos4.finset_sum _ fun j _ ↦
    Chaos4.finset_sum _ fun k _ ↦ Chaos4.finset_sum _ fun l _ ↦
      (isRealFourthChaos_toChaos4 (isRealFourthChaos_wickQuarticTerm i j k l)).const_mul
        (T i j k l)

/-- **Sharp Gaussian `L¹`–`L²` inequality (`≤`) for real Wick quartics**: for every `d : ℕ` and
every real 4-tensor `T : Fin d → Fin d → Fin d → Fin d → ℝ`,
`∫ x, |wickQuartic T x| ∂(gaussianMeasure d)`
`≤ √(2 / π) * √(∫ x, (wickQuartic T x)² ∂(gaussianMeasure d))`. -/
theorem wickQuartic_l1_le_sqrt_two_div_pi {d : ℕ} (T : Fin d → Fin d → Fin d → Fin d → ℝ) :
    ∫ x, |wickQuartic T x| ∂(gaussianMeasure d)
      ≤ √(2 / Real.pi) * √(∫ x, (wickQuartic T x) ^ 2 ∂(gaussianMeasure d)) := by
  simp_rw [← eval_wickQuarticPoly]
  rw [← gaussE_pow_eq_integral (wickQuarticPoly T) 2, gaussianMeasure_eq_stdGaussian]
  exact chaos4_l1_le_sqrt_two_div_pi_sharp (chaos4_wickQuarticPoly T)

/-- **Strict sharp Gaussian `L¹`–`L²` inequality (`<`) for nonzero real Wick quartics**: whenever
`0 < ∫ x, (wickQuartic T x)² ∂(gaussianMeasure d)`,
`∫ x, |wickQuartic T x| ∂(gaussianMeasure d)`
`< √(2 / π) * √(∫ x, (wickQuartic T x)² ∂(gaussianMeasure d))`. -/
theorem wickQuartic_l1_lt_sqrt_two_div_pi {d : ℕ} (T : Fin d → Fin d → Fin d → Fin d → ℝ)
    (hpos : 0 < ∫ x, (wickQuartic T x) ^ 2 ∂(gaussianMeasure d)) :
    ∫ x, |wickQuartic T x| ∂(gaussianMeasure d)
      < √(2 / Real.pi) * √(∫ x, (wickQuartic T x) ^ 2 ∂(gaussianMeasure d)) := by
  simp_rw [← eval_wickQuarticPoly] at hpos ⊢
  rw [← gaussE_pow_eq_integral (wickQuarticPoly T) 2] at hpos ⊢
  rw [gaussianMeasure_eq_stdGaussian]
  exact chaos4_l1_lt_sqrt_two_div_pi_sharp (chaos4_wickQuarticPoly T) hpos

/-- **Dimension-free global `L¹`–`L²` inequality for real Wick quartics**: for every `d : ℕ` and
every real 4-tensor `T : Fin d → Fin d → Fin d → Fin d → ℝ`,
`∫ x, |wickQuartic T x| ∂(gaussianMeasure d)`
`≤ (829 / 1000) * √(∫ x, (wickQuartic T x)² ∂(gaussianMeasure d))`. -/
theorem wickQuartic_l1_le_829_div_1000 {d : ℕ} (T : Fin d → Fin d → Fin d → Fin d → ℝ) :
    ∫ x, |wickQuartic T x| ∂(gaussianMeasure d)
      ≤ (829 / 1000 : ℝ) * √(∫ x, (wickQuartic T x) ^ 2 ∂(gaussianMeasure d)) := by
  simp_rw [← eval_wickQuarticPoly]
  rw [← gaussE_pow_eq_integral (wickQuarticPoly T) 2, gaussianMeasure_eq_stdGaussian]
  exact chaos4_l1_le_829_div_1000 (chaos4_wickQuarticPoly T)

/-- **Strict global `L¹`–`L²` inequality for nonzero real Wick quartics**: whenever
`0 < ∫ x, (wickQuartic T x)² ∂(gaussianMeasure d)`,
`∫ x, |wickQuartic T x| ∂(gaussianMeasure d)`
`< (829 / 1000) * √(∫ x, (wickQuartic T x)² ∂(gaussianMeasure d))`. -/
theorem wickQuartic_l1_lt_829_div_1000 {d : ℕ} (T : Fin d → Fin d → Fin d → Fin d → ℝ)
    (hpos : 0 < ∫ x, (wickQuartic T x) ^ 2 ∂(gaussianMeasure d)) :
    ∫ x, |wickQuartic T x| ∂(gaussianMeasure d)
      < (829 / 1000 : ℝ) * √(∫ x, (wickQuartic T x) ^ 2 ∂(gaussianMeasure d)) := by
  simp_rw [← eval_wickQuarticPoly] at hpos ⊢
  rw [← gaussE_pow_eq_integral (wickQuarticPoly T) 2] at hpos ⊢
  rw [gaussianMeasure_eq_stdGaussian]
  exact chaos4_l1_lt_829_div_1000 (chaos4_wickQuarticPoly T) hpos

/-! ### Section 5: Public theorems on `complexWick31 c` and `complexWick22 c` -/

private lemma evalCPoly_zTwo {n : ℕ} (l : Fin n) (x : Fin (n + n) → ℝ) :
    evalCPoly x (zTwo n l) = ((√2 : ℝ) : ℂ) * stdComplexCoord n l x := by
  have hs2_ne : (√2 : ℝ) ≠ 0 := (Real.sqrt_pos.2 (by norm_num)).ne'
  apply Complex.ext <;> simp [evalCPoly, zTwo, xP, yP, stdComplexCoord, mul_div_cancel₀ _ hs2_ne]

private lemma evalCPoly_zbarTwo {n : ℕ} (l : Fin n) (x : Fin (n + n) → ℝ) :
    evalCPoly x (zbarTwo n l) = ((√2 : ℝ) : ℂ) * conj (stdComplexCoord n l x) := by
  have hs2_ne : (√2 : ℝ) ≠ 0 := (Real.sqrt_pos.2 (by norm_num)).ne'
  apply Complex.ext
  · simp [evalCPoly, zbarTwo, xP, stdComplexCoord, mul_div_cancel₀ _ hs2_ne]
  · simp only [evalCPoly, zbarTwo, yP, stdComplexCoord, map_neg, eval_X, Complex.mul_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.conj_im, zero_mul, add_zero, mul_neg]
    rw [mul_div_cancel₀ _ hs2_ne]

private lemma csqrt2_mul_self : (((√2 : ℝ) : ℂ) * ((√2 : ℝ) : ℂ)) = (2 : ℂ) := by
  exact_mod_cast Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)

private lemma c_ite_quad (P : Prop) [Decidable P] (u v : ℂ) :
    ((if P then (2 : ℝ) else 0 : ℝ) : ℂ) * ((((√2 : ℝ) : ℂ) * u) * (((√2 : ℝ) : ℂ) * v))
      = 4 * (if P then u * v else 0) := by
  have h2 : ((((√2 : ℝ) : ℂ) * u) * (((√2 : ℝ) : ℂ) * v)) = 2 * (u * v) := by
    calc ((((√2 : ℝ) : ℂ) * u) * (((√2 : ℝ) : ℂ) * v))
        = (((√2 : ℝ) : ℂ) * ((√2 : ℝ) : ℂ)) * (u * v) := by ring
      _ = 2 * (u * v) := by rw [csqrt2_mul_self]
  rw [h2]
  split_ifs <;> push_cast <;> ring

private lemma evalCPoly_w31Term {n : ℕ} (a b q k : Fin n) (x : Fin (n + n) → ℝ) :
    ((1 / 4 : ℝ) : ℂ) * evalCPoly x (w31Term n a b q k)
      = stdComplexCoord n a x * stdComplexCoord n b x * stdComplexCoord n q x
          * conj (stdComplexCoord n k x)
        - (if a = k then stdComplexCoord n b x * stdComplexCoord n q x else 0)
        - (if b = k then stdComplexCoord n a x * stdComplexCoord n q x else 0)
        - (if q = k then stdComplexCoord n a x * stdComplexCoord n b x else 0) := by
  unfold w31Term
  simp only [evalCPoly_sub, evalCPoly_scale, evalCPoly_mul, evalCPoly_zTwo, evalCPoly_zbarTwo,
    c_ite_quad]
  set za := stdComplexCoord n a x
  set zb := stdComplexCoord n b x
  set zq := stdComplexCoord n q x
  set zk := conj (stdComplexCoord n k x)
  have h4 : (((((√2 : ℝ) : ℂ) * za) * (((√2 : ℝ) : ℂ) * zb)) * (((√2 : ℝ) : ℂ) * zq))
        * (((√2 : ℝ) : ℂ) * zk)
      = 4 * (za * zb * zq * zk) := by
    calc (((((√2 : ℝ) : ℂ) * za) * (((√2 : ℝ) : ℂ) * zb)) * (((√2 : ℝ) : ℂ) * zq))
            * (((√2 : ℝ) : ℂ) * zk)
        = (((√2 : ℝ) : ℂ) * ((√2 : ℝ) : ℂ)) * (((√2 : ℝ) : ℂ) * ((√2 : ℝ) : ℂ))
            * (za * zb * zq * zk) := by ring
      _ = 4 * (za * zb * zq * zk) := by rw [csqrt2_mul_self]; ring
  rw [h4]
  push_cast
  ring

private lemma evalCPoly_w22Term {n : ℕ} (a b j k : Fin n) (x : Fin (n + n) → ℝ) :
    ((1 / 4 : ℝ) : ℂ) * evalCPoly x (w22Term n a b j k)
      = stdComplexCoord n a x * stdComplexCoord n b x
          * conj (stdComplexCoord n j x) * conj (stdComplexCoord n k x)
        - (if a = j then stdComplexCoord n b x * conj (stdComplexCoord n k x) else 0)
        - (if a = k then stdComplexCoord n b x * conj (stdComplexCoord n j x) else 0)
        - (if b = j then stdComplexCoord n a x * conj (stdComplexCoord n k x) else 0)
        - (if b = k then stdComplexCoord n a x * conj (stdComplexCoord n j x) else 0)
        + (if a = j ∧ b = k then (1 : ℂ) else 0)
        + (if a = k ∧ b = j then (1 : ℂ) else 0) := by
  have hc4 : ∀ (P : Prop) [Decidable P],
      ((if P then (4 : ℝ) else 0 : ℝ) : ℂ) = 4 * (if P then (1 : ℂ) else 0) := fun P _ ↦ by
    split_ifs <;> push_cast <;> ring
  unfold w22Term
  simp only [evalCPoly_add, evalCPoly_sub, evalCPoly_scale, evalCPoly_const, evalCPoly_mul,
    evalCPoly_zTwo, evalCPoly_zbarTwo, c_ite_quad, hc4]
  set za := stdComplexCoord n a x
  set zb := stdComplexCoord n b x
  set zj := conj (stdComplexCoord n j x)
  set zk := conj (stdComplexCoord n k x)
  have h4 : ((((√2 : ℝ) : ℂ) * za) * (((√2 : ℝ) : ℂ) * zb))
        * ((((√2 : ℝ) : ℂ) * zj) * (((√2 : ℝ) : ℂ) * zk))
      = 4 * (za * zb * zj * zk) := by
    calc ((((√2 : ℝ) : ℂ) * za) * (((√2 : ℝ) : ℂ) * zb))
            * ((((√2 : ℝ) : ℂ) * zj) * (((√2 : ℝ) : ℂ) * zk))
        = (((√2 : ℝ) : ℂ) * ((√2 : ℝ) : ℂ)) * (((√2 : ℝ) : ℂ) * ((√2 : ℝ) : ℂ))
            * (za * zb * zj * zk) := by ring
      _ = 4 * (za * zb * zj * zk) := by rw [csqrt2_mul_self]; ring
  rw [h4]
  push_cast
  ring

private lemma chaos4_w31Term {n : ℕ} (a b q k : Fin n) :
    Chaos4 (w31Term n a b q k).1 ∧ Chaos4 (w31Term n a b q k).2 := by
  have hdeg := totalDegree_w31Term n a b q k
  have hou := ouLC_w31Term n a b q k
  have h1 : ornsteinUhlenbeck (w31Term n a b q k).1 = -(4 * (w31Term n a b q k).1) := by
    rw [ornsteinUhlenbeck_eq_ouL]
    have h := congrArg Prod.fst hou
    dsimp only [ouLC, cScale] at h
    rw [h, map_neg, map_ofNat, neg_mul]
  have h2 : ornsteinUhlenbeck (w31Term n a b q k).2 = -(4 * (w31Term n a b q k).2) := by
    rw [ornsteinUhlenbeck_eq_ouL]
    have h := congrArg Prod.snd hou
    dsimp only [ouLC, cScale] at h
    rw [h, map_neg, map_ofNat, neg_mul]
  exact ⟨isRealFourthChaos_toChaos4 ⟨hdeg.1, h1⟩, isRealFourthChaos_toChaos4 ⟨hdeg.2, h2⟩⟩

private lemma chaos4_w22Term {n : ℕ} (a b j k : Fin n) :
    Chaos4 (w22Term n a b j k).1 ∧ Chaos4 (w22Term n a b j k).2 := by
  have hdeg := totalDegree_w22Term n a b j k
  have hou := ouLC_w22Term n a b j k
  have h1 : ornsteinUhlenbeck (w22Term n a b j k).1 = -(4 * (w22Term n a b j k).1) := by
    rw [ornsteinUhlenbeck_eq_ouL]
    have h := congrArg Prod.fst hou
    dsimp only [ouLC, cScale] at h
    rw [h, map_neg, map_ofNat, neg_mul]
  have h2 : ornsteinUhlenbeck (w22Term n a b j k).2 = -(4 * (w22Term n a b j k).2) := by
    rw [ornsteinUhlenbeck_eq_ouL]
    have h := congrArg Prod.snd hou
    dsimp only [ouLC, cScale] at h
    rw [h, map_neg, map_ofNat, neg_mul]
  exact ⟨isRealFourthChaos_toChaos4 ⟨hdeg.1, h1⟩, isRealFourthChaos_toChaos4 ⟨hdeg.2, h2⟩⟩

private def reP31 {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ) :
    MvPolynomial (Fin (n + n)) ℝ :=
  C (1 / 4 : ℝ) * ∑ a : Fin n, ∑ b : Fin n, ∑ q : Fin n, ∑ k : Fin n,
    (C (c a b q k).re * (w31Term n a b q k).1 - C (c a b q k).im * (w31Term n a b q k).2)

private def imP31 {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ) :
    MvPolynomial (Fin (n + n)) ℝ :=
  C (1 / 4 : ℝ) * ∑ a : Fin n, ∑ b : Fin n, ∑ q : Fin n, ∑ k : Fin n,
    (C (c a b q k).re * (w31Term n a b q k).2 + C (c a b q k).im * (w31Term n a b q k).1)

private def reP22 {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ) :
    MvPolynomial (Fin (n + n)) ℝ :=
  C (1 / 4 : ℝ) * ∑ a : Fin n, ∑ b : Fin n, ∑ j : Fin n, ∑ k : Fin n,
    (C (c a b j k).re * (w22Term n a b j k).1 - C (c a b j k).im * (w22Term n a b j k).2)

private def imP22 {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ) :
    MvPolynomial (Fin (n + n)) ℝ :=
  C (1 / 4 : ℝ) * ∑ a : Fin n, ∑ b : Fin n, ∑ j : Fin n, ∑ k : Fin n,
    (C (c a b j k).re * (w22Term n a b j k).2 + C (c a b j k).im * (w22Term n a b j k).1)

private lemma chaos4_reP31_imP31 {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ) :
    Chaos4 (reP31 c) ∧ Chaos4 (imP31 c) :=
  ⟨(Chaos4.finset_sum _ fun a _ ↦ Chaos4.finset_sum _ fun b _ ↦
      Chaos4.finset_sum _ fun q _ ↦ Chaos4.finset_sum _ fun k _ ↦
        ((chaos4_w31Term a b q k).1.const_mul (c a b q k).re).sub
          ((chaos4_w31Term a b q k).2.const_mul (c a b q k).im)).const_mul (1 / 4),
   (Chaos4.finset_sum _ fun a _ ↦ Chaos4.finset_sum _ fun b _ ↦
      Chaos4.finset_sum _ fun q _ ↦ Chaos4.finset_sum _ fun k _ ↦
        ((chaos4_w31Term a b q k).2.const_mul (c a b q k).re).add
          ((chaos4_w31Term a b q k).1.const_mul (c a b q k).im)).const_mul (1 / 4)⟩

private lemma chaos4_reP22_imP22 {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ) :
    Chaos4 (reP22 c) ∧ Chaos4 (imP22 c) :=
  ⟨(Chaos4.finset_sum _ fun a _ ↦ Chaos4.finset_sum _ fun b _ ↦
      Chaos4.finset_sum _ fun j _ ↦ Chaos4.finset_sum _ fun k _ ↦
        ((chaos4_w22Term a b j k).1.const_mul (c a b j k).re).sub
          ((chaos4_w22Term a b j k).2.const_mul (c a b j k).im)).const_mul (1 / 4),
   (Chaos4.finset_sum _ fun a _ ↦ Chaos4.finset_sum _ fun b _ ↦
      Chaos4.finset_sum _ fun j _ ↦ Chaos4.finset_sum _ fun k _ ↦
        ((chaos4_w22Term a b j k).2.const_mul (c a b j k).re).add
          ((chaos4_w22Term a b j k).1.const_mul (c a b j k).im)).const_mul (1 / 4)⟩

private lemma complexWick31_eq_re_im {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ)
    (x : Fin (n + n) → ℝ) :
    complexWick31 c x = ⟨eval x (reP31 c), eval x (imP31 c)⟩ := by
  unfold complexWick31 reP31 imP31
  simp_rw [← evalCPoly_w31Term]
  apply Complex.ext
  · simp only [Complex.re_sum, Complex.mul_re, Complex.mul_im, Complex.ofReal_re,
      Complex.ofReal_im, evalCPoly, map_mul, map_sum, map_sub, eval_C, Finset.mul_sum]
    exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun q _ ↦ Finset.sum_congr rfl fun k _ ↦ by ring
  · simp only [Complex.im_sum, Complex.mul_re, Complex.mul_im, Complex.ofReal_re,
      Complex.ofReal_im, evalCPoly, map_mul, map_sum, map_add, eval_C, Finset.mul_sum]
    exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun q _ ↦ Finset.sum_congr rfl fun k _ ↦ by ring

private lemma complexWick22_eq_re_im {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ)
    (x : Fin (n + n) → ℝ) :
    complexWick22 c x = ⟨eval x (reP22 c), eval x (imP22 c)⟩ := by
  unfold complexWick22 reP22 imP22
  simp_rw [← evalCPoly_w22Term]
  apply Complex.ext
  · simp only [Complex.re_sum, Complex.mul_re, Complex.mul_im, Complex.ofReal_re,
      Complex.ofReal_im, evalCPoly, map_mul, map_sum, map_sub, eval_C, Finset.mul_sum]
    exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun j _ ↦ Finset.sum_congr rfl fun k _ ↦ by ring
  · simp only [Complex.im_sum, Complex.mul_re, Complex.mul_im, Complex.ofReal_re,
      Complex.ofReal_im, evalCPoly, map_mul, map_sum, map_add, eval_C, Finset.mul_sum]
    exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun j _ ↦ Finset.sum_congr rfl fun k _ ↦ by ring

private lemma circularWeight2_reP31_imP31 {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ) :
    CircularWeight2 (Jstd n) (reP31 c) (imP31 c) where
  anti := Jstd_anti n
  da := by
    unfold reP31 imP31
    rw [rotD_C_mul]
    have hrhs : -(2 * (C (1 / 4 : ℝ) * ∑ a : Fin n, ∑ b : Fin n, ∑ q : Fin n, ∑ k : Fin n,
          (C (c a b q k).re * (w31Term n a b q k).2
            + C (c a b q k).im * (w31Term n a b q k).1)))
        = C (1 / 4 : ℝ) * ∑ a : Fin n, ∑ b : Fin n, ∑ q : Fin n, ∑ k : Fin n,
            (-(2 * (C (c a b q k).re * (w31Term n a b q k).2
              + C (c a b q k).im * (w31Term n a b q k).1))) := by
      simp only [Finset.mul_sum, ← Finset.sum_neg_distrib]
      exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦
        Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ by ring
    rw [hrhs]
    congr 1
    simp_rw [rotD_finset_sum]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun q _ ↦ Finset.sum_congr rfl fun k _ ↦ ?_
    have hr := rotDC_w31Term n a b q k
    have h1 := congrArg Prod.fst hr
    have h2 := congrArg Prod.snd hr
    dsimp only [rotDC] at h1 h2
    rw [rotD_sub, rotD_C_mul, rotD_C_mul, h1, h2]
    ring
  db := by
    unfold reP31 imP31
    rw [rotD_C_mul]
    have hrhs : 2 * (C (1 / 4 : ℝ) * ∑ a : Fin n, ∑ b : Fin n, ∑ q : Fin n, ∑ k : Fin n,
          (C (c a b q k).re * (w31Term n a b q k).1
            - C (c a b q k).im * (w31Term n a b q k).2))
        = C (1 / 4 : ℝ) * ∑ a : Fin n, ∑ b : Fin n, ∑ q : Fin n, ∑ k : Fin n,
            (2 * (C (c a b q k).re * (w31Term n a b q k).1
              - C (c a b q k).im * (w31Term n a b q k).2)) := by
      simp only [Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦
        Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ by ring
    rw [hrhs]
    congr 1
    simp_rw [rotD_finset_sum]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun q _ ↦ Finset.sum_congr rfl fun k _ ↦ ?_
    have hr := rotDC_w31Term n a b q k
    have h1 := congrArg Prod.fst hr
    have h2 := congrArg Prod.snd hr
    dsimp only [rotDC] at h1 h2
    rw [rotD_add, rotD_C_mul, rotD_C_mul, h1, h2]
    ring

private lemma pair_norm_integrals {d : ℕ} {Q : (Fin d → ℝ) → ℂ}
    {a b : MvPolynomial (Fin d) ℝ}
    (hQ : ∀ x, Q x = ⟨eval x a, eval x b⟩) :
    (∫ x, ‖Q x‖ ∂(gaussianMeasure d) = ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)) ∧
    (∫ x, ‖Q x‖ ^ 2 ∂(gaussianMeasure d) = gaussE d (a ^ 2 + b ^ 2)) ∧
    (∫ x, ‖Q x‖ ^ 4 ∂(gaussianMeasure d) = gaussE d ((a ^ 2 + b ^ 2) ^ 2)) := by
  have hn : ∀ x, ‖Q x‖ = √(eval x a ^ 2 + eval x b ^ 2) := fun x ↦ by
    rw [hQ x, Complex.norm_def, Complex.normSq_mk]
    exact congrArg Real.sqrt (by ring)
  have hn2 : ∀ x, ‖Q x‖ ^ 2 = eval x (a ^ 2 + b ^ 2) := fun x ↦ by
    rw [hQ x, Complex.sq_norm, Complex.normSq_mk]
    simp only [map_add, map_pow]
    ring
  have hn4 : ∀ x, ‖Q x‖ ^ 4 = eval x ((a ^ 2 + b ^ 2) ^ 2) := fun x ↦ by
    calc ‖Q x‖ ^ 4 = (‖Q x‖ ^ 2) ^ 2 := by ring
      _ = eval x ((a ^ 2 + b ^ 2) ^ 2) := by rw [hn2 x, map_pow]
  refine ⟨?_, ?_, ?_⟩
  · rw [gaussianMeasure_eq_stdGaussian]
    exact integral_congr_ae (Eventually.of_forall hn)
  · rw [gaussianMeasure_eq_stdGaussian, gaussE_apply]
    exact integral_congr_ae (Eventually.of_forall hn2)
  · rw [gaussianMeasure_eq_stdGaussian, gaussE_apply]
    exact integral_congr_ae (Eventually.of_forall hn4)

/-- **Unconditional global `L¹`–`L²` inequality on complex `H_{3,1}(ℂ^n)`**:
`∫ x, ‖complexWick31 c x‖ ∂γ_{2n} ≤ (829 π / (2000 √2)) √(∫ x, ‖complexWick31 c x‖² ∂γ_{2n})`. -/
theorem complex_wick31_l1_le {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ) :
    ∫ x, ‖complexWick31 c x‖ ∂(gaussianMeasure (n + n))
      ≤ (829 * Real.pi / (2000 * √2))
        * √(∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  obtain ⟨h1, h2, _⟩ := pair_norm_integrals (complexWick31_eq_re_im c)
  obtain ⟨ha, hb⟩ := chaos4_reP31_imP31 c
  rw [h1, h2]
  exact chaos4_pair_l1_le_global ha hb

/-- **Strict global `L¹`–`L²` inequality on complex `H_{3,1}(ℂ^n)`**: whenever `0 < E[‖q‖²]`,
`∫ x, ‖complexWick31 c x‖ ∂γ_{2n} < (829 π / (2000 √2)) √(∫ x, ‖complexWick31 c x‖² ∂γ_{2n})`. -/
theorem complex_wick31_l1_lt {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ)
    (hpos : 0 < ∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) :
    ∫ x, ‖complexWick31 c x‖ ∂(gaussianMeasure (n + n))
      < (829 * Real.pi / (2000 * √2))
        * √(∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  obtain ⟨h1, h2, _⟩ := pair_norm_integrals (complexWick31_eq_re_im c)
  obtain ⟨ha, hb⟩ := chaos4_reP31_imP31 c
  rw [h2] at hpos
  rw [h1, h2]
  exact chaos4_pair_l1_lt_global ha hb hpos

/-- Rational global corollary `E‖complexWick31 c‖ < (461 / 500) ‖complexWick31 c‖₂` (`= 0.922`). -/
theorem complex_wick31_l1_lt_461_div_500 {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ)
    (hpos : 0 < ∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) :
    ∫ x, ‖complexWick31 c x‖ ∂(gaussianMeasure (n + n))
      < (461 / 500 : ℝ) * √(∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) :=
  (complex_wick31_l1_lt c hpos).trans
    (mul_lt_mul_of_pos_right const_829_pi_div_2000_sqrt2_lt (Real.sqrt_pos.2 hpos))

/-- **Unconditional global `L¹`–`L²` inequality on complex `H_{2,2}(ℂ^n)`**:
`∫ x, ‖complexWick22 c x‖ ∂γ_{2n} ≤ (829 π / (2000 √2)) √(∫ x, ‖complexWick22 c x‖² ∂γ_{2n})`. -/
theorem complex_wick22_l1_le {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ) :
    ∫ x, ‖complexWick22 c x‖ ∂(gaussianMeasure (n + n))
      ≤ (829 * Real.pi / (2000 * √2))
        * √(∫ x, ‖complexWick22 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  obtain ⟨h1, h2, _⟩ := pair_norm_integrals (complexWick22_eq_re_im c)
  obtain ⟨ha, hb⟩ := chaos4_reP22_imP22 c
  rw [h1, h2]
  exact chaos4_pair_l1_le_global ha hb

/-- **Strict global `L¹`–`L²` inequality on complex `H_{2,2}(ℂ^n)`**: whenever `0 < E[‖Q‖²]`,
`∫ x, ‖complexWick22 c x‖ ∂γ_{2n} < (829 π / (2000 √2)) √(∫ x, ‖complexWick22 c x‖² ∂γ_{2n})`. -/
theorem complex_wick22_l1_lt {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ)
    (hpos : 0 < ∫ x, ‖complexWick22 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) :
    ∫ x, ‖complexWick22 c x‖ ∂(gaussianMeasure (n + n))
      < (829 * Real.pi / (2000 * √2))
        * √(∫ x, ‖complexWick22 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  obtain ⟨h1, h2, _⟩ := pair_norm_integrals (complexWick22_eq_re_im c)
  obtain ⟨ha, hb⟩ := chaos4_reP22_imP22 c
  rw [h2] at hpos
  rw [h1, h2]
  exact chaos4_pair_l1_lt_global ha hb hpos

/-- Rational global corollary `E‖complexWick22 c‖ < (461 / 500) ‖complexWick22 c‖₂` (`= 0.922`). -/
theorem complex_wick22_l1_lt_461_div_500 {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ)
    (hpos : 0 < ∫ x, ‖complexWick22 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) :
    ∫ x, ‖complexWick22 c x‖ ∂(gaussianMeasure (n + n))
      < (461 / 500 : ℝ) * √(∫ x, ‖complexWick22 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) :=
  (complex_wick22_l1_lt c hpos).trans
    (mul_lt_mul_of_pos_right const_829_pi_div_2000_sqrt2_lt (Real.sqrt_pos.2 hpos))

/-- **Sharp circular fourth-cumulant bounds on `H_{3,1}(ℂ^n)`**: for nonzero `q = complexWick31 c`,
`0 < E[‖q‖⁴] - 2 (E[‖q‖²])² ≤ 424 (E[‖q‖²])²` (since `(2 / 3) · 636 = 424`). -/
theorem complex_wick31_fourth_moment_bounds {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ)
    (hpos : 0 < ∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) :
    0 < (∫ x, ‖complexWick31 c x‖ ^ 4 ∂(gaussianMeasure (n + n)))
          - 2 * (∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) ^ 2 ∧
      (∫ x, ‖complexWick31 c x‖ ^ 4 ∂(gaussianMeasure (n + n)))
          - 2 * (∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) ^ 2
        ≤ 424 * (∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) ^ 2 := by
  obtain ⟨_, h2, h4⟩ := pair_norm_integrals (complexWick31_eq_re_im c)
  obtain ⟨ha, _⟩ := chaos4_reP31_imP31 c
  have hE := gaussE_isGaussianExpectation (n + n)
  obtain ⟨hm2, hm4⟩ := (circularWeight2_reP31_imP31 c).slice_moments hE 0
  have hF0 : C (Real.cos 0) * reP31 c - C (Real.sin 0) * imP31 c = reP31 c := by
    rw [Real.cos_zero, Real.sin_zero]; simp
  rw [hF0] at hm2 hm4
  rw [h2] at hpos
  have ha2_pos : 0 < gaussE (n + n) (reP31 c ^ 2) := by linarith
  have hc_pos := ha.fourth_cumulant_pos ha2_pos
  have hc_le := ha.fourth_cumulant_le_636 hE
  rw [h2, h4]
  rw [hm2, hm4] at hc_pos hc_le
  exact ⟨by linarith, by linarith⟩

/-- **Circular `H_{3,1}(ℂ^n)` regime bound `E‖q‖ < (π √17 / (10 √2)) ‖q‖₂`**
for `χ(q) ∈ [0, 30] ∪ [292 / 3, 424]`. -/
theorem complex_wick31_l1_lt_sqrt17_regime {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ)
    (hpos : 0 < ∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n)))
    (hchi : (∫ x, ‖complexWick31 c x‖ ^ 4 ∂(gaussianMeasure (n + n)))
          - 2 * (∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) ^ 2
        ≤ 30 * (∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) ^ 2
      ∨ (292 / 3 : ℝ) * (∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) ^ 2
        ≤ (∫ x, ‖complexWick31 c x‖ ^ 4 ∂(gaussianMeasure (n + n)))
          - 2 * (∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) ^ 2) :
    ∫ x, ‖complexWick31 c x‖ ∂(gaussianMeasure (n + n))
      < (Real.pi * √17 / (10 * √2))
        * √(∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  obtain ⟨h1, h2, h4⟩ := pair_norm_integrals (complexWick31_eq_re_im c)
  obtain ⟨ha, hb⟩ := chaos4_reP31_imP31 c
  rw [h2] at hpos hchi
  rw [h4] at hchi
  rw [h1, h2]
  exact circularWeight2_l1_lt_sqrt17 ha hb (circularWeight2_reP31_imP31 c) hpos hchi

/-- Rational corollary `E‖q‖ < (916 / 1000) ‖q‖₂` on `H_{3,1}(ℂ^n)` in the
`χ(q) ∈ [0, 30] ∪ [292 / 3, 424]` regime. -/
theorem complex_wick31_l1_lt_916_div_1000_regime {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ)
    (hpos : 0 < ∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n)))
    (hchi : (∫ x, ‖complexWick31 c x‖ ^ 4 ∂(gaussianMeasure (n + n)))
          - 2 * (∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) ^ 2
        ≤ 30 * (∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) ^ 2
      ∨ (292 / 3 : ℝ) * (∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) ^ 2
        ≤ (∫ x, ‖complexWick31 c x‖ ^ 4 ∂(gaussianMeasure (n + n)))
          - 2 * (∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) ^ 2) :
    ∫ x, ‖complexWick31 c x‖ ∂(gaussianMeasure (n + n))
      < (916 / 1000 : ℝ) * √(∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) :=
  (complex_wick31_l1_lt_sqrt17_regime c hpos hchi).trans
    (mul_lt_mul_of_pos_right const_pi_sqrt17_div_10_sqrt2_lt (Real.sqrt_pos.2 hpos))

/-- **Sharp complex Gaussian `L¹`–`L²` inequality (`≤`) on `H_{3,1}(ℂ^n)`**:
`∫ x, ‖complexWick31 c x‖ ∂γ_{2n} ≤ (√π / 2) * √(∫ x, ‖complexWick31 c x‖² ∂γ_{2n})`. -/
theorem complex_wick31_l1_le_sqrt_pi_div_two {n : ℕ}
    (c : Fin n → Fin n → Fin n → Fin n → ℂ) :
    ∫ x, ‖complexWick31 c x‖ ∂(gaussianMeasure (n + n))
      ≤ (√Real.pi / 2) * √(∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  obtain ⟨h1, h2, _⟩ := pair_norm_integrals (complexWick31_eq_re_im c)
  obtain ⟨ha, hb⟩ := chaos4_reP31_imP31 c
  rw [h1, h2]
  exact chaos4_pair_l1_le_sqrt_pi_div_two ha hb

/-- **Strict sharp complex Gaussian `L¹`–`L²` inequality (`<`) on `H_{3,1}(ℂ^n)`**: whenever
`0 < ∫ x, ‖complexWick31 c x‖² ∂γ_{2n}`,
`∫ x, ‖complexWick31 c x‖ ∂γ_{2n} < (√π / 2) * √(∫ x, ‖complexWick31 c x‖² ∂γ_{2n})`. -/
theorem complex_wick31_l1_lt_sqrt_pi_div_two {n : ℕ}
    (c : Fin n → Fin n → Fin n → Fin n → ℂ)
    (hpos : 0 < ∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) :
    ∫ x, ‖complexWick31 c x‖ ∂(gaussianMeasure (n + n))
      < (√Real.pi / 2) * √(∫ x, ‖complexWick31 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  obtain ⟨h1, h2, _⟩ := pair_norm_integrals (complexWick31_eq_re_im c)
  obtain ⟨ha, hb⟩ := chaos4_reP31_imP31 c
  rw [h2] at hpos
  rw [h1, h2]
  exact chaos4_pair_l1_lt_sqrt_pi_div_two ha hb hpos

/-- **Sharp complex Gaussian `L¹`–`L²` inequality (`≤`) on `H_{2,2}(ℂ^n)`**:
`∫ x, ‖complexWick22 c x‖ ∂γ_{2n} ≤ (√π / 2) * √(∫ x, ‖complexWick22 c x‖² ∂γ_{2n})`. -/
theorem complex_wick22_l1_le_sqrt_pi_div_two {n : ℕ}
    (c : Fin n → Fin n → Fin n → Fin n → ℂ) :
    ∫ x, ‖complexWick22 c x‖ ∂(gaussianMeasure (n + n))
      ≤ (√Real.pi / 2) * √(∫ x, ‖complexWick22 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  obtain ⟨h1, h2, _⟩ := pair_norm_integrals (complexWick22_eq_re_im c)
  obtain ⟨ha, hb⟩ := chaos4_reP22_imP22 c
  rw [h1, h2]
  exact chaos4_pair_l1_le_sqrt_pi_div_two ha hb

/-- **Strict sharp complex Gaussian `L¹`–`L²` inequality (`<`) on `H_{2,2}(ℂ^n)`**: whenever
`0 < ∫ x, ‖complexWick22 c x‖² ∂γ_{2n}`,
`∫ x, ‖complexWick22 c x‖ ∂γ_{2n} < (√π / 2) * √(∫ x, ‖complexWick22 c x‖² ∂γ_{2n})`. -/
theorem complex_wick22_l1_lt_sqrt_pi_div_two {n : ℕ}
    (c : Fin n → Fin n → Fin n → Fin n → ℂ)
    (hpos : 0 < ∫ x, ‖complexWick22 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) :
    ∫ x, ‖complexWick22 c x‖ ∂(gaussianMeasure (n + n))
      < (√Real.pi / 2) * √(∫ x, ‖complexWick22 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  obtain ⟨h1, h2, _⟩ := pair_norm_integrals (complexWick22_eq_re_im c)
  obtain ⟨ha, hb⟩ := chaos4_reP22_imP22 c
  rw [h2] at hpos
  rw [h1, h2]
  exact chaos4_pair_l1_lt_sqrt_pi_div_two ha hb hpos

end

end Chaos.Fourth.Statement
