import Chaos.Core.Gaussian

/-!
# Polynomial Stein identities in arbitrary Wiener chaos

Gaussian integration by parts on powers of a polynomial gives all the moment identities
used in the near-Gaussian expansions. Keeping the polynomial weight allows one to test
individual Ornstein–Uhlenbeck modes without dividing by an eigenvalue difference.
-/

open MvPolynomial

namespace Chaos.Core

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

private lemma gam_pow_succ (F W : MvPolynomial (Fin n) ℝ) (k : ℕ) :
    gam (F ^ (k + 1)) W = C ((k : ℝ) + 1) * (F ^ k * gam F W) := by
  simp only [gam, pderiv_pow, Nat.add_sub_cancel, Nat.cast_add, Nat.cast_one, map_add,
    map_natCast, map_one, Finset.mul_sum]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

/-- Gaussian integration by parts against a power of an arbitrary chaos polynomial. -/
theorem WienerChaos.gamma_moment (hF : WienerChaos d F) (k : ℕ) :
    ((k : ℝ) + 1) * gaussE n (F ^ k * gam F F) = d * gaussE n (F ^ (k + 2)) := by
  have h := (gaussE_isGaussianExpectation n).ibp_ouL (F ^ (k + 1)) F
  rw [hF.eig, gam_pow_succ, C_mul_apply,
    show F ^ (k + 1) * -((d : MvPolynomial (Fin n) ℝ) * F) =
      -(C (d : ℝ) * F ^ (k + 2)) by rw [map_natCast, pow_succ F (k + 1)]; ring,
    map_neg, C_mul_apply] at h
  exact (neg_inj.mp h).symm

/-- Weighted recurrence. When `ouL W = -m W`, the coefficient on the right becomes
`(k + 2) d - m`. This identity also holds at resonance and for a general weight. -/
theorem WienerChaos.gamma_moment_weighted (hF : WienerChaos d F)
    (W : MvPolynomial (Fin n) ℝ) (k : ℕ) :
    ((k : ℝ) + 2) * (k + 1) * gaussE n (W * (F ^ k * gam F F)) =
      ((k : ℝ) + 2) * d * gaussE n (W * F ^ (k + 2)) +
        gaussE n (F ^ (k + 2) * ouL W) := by
  have h := (gaussE_isGaussianExpectation n).ibp_ouL (W * F ^ (k + 1)) F
  rw [hF.eig, gam_mul_left, gam_pow_succ, gam_comm W F, mul_left_comm W (C _),
    map_add, C_mul_apply,
    show W * F ^ (k + 1) * -((d : MvPolynomial (Fin n) ℝ) * F) =
      -(C (d : ℝ) * (W * F ^ (k + 2))) by rw [map_natCast, pow_succ F (k + 1)]; ring,
    map_neg, C_mul_apply] at h
  have hW := (gaussE_isGaussianExpectation n).ibp_ouL (F ^ (k + 2)) W
  rw [gam_pow_succ F W (k + 1), C_mul_apply, Nat.cast_add, Nat.cast_one] at hW
  linear_combination ((k : ℝ) + 2) * h - hW

/-- Subtracting the Gaussian recursion expresses the moment defect as a pairing. -/
theorem WienerChaos.centered_gamma_moment (hF : WienerChaos d F) (k : ℕ) :
    ((k : ℝ) + 1) * gaussE n (F ^ k * (gam F F - C (d : ℝ))) =
      d * (gaussE n (F ^ (k + 2)) - (k + 1) * gaussE n (F ^ k)) := by
  rw [mul_sub, mul_comm _ (C _), map_sub, C_mul_apply, mul_sub, hF.gamma_moment]
  ring

/-- At unit variance the quadratic Hermite pairing is the scaled fourth cumulant. -/
theorem WienerChaos.hermite_two_gamma (hF : WienerChaos d F) (hv : gaussE n (F ^ 2) = 1) :
    gaussE n ((F ^ 2 - 1) * (gam F F - C (d : ℝ))) =
      (d : ℝ) / 3 * (gaussE n (F ^ 4) - 3) := by
  have h₀ := hF.centered_gamma_moment 0
  have h₂ := hF.centered_gamma_moment 2
  norm_num only [pow_zero, one_mul, hv, (gaussE_isGaussianExpectation n).one] at h₀ h₂
  rw [sub_mul, one_mul, map_sub]
  linarith only [h₀, h₂]

/-- At unit variance the fourth Hermite pairing gives the sixth Hermite moment.
For nonsymmetric laws this includes the contribution of the squared third moment. -/
theorem WienerChaos.hermite_four_gamma (hF : WienerChaos d F) (hv : gaussE n (F ^ 2) = 1) :
    gaussE n ((F ^ 4 - 6 * F ^ 2 + 3) * (gam F F - C (d : ℝ))) =
      (d : ℝ) / 5 * (gaussE n (F ^ 6) - 15 * gaussE n (F ^ 4) + 30) := by
  have h₀ := hF.centered_gamma_moment 0
  have h₂ := hF.centered_gamma_moment 2
  have h₄ := hF.centered_gamma_moment 4
  norm_num only [pow_zero, one_mul, hv, (gaussE_isGaussianExpectation n).one] at h₀ h₂ h₄
  rw [add_mul, sub_mul, mul_assoc (6 : MvPolynomial (Fin n) ℝ), map_add, map_sub,
    ofNat_mul_apply, ofNat_mul_apply]
  linarith only [h₀, h₂, h₄]

end Chaos.Core
