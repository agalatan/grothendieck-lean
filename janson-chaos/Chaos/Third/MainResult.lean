-- Chaos/Third/MainResult.lean
import Chaos.Third.Statement
import Chaos.Third.SharpChaos3
import Chaos.Core.PairNorm

/-!
# Main standalone results: sharp `L¹`–`L²` bounds on `V₃(ℝ^d)` and `H_{2,1}(ℂ^n)`

This module proves the standalone theorems stated solely in terms of the `Mathlib`-only definitions
of `Chaos/Third/Statement.lean`:

1. **Real third Wiener chaos `V₃(ℝ^d)` — Ornstein–Uhlenbeck presentation**:
   * `real_third_chaos_l1_le_sqrt_two_div_pi`:
     `E|F| ≤ √(2 / π) √(E[F²])` for every `d : ℕ` and every `IsRealThirdChaos F`;
   * `real_third_chaos_l1_lt_sqrt_two_div_pi`:
     strict inequality `E|F| < √(2 / π) √(E[F²])` whenever `0 < E[F²]`;
   * `real_third_chaos_l1_le_sqrt17_div_5`:
     `E|F| ≤ (√17 / 5) √(E[F²])` (the practical threshold of `#458`);
   * `real_third_chaos_l1_le_nearGauss_slope`:
     `E|F| ≤ √(2 / π) (1 - (E[F⁴] - 3) / 48)` when `E[F²] = 1` and `E[F⁴] - 3 ≤ 1 / 6920`.
2. **Real third Wiener chaos `V₃(ℝ^d)` — explicit Wick-tensor presentation**:
   * `wickCubic_l1_le_sqrt_two_div_pi` and `wickCubic_l1_lt_sqrt_two_div_pi` for every `d : ℕ` and
     every `T : Fin d → Fin d → Fin d → ℝ`.
3. **Complex `(2, 1)`-chaos `H_{2,1}(ℂ^n)` — explicit Wick-tensor presentation**:
   * `complex_wick21_l1_le_sqrt_pi_div_two` and `complex_wick21_l1_lt_sqrt_pi_div_two`:
     `E‖W_{2,1}(c)‖ ≤ (√π / 2) √(E[‖W_{2,1}(c)‖²])`, with strict inequality whenever the `L²`
     norm is positive.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

namespace Chaos.Third.Statement

open Filter MeasureTheory MvPolynomial Chaos.Third
open scoped ComplexConjugate

noncomputable section

/-! ### Section 1: Bridges from `Statement.lean` to `Chaos3` and `Circular` -/

private lemma gaussianMeasure_eq_stdGaussian (d : ℕ) :
    gaussianMeasure d = stdGaussian d := rfl

private lemma ornsteinUhlenbeck_eq_ouL {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    ornsteinUhlenbeck F = ouL F := rfl

private lemma cubic_of_totalDegree_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (h : F.totalDegree ≤ 3) (i j k : Fin d) :
    ∃ t : ℝ, pderiv i (pderiv j (pderiv k F)) = C t := by
  refine ⟨_, Chaos.Core.eq_C_of_totalDegree_eq_zero ?_⟩
  have h₁ := Chaos.Core.totalDegree_pderiv_le k F
  have h₂ := Chaos.Core.totalDegree_pderiv_le j (pderiv k F)
  have h₃ := Chaos.Core.totalDegree_pderiv_le i (pderiv j (pderiv k F))
  omega

private lemma isRealThirdChaos_toChaos3 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealThirdChaos F) : Chaos3 F where
  eig := by rw [← ornsteinUhlenbeck_eq_ouL]; exact hF.2
  cubic := cubic_of_totalDegree_le hF.1

private lemma gaussE_sq_eq_integral {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    gaussE d (F * F) = ∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d) := by
  rw [gaussianMeasure_eq_stdGaussian, gaussE_apply]
  exact integral_congr_ae (Eventually.of_forall fun x ↦ by simp [sq])

/-! ### Section 2: Public theorems on `IsRealThirdChaos` -/

