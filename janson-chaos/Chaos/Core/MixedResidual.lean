import Chaos.Core.SteinMoments

/-!
# The quadratic residual in the mixed sixth moment

For a centered unit polynomial F, remove 1 and F before testing against F².
The discriminant form works even when a residual has zero norm.

Agent-ID: codex-8b2f · #1187
-/

open MvPolynomial

namespace Chaos.Core

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

private lemma quadratic_residual (P : MvPolynomial (Fin n) ℝ)
    (hz : gaussE n F = 0) (hv : gaussE n (F ^ 2) = 1) :
    (gaussE n (F ^ 2 * P) - gaussE n P - gaussE n (F ^ 3) * gaussE n (F * P)) ^ 2 ≤
      (gaussE n (F ^ 4) - 1 - gaussE n (F ^ 3) ^ 2) *
        (gaussE n (P ^ 2) - gaussE n P ^ 2 - gaussE n (F * P) ^ 2) := by
  let A := gaussE n (F ^ 4) - 1 - gaussE n (F ^ 3) ^ 2
  let B := gaussE n (F ^ 2 * P) - gaussE n P - gaussE n (F ^ 3) * gaussE n (F * P)
  let D := gaussE n (P ^ 2) - gaussE n P ^ 2 - gaussE n (F * P) ^ 2
  have hq : ∀ x : ℝ, 0 ≤ A * (x * x) + (-2 * B) * x + D := by
    intro x
    let b := gaussE n P - x
    let c := gaussE n (F * P) - x * gaussE n (F ^ 3)
    have h := gaussE_mul_self_nonneg (P - C x * F ^ 2 - C b - C c * F)
    rw [show (P - C x * F ^ 2 - C b - C c * F) * (P - C x * F ^ 2 - C b - C c * F) =
        P ^ 2 - C (2 * x) * (F ^ 2 * P) + C (x ^ 2) * F ^ 4 -
        C (2 * b) * P - C (2 * c) * (F * P) + C (b ^ 2) +
        C (2 * b * c) * F + C (c ^ 2) * F ^ 2 + C (2 * b * x) * F ^ 2 + C (2 * c * x) * F ^ 3 by
          simp only [map_mul, map_ofNat, map_pow]; ring] at h
    simp only [map_add, map_sub, C_mul_apply, (gaussE_isGaussianExpectation n).const,
      hz, hv] at h
    dsimp only [A, B, D, b, c] at *
    linarith only [h]
  have h := discrim_le_zero hq
  rw [discrim] at h
  dsimp only [A, B, D] at h
  linarith only [h]

/-- Project the cubic subtraction against the remaining quadratic mode.
Keeping the coefficient free permits a second discriminant. -/
theorem WienerChaos.mixed_residual (hF : WienerChaos d F) (hd : 0 < d)
    (hv : gaussE n (F ^ 2) = 1) (a : ℝ) :
    let m := fun k : ℕ => gaussE n (F ^ k)
    (((d : ℝ) / 4 - a) * m 5 - ((d : ℝ) / 2 - a) * m 3 - ((d : ℝ) / 3 - a) * m 3 * m 4) ^ 2 ≤
      (m 4 - 1 - m 3 ^ 2) * (gaussE n (F ^ 2 * gam F F ^ 2) -
        ((d : ℝ) / 2 - a) ^ 2 * m 3 ^ 2 - ((d : ℝ) / 3 - a) ^ 2 * m 4 ^ 2 -
        a * (2 * (d : ℝ) / 5 - a) * m 6) := by
  have hz := (gaussE_isGaussianExpectation n).ouL_eq_zero F
  rw [hF.eig, ← map_natCast (C : ℝ →+* MvPolynomial (Fin n) ℝ) d, map_neg, C_mul_apply] at hz
  have h₀ : gaussE n F = 0 := (mul_eq_zero.mp (neg_eq_zero.mp hz)).resolve_left (by positivity)
  have e (k : ℕ) : gaussE n (F ^ k * gam F F) =
      (d : ℝ) / (k + 1 : ℝ) * gaussE n (F ^ (k + 2)) := by
    rw [div_mul_eq_mul_div, eq_div_iff (by positivity), mul_comm]
    exact hF.gamma_moment k
  have h := quadratic_residual (F * gam F F - C a * F ^ 3) h₀ hv
  rw [show (F * gam F F - C a * F ^ 3) ^ 2 =
      F ^ 2 * gam F F ^ 2 - C (2 * a) * (F ^ 4 * gam F F) + C (a ^ 2) * F ^ 6 by
        rw [map_mul, map_ofNat, map_pow]; ring,
    show F * (F * gam F F - C a * F ^ 3) = F ^ 2 * gam F F - C a * F ^ 4 by ring,
    show F ^ 2 * (F * gam F F - C a * F ^ 3) = F ^ 3 * gam F F - C a * F ^ 5 by ring] at h
  have e₁ := e 1
  norm_num only [pow_one, Nat.cast_one, Nat.reduceAdd] at e₁
  simp only [map_sub, map_add, C_mul_apply, e₁, e 2, e 3, e 4] at h
  norm_num only [Nat.cast_ofNat, Nat.reduceAdd, show (1 : ℝ) + 1 = 2 by norm_num,
    show (2 : ℝ) + 1 = 3 by norm_num, show (3 : ℝ) + 1 = 4 by norm_num,
    show (4 : ℝ) + 1 = 5 by norm_num] at h
  dsimp only
  linarith only [h]

