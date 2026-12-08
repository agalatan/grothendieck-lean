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

private def wickForm (A : Fin n → Fin n → ℝ) : MvPolynomial (Fin n) ℝ :=
  ∑ i, ∑ j, C (A i j) * (X i * X j - pderiv i (X j))

private lemma wickForm_pair (A : Fin n → Fin n → ℝ) (P : MvPolynomial (Fin n) ℝ) :
    gaussE n (wickForm A * P) =
      ∑ i, ∑ j, A i j * gaussE n (pderiv j (pderiv i P)) := by
  simp only [wickForm, Finset.sum_mul, map_sum, mul_assoc, C_mul_apply]
  refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
  have h := gaussE_isGaussianExpectation n
  rw [sub_mul, map_sub, mul_assoc, h.ibp, pderiv_mul, map_add, h.ibp]
  ring

private lemma wickForm_deriv (A : Fin n → Fin n → ℝ) (i : Fin n) :
    pderiv i (wickForm A) =
      (∑ j, C (A i j) * X j) + ∑ j, C (A j i) * X j := by
  have hc (j k : Fin n) : pderiv i (pderiv j (X k : MvPolynomial (Fin n) ℝ)) = 0 := by
    rw [pderiv_X, Pi.single_apply]
    split <;> simp
  simp only [wickForm, map_sum, map_sub, hc, sub_zero, pderiv_mul]
  simp [pderiv_X, Pi.single_apply, ite_mul, mul_ite, mul_add, Finset.sum_add_distrib]

private lemma wickForm_sq (A : Fin n → Fin n → ℝ) (hs : ∀ i j, A i j = A j i) :
    gaussE n (wickForm A ^ 2) = 2 * ∑ i, ∑ j, A i j ^ 2 := by
  rw [sq, wickForm_pair]
  simp only [Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
  rw [wickForm_deriv]
  simp [pderiv_X, Pi.single_apply, mul_ite,
    (gaussE_isGaussianExpectation n).const, hs j i]
  ring

private lemma hessian_ouL (P : MvPolynomial (Fin n) ℝ) (i j : Fin n) :
    gaussE n (pderiv j (pderiv i (ouL P))) = -2 * gaussE n (pderiv j (pderiv i P)) := by
  have h := (gaussE_isGaussianExpectation n).ouL_eq_zero (pderiv j (pderiv i P))
  simp only [ouL_pderiv, map_add] at h
  linarith

private lemma hessian_gamma (hF : WienerChaos d F) (hd : 2 < d) (i j : Fin n) :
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
  have h := hessian_ouL (F * F) i j
  have he : ouL (F * F) = C (2 : ℝ) * gam F F - C (2 * (d : ℝ)) * (F * F) := by
    rw [hF.ouL_sq, map_mul, map_ofNat, map_natCast]
  rw [he] at h
  simp only [map_sub, pderiv_C_mul, C_mul_apply, hsq] at h
  linarith only [h]

/-- For unit variance in order greater than two, the full matrix of gradient
second moments gives a dimension-free refinement of the skewness floor.
The matrix used here has trace equal to the chaos order. -/
theorem WienerChaos.fourth_cumulant_lower_gradient (hF : WienerChaos d F) (hd : 2 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    6 * ((d : ℝ) - 1) * (∑ i, ∑ j, gaussE n (MvPolynomial.pderiv i F * MvPolynomial.pderiv j F) ^ 2) ≤
      (d : ℝ) * (gaussE n (F ^ 4) - 3 - 3 / 2 * gaussE n (F ^ 3) ^ 2) := by
  let A := fun i j : Fin n ↦ gaussE n (MvPolynomial.pderiv i F * MvPolynomial.pderiv j F)
  let t := (d : ℝ) - 1
  let G := gam F F - C (d : ℝ) - C ((d : ℝ) / 2 * gaussE n (F ^ 3)) * F
  have hs : ∀ i j, A i j = A j i := fun i j ↦ by simp only [A, mul_comm]
  have hz (i j : Fin n) : gaussE n (MvPolynomial.pderiv j (MvPolynomial.pderiv i F)) = 0 := by
    have he := hessian_ouL F i j
    rw [show ouL F = C (-(d : ℝ)) * F by rw [hF.eig, map_neg, map_natCast, neg_mul],
      pderiv_C_mul, pderiv_C_mul, C_mul_apply] at he
    have hd' : (2 : ℝ) < d := by exact_mod_cast hd
    exact (mul_eq_zero.mp (show ((d : ℝ) - 2) * gaussE n (MvPolynomial.pderiv j (MvPolynomial.pderiv i F)) = 0
      by linarith only [he])).resolve_left (sub_ne_zero.mpr hd'.ne')
  have hp : gaussE n (wickForm A * G) = 2 * t * ∑ i, ∑ j, A i j ^ 2 := by
    rw [wickForm_pair]
    simp only [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
    simp only [G, map_sub, pderiv_C, map_zero, pderiv_C_mul, C_mul_apply, hz,
      hessian_gamma hF hd, t, A]
    ring
  have h := gaussE_mul_self_nonneg (G - C t * wickForm A)
  rw [← sq] at h
  rw [show (G - C t * wickForm A) ^ 2 = G ^ 2 - C (2 * t) * (wickForm A * G) +
      C (t ^ 2) * wickForm A ^ 2 by rw [map_mul, map_ofNat, map_pow]; ring,
    map_add, map_sub, C_mul_apply, C_mul_apply, hp, wickForm_sq A hs] at h
  have hu := hF.gamma_perp_variance_le (by omega) hv
  have ht : 0 < (d : ℝ) - 1 := by
    have : (2 : ℝ) < d := by exact_mod_cast hd
    linarith
  apply le_of_mul_le_mul_left _ ht
  unfold G t A at h
  linarith only [h, hu]

end Chaos.Core
