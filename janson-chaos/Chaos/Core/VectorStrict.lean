import Chaos.Core.Radial

/-!
# Strict comparison of the first and second moments of a vector chaos

The squared norm of a nonzero vector in a common positive chaos has positive
covariance with the squared radius. This excludes equality in Jensen's inequality.

Agent-ID: codex-8dc2 · #1062
-/

open MeasureTheory MvPolynomial

namespace Chaos.Core

lemma integrable_vector_norm {m n : ℕ} (P : Fin m → MvPolynomial (Fin n) ℝ) :
    Integrable (fun y ↦ √(∑ i, (eval y (P i)) ^ 2)) (stdGaussian n) := by
  let S := ∑ i, P i ^ 2
  suffices h : Integrable (fun y ↦ √(eval y S)) (stdGaussian n) by
    simpa only [S, map_sum, map_pow] using h
  apply integrable_of_abs_le_eval (continuous_eval S).sqrt.aestronglyMeasurable (1 + S)
  intro y
  have hs : 0 ≤ eval y S := by
    simp only [S, map_sum, map_pow]
    exact Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
  rw [abs_of_nonneg (Real.sqrt_nonneg _), map_add, map_one, Real.sqrt_le_left (by positivity)]
  nlinarith [sq_nonneg (eval y S)]

/-- Strict Jensen for the norm of any nonzero vector of a common positive chaos order. -/
theorem vector_l1_lt_l2 {m n k : ℕ} (P : Fin m → MvPolynomial (Fin n) ℝ)
    (hp : ∀ i, WienerChaos k (P i)) (hk : 0 < k) (hv : 0 < gaussE n (∑ i, P i ^ 2)) :
    (∫ y, √(∑ i, (eval y (P i)) ^ 2) ∂stdGaussian n) < √(gaussE n (∑ i, P i ^ 2)) := by
  let S := ∑ i, P i ^ 2
  have hs (y : Fin n → ℝ) : eval y S ∈ Set.Ici (0 : ℝ) := by
    simp only [Set.mem_Ici, S, map_sum, map_pow]
    exact Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
  have hi : Integrable (fun y ↦ √(eval y S)) (stdGaussian n) := by
    simpa only [S, map_sum, map_pow] using integrable_vector_norm P
  have hj := Real.strictConcaveOn_sqrt.ae_eq_const_or_lt_map_average
    Real.continuous_sqrt.continuousOn isClosed_Ici (Filter.Eventually.of_forall hs)
    (integrable_eval S) hi
  simp only [average_eq_integral, ← gaussE_apply] at hj
  rcases hj with he | hlt
  · have hr : gaussE n (Radial.radius n * S) = gaussE n (C (gaussE n S) * Radial.radius n) := by
      rw [gaussE_apply, gaussE_apply]
      apply integral_congr_ae
      filter_upwards [he] with y hy
      change eval y S = gaussE n S at hy
      rw [map_mul, map_mul, eval_C, hy, mul_comm]
    have hm : gaussE n (Radial.radius n * S) = (n + 2 * (k : ℝ)) * gaussE n S := by
      simp only [S, Finset.mul_sum, map_sum, sq]
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      have hc := Radial.center (F := P i) (k := (k : ℝ))
        (by rw [(hp i).eig, map_neg, map_natCast, neg_mul])
      rwa [Radial.shifted, sub_mul, map_sub, C_mul_apply, sub_eq_zero] at hc
    have hmean := (Radial.shift_moments n).1
    rw [Radial.shifted, map_sub, (gaussE_isGaussianExpectation n).const] at hmean
    rw [hm, C_mul_apply, sub_eq_zero.mp hmean] at hr
    have hk' : 0 < (k : ℝ) := by exact_mod_cast hk
    change 0 < gaussE n S at hv
    nlinarith only [hr, mul_pos hk' hv]
  · simpa only [S, map_sum, map_pow] using hlt

end Chaos.Core
