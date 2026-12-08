import Chaos.NearGauss.Signed

/-!
# A quantitative lower bound for the positive part of the Stein identity

Use the tangent to the rational curvature bound as a function of the square.
The only extra moment required is the second moment under the squared-gradient
fluctuation tilt.
-/

open MeasureTheory MvPolynomial Chaos.NearGauss

namespace Chaos.Core

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

private lemma tangent {a : ℝ} (ha : 0 ≤ a) (x : ℝ) :
    6 * cGauss / (a ^ 2 + 10 * a + 15) +
      (6 * cGauss * (2 * a + 10) / (a ^ 2 + 10 * a + 15) ^ 2) * (a - x ^ 2) ≤
        -steinG'' x := by
  refine le_trans ?_ (steinG_curvature_lower x).le
  have hc := cGauss_pos
  field_simp
  nlinarith only [show 0 ≤ (x ^ 2 - a) ^ 2 *
    ((2 * a + 10) * x ^ 2 + a ^ 2 + 20 * a + 85) by positivity]

/-- At unit variance, a bound `a` on the second moment under the `W²` tilt gives
a quantitative deficit, retaining the signed remainder in every order. -/
theorem WienerChaos.abs_moment_deficit_lower (hF : WienerChaos d F)
    (hv : gaussE n (F ^ 2) = 1) {a : ℝ} (ha : 0 ≤ a)
    (hm : gaussE n (F ^ 2 * gammaFluctuation d F ^ 2) ≤
      a * gaussE n (gammaFluctuation d F ^ 2)) :
    6 * cGauss / (a ^ 2 + 10 * a + 15) * gaussE n (gammaFluctuation d F ^ 2) +
      steinRemainder d F ≤ 3 * (d : ℝ) ^ 2 * (cGauss - ∫ x, |eval x F| ∂stdGaussian n) := by
  rw [hF.abs_moment_deficit hv]
  apply add_le_add_left
  let W := gammaFluctuation d F
  let b := 6 * cGauss / (a ^ 2 + 10 * a + 15)
  let e := 6 * cGauss * (2 * a + 10) / (a ^ 2 + 10 * a + 15) ^ 2
  have he : 0 ≤ e := by have := cGauss_pos; unfold e; positivity
  let P := C b * W ^ 2 + C e * (C a * W ^ 2 - F ^ 2 * W ^ 2)
  calc
    _ ≤ gaussE n P := by
      unfold P
      rw [map_add, C_mul_apply, C_mul_apply, map_sub, C_mul_apply]
      exact le_add_of_nonneg_right (mul_nonneg he (sub_nonneg.mpr hm))
    _ ≤ _ := by
      rw [gaussE_apply]
      apply integral_mono (integrable_eval P) (stein_weighted_integrable F W)
      intro x
      simp only [P, map_add, map_sub, map_mul, map_pow, eval_C]
      refine le_trans (le_of_eq ?_) (mul_le_mul_of_nonneg_left (tangent ha (eval x F))
        (sq_nonneg (eval x W)))
      unfold b e
      ring

/-- A dimension-free linear stability estimate for unit quadratic chaos. -/
theorem WienerChaos.quadratic_abs_moment_gap (hF : WienerChaos 2 F)
    (hv : gaussE n (F ^ 2) = 1) :
    cGauss / 1170 * (gaussE n (F ^ 4) - 3) ≤ cGauss - ∫ x, |eval x F| ∂stdGaussian n := by
  let W := gammaFluctuation 2 F
  have hw := hF.quadratic_fluctuation hv
  have hm : gaussE n (F ^ 2 * W ^ 2) ≤ 15 * gaussE n (W ^ 2) := by
    have h := (le_abs_self _).trans (gE_mul_le_of_sq_le (F ^ 2) (W ^ 2)
      (Real.sqrt_nonneg 15) (mul_nonneg (Real.sqrt_nonneg 15) (gaussE_sq_nonneg W))
      (by rw [← pow_mul, Real.sq_sqrt (by norm_num)]; simpa [hv] using hF.quadratic_fourth_le)
      (by rw [← pow_mul, mul_pow, Real.sq_sqrt (by norm_num)]; exact hw.quadratic_fourth_le))
    rwa [← mul_assoc, ← sq, Real.sq_sqrt (by norm_num)] at h
  have hg := hF.abs_moment_deficit_lower hv (by norm_num : (0 : ℝ) ≤ 15) hm
  have he := hF.quadratic_gamma_variance
  rw [hv, mul_one, one_pow, mul_one] at he
  rw [hF.quadratic_remainder hv, add_zero, gammaFluctuation, Nat.cast_ofNat, he] at hg
  linarith only [hg]