/-- **Sharp global `L¹`–`L²` inequality on `V₃(ℝ^d)`**: for every `d : ℕ` and every real third-chaos
polynomial `F` (`IsRealThirdChaos F`),
`∫ x, |eval x F| ∂(gaussianMeasure d) ≤ √(2 / π) * √(∫ x, (eval x F)² ∂(gaussianMeasure d))`. -/
theorem real_third_chaos_l1_le_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealThirdChaos F) :
    ∫ x, |eval x F| ∂(gaussianMeasure d)
      ≤ √(2 / Real.pi) * √(∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) := by
  rw [← gaussE_sq_eq_integral, gaussianMeasure_eq_stdGaussian]
  exact chaos3_l1_le_sqrt_two_div_pi (isRealThirdChaos_toChaos3 hF)

/-- **Sharp strict `L¹`–`L²` inequality on `V₃(ℝ^d)`**: whenever `0 < ∫ (eval x F)²`,
`∫ x, |eval x F| ∂(gaussianMeasure d) < √(2 / π) * √(∫ x, (eval x F)² ∂(gaussianMeasure d))`. -/
theorem real_third_chaos_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealThirdChaos F)
    (hpos : 0 < ∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) :
    ∫ x, |eval x F| ∂(gaussianMeasure d)
      < √(2 / Real.pi) * √(∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) := by
  rw [← gaussE_sq_eq_integral] at hpos ⊢
  rw [gaussianMeasure_eq_stdGaussian]
  exact chaos3_l1_lt_sqrt_two_div_pi (isRealThirdChaos_toChaos3 hF) hpos

/-- **Unconditional `#458` bound on `V₃(ℝ^d)`**: for every `d : ℕ` and `IsRealThirdChaos F`,
`∫ x, |eval x F| ∂(gaussianMeasure d) ≤ (√17 / 5) * √(∫ x, (eval x F)² ∂(gaussianMeasure d))`. -/
theorem real_third_chaos_l1_le_sqrt17_div_5 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealThirdChaos F) :
    ∫ x, |eval x F| ∂(gaussianMeasure d)
      ≤ (√17 / 5 : ℝ) * √(∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d)) := by
  rw [← gaussE_sq_eq_integral, gaussianMeasure_eq_stdGaussian]
  exact chaos3_l1_le_sqrt17_div_5 (isRealThirdChaos_toChaos3 hF)

/-- **Near-Gaussian linear-slope bound on `V₃(ℝ^d)`**: for unit-variance `IsRealThirdChaos F` with
fourth cumulant `s = ∫ F⁴ - 3 ≤ 1 / 6920`,
`∫ x, |eval x F| ∂(gaussianMeasure d) ≤ √(2 / π) * (1 - s / 48)`. -/
theorem real_third_chaos_l1_le_nearGauss_slope {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealThirdChaos F)
    (hF2 : ∫ x, (eval x F) ^ 2 ∂(gaussianMeasure d) = 1)
    (hs : (∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d)) - 3 ≤ 1 / 6920) :
    ∫ x, |eval x F| ∂(gaussianMeasure d)
      ≤ √(2 / Real.pi) * (1 - ((∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d)) - 3) / 48) := by
  have hF2' : gaussE d (F * F) = 1 := by rw [gaussE_sq_eq_integral, hF2]
  have hF4_eq : gaussE d (F ^ 4) = ∫ x, (eval x F) ^ 4 ∂(gaussianMeasure d) := by
    rw [gaussianMeasure_eq_stdGaussian, gaussE_apply]
    exact integral_congr_ae (Eventually.of_forall fun x ↦ by simp)
  rw [← hF4_eq] at hs ⊢
  rw [gaussianMeasure_eq_stdGaussian]
  exact chaos3_l1_le_nearGauss_slope (isRealThirdChaos_toChaos3 hF) hF2' hs

/-! ### Section 3: Public theorems on `wickCubic T` -/

