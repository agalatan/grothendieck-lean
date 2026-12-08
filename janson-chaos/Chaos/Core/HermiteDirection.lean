import Chaos.Core.HermiteNorm
import Chaos.Core.HermiteSlice

/-!
# A Gaussian direction with no constant or linear Hermite component

The coefficient functions may live on any probability space. Only pairwise
orthogonality in that space enters the estimate. In particular different
orders of the remaining Wiener chaos can use the same coordinates.

Agent-ID: codex-8dc2 · #1062
-/

open MeasureTheory ProbabilityTheory Chaos.GaussianHilbertCompat

namespace Chaos.Core.Hermite

variable {ι Ω : Type*} [Fintype ι] [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ]

private lemma square_from_two {r : ℝ} (hr : r ^ 2 = 9/14) {n : ℕ} (hn : 2 ≤ n) :
    square r n ≤ 187 / 392 * (n.factorial : ℝ) := by
  apply square_bound hr hn
  rw [square_succ r 0, square_one, square_zero, hr]
  norm_num [Nat.factorial]

/-- A bound for the full expansion, retaining the order of every coefficient. -/
theorem directional_tilt (n : ι → ℕ) (Q : ι → Ω → ℝ) (hq : ∀ i, MemLp (Q i) 2 μ)
    (ho : ∀ i j, i ≠ j → (∫ y, Q i y * Q j y ∂μ) = 0) :
    (∫ x, ∫ y, |∑ i, hermiteEval (n i) x * Q i y| ∂μ ∂gaussianReal 0 1) ^ 2 ≤
      9 / (2 * √14) * ∑ i, (∫ y, Q i y ^ 2 ∂μ) * square (√(9/14)) (n i) := by
  let r := √(9/14 : ℝ)
  let w (i : ι) := ∫ y, Q i y ^ 2 ∂μ
  let f (x : ℝ) := √(∑ i, w i * hermiteEval (n i) x ^ 2)
  have hw (i : ι) : 0 ≤ w i := integral_nonneg fun _ ↦ sq_nonneg _
  have he (x : ℝ) : f x ^ 2 = ∑ i, w i * hermiteEval (n i) x ^ 2 :=
    Real.sq_sqrt (Finset.sum_nonneg fun i _ ↦ mul_nonneg (hw i) (sq_nonneg _))
  have hi (a : ℝ) : Integrable (fun x ↦ f (a*x) ^ 2) (gaussianReal 0 1) := by
    simp_rw [he]
    exact integrable_finsetSum _ fun i _ ↦ (integrable_square a (n i)).const_mul _
  have hf : Integrable f (gaussianReal 0 1) := by
    have hc : Continuous f := by unfold f hermiteEval; fun_prop
    have h2 : MemLp f 2 (gaussianReal 0 1) :=
      (memLp_two_iff_integrable_sq hc.aestronglyMeasurable).mpr (by simpa only [one_mul] using hi 1)
    exact h2.integrable (by norm_num)
  have h := tilt_function r (Real.sq_sqrt (by norm_num)) (by unfold r; positivity)
    f (fun _ ↦ Real.sqrt_nonneg _) (hi r)
  simp_rw [he] at h
  rw [integral_finsetSum _ (fun i _ ↦ (integrable_square r (n i)).const_mul (w i))] at h
  simp_rw [integral_const_mul] at h
  refine le_trans (pow_le_pow_left₀ ?_ ?_ 2) h
  · exact integral_nonneg fun _ ↦ integral_nonneg fun _ ↦ abs_nonneg _
  · exact integral_mono_of_nonneg
      (ae_of_all _ fun _ ↦ integral_nonneg fun _ ↦ abs_nonneg _) hf
      (ae_of_all _ fun x ↦ slice_le Q hq ho (fun i ↦ hermiteEval (n i) x))

/-- Parseval for a Hermite expansion with orthogonal coefficient functions. -/
theorem expansion_sq (n : ι → ℕ) (Q : ι → Ω → ℝ) (hq : ∀ i, MemLp (Q i) 2 μ)
    (ho : ∀ i j, i ≠ j → (∫ y, Q i y * Q j y ∂μ) = 0) :
    (∫ x, ∫ y, (∑ i, hermiteEval (n i) x * Q i y) ^ 2 ∂μ ∂gaussianReal 0 1) =
      ∑ i, (∫ y, Q i y ^ 2 ∂μ) * ((n i).factorial : ℝ) := by
  simp_rw [slice_sq Q hq ho]
  have hi (i : ι) : Integrable (fun x ↦ hermiteEval (n i) x ^ 2) (gaussianReal 0 1) := by
    simpa only [one_mul] using integrable_square 1 (n i)
  rw [integral_finsetSum _ (fun i _ ↦ (hi i).const_mul _)]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [integral_const_mul]
  congr 1
  simpa only [sq, ite_true] using hermiteEval_inner_gaussianReal (n i) (n i)

/-- Uniform squared norm bound if every term has at least two slots in one direction. -/
theorem directional_sq_le (n : ι → ℕ) (hn : ∀ i, 2 ≤ n i)
    (Q : ι → Ω → ℝ) (hq : ∀ i, MemLp (Q i) 2 μ)
    (ho : ∀ i j, i ≠ j → (∫ y, Q i y * Q j y ∂μ) = 0) :
    (∫ x, ∫ y, |∑ i, hermiteEval (n i) x * Q i y| ∂μ ∂gaussianReal 0 1) ^ 2 ≤
      1683 / (784 * √14) *
        ∫ x, ∫ y, (∑ i, hermiteEval (n i) x * Q i y) ^ 2 ∂μ ∂gaussianReal 0 1 := by
  refine (directional_tilt n Q hq ho).trans ?_
  rw [expansion_sq n Q hq ho, Finset.mul_sum, Finset.mul_sum]
  refine Finset.sum_le_sum fun i _ ↦ ?_
  have hw : 0 ≤ ∫ y, Q i y ^ 2 ∂μ := integral_nonneg fun _ ↦ sq_nonneg _
  refine (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left
    (square_from_two (Real.sq_sqrt (by norm_num)) (hn i)) hw) (by positivity)).trans_eq ?_
  ring

/-- The directional constant improves the squared bound at tilt one half. -/
theorem directional_constant_lt : 1683 / (784 * √14) < 1 / √3 ∧
    1 / √3 < 2 / Real.pi := by
  constructor
  · rw [div_lt_div_iff₀ (by positivity) (by positivity)]
    apply lt_of_pow_lt_pow_left₀ 2 (by positivity)
    rw [one_mul, mul_pow, mul_pow, Real.sq_sqrt (by norm_num), Real.sq_sqrt (by norm_num)]
    norm_num
  · rw [div_lt_div_iff₀ (by positivity) (by positivity)]
    have h : (1.7 : ℝ) < √3 := (Real.lt_sqrt (by norm_num)).mpr (by norm_num)
    linarith only [Real.pi_lt_d4, h]

end Chaos.Core.Hermite
