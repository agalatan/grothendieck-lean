import Chaos.Core.Gaussian

/-!
# Gaussian gradient energy for polynomials of bounded degree

Commute each partial derivative with the Ornstein–Uhlenbeck generator to
reduce the bound by one degree. The argument allows arbitrary lower terms.

Agent-ID: codex-15dd · #1122
-/

open MvPolynomial

namespace Chaos.Core

private lemma energy_le_of_ouL {n : ℕ} (P : MvPolynomial (Fin n) ℝ) {t : ℝ} (ht : 0 < t)
    (hL : gaussE n (ouL P * ouL P) ≤ t * gaussE n (gam P P)) :
    gaussE n (gam P P) ≤ t * gaussE n (P * P) := by
  have hs := gaussE_mul_self_nonneg (ouL P + C t * P)
  rw [show (ouL P + C t * P) * (ouL P + C t * P) =
      ouL P * ouL P + C (2 * t) * (P * ouL P) + C (t ^ 2) * (P * P) by
        rw [map_mul, map_ofNat, map_pow]; ring,
    map_add, map_add, C_mul_apply, C_mul_apply, (gaussE_isGaussianExpectation n).ibp_ouL P P] at hs
  apply le_of_mul_le_mul_left _ ht
  linarith only [hs, hL]

/-- The expected squared gradient of a polynomial of degree at most `k` is at most
`k` times its Gaussian second moment. -/
theorem gaussE_energy_le {n k : ℕ} (P : MvPolynomial (Fin n) ℝ) (hp : P.totalDegree ≤ k) :
    gaussE n (gam P P) ≤ (k : ℝ) * gaussE n (P * P) := by
  induction k generalizing P with
  | zero =>
    rw [eq_C_of_totalDegree_eq_zero (Nat.eq_zero_of_le_zero hp), gam_C_left, map_zero,
      Nat.cast_zero, zero_mul]
  | succ k ih =>
    rw [Nat.cast_succ]
    apply energy_le_of_ouL P (by positivity)
    have hE := gaussE_isGaussianExpectation n
    -- Each coordinate contributes the derivative's second moment plus its energy.
    rw [hE.ibp_ouL, gam_comm (ouL P) P]
    unfold gam
    rw [map_sum, map_sum, ← Finset.sum_neg_distrib, Finset.mul_sum]
    refine Finset.sum_le_sum fun i _ ↦ ?_
    have hi := hE.ibp_ouL (pderiv i P) (pderiv i P)
    rw [ouL_pderiv, mul_add, map_add] at hi
    have hd := ih (pderiv i P) ((totalDegree_pderiv_le i P).trans (by omega))
    linarith only [hi, hd]

/-- Keeping the projection onto one normalized eigenfunction strengthens the
degree bound by the difference of the two orders times its squared coefficient. -/
theorem WienerChaos.energy_le_perp {n k d : ℕ} {F : MvPolynomial (Fin n) ℝ}
    (hF : WienerChaos d F) (hv : gaussE n (F ^ 2) = 1) (hd : d ≤ k)
    (P : MvPolynomial (Fin n) ℝ) (hp : P.totalDegree ≤ k) :
    gaussE n (gam P P) + ((k : ℝ) - d) * gaussE n (P * F) ^ 2 ≤
      k * gaussE n (P * P) := by
  let a := gaussE n (P * F)
  have he (Q : MvPolynomial (Fin n) ℝ) : gaussE n (gam Q F) = d * gaussE n (Q * F) := by
    have h := (gaussE_isGaussianExpectation n).ibp_ouL Q F
    rw [hF.eig, show Q * -((d : MvPolynomial (Fin n) ℝ) * F) =
      -(C (d : ℝ) * (Q * F)) by rw [map_natCast]; ring, map_neg, C_mul_apply] at h
    exact (neg_inj.mp h).symm
  have h := gaussE_energy_le (k := k) (P - C a * F)
    ((totalDegree_sub _ _).trans (max_le hp ((totalDegree_mul _ _).trans
      (by rw [totalDegree_C, zero_add]; exact hF.deg.trans hd))))
  rw [gam_sub_left, gam_sub_right, gam_sub_right, gam_comm P (C a * F), gam_C_mul_left,
    gam_C_mul_left, gam_comm F (C a * F), gam_C_mul_left, gam_comm F P,
    show (P - C a * F) * (P - C a * F) =
      P * P - C (2 * a) * (P * F) + C (a ^ 2) * (F ^ 2) by
        rw [map_mul, map_ofNat, map_pow]; ring] at h
  simp only [map_add, map_sub, C_mul_apply, he, ← sq F, hv] at h
  unfold a at h
  linarith only [h]

end Chaos.Core
