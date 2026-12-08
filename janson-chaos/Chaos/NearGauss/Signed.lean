import Chaos.Core.QuadraticMoments
import Chaos.Core.Radial
import Chaos.NearGauss.Curvature
import Chaos.NearGauss.TwoStep

/-!
# The signed absolute-moment identity and the sharp quadratic comparison

For unit variance put `W = Γ(F,F) - d`. Two integrations by parts split the deficit into
a weighted square, strictly positive for `d > 1`, and a pairing against `(L + d)W`.
For quadratic chaos the latter polynomial vanishes identically.
-/

open Filter MeasureTheory MvPolynomial Chaos.NearGauss

noncomputable section

namespace Chaos.Core

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

/-- The fluctuation of the squared gradient around its mean for a unit chaos. -/
def gammaFluctuation (d : ℕ) (F : MvPolynomial (Fin n) ℝ) :=
  gam F F - C (d : ℝ)

/-- The term of undetermined sign in the absolute-moment identity. -/
def steinRemainder (d : ℕ) (F : MvPolynomial (Fin n) ℝ) :=
  let W := gammaFluctuation d F
  ∫ x, eval x (ouL W + C (d : ℝ) * W) * steinG (eval x F) ∂stdGaussian n

private lemma gammaFluctuation_mean (hF : WienerChaos d F) (hv : gaussE n (F ^ 2) = 1) :
    gaussE n (gammaFluctuation d F) = 0 := by
  rw [gammaFluctuation, map_sub, hF.gamma_mean hv, (gaussE_isGaussianExpectation n).const,
    sub_self]

lemma stein_weighted_integrable (F W : MvPolynomial (Fin n) ℝ) :
    Integrable (fun x ↦ eval x W ^ 2 * -steinG'' (eval x F)) (stdGaussian n) := by
  refine (steinG'_test.integrable' (W ^ 2) F).neg.congr (Eventually.of_forall fun x ↦ ?_)
  simp only [Pi.neg_apply, map_pow, mul_neg]

