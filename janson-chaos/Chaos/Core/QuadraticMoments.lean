import Chaos.Core.SteinMoments
import Chaos.Core.FourthMoment
import Chaos.Core.ComplexTransfer

/-!
# Sharp quadratic fourth-moment bounds

The centered squared gradient of a second-chaos polynomial is again in the
second chaos. Its variance is exactly two thirds of the fourth cumulant.
Cauchy–Schwarz on the squared linear derivatives then gives the sharp fourth
moment constant 15 without choosing an eigenbasis for the quadratic form.

Agent-ID: codex-8dc2 · #1062
-/

open MvPolynomial

namespace Chaos.Core

variable {n d : ℕ} {F P Q : MvPolynomial (Fin n) ℝ}

private lemma linear_square (hP : WienerChaos 1 P) :
    WienerChaos 2 (P ^ 2 - C (gaussE n (P ^ 2))) := by
  obtain ⟨Z, hz, he⟩ := hP.centered_square_decomposition
  simp only [Finset.range_one, Finset.sum_singleton] at he
  rw [he]
  exact hz 0 (by simp)

private lemma quadratic_pair (hF : WienerChaos d F) (hQ : WienerChaos 2 Q) :
    gaussE n (Q * gam F F) = ((d : ℝ) - 1) * gaussE n (Q * F ^ 2) := by
  have h := hF.gamma_moment_weighted Q 0
  have he : F ^ (0 + 2) * ouL Q = -(2 * (Q * F ^ 2)) := by
    rw [hQ.eig]
    norm_num
    ring
  rw [he, map_neg, ofNat_mul_apply] at h
  norm_num only [pow_zero, one_mul] at h
  linarith only [h]

private lemma linear_fourth (hP : WienerChaos 1 P) :
    gaussE n (P ^ 4) = 3 * gaussE n (P ^ 2) ^ 2 := by
  have hm : gaussE n (gam P P) = gaussE n (P ^ 2) := by simpa using hP.gamma_moment 0
  have h := quadratic_pair hP (linear_square hP)
  rw [sub_mul, map_sub, C_mul_apply, hm] at h
  have h₂ := hP.gamma_moment 2
  norm_num only [sub_self, zero_mul] at h h₂
  linarith only [h, h₂]

private lemma linear_cross (hP : WienerChaos 1 P) (hQ : WienerChaos 1 Q) :
    gaussE n (P ^ 2 * Q ^ 2) ≤ 3 * (gaussE n (P ^ 2) * gaussE n (Q ^ 2)) := by
  have hb {R : MvPolynomial (Fin n) ℝ} (hR : WienerChaos 1 R) :
      gaussE n ((R ^ 2) ^ 2) ≤ (√3 * gaussE n (R ^ 2)) ^ 2 := by
    rw [← pow_mul, mul_pow, Real.sq_sqrt (by norm_num)]
    exact (linear_fourth hR).le
  have h := (le_abs_self _).trans (gE_mul_le_of_sq_le (P ^ 2) (Q ^ 2)
    (mul_nonneg (Real.sqrt_nonneg _) (gaussE_sq_nonneg P))
    (mul_nonneg (Real.sqrt_nonneg _) (gaussE_sq_nonneg Q)) (hb hP) (hb hQ))
  rwa [mul_mul_mul_comm, ← sq, Real.sq_sqrt (by norm_num)] at h

private lemma quadratic_mean (hF : WienerChaos 2 F) :
    gaussE n (gam F F) = 2 * gaussE n (F ^ 2) := by
  simpa using hF.gamma_moment 0

/-- The fluctuation of the squared gradient has the same order as the quadratic chaos. -/
theorem WienerChaos.quadratic_centered_gamma (hF : WienerChaos 2 F) :
    WienerChaos 2 (gam F F - C (2 * gaussE n (F ^ 2))) := by
  rw [← quadratic_mean hF]
  have h := WienerChaos.finset_sum Finset.univ
    (P := fun i ↦ (MvPolynomial.pderiv i F) ^ 2 - C (gaussE n ((MvPolynomial.pderiv i F) ^ 2)))
    (fun i _ ↦ linear_square (hF.pderiv i))
  simpa only [Finset.sum_sub_distrib, gam, map_sum, sq] using h

/-- At order two the squared-gradient variance bound is an equality at every scale. -/
theorem WienerChaos.quadratic_gamma_variance (hF : WienerChaos 2 F) :
    gaussE n ((gam F F - C (2 * gaussE n (F ^ 2))) ^ 2) =
      2 / 3 * (gaussE n (F ^ 4) - 3 * gaussE n (F ^ 2) ^ 2) := by
  let W := gam F F - C (2 * gaussE n (F ^ 2))
  have hz : gaussE n W = 0 := by
    unfold W
    rw [map_sub, (gaussE_isGaussianExpectation n).const, quadratic_mean hF, sub_self]
  have hw : W ^ 2 = W * gam F F - C (2 * gaussE n (F ^ 2)) * W := by unfold W; ring
  change gaussE n (W ^ 2) = _
  rw [hw, map_sub, C_mul_apply, hz, mul_zero, sub_zero]
  unfold W
  rw [quadratic_pair hF hF.quadratic_centered_gamma, sub_mul (gam F F), map_sub,
    C_mul_apply, mul_comm (gam F F)]
  have h := hF.gamma_moment 2
  norm_num only at h ⊢
  linarith only [h]

/-- Sharp upper bound on the fourth moment of a real second-chaos polynomial. -/
theorem WienerChaos.quadratic_fourth_le (hF : WienerChaos 2 F) :
    gaussE n (F ^ 4) ≤ 15 * gaussE n (F ^ 2) ^ 2 := by
  have hgg : gaussE n (gam F F ^ 2) ≤ 3 * gaussE n (gam F F) ^ 2 := by
    rw [sq (gam F F), sq (gaussE n _),
      show gam F F = ∑ i, (MvPolynomial.pderiv i F) ^ 2 by simp only [gam, sq]]
    simp only [Finset.sum_mul, Finset.mul_sum, map_sum]
    exact Finset.sum_le_sum fun i _ ↦ Finset.sum_le_sum fun j _ ↦
      linear_cross (hF.pderiv j) (hF.pderiv i)
  rw [quadratic_mean hF] at hgg
  have h := hF.quadratic_gamma_variance
  rw [sub_sq, mul_comm (2 * gam F F) (C _), ← map_pow C, map_add, map_sub,
    C_mul_apply, ofNat_mul_apply, (gaussE_isGaussianExpectation n).const, quadratic_mean hF] at h
  linarith only [h, hgg]

end Chaos.Core
