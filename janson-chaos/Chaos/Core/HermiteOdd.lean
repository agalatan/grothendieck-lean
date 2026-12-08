import Chaos.Core.HermiteDirection
import Chaos.Core.HermiteWeight
import Chaos.Core.HermiteOddOrigin
import Chaos.Core.HermiteOddMoment

/-! # The absolute-moment loss when a Gaussian direction has only odd orders

Weighted Cauchy–Schwarz costs one sixth of the energy above the first order.
The recurrence uses boundary values of even Hermite polynomials at zero.

Agent-ID: codex-8dc2 · #1062
-/

open MeasureTheory ProbabilityTheory Chaos.GaussianHilbertCompat

namespace Chaos.Core.Hermite

/-- All odd orders above one lose at least one sixth after normalization. -/
theorem oddMoment_le (n : ℕ) (hn : Odd n) :
    oddMoment n ≤ √(2 / Real.pi) * ((if n = 1 then 1 else 5/6) * (n.factorial : ℝ)) := by
  obtain ⟨k, rfl⟩ := hn
  induction k with
  | zero => norm_num [oddMoment_one]
  | succ k ih =>
    let j := 2*k+1
    have hj : Odd j := ⟨k, rfl⟩
    have he : Even (j+1) := ⟨k+1, by unfold j; omega⟩
    have ho := even_origin_sq_le (j+1) he (by omega)
    rw [show 2*k.succ+1 = j+2 by unfold j; omega, oddMoment_step j hj,
      ite_eq_right (by omega), Nat.factorial_succ, Nat.cast_mul]
    change oddMoment j ≤ √(2 / Real.pi) *
      ((if j = 1 then 1 else 5/6) * (j.factorial : ℝ)) at ih
    refine (add_le_add (mul_le_mul_of_nonneg_left ih (sq_nonneg _))
      (mul_le_mul_of_nonneg_left ho (Real.sqrt_nonneg _))).trans ?_
    by_cases h : j = 1
    · rw [ite_eq_left h, h]
      norm_num [Nat.factorial]
      linarith
    rw [ite_eq_right h, Nat.factorial_succ j]
    push_cast
    have hx : 0 ≤ √(2 / Real.pi) * ((j:ℝ)+1) * (j.factorial : ℝ) := by positivity
    linarith only [hx]

variable {ι Ω : Type*} [Fintype ι] [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ]

/-- The order-resolved odd bound for arbitrary orthogonal coefficient functions. -/
theorem odd_directional_sq_le (n : ι → ℕ) (hn : ∀ i, Odd (n i))
    (Q : ι → Ω → ℝ) (hq : ∀ i, MemLp (Q i) 2 μ)
    (ho : ∀ i j, i ≠ j → (∫ y, Q i y * Q j y ∂μ) = 0) :
    (∫ x, ∫ y, |∑ i, hermiteEval (n i) x * Q i y| ∂μ ∂gaussianReal 0 1) ^ 2 ≤
      2 / Real.pi * ∑ i, (if n i = 1 then 1 else 5/6) *
        ((∫ y, Q i y ^ 2 ∂μ) * ((n i).factorial : ℝ)) := by
  refine (abs_weight n Q hq ho (fun i ↦ odd_origin_eq _ (hn i))
    (fun i ↦ integrable_oddMoment _ (hn i)) abs_normal).trans ?_
  rw [Finset.mul_sum, Finset.mul_sum]
  refine Finset.sum_le_sum fun i _ ↦ ?_
  have hw : 0 ≤ ∫ y, Q i y ^ 2 ∂μ := integral_nonneg fun _ ↦ sq_nonneg _
  refine (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left
    (oddMoment_le _ (hn i)) hw) (Real.sqrt_nonneg _)).trans_eq ?_
  rw [mul_left_comm _ (√(2 / Real.pi)) _, ← mul_assoc, ← sq, Real.sq_sqrt (by positivity)]
  ring

end Chaos.Core.Hermite
