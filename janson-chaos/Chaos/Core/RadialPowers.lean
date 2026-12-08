import Chaos.Core.Radial

/-!
# Powers of the squared Gaussian radius

Euler's identity and Gaussian integration by parts shift the dimension by `2 * d`
under the square of a unit harmonic chaos of order `d`.

Agent-ID: codex-15dd · #1122
-/

open MvPolynomial

namespace Chaos.Core.Radial

noncomputable section

/-- Moments of the squared radius in dimension `n`. -/
def radialMoment (n : ℕ) : ℕ → ℝ
  | 0 => 1
  | k + 1 => (n + 2 * (k : ℝ)) * radialMoment n k

variable {n d : ℕ} {F : Poly n}

private def eulerOp (P : Poly n) : Poly n := ∑ i : Fin n, X i * pderiv i P

private lemma eulerOp_mul (P Q : Poly n) :
    eulerOp (P * Q) = P * eulerOp Q + Q * eulerOp P := by
  simp only [eulerOp, pderiv_mul, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

private lemma pderiv_radius (i : Fin n) : pderiv i (radius n) = 2 * X i := by
  simp [radius, pderiv_X, Pi.single_apply, two_mul, Finset.sum_add_distrib]

private lemma eulerOp_radius_pow (n k : ℕ) :
    eulerOp (radius n ^ k) = C (2 * (k : ℝ)) * radius n ^ k := by
  have hr : eulerOp (radius n) = 2 * radius n := by
    simp only [eulerOp, pderiv_radius]
    rw [radius, Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ ↦ by ring
  induction k with
  | zero => simp [eulerOp]
  | succ k ih =>
    rw [pow_succ, eulerOp_mul, ih, hr, Nat.cast_succ]
    simp only [map_mul, map_add, map_ofNat, map_one]
    ring

private lemma eulerOp_sq (hF : WienerChaos d F) (hl : lap F = 0) :
    eulerOp (F ^ 2) = C (2 * (d : ℝ)) * F ^ 2 := by
  have h := hF.eig
  rw [ouL_apply, Finset.sum_sub_distrib] at h
  change lap F - eulerOp F = -((d : Poly n) * F) at h
  rw [hl, zero_sub, neg_inj] at h
  rw [sq, eulerOp_mul, h, map_mul, map_ofNat, map_natCast]
  ring

private lemma radius_ibp (P : Poly n) :
    gaussE n (radius n * P) = n * gaussE n P + gaussE n (eulerOp P) := by
  rw [radius, Finset.sum_mul, map_sum, eulerOp, map_sum]
  have hterm (i : Fin n) : gaussE n (X i * X i * P) =
      gaussE n P + gaussE n (X i * pderiv i P) := by
    rw [mul_assoc, (gaussE_isGaussianExpectation n).ibp, pderiv_mul, pderiv_X_self,
      one_mul, map_add]
  simp [hterm, Finset.sum_add_distrib]

private lemma tilted_moment (h : eulerOp F = C (2 * (d : ℝ)) * F)
    (hv : gaussE n F = 1) (k : ℕ) :
    gaussE n (radius n ^ k * F) = radialMoment (n + 2 * d) k := by
  induction k with
  | zero => simp [radialMoment, hv]
  | succ k ih =>
    have he : eulerOp (radius n ^ k * F) =
        C (2 * (d : ℝ) + 2 * (k : ℝ)) * (radius n ^ k * F) := by
      rw [eulerOp_mul, h, eulerOp_radius_pow, map_add]
      ring
    rw [pow_succ', mul_assoc, radius_ibp, he, C_mul_apply, ih, radialMoment]
    push_cast
    ring

/-- Every radial polynomial is orthogonal to a harmonic chaos of positive order. -/
lemma gaussE_radius_pow_mul (hF : WienerChaos d F) (hd : 0 < d) (hl : lap F = 0) (k : ℕ) :
    gaussE n (radius n ^ k * F) = 0 := by
  have he := hF.eig
  rw [ouL_apply, Finset.sum_sub_distrib] at he
  change lap F - eulerOp F = -((d : Poly n) * F) at he
  rw [hl, zero_sub, neg_inj] at he
  have hz := (gaussE_isGaussianExpectation n).ouL_eq_zero F
  rw [hF.eig, ← map_natCast (C : ℝ →+* Poly n) d, map_neg, C_mul_apply] at hz
  have h0 : gaussE n F = 0 := (mul_eq_zero.mp (neg_eq_zero.mp hz)).resolve_left (by positivity)
  induction k with
  | zero => simp [h0]
  | succ k ih =>
    rw [pow_succ', mul_assoc, radius_ibp, eulerOp_mul, he, eulerOp_radius_pow,
      show radius n ^ k * ((d : Poly n) * F) + F * (C (2 * (k : ℝ)) * radius n ^ k) =
        C ((d : ℝ) + 2 * k) * (radius n ^ k * F) by rw [map_add, map_natCast]; ring,
      C_mul_apply, ih, mul_zero, mul_zero, zero_add]

/-- The ordinary radial moments follow the dimension-`n` recursion. -/
lemma gaussE_radius_pow (n k : ℕ) : gaussE n (radius n ^ k) = radialMoment n k := by
  have h : eulerOp (1 : Poly n) = C (2 * ((0 : ℕ) : ℝ)) * 1 := by simp [eulerOp]
  simpa using tilted_moment (d := 0) h (gaussE_isGaussianExpectation n).one k

/-- Squaring a normalized harmonic chaos shifts the radial dimension by twice its order. -/
lemma gaussE_radius_pow_mul_sq (hF : WienerChaos d F) (hl : lap F = 0)
    (hv : gaussE n (F ^ 2) = 1) (k : ℕ) :
    gaussE n (radius n ^ k * F ^ 2) = radialMoment (n + 2 * d) k :=
  tilted_moment (eulerOp_sq hF hl) hv k

private lemma gam_radius_euler (P : Poly n) (k : ℕ) :
    gam (radius n ^ (k + 1)) P = C (2 * ((k : ℝ) + 1)) * (radius n ^ k * eulerOp P) := by
  simp only [gam, pderiv_pow, Nat.add_sub_cancel, pderiv_radius, eulerOp, Nat.cast_add,
    Nat.cast_one, map_mul, map_ofNat, map_add, map_natCast, map_one, Finset.mul_sum]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

/-- Squared gradient of a positive power of the squared radius. -/
lemma gam_radius_pow (n k : ℕ) :
    gam (radius n ^ (k + 1)) (radius n ^ (k + 1)) =
      C (4 * ((k : ℝ) + 1) ^ 2) * radius n ^ (2 * k + 1) := by
  rw [gam_radius_euler, eulerOp_radius_pow, Nat.cast_succ,
    show 2 * k + 1 = k + (k + 1) by omega, pow_add (radius n) k (k + 1)]
  simp only [map_mul, map_ofNat, map_pow]
  ring

/-- Mixed gradient with the square of a harmonic chaos. -/
lemma gam_radius_pow_sq (hF : WienerChaos d F) (hl : lap F = 0) (k : ℕ) :
    gam (radius n ^ (k + 1)) (F ^ 2) =
      C (4 * ((k : ℝ) + 1) * d) * (radius n ^ k * F ^ 2) := by
  rw [gam_radius_euler, eulerOp_sq hF hl]
  simp only [map_mul, map_ofNat]
  ring

end

end Chaos.Core.Radial
