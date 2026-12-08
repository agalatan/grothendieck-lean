import Chaos.Core.SteinMoments

/-!
# A mixed sixth-moment lower bound

Remove the constant and linear projections of `F Γ(F,F) - a F³` before using
positivity. The free coefficient lets one also retain the residual of `F³`.

Agent-ID: codex-8b2f · #1076
-/

open MvPolynomial

namespace Chaos.Core

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

private lemma projections_le (P : MvPolynomial (Fin n) ℝ)
    (h₀ : gaussE n F = 0) (hv : gaussE n (F ^ 2) = 1) :
    gaussE n P ^ 2 + gaussE n (F * P) ^ 2 ≤ gaussE n (P ^ 2) := by
  let b := gaussE n P
  let c := gaussE n (F * P)
  have h := gaussE_mul_self_nonneg (P - C b - C c * F)
  rw [show (P - C b - C c * F) * (P - C b - C c * F) =
      P ^ 2 - C (2 * b) * P - C (2 * c) * (F * P) + C (b ^ 2) +
        C (2 * b * c) * F + C (c ^ 2) * F ^ 2 by
          simp only [map_mul, map_ofNat, map_pow]; ring,
    map_add, map_add, map_add, map_sub, map_sub, C_mul_apply, C_mul_apply,
    (gaussE_isGaussianExpectation n).const, C_mul_apply, C_mul_apply, h₀, hv] at h
  dsimp only [b, c] at h
  linarith only [h]

/-- A lower bound on the mixed sixth moment for any cubic subtraction.
The normalization keeps the gradient energy unscaled. -/
theorem WienerChaos.mixed_sixth_lower (hF : WienerChaos d F) (hd : 0 < d)
    (hv : gaussE n (F ^ 2) = 1) (a : ℝ) :
    ((d : ℝ) / 2 - a) ^ 2 * gaussE n (F ^ 3) ^ 2 +
      ((d : ℝ) / 3 - a) ^ 2 * gaussE n (F ^ 4) ^ 2 +
      a * (2 * (d : ℝ) / 5 - a) * gaussE n (F ^ 6) ≤
      gaussE n (F ^ 2 * gam F F ^ 2) := by
  have hz := (gaussE_isGaussianExpectation n).ouL_eq_zero F
  rw [hF.eig, ← map_natCast (C : ℝ →+* MvPolynomial (Fin n) ℝ) d, map_neg, C_mul_apply] at hz
  have h₀ : gaussE n F = 0 := (mul_eq_zero.mp (neg_eq_zero.mp hz)).resolve_left (by positivity)
  have h₁ := hF.gamma_moment 1
  have h₂ := hF.gamma_moment 2
  have h₄ := hF.gamma_moment 4
  norm_num only [pow_one, Nat.cast_ofNat, Nat.cast_one, Nat.reduceAdd] at h₁ h₂ h₄
  have e₁ : gaussE n (F * gam F F) = (d : ℝ) / 2 * gaussE n (F ^ 3) := by linarith only [h₁]
  have e₂ : gaussE n (F ^ 2 * gam F F) = (d : ℝ) / 3 * gaussE n (F ^ 4) := by linarith only [h₂]
  have e₄ : gaussE n (F ^ 4 * gam F F) = (d : ℝ) / 5 * gaussE n (F ^ 6) := by linarith only [h₄]
  have h := projections_le (F * gam F F - C a * F ^ 3) h₀ hv
  rw [show (F * gam F F - C a * F ^ 3) ^ 2 =
      F ^ 2 * gam F F ^ 2 - C (2 * a) * (F ^ 4 * gam F F) + C (a ^ 2) * F ^ 6 by
        rw [map_mul, map_ofNat, map_pow]; ring,
    show F * (F * gam F F - C a * F ^ 3) = F ^ 2 * gam F F - C a * F ^ 4 by ring,
    map_sub, map_sub, map_add, map_sub, C_mul_apply, C_mul_apply, C_mul_apply, C_mul_apply,
    e₁, e₂, e₄] at h
  linarith only [h]

/-- At `a = d/5` the sixth moment contributes its Cauchy bound, with two
additional nonnegative terms from the skewness and fourth moment. -/
theorem WienerChaos.mixed_sixth_bound (hF : WienerChaos d F) (hd : 0 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    (d : ℝ) ^ 2 * (36 * gaussE n (F ^ 6) + 16 * gaussE n (F ^ 4) ^ 2 +
      81 * gaussE n (F ^ 3) ^ 2) ≤ 900 * gaussE n (F ^ 2 * gam F F ^ 2) := by
  linarith only [hF.mixed_sixth_lower hd hv ((d : ℝ) / 5)]

/-- Optimize the cubic subtraction by taking the discriminant. This form
bounds the mixed moment of the centered gradient and allows a zero residual cubic. -/
theorem WienerChaos.mixed_sixth_det (hF : WienerChaos d F) (hd : 0 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    ((d : ℝ) * (gaussE n (F ^ 6) / 5 - gaussE n (F ^ 4) ^ 2 / 3 -
      gaussE n (F ^ 3) ^ 2 / 2)) ^ 2 ≤
    (gaussE n (F ^ 6) - gaussE n (F ^ 4) ^ 2 - gaussE n (F ^ 3) ^ 2) *
      (gaussE n (F ^ 2 * (gam F F - C (d : ℝ)) ^ 2) -
        (d : ℝ) ^ 2 * ((gaussE n (F ^ 4) - 3) ^ 2 / 9 + gaussE n (F ^ 3) ^ 2 / 4)) := by
  have h₂ := hF.gamma_moment 2
  norm_num only [Nat.cast_ofNat, Nat.reduceAdd] at h₂
  have he : gaussE n (F ^ 2 * gam F F) = (d : ℝ) / 3 * gaussE n (F ^ 4) := by
    linarith only [h₂]
  rw [show F ^ 2 * (gam F F - C (d : ℝ)) ^ 2 =
      F ^ 2 * gam F F ^ 2 - C (2 * (d : ℝ)) * (F ^ 2 * gam F F) +
        C ((d : ℝ) ^ 2) * F ^ 2 by simp only [map_mul, map_ofNat, map_pow]; ring,
    map_add, map_sub, C_mul_apply, C_mul_apply, he, hv]
  let A := gaussE n (F ^ 6) - gaussE n (F ^ 4) ^ 2 - gaussE n (F ^ 3) ^ 2
  let B := (d : ℝ) * (gaussE n (F ^ 6) / 5 - gaussE n (F ^ 4) ^ 2 / 3 -
    gaussE n (F ^ 3) ^ 2 / 2)
  let D := gaussE n (F ^ 2 * gam F F ^ 2) -
    (d : ℝ) ^ 2 * (gaussE n (F ^ 4) ^ 2 / 9 + gaussE n (F ^ 3) ^ 2 / 4)
  have hq : ∀ a : ℝ, 0 ≤ A * (a * a) + (-2 * B) * a + D := by
    intro a
    dsimp only [A, B, D]
    linarith only [hF.mixed_sixth_lower hd hv a]
  have h := discrim_le_zero hq
  rw [discrim] at h
  dsimp only [A, B, D] at h
  linarith only [h]

end Chaos.Core