private lemma abs_steinG_le (x : ℝ) : |steinG x| ≤ |x| := by
  have hm : Antitone steinPhi := antitone_of_deriv_nonpos
    (fun y ↦ (hasDerivAt_steinPhi y).differentiableAt) fun y ↦ by
      rw [(hasDerivAt_steinPhi y).deriv]
      exact steinPhi'_nonpos y
  have hn : steinG x ≤ 0 := by
    rcases le_total x 0 with hx | hx
    · exact mul_nonpos_of_nonpos_of_nonneg hx (steinPhi_zero ▸ hm hx)
    · exact mul_nonpos_of_nonneg_of_nonpos hx (steinPhi_zero ▸ hm hx)
  rw [abs_of_nonpos hn]
  have h := (abs_le.mp (abs_steinPhi'_le x)).1
  unfold steinG
  unfold steinPhi' at h
  linarith only [h]

private lemma remainder_gt (hv : gaussE n (F ^ 2) = 1)
    (R : MvPolynomial (Fin n) ℝ) {t : ℝ} (ht : 0 ≤ t) (hR : gaussE n (R ^ 2) < t ^ 2) :
    -t < ∫ x, eval x R * steinG (eval x F) ∂stdGaussian n := by
  have hi := (steinG_test.integrable R F).const_mul (2 * t)
  have h := integral_mono ((integrable_eval (R ^ 2)).neg.sub
    ((integrable_eval (F ^ 2)).const_mul (t ^ 2))) hi (fun x ↦ by
      simp only [Pi.neg_apply, Pi.sub_apply, map_pow]
      nlinarith only [sq_nonneg (eval x R + t * steinG (eval x F)),
        mul_le_mul_of_nonneg_left (sq_le_sq.mpr (abs_steinG_le (eval x F))) (sq_nonneg t)])
  simp only [Pi.sub_apply] at h
  rw [integral_sub (integrable_eval (R ^ 2)).neg ((integrable_eval (F ^ 2)).const_mul _)] at h
  simp only [Pi.neg_apply] at h
  rw [integral_neg, integral_const_mul, integral_const_mul, ← gaussE_apply, ← gaussE_apply, hv] at h
  apply lt_of_mul_lt_mul_left _ (show 0 ≤ 2 * t by positivity)
  linarith only [h, hR]

/-- An entirely polynomial sufficient condition in every order. The residual
may have either sign in its pairing with the Stein solution. -/
theorem WienerChaos.l1_lt_of_polynomial_moments (hF : WienerChaos d F)
    (hv : gaussE n (F ^ 2) = 1) {a : ℝ} (ha : 0 ≤ a)
    (hm : gaussE n (F ^ 2 * gammaFluctuation d F ^ 2) ≤
      a * gaussE n (gammaFluctuation d F ^ 2))
    (hr : gaussE n ((ouL (gammaFluctuation d F) + C (d : ℝ) * gammaFluctuation d F) ^ 2) <
      (6 * cGauss / (a ^ 2 + 10 * a + 15) * gaussE n (gammaFluctuation d F ^ 2)) ^ 2) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) := by
  have hc := cGauss_pos
  have h := remainder_gt hv _ (mul_nonneg (by positivity) (gaussE_sq_nonneg _)) hr
  rw [neg_lt_iff_pos_add, add_comm] at h
  have hp := h.trans_le (hF.abs_moment_deficit_lower hv ha hm)
  exact sub_pos.mp (pos_of_mul_pos_right hp (by positivity))

end Chaos.Core
