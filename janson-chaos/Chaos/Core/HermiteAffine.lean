import Chaos.Core.HermiteOdd

/-!
# An affine zero in one Gaussian coordinate

The coefficients below are the active terms of an orthogonal expansion.
Only a first-order slice can escape the strict estimate. In positive
complementary chaos order this last case is covered by the linear-block theorem.

Agent-ID: codex-8dc2 · #1062
-/

open MeasureTheory ProbabilityTheory Chaos.GaussianHilbertCompat

namespace Chaos.Core.Hermite

variable {ι Ω : Type*} [Fintype ι] [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ]

/-- At a zero of a slice, every active Hermite polynomial vanishes individually. -/
theorem affine_orders (n : ι → ℕ) (Q : ι → Ω → ℝ) (hq : ∀ i, MemLp (Q i) 2 μ)
    (ho : ∀ i j, i ≠ j → (∫ y, Q i y * Q j y ∂μ) = 0)
    (hp : ∀ i, 0 < ∫ y, Q i y ^ 2 ∂μ)
    (a : ℝ) (ha : ∀ᵐ y ∂μ, ∑ i, hermiteEval (n i) a * Q i y = 0) :
    (∀ i, Odd (n i)) ∨ (∀ i, 2 ≤ n i) := by
  have he := slice_sq Q hq ho (fun i ↦ hermiteEval (n i) a)
  have hz : (∫ y, (∑ i, hermiteEval (n i) a * Q i y) ^ 2 ∂μ) = 0 := by
    refine integral_eq_zero_of_ae ?_
    filter_upwards [ha] with y hy
    simp [hy]
  have h (i : ι) : hermiteEval (n i) a = 0 := by
    have hs := (Finset.sum_eq_zero_iff_of_nonneg
      (fun j _ ↦ mul_nonneg (hp j).le (sq_nonneg _))).mp (he.symm.trans hz) i (Finset.mem_univ _)
    exact sq_eq_zero_iff.mp ((mul_eq_zero.mp hs).resolve_left (hp i).ne')
  by_cases ha0 : a = 0
  · subst a
    exact Or.inl fun i ↦ (Nat.even_or_odd (n i)).resolve_left fun hev ↦
      even_origin_ne _ hev (h i)
  right
  intro i
  have hh := h i
  by_contra! hlt
  interval_cases n i <;> simp [hermiteEval, ha0] at hh

/-- Strict comparison at an affine zero whenever some active order differs from one. -/
theorem affine_sq_lt (n : ι → ℕ) (Q : ι → Ω → ℝ) (hq : ∀ i, MemLp (Q i) 2 μ)
    (ho : ∀ i j, i ≠ j → (∫ y, Q i y * Q j y ∂μ) = 0)
    (hp : ∀ i, 0 < ∫ y, Q i y ^ 2 ∂μ)
    (a : ℝ) (ha : ∀ᵐ y ∂μ, ∑ i, hermiteEval (n i) a * Q i y = 0)
    (hn : ∃ i, n i ≠ 1) :
    (∫ x, ∫ y, |∑ i, hermiteEval (n i) x * Q i y| ∂μ ∂gaussianReal 0 1) ^ 2 <
      2 / Real.pi * ∫ x, ∫ y, (∑ i, hermiteEval (n i) x * Q i y) ^ 2 ∂μ ∂gaussianReal 0 1 := by
  have he (i : ι) : 0 < (∫ y, Q i y ^ 2 ∂μ) * ((n i).factorial : ℝ) :=
    mul_pos (hp i) (by positivity)
  obtain ⟨j, hj⟩ := hn
  rcases affine_orders n Q hq ho hp a ha with h | h
  · refine (odd_directional_sq_le n h Q hq ho).trans_lt ?_
    rw [expansion_sq n Q hq ho]
    apply mul_lt_mul_of_pos_left _ (by positivity)
    apply Finset.sum_lt_sum
    · intro i _
      exact mul_le_of_le_one_left (he i).le (by split <;> norm_num)
    · exact ⟨j, Finset.mem_univ _, mul_lt_of_lt_one_left (he j) (by rw [ite_eq_right hj]; norm_num)⟩
  · refine (directional_sq_le n h Q hq ho).trans_lt ?_
    apply mul_lt_mul_of_pos_right (directional_constant_lt.1.trans directional_constant_lt.2)
    rw [expansion_sq n Q hq ho]
    exact Finset.sum_pos (fun i _ ↦ he i) ⟨j, Finset.mem_univ _⟩

end Chaos.Core.Hermite