/-- The extra square at the natural sixth-moment coefficient d/5.
It only uses the third through sixth moments and vanishes in odd orders. -/
theorem WienerChaos.mixed_residual_bound (hF : WienerChaos d F) (hd : 0 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    let m := fun k : ℕ => gaussE n (F ^ k)
    ((d : ℝ) * (3 * m 5 - 18 * m 3 - 8 * m 3 * m 4)) ^ 2 ≤
      4 * (m 4 - 1 - m 3 ^ 2) * (900 * gaussE n (F ^ 2 * gam F F ^ 2) -
        (d : ℝ) ^ 2 * (36 * m 6 + 16 * m 4 ^ 2 + 81 * m 3 ^ 2)) := by
  dsimp only
  have h := hF.mixed_residual hd hv ((d : ℝ) / 5)
  dsimp only at h
  linarith only [h]

/-- Optimize the cubic subtraction after removing the quadratic residual.
The second Gram factor uses the uncentered gradient, with its constant
and linear projections already subtracted. No inverse moment is used. -/
theorem WienerChaos.mixed_residual_det (hF : WienerChaos d F) (hd : 0 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    let m := fun k : ℕ => gaussE n (F ^ k)
    let D := m 4 - 1 - m 3 ^ 2
    let U := m 5 - (1 + m 4) * m 3
    let H := (d : ℝ) * (m 5 / 4 - m 3 / 2 - m 3 * m 4 / 3)
    let A := m 6 - m 4 ^ 2 - m 3 ^ 2
    let L := (d : ℝ) * (m 6 / 5 - m 4 ^ 2 / 3 - m 3 ^ 2 / 2)
    let R := gaussE n (F ^ 2 * gam F F ^ 2) -
      (d : ℝ) ^ 2 * (m 4 ^ 2 / 9 + m 3 ^ 2 / 4)
    (D * L - U * H) ^ 2 ≤ (D * A - U ^ 2) * (D * R - H ^ 2) := by
  intro m D U H A L R
  have hq : ∀ a : ℝ, 0 ≤ (D * A - U ^ 2) * (a * a) +
      (-2 * (D * L - U * H)) * a + (D * R - H ^ 2) := by
    intro a
    have h := hF.mixed_residual hd hv a
    dsimp only at h
    dsimp only [D, A, U, L, H, R, m]
    linarith only [h]
  have h := discrim_le_zero hq
  rw [discrim] at h
  linarith only [h]

/-- Scalar step of the spectral lower bound. The spectral estimate is an
explicit hypothesis. The sum of squares keeps the optimal coefficient of b². -/
theorem mixed_spectral_floor {B b s : ℝ} (hs : 6 * b ^ 2 ≤ s)
    (h : b ^ 2 * (2 + s / 3) ^ 2 ≤ (2 + s - 4 * b ^ 2) * (B - b ^ 2 - s ^ 2 / 9)) :
    3 * b ^ 2 + 5 * s ^ 2 / 48 ≤ B := by
  have hd : 0 < 2 + s - 4 * b ^ 2 := by linarith [sq_nonneg b]
  have hs₀ : 0 ≤ s := by linarith [sq_nonneg b]
  apply le_of_mul_le_mul_left _ hd
  have hr : 0 ≤ s ^ 2 * (s + 12 * b ^ 2) := by positivity
  linarith only [h, hr, sq_nonneg (b ^ 2 - s / 24)]

end Chaos.Core
