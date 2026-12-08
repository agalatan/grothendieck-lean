import Chaos.Core.HermiteSlice

/-! # Cauchy–Schwarz with the absolute Gaussian coordinate as weight

A conditional second-moment identity reduces the estimate to a finite sum of
one-dimensional integrals. The point at zero is handled directly.

Agent-ID: codex-8dc2 · #1062
-/

open MeasureTheory ProbabilityTheory Chaos.GaussianHilbertCompat

namespace Chaos.Core.Hermite

variable {ι Ω : Type*} [Fintype ι] [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ]

/-- Weighted comparison for orthogonal coefficients, with no regularity needed at zero. -/
theorem abs_weight (n : ι → ℕ) (Q : ι → Ω → ℝ) (hq : ∀ i, MemLp (Q i) 2 μ)
    (ho : ∀ i j, i ≠ j → (∫ y, Q i y * Q j y ∂μ) = 0)
    (hz : ∀ i, hermiteEval (n i) 0 = 0)
    (hi : ∀ i, Integrable (fun x : ℝ ↦ hermiteEval (n i) x ^ 2 / |x|) (gaussianReal 0 1))
    (hc : (∫ x : ℝ, |x| ∂gaussianReal 0 1) = √(2 / Real.pi)) :
    (∫ x, ∫ y, |∑ i, hermiteEval (n i) x * Q i y| ∂μ ∂gaussianReal 0 1) ^ 2 ≤
      √(2 / Real.pi) * ∑ i, (∫ y, Q i y ^ 2 ∂μ) *
        ∫ x : ℝ, hermiteEval (n i) x ^ 2 / |x| ∂gaussianReal 0 1 := by
  let c := √(2 / Real.pi)
  let f (x : ℝ) := ∫ y, |∑ i, hermiteEval (n i) x * Q i y| ∂μ
  let m := ∫ x, f x ∂gaussianReal 0 1
  let w (i : ι) := ∫ y, Q i y ^ 2 ∂μ
  let V (x : ℝ) := ∑ i, w i * hermiteEval (n i) x ^ 2
  have hc' : 0 < c := by unfold c; positivity
  have hf (x : ℝ) : 0 ≤ f x := integral_nonneg fun _ ↦ abs_nonneg _
  have hm : 0 ≤ m := integral_nonneg hf
  have hw (i : ι) : 0 ≤ w i := integral_nonneg fun _ ↦ sq_nonneg _
  have hv (x : ℝ) : 0 ≤ V x := Finset.sum_nonneg fun i _ ↦ mul_nonneg (hw i) (sq_nonneg _)
  have ix := Integrable.of_integral_ne_zero (hc.trans_ne hc'.ne')
  have iv : Integrable (fun x ↦ V x / |x|) (gaussianReal 0 1) := by
    simp only [V, Finset.sum_div, mul_div_assoc]
    exact integrable_finsetSum _ fun i _ ↦ (hi i).const_mul _
  have h : (∫ x, 2 * (c*m) * f x ∂gaussianReal 0 1) ≤
      ∫ x, m ^ 2 * |x| + c ^ 2 * (V x / |x|) ∂gaussianReal 0 1 := by
    refine integral_mono_of_nonneg (ae_of_all _ fun x ↦ mul_nonneg (by positivity) (hf x))
      ((ix.const_mul _).add (iv.const_mul _)) (ae_of_all _ fun x ↦ ?_)
    by_cases hx : x = 0
    · simp [hx, f, hz]
    have hfx : f x ≤ √(V x) := slice_le Q hq ho (fun i ↦ hermiteEval (n i) x)
    refine (mul_le_mul_of_nonneg_left hfx (by positivity)).trans ?_
    apply le_of_mul_le_mul_right _ (abs_pos.mpr hx)
    rw [add_mul, mul_assoc (c ^ 2), div_mul_cancel₀ _ (abs_ne_zero.mpr hx)]
    have hs := sq_nonneg (m * |x| - c * √(V x))
    rw [sub_sq, mul_pow, mul_pow, Real.sq_sqrt (hv x)] at hs
    linarith only [hs]
  rw [integral_const_mul, integral_add (ix.const_mul _) (iv.const_mul _),
    integral_const_mul, hc, integral_const_mul] at h
  simp only [V, Finset.sum_div, mul_div_assoc] at h
  rw [integral_finsetSum _ (fun i _ ↦ (hi i).const_mul (w i))] at h
  simp_rw [integral_const_mul] at h
  apply le_of_mul_le_mul_left _ hc'
  dsimp only [c, m, w, f] at *
  linarith only [h]

end Chaos.Core.Hermite