private def wickCubicTerm {d : ℕ} (i j k : Fin d) : MvPolynomial (Fin d) ℝ :=
  X i * X j * X k
    - C (if i = j then 1 else 0) * X k
    - C (if i = k then 1 else 0) * X j
    - C (if j = k then 1 else 0) * X i

private def wickCubicPoly {d : ℕ} (T : Fin d → Fin d → Fin d → ℝ) : MvPolynomial (Fin d) ℝ :=
  ∑ i : Fin d, ∑ j : Fin d, ∑ k : Fin d, C (T i j k) * wickCubicTerm i j k

private lemma eval_wickCubicPoly {d : ℕ} (T : Fin d → Fin d → Fin d → ℝ) (x : Fin d → ℝ) :
    eval x (wickCubicPoly T) = wickCubic T x := by
  unfold wickCubicPoly wickCubic wickCubicTerm
  simp only [map_sum, map_mul, map_sub, eval_C, eval_X]
  refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦
    Finset.sum_congr rfl fun k _ ↦ ?_
  congr 1
  split_ifs <;> ring

private lemma chaos3_wickCubicTerm {d : ℕ} (i j k : Fin d) : Chaos3 (wickCubicTerm i j k) where
  eig := by
    unfold wickCubicTerm
    simp only [map_sub, ouL_cub, ouL_C_mul, ouL_X]
    ring
  cubic := by
    apply cubic_of_totalDegree_le
    unfold wickCubicTerm
    have hterm (r : ℝ) (m : Fin d) : (C r * X m).totalDegree ≤ 3 :=
      (totalDegree_mul _ _).trans (by simp)
    iterate 3 refine (totalDegree_sub _ _).trans (max_le ?_ (hterm _ _))
    refine (totalDegree_mul _ _).trans ?_
    have h := totalDegree_mul (X i : MvPolynomial (Fin d) ℝ) (X j)
    simp only [totalDegree_X] at h ⊢
    omega

private lemma chaos3_wickCubicPoly {d : ℕ} (T : Fin d → Fin d → Fin d → ℝ) :
    Chaos3 (wickCubicPoly T) :=
  Chaos3.finset_sum _ fun i _ ↦ Chaos3.finset_sum _ fun j _ ↦
    Chaos3.finset_sum _ fun k _ ↦ (chaos3_wickCubicTerm i j k).const_mul (T i j k)

/-- **Sharp global `L¹`–`L²` inequality for real Wick cubics**: for every `d : ℕ` and every real
3-tensor `T : Fin d → Fin d → Fin d → ℝ`,
`∫ x, |wickCubic T x| ∂(gaussianMeasure d)`
`≤ √(2 / π) * √(∫ x, (wickCubic T x)² ∂(gaussianMeasure d))`. -/
theorem wickCubic_l1_le_sqrt_two_div_pi {d : ℕ} (T : Fin d → Fin d → Fin d → ℝ) :
    ∫ x, |wickCubic T x| ∂(gaussianMeasure d)
      ≤ √(2 / Real.pi) * √(∫ x, (wickCubic T x) ^ 2 ∂(gaussianMeasure d)) := by
  simp_rw [← eval_wickCubicPoly]
  rw [← gaussE_sq_eq_integral, gaussianMeasure_eq_stdGaussian]
  exact chaos3_l1_le_sqrt_two_div_pi (chaos3_wickCubicPoly T)

/-- **Sharp strict `L¹`–`L²` inequality for nonzero real Wick cubics**: whenever
`0 < ∫ x, (wickCubic T x)² ∂(gaussianMeasure d)`,
`∫ x, |wickCubic T x| ∂(gaussianMeasure d)`
`< √(2 / π) * √(∫ x, (wickCubic T x)² ∂(gaussianMeasure d))`. -/
theorem wickCubic_l1_lt_sqrt_two_div_pi {d : ℕ} (T : Fin d → Fin d → Fin d → ℝ)
    (hpos : 0 < ∫ x, (wickCubic T x) ^ 2 ∂(gaussianMeasure d)) :
    ∫ x, |wickCubic T x| ∂(gaussianMeasure d)
      < √(2 / Real.pi) * √(∫ x, (wickCubic T x) ^ 2 ∂(gaussianMeasure d)) := by
  simp_rw [← eval_wickCubicPoly] at hpos ⊢
  rw [← gaussE_sq_eq_integral] at hpos ⊢
  rw [gaussianMeasure_eq_stdGaussian]
  exact chaos3_l1_lt_sqrt_two_div_pi (chaos3_wickCubicPoly T) hpos

