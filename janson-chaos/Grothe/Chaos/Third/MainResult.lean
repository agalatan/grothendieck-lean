-- Grothe/Chaos/Third/MainResult.lean
import Grothe.Chaos.Third.Statement
import Grothe.Chaos.Third.SharpChaos3

/-!
# Main standalone results: sharp `L¹`–`L²` bounds on `V₃(ℝ^d)` and `H_{2,1}(ℂ^n)`

This module proves the standalone theorems stated solely in terms of the `Mathlib`-only definitions
of `Grothe/Chaos/Third/Statement.lean`:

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

namespace Grothe.Chaos.Third.Statement

open Filter MeasureTheory MvPolynomial Grothe.Chaos.Third
open scoped ComplexConjugate

noncomputable section

/-! ### Section 1: Bridges from `Statement.lean` to `Chaos3` and `Circular` -/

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

private lemma isRealThirdChaos_toChaos3 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : IsRealThirdChaos F) : Chaos3 F where
  eig := by rw [← ornsteinUhlenbeck_eq_ouL]; exact hF.2
  cubic i j k := by
    have hd1 : (pderiv k F).totalDegree ≤ 2 := by
      have h := totalDegree_pderiv_le k F; have hf := hF.1; omega
    have hd2 : (pderiv j (pderiv k F)).totalDegree ≤ 1 := by
      have h := totalDegree_pderiv_le j (pderiv k F); omega
    have hd3 : (pderiv i (pderiv j (pderiv k F))).totalDegree ≤ 0 := by
      have h := totalDegree_pderiv_le i (pderiv j (pderiv k F)); omega
    exact ⟨(pderiv i (pderiv j (pderiv k F))).coeff 0, eq_C_of_totalDegree_le_zero hd3⟩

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
  cubic a b c := by
    refine ⟨(pderiv a (pderiv b (pderiv c (wickCubicTerm i j k)))).coeff 0, ?_⟩
    apply eq_C_of_totalDegree_le_zero
    have hdeg : (wickCubicTerm i j k).totalDegree ≤ 3 := by
      unfold wickCubicTerm
      have hX : ∀ m : Fin d, (X m : MvPolynomial (Fin d) ℝ).totalDegree ≤ 1 := fun m ↦ by
        rw [X]; exact (totalDegree_monomial_le _ _).trans (by simp)
      have hC : ∀ r : ℝ, (C r : MvPolynomial (Fin d) ℝ).totalDegree = 0 :=
        fun r ↦ totalDegree_C r
      have h12 : (X i * X j : MvPolynomial (Fin d) ℝ).totalDegree ≤ 2 :=
        (totalDegree_mul _ _).trans (by have := hX i; have := hX j; omega)
      have h123 : (X i * X j * X k : MvPolynomial (Fin d) ℝ).totalDegree ≤ 3 :=
        (totalDegree_mul _ _).trans (by have := hX k; omega)
      have hCX : ∀ (r : ℝ) (m : Fin d), (C r * X m : MvPolynomial (Fin d) ℝ).totalDegree ≤ 1 :=
        fun r m ↦ (totalDegree_mul _ _).trans (by rw [hC r]; have := hX m; omega)
      refine (totalDegree_sub _ _).trans (max_le ?_ ((hCX _ _).trans (by omega)))
      refine (totalDegree_sub _ _).trans (max_le ?_ ((hCX _ _).trans (by omega)))
      exact (totalDegree_sub _ _).trans (max_le h123 ((hCX _ _).trans (by omega)))
    have hd1 := totalDegree_pderiv_le c (wickCubicTerm i j k)
    have hd2 := totalDegree_pderiv_le b (pderiv c (wickCubicTerm i j k))
    have hd3 := totalDegree_pderiv_le a (pderiv b (pderiv c (wickCubicTerm i j k)))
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

