import Chaos.Core.ComplexTransfer
import Chaos.Core.Stein

/-!
# Shared estimates and the second Stein identity

The two Gaussian integration-by-parts formulas cancel the mixed gradient.
The weight may be any polynomial, including the centered squared gradient itself.
-/

open Filter MeasureTheory MvPolynomial

namespace Chaos.Core

/-- Binomial `L²` triangle inequality for `gaussE d`. -/
lemma gE_add_sq_le {d : ℕ} (P Q : MvPolynomial (Fin d) ℝ) {a b : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hP : gaussE d (P ^ 2) ≤ a ^ 2) (hQ : gaussE d (Q ^ 2) ≤ b ^ 2) :
    gaussE d ((P + Q) ^ 2) ≤ (a + b) ^ 2 := by
  have hPQ := (le_abs_self _).trans (gE_mul_le_of_sq_le P Q ha hb hP hQ)
  have hexp : (P + Q) ^ 2 = P ^ 2 + 2 * (P * Q) + Q ^ 2 := by ring
  rw [hexp, map_add, map_add, ofNat_mul_apply]
  nlinarith

/-- Binomial `L⁴` Minkowski inequality for `gaussE d` via pure polynomial Cauchy–Schwarz. -/
lemma gE_add_four_le {d : ℕ} (P Q : MvPolynomial (Fin d) ℝ) {a b : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hP : gaussE d (P ^ 4) ≤ a ^ 4) (hQ : gaussE d (Q ^ 4) ≤ b ^ 4) :
    gaussE d ((P + Q) ^ 4) ≤ (a + b) ^ 4 := by
  have hP2 : gaussE d ((P ^ 2) ^ 2) ≤ (a ^ 2) ^ 2 := by
    simpa [show (P ^ 2) ^ 2 = P ^ 4 by ring, show (a ^ 2) ^ 2 = a ^ 4 by ring] using hP
  have hQ2 : gaussE d ((Q ^ 2) ^ 2) ≤ (b ^ 2) ^ 2 := by
    simpa [show (Q ^ 2) ^ 2 = Q ^ 4 by ring, show (b ^ 2) ^ 2 = b ^ 4 by ring] using hQ
  have h22_abs := gE_mul_le_of_sq_le (P ^ 2) (Q ^ 2) (sq_nonneg a) (sq_nonneg b) hP2 hQ2
  have h22 : gaussE d (P ^ 2 * Q ^ 2) ≤ a ^ 2 * b ^ 2 := (le_abs_self _).trans h22_abs
  have hPQ_sq : gaussE d ((P * Q) ^ 2) ≤ (a * b) ^ 2 := by
    simpa [mul_pow] using h22
  have h31 : gaussE d (P ^ 3 * Q) ≤ a ^ 3 * b := by
    rw [show P ^ 3 * Q = P ^ 2 * (P * Q) by ring, show a ^ 3 * b = a ^ 2 * (a * b) by ring]
    exact (le_abs_self _).trans
      (gE_mul_le_of_sq_le (P ^ 2) (P * Q) (sq_nonneg a) (mul_nonneg ha hb) hP2 hPQ_sq)
  have h13 : gaussE d (P * Q ^ 3) ≤ a * b ^ 3 := by
    rw [show P * Q ^ 3 = (P * Q) * Q ^ 2 by ring, show a * b ^ 3 = (a * b) * b ^ 2 by ring]
    exact (le_abs_self _).trans
      (gE_mul_le_of_sq_le (P * Q) (Q ^ 2) (mul_nonneg ha hb) (sq_nonneg b) hPQ_sq hQ2)
  have hexp : (P + Q) ^ 4 = P ^ 4 + C 4 * (P ^ 3 * Q) + C 6 * (P ^ 2 * Q ^ 2)
      + C 4 * (P * Q ^ 3) + Q ^ 4 := by simp only [map_ofNat]; ring
  rw [hexp]
  simp only [map_add, C_mul_apply]
  linarith [show (a + b) ^ 4 = a ^ 4 + 4 * (a ^ 3 * b) + 6 * (a ^ 2 * b ^ 2)
    + 4 * (a * b ^ 3) + b ^ 4 by ring]

