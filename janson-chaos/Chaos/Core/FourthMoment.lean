import Chaos.Core.Gaussian

open MvPolynomial

namespace Chaos.Core

noncomputable section

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

private lemma gamma_expectation (hF : WienerChaos d F) :
    gaussE n (gam F F) = (d : ℝ) * gaussE n (F ^ 2) := by
  have h := (gaussE_isGaussianExpectation n).ibp_ouL F F
  rw [hF.eig, show F * -((d : MvPolynomial (Fin n) ℝ) * F) =
      -(C (d : ℝ) * F ^ 2) by simp only [map_natCast]; ring, map_neg, C_mul_apply] at h
  exact (neg_inj.mp h).symm

/-- The expected squared gradient of a normalized chaos polynomial is its chaos degree. -/
theorem WienerChaos.gamma_mean (hF : WienerChaos d F) (hV : gaussE n (F ^ 2) = 1) :
    gaussE n (gam F F) = (d : ℝ) := by
  rw [gamma_expectation hF, hV, mul_one]

end

end Chaos.Core
