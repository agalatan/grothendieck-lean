import Chaos.Core.FourthMoment

/-!
# The full quadratic projection of the gradient energy

Two integrations by parts test against every centered quadratic monomial.
For order greater than two these tests are orthogonal to the chaos itself,
so the full gradient covariance and the skewness contribute additively.
-/

open MvPolynomial
noncomputable section

namespace Chaos.Core

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

private lemma hessian_square_gamma (hF : WienerChaos d F) (hd : 2 < d) (i j : Fin n) :
    gaussE n (pderiv j (pderiv i (F ^ 2))) = 2 * gaussE n (pderiv i F * pderiv j F) ∧
    gaussE n (pderiv j (pderiv i (gam F F))) =
      2 * ((d : ℝ) - 1) * gaussE n (pderiv i F * pderiv j F) := by
  have hE := gaussE_isGaussianExpectation n
  have ho : gaussE n (F * pderiv j (pderiv i F)) = 0 := by
    obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le (show 2 ≤ d by omega)
    rw [add_comm] at hF
    have H := (hF.pderiv i).pderiv j
    apply hE.ortho_eigen (show -((k + 2 : ℕ) : ℝ) ≠ -(k : ℝ) by push_cast; linarith)
    · rw [hF.eig, map_neg, map_natCast, neg_mul]
    · rw [H.eig, map_neg, map_natCast, neg_mul]
  have hsq : gaussE n (pderiv j (pderiv i (F * F))) =
      2 * gaussE n (pderiv i F * pderiv j F) := by
    simp only [pderiv_mul, map_add, mul_comm (pderiv j (pderiv i F)) F,
      mul_comm (pderiv j F) (pderiv i F), ho]
    ring
  refine ⟨by rw [sq, hsq], ?_⟩
  have h := hessian_ouL (F * F) i j
  have he : ouL (F * F) = C (2 : ℝ) * gam F F - C (2 * (d : ℝ)) * (F * F) := by
    rw [hF.ouL_sq, map_mul, map_ofNat, map_natCast]
  rw [he] at h
  simp only [map_sub, pderiv_C_mul, C_mul_apply, hsq] at h
  linarith only [h]

/-- The order-two contribution to the fourth cumulant and both endpoints for
the squared-gradient variance. The unnormalized gradient covariance has trace d. -/
theorem WienerChaos.gamma_variance_gradient (hF : WienerChaos d F) (hd : 2 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    let D : ℝ := d
    let B := ∑ i, ∑ j, gaussE n (MvPolynomial.pderiv i F * MvPolynomial.pderiv j F) ^ 2
    let s := gaussE n (F ^ 4) - 3
    let m := gaussE n (F ^ 3)
    let V := gaussE n ((gam F F - C D) ^ 2)
    6 * (D - 1) * B ≤ D * (s - 3 / 2 * m ^ 2) ∧
    D / 3 * s + 2 * (D - 1) * (D - 2) * B + D * (D - 2) / 4 * m ^ 2 ≤ V ∧
    V ≤ D * (D - 2) / 3 * s + 2 * (D - 1) * B - D * (D - 4) / 4 * m ^ 2 := by
  let G := gam F F - C (d : ℝ)
  let m := gaussE n (F ^ 3)
  let b := (d : ℝ) / 2 * m
  have hz (i j : Fin n) : gaussE n (MvPolynomial.pderiv j (MvPolynomial.pderiv i F)) = 0 := by
    have he := hessian_ouL F i j
    rw [show ouL F = C (-(d : ℝ)) * F by rw [hF.eig, map_neg, map_natCast, neg_mul],
      pderiv_C_mul, pderiv_C_mul, C_mul_apply] at he
    have hd' : (2 : ℝ) < d := by exact_mod_cast hd
    exact (mul_eq_zero.mp (show ((d : ℝ) - 2) * gaussE n (MvPolynomial.pderiv j (MvPolynomial.pderiv i F)) = 0
      by linarith only [he])).resolve_left (sub_ne_zero.mpr hd'.ne')
  have hp : secondPair (G - C b * F) (F ^ 2 - 1 - C m * F) =
      2 * ((d : ℝ) - 1) * ∑ i, ∑ j,
        gaussE n (MvPolynomial.pderiv i F * MvPolynomial.pderiv j F) ^ 2 := by
    unfold secondPair
    rw [div_eq_iff (by norm_num : (2 : ℝ) ≠ 0)]
    simp only [Finset.mul_sum, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
    obtain ⟨hs, hg⟩ := hessian_square_gamma hF hd i j
    simp only [G, map_sub, pderiv_C, map_zero, pderiv_C_mul, C_mul_apply, hz,
      hs, hg, MvPolynomial.pderiv_one]
    ring
  have hd0 : 0 < d := by omega
  have h := hF.gamma_perp_bounds hd0 hv
  dsimp only at h ⊢
  rw [hp, show (G - C b * F) ^ 2 = G ^ 2 - C (2 * b) * (F * G) + C (b ^ 2) * F ^ 2 by
      rw [map_mul C 2 b, map_ofNat, map_pow]; ring,
    map_add, map_sub, C_mul_apply, C_mul_apply, hv, hF.gamma_third hd0] at h
  unfold G b m at h
  obtain ⟨h0, hl, hu⟩ := h
  exact ⟨by linarith only [h0], by linarith only [hl], by linarith only [hu]⟩

/-- For unit variance in order greater than two, the full matrix of gradient
second moments gives a dimension-free refinement of the skewness floor.
The matrix used here has trace equal to the chaos order. -/
theorem WienerChaos.fourth_cumulant_lower_gradient (hF : WienerChaos d F) (hd : 2 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    6 * ((d : ℝ) - 1) * (∑ i, ∑ j, gaussE n (MvPolynomial.pderiv i F * MvPolynomial.pderiv j F) ^ 2) ≤
      (d : ℝ) * (gaussE n (F ^ 4) - 3 - 3 / 2 * gaussE n (F ^ 3) ^ 2) := by
  exact (hF.gamma_variance_gradient hd hv).1

/-- In order three there is only one mode above degree two, so the two bounds agree. -/
theorem WienerChaos.gamma_variance_cubic {F : MvPolynomial (Fin n) ℝ}
    (hF : WienerChaos 3 F) (hv : gaussE n (F ^ 2) = 1) :
    gaussE n ((gam F F - C (3 : ℝ)) ^ 2) = gaussE n (F ^ 4) - 3 +
      4 * ∑ i, ∑ j, gaussE n (MvPolynomial.pderiv i F * MvPolynomial.pderiv j F) ^ 2 := by
  have hz : gaussE n (F ^ 3) = 0 := by
    rw [gaussE_apply]
    simpa only [map_pow] using hF.integral_pow_odd_eq_zero (by decide) (show Odd 3 by decide)
  obtain ⟨_, hl, hu⟩ := hF.gamma_variance_gradient (by decide) hv
  norm_num [hz] at hl hu
  linarith only [hl, hu]

end Chaos.Core