variable {n d : ℕ} {F W : MvPolynomial (Fin n) ℝ}
  {g g' g'' : ℝ → ℝ} {M₁ M₂ : ℝ} {k₁ k₂ : ℕ}

/-- The chain rule for the OU generator, tested against an arbitrary polynomial. -/
theorem WienerChaos.stein_chain (hF : WienerChaos d F) (W : MvPolynomial (Fin n) ℝ)
    (hg : PolyBoundC1 g g' M₁ k₁) (hg' : PolyBoundC1 g' g'' M₂ k₂) :
    ∫ x, ((eval x (gam F F) * g'' (eval x F) - (d : ℝ) * eval x F * g' (eval x F)) *
      eval x W - eval x (ouL W) * g (eval x F)) ∂stdGaussian n = 0 := by
  have ha : Integrable (fun x ↦
      (eval x (gam F F) * g'' (eval x F) - (d : ℝ) * eval x F * g' (eval x F)) *
        eval x W + eval x (gam F W) * g' (eval x F)) (stdGaussian n) := by
    refine (((hg'.integrable' (gam F F * W) F).sub
      ((hg'.integrable (F * W) F).const_mul (d : ℝ))).add
      (hg'.integrable (gam F W) F)).congr (Eventually.of_forall fun x ↦ ?_)
    simp only [Pi.add_apply, Pi.sub_apply, map_mul]
    ring
  have hb : Integrable (fun x ↦ eval x (gam F W) * g' (eval x F) +
      eval x (ouL W) * g (eval x F)) (stdGaussian n) :=
    (hg'.integrable (gam F W) F).add (hg.integrable (ouL W) F)
  have h := integral_sub ha hb
  rw [hg'.chaos_stein_F hF.eig, hg.stein_ouL, sub_zero] at h
  refine Eq.trans (integral_congr_ae (Eventually.of_forall fun x ↦ ?_)) h
  ring

/-- Two-step Stein identity for a weight in a single OU eigenspace. -/
theorem WienerChaos.two_step_stein (hF : WienerChaos d F) (hd : 0 < d)
    {m : ℝ} (hW : ouL W = -(C m * W))
    (hg : PolyBoundC1 g g' M₁ k₁) (hg' : PolyBoundC1 g' g'' M₂ k₂) :
    ∫ x, (g'' (eval x F) - eval x F * g' (eval x F) + (m / d) * g (eval x F)) * eval x W
        ∂stdGaussian n =
      -(1 / (d : ℝ)) * ∫ x, g'' (eval x F) * eval x (gam F F - C (d : ℝ)) * eval x W
        ∂stdGaussian n := by
  have hd' : 0 < (d : ℝ) := by exact_mod_cast hd
  have hl : Integrable (fun x ↦
      (g'' (eval x F) - eval x F * g' (eval x F) + (m / d) * g (eval x F)) * eval x W)
      (stdGaussian n) := by
    refine (((hg'.integrable' W F).sub (hg'.integrable (F * W) F)).add
      ((hg.integrable W F).const_mul (m / d))).congr (Eventually.of_forall fun x ↦ ?_)
    simp only [Pi.add_apply, Pi.sub_apply, map_mul]
    ring
  have hr : Integrable (fun x ↦
      g'' (eval x F) * eval x (gam F F - C (d : ℝ)) * eval x W) (stdGaussian n) := by
    refine (hg'.integrable' ((gam F F - C (d : ℝ)) * W) F).congr
      (Eventually.of_forall fun x ↦ ?_)
    simp only [map_mul]
    ring
  rw [neg_mul, ← add_eq_zero_iff_eq_neg, ← integral_const_mul, ← integral_add hl
    (hr.const_mul (1 / (d : ℝ)))]
  have h := congrArg (fun t ↦ 1 / (d : ℝ) * t) (hF.stein_chain W hg hg')
  rw [mul_zero, ← integral_const_mul] at h
  refine Eq.trans (integral_congr_ae (Eventually.of_forall fun x ↦ ?_)) h
  simp only [hW, map_neg, map_mul, eval_C, map_sub]
  field_simp
  ring

end Chaos.Core
