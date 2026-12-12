-- Grothe/Janson/Stein.lean
import Grothe.Janson.Weighted

/-!
# Gaussian integration by parts for test functions of polynomial growth

Adapted from `janson-chaos/Chaos/Core/Stein.lean` (namespace `Chaos.Core` renamed
`Grothe.Janson`) so that the main proof uses no separate package; the package `janson-chaos/`
stays the reference for the article.
-/

open MeasureTheory MvPolynomial

namespace Grothe.Janson

noncomputable section

/-- A `C¹` test function `g` with derivative `g'` bounded by `M (1 + t^{2k})`. -/
structure PolyBoundC1 (g g' : ℝ → ℝ) (M : ℝ) (k : ℕ) : Prop where
  deriv : ∀ t, HasDerivAt g (g' t) t
  nonneg : 0 ≤ M
  bound : ∀ t, |g t| ≤ M * (1 + t ^ (2 * k))
  bound' : ∀ t, |g' t| ≤ M * (1 + t ^ (2 * k))

section stein_ibp

variable {d : ℕ} {g g' : ℝ → ℝ} {M : ℝ} {k : ℕ} (hg : PolyBoundC1 g g' M k)
include hg

lemma PolyBoundC1.integrable (P F : MvPolynomial (Fin d) ℝ) :
    Integrable (fun x ↦ eval x P * g (eval x F)) (stdGaussian d) := by
  have hgc : Continuous g := continuous_iff_continuousAt.2 fun t ↦ (hg.deriv t).continuousAt
  refine integrable_of_abs_le_eval
    ((continuous_eval P).mul (hgc.comp (continuous_eval F))).aestronglyMeasurable
    (C M * (1 + F ^ (2 * k)) * (1 + P * P)) fun x ↦ ?_
  have hP : |eval x P| ≤ 1 + eval x P * eval x P := by
    rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval x P - 1), sq_nonneg (eval x P + 1)]
  have hgb := hg.bound (eval x F)
  have hM := hg.nonneg
  have hprod : |eval x P * g (eval x F)|
      ≤ (1 + eval x P * eval x P) * (M * (1 + eval x F ^ (2 * k))) := by
    rw [abs_mul]
    exact mul_le_mul hP hgb (abs_nonneg _) (add_nonneg zero_le_one (mul_self_nonneg _))
  simp only [map_mul, map_add, map_one, map_pow, eval_C]
  linarith

lemma PolyBoundC1.integrable' (P F : MvPolynomial (Fin d) ℝ) :
    Integrable (fun x ↦ eval x P * g' (eval x F)) (stdGaussian d) := by
  have hg'_eq : g' = _root_.deriv g := funext fun t ↦ (hg.deriv t).deriv.symm
  have hm : Measurable g' := hg'_eq ▸ measurable_deriv g
  refine integrable_of_abs_le_eval
    ((continuous_eval P).measurable.mul
      (hm.comp (continuous_eval F).measurable)).aestronglyMeasurable
    (C M * (1 + F ^ (2 * k)) * (1 + P * P)) fun x ↦ ?_
  have hP : |eval x P| ≤ 1 + eval x P * eval x P := by
    rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval x P - 1), sq_nonneg (eval x P + 1)]
  have hgb := hg.bound' (eval x F)
  have hM := hg.nonneg
  have hprod : |eval x P * g' (eval x F)|
      ≤ (1 + eval x P * eval x P) * (M * (1 + eval x F ^ (2 * k))) := by
    rw [abs_mul]
    exact mul_le_mul hP hgb (abs_nonneg _) (add_nonneg zero_le_one (mul_self_nonneg _))
  simp only [map_mul, map_add, map_one, map_pow, eval_C]
  linarith

lemma PolyBoundC1.stein_coord (P F : MvPolynomial (Fin d) ℝ) (j : Fin d) :
    ∫ x, eval x (X j * P) * g (eval x F) ∂(stdGaussian d)
      = ∫ x, (eval x (pderiv j P) * g (eval x F)
          + eval x (P * pderiv j F) * g' (eval x F)) ∂(stdGaussian d) := by
  have h1 := hg.integrable (pderiv j P) F
  have h2 := hg.integrable' (P * pderiv j F) F
  have hxP : Integrable (fun x ↦ x j * (eval x P * g (eval x F))) (stdGaussian d) :=
    (hg.integrable (X j * P) F).congr (Filter.Eventually.of_forall fun x ↦ by
      simp only [map_mul, eval_X]; ring)
  have hsc := stein_coordinate j (fun x ↦ eval x P * g (eval x F))
    (fun x ↦ eval x (pderiv j P) * g (eval x F) + eval x (P * pderiv j F) * g' (eval x F))
    (hg.integrable P F) (h1.add h2) hxP fun x ↦ by
      have hp := hasDerivAt_eval_update P x j (x j)
      have hf := hasDerivAt_eval_update F x j (x j)
      rw [Function.update_eq_self] at hp hf
      have hdg : HasDerivAt g (g' (eval x F)) (eval (Function.update x j (x j)) F) := by
        rw [Function.update_eq_self]; exact hg.deriv _
      refine (hp.mul (hdg.comp (x j) hf)).congr_deriv ?_
      dsimp only [Function.comp_apply]
      rw [Function.update_eq_self]
      simp only [map_mul]; ring
  rw [hsc]
  exact integral_congr_ae (Filter.Eventually.of_forall fun x ↦ by
    simp only [map_mul, eval_X]; ring)

/-- Weighted integration by parts for a test of one eigenfunction. -/
theorem PolyBoundC1.weighted_stein {m : ℕ} {w : Fin d → ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : WeightedChaos w m F) :
    ∫ x, (eval x (weightedEnergy w F) * g' (eval x F) -
      (m : ℝ) * eval x F * g (eval x F)) ∂stdGaussian d = 0 := by
  let P (i : Fin d) := C (w i : ℝ) * pderiv i F
  have hn : ∑ i, (X i * P i - pderiv i (P i)) = (m : MvPolynomial (Fin d) ℝ) * F := by
    rw [← hF.eig, weightedNumber]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    dsimp only [P]
    rw [pderiv_C_mul]
    ring
  have he : weightedEnergy w F = ∑ i, P i * pderiv i F := by
    simp only [weightedEnergy, P, mul_assoc]
  have hsum : ∑ i, ∫ x, (eval x (P i * pderiv i F) * g' (eval x F) -
      eval x (X i * P i - pderiv i (P i)) * g (eval x F)) ∂stdGaussian d = 0 := by
    refine Finset.sum_eq_zero fun i _ ↦ ?_
    have hi := hg.stein_coord (P i) F i
    rw [integral_add (hg.integrable _ _) (hg.integrable' _ _)] at hi
    rw [integral_sub (hg.integrable' _ _) (hg.integrable _ _)]
    simp_rw [map_sub, sub_mul]
    rw [integral_sub (hg.integrable _ _) (hg.integrable _ _), hi, add_sub_cancel_left, sub_self]
  rw [← integral_finsetSum Finset.univ (fun i _ ↦
    (hg.integrable' (P i * pderiv i F) F).sub' (hg.integrable (X i * P i - pderiv i (P i)) F))]
    at hsum
  refine Eq.trans (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)) hsum
  have hnum := congrArg (eval x) hn
  rw [map_sum, map_mul, map_natCast] at hnum
  dsimp only
  rw [he, map_sum, ← hnum, Finset.sum_sub_distrib, Finset.sum_mul, Finset.sum_mul]

end stein_ibp

end

end Grothe.Janson