/-- Exact signed deficit formula, with the squared gradient left unscaled. -/
theorem WienerChaos.abs_moment_deficit (hF : WienerChaos d F) (hv : gaussE n (F ^ 2) = 1) :
    3 * (d : ℝ) ^ 2 * (cGauss - ∫ x, |eval x F| ∂stdGaussian n) =
      (∫ x, eval x (gammaFluctuation d F) ^ 2 * -steinG'' (eval x F) ∂stdGaussian n) +
        steinRemainder d F := by
  let W := gammaFluctuation d F
  let R := ouL W + C (d : ℝ) * W
  let B := fun x ↦ eval x (gam F F) * steinPhi' (eval x F) -
    (d : ℝ) * eval x F * steinPhi (eval x F)
  have hi : Integrable B (stdGaussian n) := by
    unfold B
    simp only [mul_assoc]
    exact (stein_test.integrable' (gam F F) F).sub
      ((stein_test.integrable F F).const_mul (d : ℝ))
  have hb : (∫ x, B x ∂stdGaussian n) = 0 := by
    have h := stein_test.chaos_stein_F hF.eig 1
    have hz : gam F 1 = 0 := by simp [gam]
    simpa only [B, hz, map_one, map_zero, mul_one, zero_mul, add_zero] using h
  have hc := hF.stein_chain W steinG_test steinG'_test
  have h : (∫ x, (3 * (d : ℝ) * B x +
      3 * (d : ℝ) ^ 2 * (cGauss - |eval x F|) + (d : ℝ) * cGauss * eval x W -
      (eval x W ^ 2 * -steinG'' (eval x F) + eval x R * steinG (eval x F)))
      ∂stdGaussian n) = 0 := by
    refine Eq.trans (integral_congr_ae (Eventually.of_forall fun x ↦ ?_)) hc
    have hw : eval x W = eval x (gam F F) - d := by simp [W, gammaFluctuation]
    have hr : eval x R = eval x (ouL W) + d * eval x W := by simp [R]
    dsimp only [B]
    rw [hr, hw]
    have ho := steinG_ode (eval x F)
    unfold steinPhi' at ho ⊢
    linear_combination -(d : ℝ) * (eval x (gam F F) - d) * ho
  have ht : Integrable (fun x ↦ cGauss - |eval x F|) (stdGaussian n) :=
    (integrable_const _).sub (integrable_eval F).abs
  have ha : Integrable (fun x ↦ 3 * (d : ℝ) * B x +
      3 * (d : ℝ) ^ 2 * (cGauss - |eval x F|)) (stdGaussian n) :=
    (hi.const_mul _).add (ht.const_mul _)
  have hw := (integrable_eval W).const_mul ((d : ℝ) * cGauss)
  have hk := stein_weighted_integrable F W
  have hr := steinG_test.integrable R F
  have hsub := integral_sub (ha.add hw) (hk.add hr)
  simp only [Pi.add_apply] at hsub
  rw [hsub, integral_add ha hw,
    integral_add (hi.const_mul _) (ht.const_mul _), integral_add hk hr,
    integral_const_mul, hb, integral_const_mul,
    integral_sub (integrable_const _) (integrable_eval F).abs, integral_const_mul,
    ← gaussE_apply, gammaFluctuation_mean hF hv] at h
  simpa [steinRemainder, R, W, sub_eq_zero] using h

private lemma weighted_pos (hF : WienerChaos d F) (hd : 1 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    0 < ∫ x, eval x (gammaFluctuation d F) ^ 2 * -steinG'' (eval x F) ∂stdGaussian n := by
  let W := gammaFluctuation d F
  have hnn (x : Fin n → ℝ) : 0 ≤ eval x W ^ 2 * -steinG'' (eval x F) :=
    mul_nonneg (sq_nonneg _) (neg_pos.mpr (steinG_second_neg _)).le
  refine lt_of_le_of_ne (integral_nonneg hnn) fun hz ↦ ?_
  have hae := (integral_eq_zero_iff_of_nonneg hnn (stein_weighted_integrable F W)).mp hz.symm
  have hzero : gaussE n (Radial.radius n * W) = 0 := by
    rw [gaussE_apply]
    apply integral_eq_zero_of_ae
    filter_upwards [hae] with x hx
    have hx' := (mul_eq_zero.mp hx).resolve_right (neg_pos.mpr (steinG_second_neg _)).ne'
    rw [map_mul, sq_eq_zero_iff.mp hx', mul_zero, Pi.zero_apply]
  have heig : ouL F = C (-(d : ℝ)) * F := by rw [hF.eig, map_neg, map_natCast, neg_mul]
  have hm := (Radial.shift_moments n).1
  rw [Radial.shifted, map_sub, (gaussE_isGaussianExpectation n).const] at hm
  unfold W gammaFluctuation at hzero
  rw [mul_sub, map_sub, Radial.radial_gradient heig, ← sq, hv,
    mul_comm _ (C _), C_mul_apply, sub_eq_zero.mp hm] at hzero
  have hd' : (1 : ℝ) < d := by exact_mod_cast hd
  nlinarith only [hzero, hd']

/-- In every order above one, a nonnegative remainder suffices for strict comparison. -/
theorem WienerChaos.l1_lt_of_stein_remainder (hF : WienerChaos d F) (hd : 1 < d)
    (hv : gaussE n (F ^ 2) = 1) (hr : 0 ≤ steinRemainder d F) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) := by
  have h := add_pos_of_pos_of_nonneg (weighted_pos hF hd hv) hr
  rw [← hF.abs_moment_deficit hv] at h
  exact sub_pos.mp (pos_of_mul_pos_right h (by positivity))

/-- With unit variance the centered squared gradient is itself quadratic chaos. -/
theorem WienerChaos.quadratic_fluctuation (hF : WienerChaos 2 F)
    (hv : gaussE n (F ^ 2) = 1) : WienerChaos 2 (gammaFluctuation 2 F) := by
  simpa only [gammaFluctuation, hv, mul_one, Nat.cast_ofNat] using hF.quadratic_centered_gamma

/-- At order two only the positive weighted square survives. -/
theorem WienerChaos.quadratic_remainder (hF : WienerChaos 2 F)
    (hv : gaussE n (F ^ 2) = 1) : steinRemainder 2 F = 0 := by
  simp [steinRemainder, (hF.quadratic_fluctuation hv).eig]

/-- Strict sharp comparison for every nonzero real quadratic chaos, in every dimension. -/
theorem WienerChaos.l1_lt_quadratic (hF : WienerChaos 2 F)
    (hv : 0 < gaussE n (F ^ 2)) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) * √(gaussE n (F ^ 2)) := by
  let r := √(gaussE n (F ^ 2))
  have hr : 0 < r := Real.sqrt_pos.mpr hv
  have hr2 : r ^ 2 = gaussE n (F ^ 2) := Real.sq_sqrt hv.le
  have hnorm : gaussE n ((C r⁻¹ * F) ^ 2) = 1 := by
    rw [mul_pow, ← map_pow, C_mul_apply, inv_pow, hr2, inv_mul_cancel₀ hv.ne']
  have hG := hF.const_mul r⁻¹
  have h := hG.l1_lt_of_stein_remainder (by decide) hnorm (hG.quadratic_remainder hnorm).ge
  simp only [map_mul, eval_C, abs_mul, abs_inv, abs_of_pos hr, integral_const_mul] at h
  rwa [← div_lt_iff₀ hr, div_eq_inv_mul]

/-- Real sharp comparison including the zero polynomial. -/
theorem WienerChaos.l1_le_quadratic (hF : WienerChaos 2 F) :
    (∫ x, |eval x F| ∂stdGaussian n) ≤ √(2 / Real.pi) * √(gaussE n (F ^ 2)) := by
  rcases (gaussE_sq_nonneg F).eq_or_lt with hz | hp
  · have h := integral_abs_eval_mul_le F 1 le_rfl zero_le_one
      (U := 0) (by simp [hz.symm]) (by simp [(gaussE_isGaussianExpectation n).one])
    simpa [hz.symm] using h
  · exact (hF.l1_lt_quadratic hp).le

/-- Phase averaging gives the strict complex comparison without circularity. -/
theorem WienerChaos.pair_l1_lt_quadratic {a b : MvPolynomial (Fin n) ℝ}
    (ha : WienerChaos 2 a) (hb : WienerChaos 2 b) (hv : 0 < gaussE n (a ^ 2 + b ^ 2)) :
    (∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂stdGaussian n) <
      √Real.pi / 2 * √(gaussE n (a ^ 2 + b ^ 2)) := by
  refine chaos_pair_l1_lt_sqrt_pi_div_two (fun θ hθ ↦ ?_) hv
  exact ((ha.const_mul (Real.cos θ)).sub (hb.const_mul (Real.sin θ))).l1_lt_quadratic hθ

/-- Complex sharp comparison including a pair of zero polynomials. -/
theorem WienerChaos.pair_l1_le_quadratic {a b : MvPolynomial (Fin n) ℝ}
    (ha : WienerChaos 2 a) (hb : WienerChaos 2 b) :
    (∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂stdGaussian n) ≤
      √Real.pi / 2 * √(gaussE n (a ^ 2 + b ^ 2)) := by
  refine chaos_pair_l1_le_sqrt_pi_div_two (fun θ hθ ↦ ?_)
  exact ((ha.const_mul (Real.cos θ)).sub (hb.const_mul (Real.sin θ))).l1_lt_quadratic hθ

end Chaos.Core
