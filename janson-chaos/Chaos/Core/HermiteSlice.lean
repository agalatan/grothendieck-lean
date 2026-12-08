import Chaos.GaussianHilbertCompat.HermitePolynomials
import Mathlib.Analysis.Convex.Integral

/-! # Moments of a slice with orthogonal coefficients

The coefficients may depend on the same variables. Orthogonality eliminates
the mixed products after taking the second moment.
-/

open MeasureTheory ProbabilityTheory Chaos.GaussianHilbertCompat

namespace Chaos.Core.Hermite

variable {ι Ω : Type*} [Fintype ι] [MeasurableSpace Ω] {μ : Measure Ω}

/-- The second moment of a linear combination of pairwise orthogonal functions. -/
theorem slice_sq [IsProbabilityMeasure μ] (Q : ι → Ω → ℝ) (hq : ∀ i, MemLp (Q i) 2 μ)
    (ho : ∀ i j, i ≠ j → (∫ y, Q i y * Q j y ∂μ) = 0) (a : ι → ℝ) :
    (∫ y, (∑ i, a i * Q i y) ^ 2 ∂μ) = ∑ i, (∫ y, Q i y ^ 2 ∂μ) * a i ^ 2 := by
  let f (i : ι) (y : Ω) := a i * Q i y
  have hf (i : ι) : MemLp (f i) 2 μ := (hq i).const_mul _
  have hi (i j : ι) : Integrable (fun y ↦ f i y * f j y) μ :=
    (hf i).integrable_mul (hf j)
  have he (i j : ι) : (∫ y, f i y * f j y ∂μ) = (a i * a j) * ∫ y, Q i y * Q j y ∂μ := by
    rw [← integral_const_mul]
    exact integral_congr_ae (ae_of_all _ fun y ↦ mul_mul_mul_comm _ _ _ _)
  change (∫ y, (∑ i, f i y) ^ 2 ∂μ) = _
  simp_rw [sq, Finset.sum_mul, Finset.mul_sum]
  rw [integral_finsetSum _ (fun i _ ↦ integrable_finsetSum _ fun j _ ↦ hi i j)]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [integral_finsetSum _ (fun j _ ↦ hi i j), Finset.sum_eq_single i]
  · rw [he, mul_comm]
  · intro j _ hji
    rw [he, ho i j hji.symm, mul_zero]
  · simp

/-- Cauchy–Schwarz bounds the absolute first moment of an orthogonal slice. -/
theorem slice_le [IsProbabilityMeasure μ] (Q : ι → Ω → ℝ) (hq : ∀ i, MemLp (Q i) 2 μ)
    (ho : ∀ i j, i ≠ j → (∫ y, Q i y * Q j y ∂μ) = 0) (a : ι → ℝ) :
    (∫ y, |∑ i, a i * Q i y| ∂μ) ≤ √(∑ i, (∫ y, Q i y ^ 2 ∂μ) * a i ^ 2) := by
  rw [← slice_sq Q hq ho a]
  apply Real.le_sqrt_of_sq_le
  have hs : MemLp (fun y ↦ ∑ i, a i * Q i y) 2 μ :=
    memLp_finsetSum _ (f := fun i y ↦ a i * Q i y) fun i _ ↦ (hq i).const_mul _
  simpa only [Function.comp_def, sq_abs] using
    (ConvexOn.map_integral_le (μ := μ) (s := Set.univ) (g := fun r : ℝ ↦ r ^ 2)
      (f := fun y ↦ |∑ i, a i * Q i y|)
      (hg := Even.convexOn_pow (𝕜 := ℝ) (n := 2) even_two)
      (hgc := continuousOn_pow 2) (hsc := isClosed_univ) (hfs := by simp)
      (hfi := (hs.integrable (by norm_num)).abs)
      (hgi := by simpa only [Function.comp_def, sq_abs] using hs.integrable_sq))

end Chaos.Core.Hermite