/-! ### Section 4: Public theorems on `complexWick21 c` (`H_{2,1}(ℂ^n)`) -/

private def reP21 {n : ℕ} (c : Fin n → Fin n → Fin n → ℂ) : MvPolynomial (Fin (n + n)) ℝ :=
  C (1 / (2 * √2)) * ∑ a : Fin n, ∑ b : Fin n, ∑ k : Fin n,
    (C (c a b k).re * reW n a b k - C (c a b k).im * imW n a b k)

private def imP21 {n : ℕ} (c : Fin n → Fin n → Fin n → ℂ) : MvPolynomial (Fin (n + n)) ℝ :=
  C (1 / (2 * √2)) * ∑ a : Fin n, ∑ b : Fin n, ∑ k : Fin n,
    (C (c a b k).re * imW n a b k + C (c a b k).im * reW n a b k)

private lemma chaos3_reP21 {n : ℕ} (c : Fin n → Fin n → Fin n → ℂ) : Chaos3 (reP21 c) :=
  (Chaos3.finset_sum _ fun a _ ↦ Chaos3.finset_sum _ fun b _ ↦ Chaos3.finset_sum _ fun k _ ↦
    ((chaos3_imW n a b k).const_mul (c a b k).im).sub
      ((chaos3_reW n a b k).const_mul (c a b k).re)).const_mul (1 / (2 * √2))

private lemma chaos3_imP21 {n : ℕ} (c : Fin n → Fin n → Fin n → ℂ) : Chaos3 (imP21 c) :=
  (Chaos3.finset_sum _ fun a _ ↦ Chaos3.finset_sum _ fun b _ ↦ Chaos3.finset_sum _ fun k _ ↦
    ((chaos3_imW n a b k).const_mul (c a b k).re).add
      ((chaos3_reW n a b k).const_mul (c a b k).im)).const_mul (1 / (2 * √2))

