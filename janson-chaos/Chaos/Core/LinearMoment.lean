import Chaos.NearGauss.AbsoluteMoment
import Chaos.Core.ComplexTransfer

/-!
# Gaussian linear forms

The order-one absolute-moment estimate is exact because its error term vanishes.
Agent-ID: codex-8dc2 · #1062
-/

open MeasureTheory MvPolynomial

namespace Chaos.Core

/-- The first absolute moment and second moment, including the zero linear form. -/
lemma linear_form_moments {m : ℕ} (a : Fin m → ℝ) :
    (∫ x, |∑ i, x i * a i| ∂stdGaussian m) = √(2 / Real.pi) * √(∑ i, a i ^ 2) ∧
    (∫ x, (∑ i, x i * a i) ^ 2 ∂stdGaussian m) = ∑ i, a i ^ 2 := by
  rcases (Finset.sum_nonneg fun i _ ↦ sq_nonneg (a i) :
      0 ≤ ∑ i, a i ^ 2).eq_or_lt with h | h
  · have ha (i : Fin m) : a i = 0 := sq_eq_zero_iff.mp
      ((Finset.sum_eq_zero_iff_of_nonneg fun j _ ↦ sq_nonneg (a j)).mp h.symm i
        (Finset.mem_univ i))
    simp [ha]
  let F : MvPolynomial (Fin m) ℝ := ∑ i, X i * C (a i)
  have he (x : Fin m → ℝ) : eval x F = ∑ i, x i * a i := by simp [F]
  have hF : WienerChaos 1 F := by
    unfold F
    refine WienerChaos.finset_sum _ fun i _ ↦ ?_
    rw [mul_comm]
    apply WienerChaos.const_mul
    refine ⟨by simp, ?_⟩
    rw [ouL_apply, Finset.sum_eq_single i]
    · simp
    · intro j _ hj
      simp [pderiv_X, Ne.symm hj]
    · simp
  have hp (j : Fin m) : pderiv j F = C (a j) := by
    unfold F
    rw [map_sum, Finset.sum_eq_single j]
    · simp
    · intro i _ hi
      simp [pderiv_X, hi]
    · simp
  have hg : gam F F = C (∑ i, a i ^ 2) := by simp only [gam, hp, map_sum, sq, map_mul]
  have hv := (gaussE_isGaussianExpectation m).ibp_ouL F F
  rw [hF.eig, Nat.cast_one, one_mul, mul_neg, map_neg, neg_inj, ← sq, hg,
    (gaussE_isGaussianExpectation m).const] at hv
  have hm := hF.abs_moment_ratio_le (by decide) (hv.symm ▸ h)
  simp only [he, hv, Nat.cast_one, sub_self, zero_div, zero_mul, Real.sqrt_zero,
    abs_nonpos_iff, sub_eq_zero] at hm
  refine ⟨(div_eq_iff (Real.sqrt_pos.mpr h).ne').mp hm, ?_⟩
  simpa only [gaussE_apply, map_pow, he] using hv

end Chaos.Core