private lemma circular_reP21_imP21 {n : ℕ} (c : Fin n → Fin n → Fin n → ℂ) :
    Circular (Jstd n) (reP21 c) (imP21 c) where
  anti := Jstd_anti n
  sq_diag := Jstd_sq_diag n
  sq_off := Jstd_sq_off n
  da := by
    unfold reP21 imP21
    rw [rotD_C_mul, ← mul_neg]
    congr 1
    rw [rotD_finset_sum, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [rotD_finset_sum, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun b _ ↦ ?_
    rw [rotD_finset_sum, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun k _ ↦ ?_
    rw [rotD_sub, rotD_C_mul, rotD_C_mul, rotD_reW, rotD_imW]
    ring
  db := by
    unfold reP21 imP21
    rw [rotD_C_mul]
    congr 1
    rw [rotD_finset_sum]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [rotD_finset_sum]
    refine Finset.sum_congr rfl fun b _ ↦ ?_
    rw [rotD_finset_sum]
    refine Finset.sum_congr rfl fun k _ ↦ ?_
    rw [rotD_add, rotD_C_mul, rotD_C_mul, rotD_reW, rotD_imW]
    ring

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

private lemma integral_complexWick21_sq {n : ℕ} (c : Fin n → Fin n → Fin n → ℂ) :
    ∫ x, ‖complexWick21 c x‖ ^ 2 ∂(gaussianMeasure (n + n))
      = 2 * gaussE (n + n) (reP21 c * reP21 c) := by
  rw [gaussianMeasure_eq_stdGaussian]
  have hpt : ∀ x : Fin (n + n) → ℝ,
      ‖complexWick21 c x‖ ^ 2 = eval x (reP21 c) ^ 2 + eval x (imP21 c) ^ 2 := fun x ↦ by
    rw [complexWick21_eq_re_im, Complex.sq_norm, Complex.normSq_mk]
    ring
  simp_rw [hpt]
  have hiA : Integrable (fun x ↦ eval x (reP21 c) ^ 2) (stdGaussian (n + n)) :=
    (integrable_eval (reP21 c * reP21 c)).congr (Eventually.of_forall fun x ↦ by simp [sq])
  have hiB : Integrable (fun x ↦ eval x (imP21 c) ^ 2) (stdGaussian (n + n)) :=
    (integrable_eval (imP21 c * imP21 c)).congr (Eventually.of_forall fun x ↦ by simp [sq])
  rw [integral_add hiA hiB]
  have hA : ∫ x, eval x (reP21 c) ^ 2 ∂(stdGaussian (n + n))
      = gaussE (n + n) (reP21 c * reP21 c) := by
    rw [gaussE_apply]
    exact integral_congr_ae (Eventually.of_forall fun x ↦ by simp [sq])
  have hB : ∫ x, eval x (imP21 c) ^ 2 ∂(stdGaussian (n + n))
      = gaussE (n + n) (imP21 c * imP21 c) := by
    rw [gaussE_apply]
    exact integral_congr_ae (Eventually.of_forall fun x ↦ by simp [sq])
  have heq := (circular_reP21_imP21 c).gE_sq_eq (gaussE_isGaussianExpectation (n + n))
  linarith

/-- **Sharp strict `L¹`–`L²` inequality on complex `H_{2,1}(ℂ^n)`**: for every `n : ℕ` and every
`c : Fin n → Fin n → Fin n → ℂ` with `0 < ∫ x, ‖complexWick21 c x‖² ∂(gaussianMeasure (n + n))`,
`∫ x, ‖complexWick21 c x‖ ∂(gaussianMeasure (n + n))`
`< (√π / 2) * √(∫ x, ‖complexWick21 c x‖² ∂(gaussianMeasure (n + n)))`. -/
theorem complex_wick21_l1_lt_sqrt_pi_div_two {n : ℕ} (c : Fin n → Fin n → Fin n → ℂ)
    (hpos : 0 < ∫ x, ‖complexWick21 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) :
    ∫ x, ‖complexWick21 c x‖ ∂(gaussianMeasure (n + n))
      < (√Real.pi / 2) * √(∫ x, ‖complexWick21 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  set σ := √(∫ x, ‖complexWick21 c x‖ ^ 2 ∂(gaussianMeasure (n + n)))
  have hσ_pos : 0 < σ := Real.sqrt_pos.2 hpos
  have hσ2 : σ ^ 2 = 2 * gaussE (n + n) (reP21 c * reP21 c) :=
    (Real.sq_sqrt hpos.le).trans (integral_complexWick21_sq c)
  set A := C (1 / σ) * reP21 c
  set B := C (1 / σ) * imP21 c
  have hA : Chaos3 A := (chaos3_reP21 c).const_mul (1 / σ)
  have hc_base := circular_reP21_imP21 c
  have hcAB : Circular (Jstd n) A B := {
    anti := hc_base.anti
    sq_diag := hc_base.sq_diag
    sq_off := hc_base.sq_off
    da := by dsimp only [A, B]; rw [rotD_C_mul, hc_base.da, mul_neg]
    db := by dsimp only [A, B]; rw [rotD_C_mul, hc_base.db]
  }
  have hAA : gaussE (n + n) (A * A) = 1 / 2 := by
    have hmul : A * A = C (1 / σ ^ 2) * (reP21 c * reP21 c) := by
      dsimp only [A]
      rw [mul_mul_mul_comm, ← C_mul]
      congr 1; congr 1; ring
    rw [hmul, C_mul_apply, hσ2]
    have hre_pos : 0 < gaussE (n + n) (reP21 c * reP21 c) := by nlinarith [sq_pos_of_pos hσ_pos]
    field_simp [hre_pos.ne']
  have hlt := integral_sqrt_radU_lt_sqrt_pi_div_two hA hAA hcAB
  have hscale : ∫ x, ‖complexWick21 c x‖ ∂(gaussianMeasure (n + n))
      = σ * ∫ x, √(eval x (radU A B)) ∂(stdGaussian (n + n)) := by
    rw [gaussianMeasure_eq_stdGaussian, ← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
    dsimp only [A, B]
    rw [complexWick21_eq_re_im, Complex.norm_def, Complex.normSq_mk]
    have hrad : eval x (radU (C (1 / σ) * reP21 c) (C (1 / σ) * imP21 c))
        = (1 / σ) ^ 2 * (eval x (reP21 c) * eval x (reP21 c)
            + eval x (imP21 c) * eval x (imP21 c)) := by
      unfold radU
      simp only [map_add, map_mul, eval_C]
      ring
    rw [hrad, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (one_div_nonneg.2 hσ_pos.le),
      ← mul_assoc, mul_one_div_cancel hσ_pos.ne', one_mul]
  rw [hscale, mul_comm σ]
  exact mul_lt_mul_of_pos_right hlt hσ_pos

/-- **Sharp global `L¹`–`L²` inequality on complex `H_{2,1}(ℂ^n)`**: for every `n : ℕ` and every
`c : Fin n → Fin n → Fin n → ℂ`,
`∫ x, ‖complexWick21 c x‖ ∂(gaussianMeasure (n + n))`
`≤ (√π / 2) * √(∫ x, ‖complexWick21 c x‖² ∂(gaussianMeasure (n + n)))`. -/
theorem complex_wick21_l1_le_sqrt_pi_div_two {n : ℕ} (c : Fin n → Fin n → Fin n → ℂ) :
    ∫ x, ‖complexWick21 c x‖ ∂(gaussianMeasure (n + n))
      ≤ (√Real.pi / 2) * √(∫ x, ‖complexWick21 c x‖ ^ 2 ∂(gaussianMeasure (n + n))) := by
  have hsq_nn : 0 ≤ ∫ x, ‖complexWick21 c x‖ ^ 2 ∂(gaussianMeasure (n + n)) :=
    integral_nonneg fun _ ↦ sq_nonneg _
  rcases hsq_nn.eq_or_lt with h0 | hpos
  · have hre2 := integral_complexWick21_sq c
    rw [← h0] at hre2
    have hre0 : gaussE (n + n) (reP21 c * reP21 c) = 0 := by linarith
    have him0 : gaussE (n + n) (imP21 c * imP21 c) = 0 :=
      ((circular_reP21_imP21 c).gE_sq_eq (gaussE_isGaussianExpectation (n + n))).symm.trans hre0
    have h1 : ∫ x, |eval x (reP21 c)| ∂(stdGaussian (n + n)) = 0 := by
      have hsq := sq_integral_abs_eval_le_gaussE (reP21 c)
      rw [hre0] at hsq
      have hnn : 0 ≤ ∫ x, |eval x (reP21 c)| ∂(stdGaussian (n + n)) :=
        integral_nonneg fun _ ↦ abs_nonneg _
      nlinarith
    have h2 : ∫ x, |eval x (imP21 c)| ∂(stdGaussian (n + n)) = 0 := by
      have hsq := sq_integral_abs_eval_le_gaussE (imP21 c)
      rw [him0] at hsq
      have hnn : 0 ≤ ∫ x, |eval x (imP21 c)| ∂(stdGaussian (n + n)) :=
        integral_nonneg fun _ ↦ abs_nonneg _
      nlinarith
    have hle0 : ∫ x, ‖complexWick21 c x‖ ∂(gaussianMeasure (n + n)) ≤ 0 := by
      rw [gaussianMeasure_eq_stdGaussian]
      have hiN : Integrable (fun x ↦ ‖complexWick21 c x‖) (stdGaussian (n + n)) := by
        refine Integrable.mono'
          ((integrable_eval (reP21 c)).norm.add (integrable_eval (imP21 c)).norm) ?_ ?_
        · have hce : (fun x : Fin (n + n) → ℝ ↦ ‖complexWick21 c x‖)
              = fun x ↦ ‖Complex.ofReal (eval x (reP21 c))
                  + Complex.ofReal (eval x (imP21 c)) * Complex.I‖ := by
            ext x
            rw [complexWick21_eq_re_im]
            congr 1
            apply Complex.ext <;> simp
          rw [hce]
          exact ((Complex.continuous_ofReal.comp (continuous_eval (reP21 c))).add
            ((Complex.continuous_ofReal.comp (continuous_eval (imP21 c))).mul
              continuous_const)).norm.aestronglyMeasurable
        · refine Eventually.of_forall fun x ↦ ?_
          rw [Real.norm_eq_abs, abs_norm, complexWick21_eq_re_im, Complex.norm_def,
            Complex.normSq_mk]
          dsimp only [Pi.add_apply, Real.norm_eq_abs]
          have hsum_nn : 0 ≤ |eval x (reP21 c)| + |eval x (imP21 c)| := by positivity
          rw [← Real.sqrt_sq hsum_nn]
          refine Real.sqrt_le_sqrt ?_
          nlinarith [abs_nonneg (eval x (reP21 c)), abs_nonneg (eval x (imP21 c)),
            sq_abs (eval x (reP21 c)), sq_abs (eval x (imP21 c))]
      have hm := integral_mono hiN
        ((integrable_eval (reP21 c)).norm.add (integrable_eval (imP21 c)).norm) fun x ↦ by
          dsimp only [Pi.add_apply, Real.norm_eq_abs]
          rw [complexWick21_eq_re_im, Complex.norm_def, Complex.normSq_mk]
          have hsum_nn : 0 ≤ |eval x (reP21 c)| + |eval x (imP21 c)| := by positivity
          rw [← Real.sqrt_sq hsum_nn]
          refine Real.sqrt_le_sqrt ?_
          nlinarith [abs_nonneg (eval x (reP21 c)), abs_nonneg (eval x (imP21 c)),
            sq_abs (eval x (reP21 c)), sq_abs (eval x (imP21 c))]
      dsimp only [Pi.add_apply] at hm
      rw [integral_add (integrable_eval (reP21 c)).norm (integrable_eval (imP21 c)).norm] at hm
      simp_rw [Real.norm_eq_abs] at hm
      rw [h1, h2, add_zero] at hm
      exact hm
    have hge0 : 0 ≤ ∫ x, ‖complexWick21 c x‖ ∂(gaussianMeasure (n + n)) :=
      integral_nonneg fun _ ↦ norm_nonneg _
    have heq0 : ∫ x, ‖complexWick21 c x‖ ∂(gaussianMeasure (n + n)) = 0 :=
      le_antisymm hle0 hge0
    rw [heq0, ← h0, Real.sqrt_zero, mul_zero]
  · exact (complex_wick21_l1_lt_sqrt_pi_div_two c hpos).le

end

end Grothe.Chaos.Third.Statement