private lemma complexWick21_eq_re_im {n : ℕ} (c : Fin n → Fin n → Fin n → ℂ)
    (x : Fin (n + n) → ℝ) :
    complexWick21 c x = (⟨eval x (reP21 c), eval x (imP21 c)⟩ : ℂ) := by
  have hs2_ne : (√2 : ℝ) ≠ 0 := (Real.sqrt_pos.2 (by norm_num)).ne'
  have hs2_sq : (√2 : ℝ) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hs2_mul : (√2 : ℝ) * √2 = 2 := Real.mul_self_sqrt (by norm_num)
  have hterm : ∀ a b k : Fin n,
      stdComplexCoord n a x * stdComplexCoord n b x * conj (stdComplexCoord n k x)
          - (if a = k then stdComplexCoord n b x else 0)
          - (if b = k then stdComplexCoord n a x else 0)
        = ⟨(1 / (2 * √2)) * eval x (reW n a b k), (1 / (2 * √2)) * eval x (imW n a b k)⟩ := by
    intro a b k
    apply Complex.ext
    · unfold stdComplexCoord reW xP yP
      simp only [Complex.sub_re, Complex.mul_re, Complex.mul_im, Complex.conj_re, Complex.conj_im,
        map_sub, map_add, map_mul, eval_C, eval_X]
      split_ifs <;> simp only [Complex.zero_re] <;> field_simp [hs2_ne] <;>
        rw [hs2_sq] <;> ring
    · unfold stdComplexCoord imW xP yP
      simp only [Complex.sub_im, Complex.mul_re, Complex.mul_im, Complex.conj_re, Complex.conj_im,
        map_sub, map_add, map_mul, eval_C, eval_X]
      split_ifs <;> simp only [Complex.zero_im] <;> field_simp [hs2_ne] <;>
        rw [hs2_sq] <;> ring
  unfold complexWick21 reP21 imP21
  simp_rw [hterm]
  apply Complex.ext
  · simp only [Complex.re_sum, Complex.mul_re, map_mul, map_sum, map_sub, eval_C, Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun k _ ↦ ?_
    ring
  · simp only [Complex.im_sum, Complex.mul_im, map_mul, map_sum, map_add, eval_C, Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun k _ ↦ ?_
    ring

private lemma cubic_slice {d : ℕ} {a b : MvPolynomial (Fin d) ℝ}
    (ha : Chaos3 a) (hb : Chaos3 b) (θ : ℝ) :
    let F := C (Real.cos θ) * a - C (Real.sin θ) * b
    0 < gaussE d (F ^ 2) →
      ∫ x, |eval x F| ∂stdGaussian d < √(2 / Real.pi) * √(gaussE d (F ^ 2)) := by
  intro F hF
  have h : Chaos3 F := (hb.const_mul (Real.sin θ)).sub (ha.const_mul (Real.cos θ))
  simpa only [sq] using chaos3_l1_lt_sqrt_two_div_pi h (by simpa only [sq] using hF)

/-- **Sharp strict `L¹`–`L²` inequality on complex `H_{2,1}(ℂ^n)`**: for every `n : ℕ` and every
`c : Fin n → Fin n → Fin n → ℂ` with `0 < ∫ x, ‖complexWick21 c x‖² ∂(gaussianMeasure (n + n))`,
`∫ x, ‖complexWick21 c x‖ ∂(gaussianMeasure (n + n))`
`< (√π / 2) * √(∫ x, ‖complexWick21 c x‖² ∂(gaussianMeasure (n + n)))`. -/
theorem complex_wick21_l1_lt_sqrt_pi_div_two {n : ℕ} (c : Fin n → Fin n → Fin n → ℂ)
    (hpos : 0 < ∫ x, ‖complexWick21 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) :
    ∫ x, ‖complexWick21 c x‖ ∂(gaussianMeasure (n + n))
      < (√Real.pi / 2) * √(∫ x, ‖complexWick21 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  obtain ⟨h1, h2, _⟩ :=
    Core.pair_norm_integrals (gaussianMeasure_eq_stdGaussian _) (complexWick21_eq_re_im c)
  rw [h1, h2]
  exact Core.chaos_pair_l1_lt_sqrt_pi_div_two
    (cubic_slice (chaos3_reP21 c) (chaos3_imP21 c)) (h2 ▸ hpos)

/-- **Sharp global `L¹`–`L²` inequality on complex `H_{2,1}(ℂ^n)`**: for every `n : ℕ` and every
`c : Fin n → Fin n → Fin n → ℂ`,
`∫ x, ‖complexWick21 c x‖ ∂(gaussianMeasure (n + n))`
`≤ (√π / 2) * √(∫ x, ‖complexWick21 c x‖² ∂(gaussianMeasure (n + n)))`. -/
theorem complex_wick21_l1_le_sqrt_pi_div_two {n : ℕ} (c : Fin n → Fin n → Fin n → ℂ) :
    ∫ x, ‖complexWick21 c x‖ ∂(gaussianMeasure (n + n))
      ≤ (√Real.pi / 2) * √(∫ x, ‖complexWick21 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  obtain ⟨h1, h2, _⟩ :=
    Core.pair_norm_integrals (gaussianMeasure_eq_stdGaussian _) (complexWick21_eq_re_im c)
  rw [h1, h2]
  exact Core.chaos_pair_l1_le_sqrt_pi_div_two
    (cubic_slice (chaos3_reP21 c) (chaos3_imP21 c))

end

end Chaos.Third.Statement
