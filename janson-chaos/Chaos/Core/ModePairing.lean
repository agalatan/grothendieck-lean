import Chaos.Core.FourthMoment

/-!
# Recovering square modes from mean derivatives

Contract the mean derivative tensors of two polynomials and divide by the factorial of
the order. Gaussian integration by parts identifies this scalar with the inner product
of their components at that order. No choice of a Hermite basis enters the formulas.
-/

open MvPolynomial
noncomputable section

namespace Chaos.Core

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

/-- The inner product of the mean derivative tensors of order k, divided by k!. -/
def modePair : ℕ → MvPolynomial (Fin n) ℝ → MvPolynomial (Fin n) ℝ → ℝ
  | 0, P, Q => gaussE n P * gaussE n Q
  | k + 1, P, Q => (∑ i, modePair k (pderiv i P) (pderiv i Q)) / ((k : ℝ) + 1)

private lemma modePair_zero (k : ℕ) (Q : MvPolynomial (Fin n) ℝ) :
    modePair k 0 Q = 0 := by
  induction k generalizing Q with
  | zero => simp [modePair]
  | succ k ih => simp [modePair, ih]

private lemma modePair_sum (k : ℕ) (s : Finset ℕ) (Z : ℕ → MvPolynomial (Fin n) ℝ)
    (Q : MvPolynomial (Fin n) ℝ) :
    modePair k (∑ j ∈ s, Z j) Q = ∑ j ∈ s, modePair k (Z j) Q := by
  induction k generalizing Z Q with
  | zero => simp [modePair, map_sum, Finset.sum_mul]
  | succ k ih =>
    simp only [modePair, map_sum, ih, ← Finset.sum_div]
    rw [Finset.sum_comm]

/-- Testing against a pure order extracts exactly that order's inner product. -/
theorem WienerChaos.modePair_eq (hF : WienerChaos d F) (k : ℕ)
    (P : MvPolynomial (Fin n) ℝ) :
    modePair k F P = if k = d then gaussE n (F * P) else 0 := by
  have hE := gaussE_isGaussianExpectation n
  induction d generalizing k F P with
  | zero =>
    rw [eq_C_of_totalDegree_eq_zero (Nat.eq_zero_of_le_zero hF.deg)]
    cases k with
    | zero => simp only [modePair, hE.const, C_mul_apply, ↓reduceIte]
    | succ k => simp [modePair, modePair_zero]
  | succ d ih =>
    have he : ouL F = C (-((d + 1 : ℕ) : ℝ)) * F := by
      rw [hF.eig, map_neg, map_natCast, neg_mul]
    cases k with
    | zero =>
      have hz := hE.ouL_eq_zero F
      rw [he, C_mul_apply] at hz
      have hf := (mul_eq_zero.mp hz).resolve_left (neg_ne_zero.mpr (by positivity))
      simp [modePair, hf]
    | succ k =>
      simp only [modePair, ih (hF.pderiv _), Nat.succ.injEq]
      by_cases hk : k = d
      · subst k
        simp only [↓reduceIte, ← map_sum]
        change gaussE n (gam F P) / _ = _
        have h := hE.ibp_ouL P F
        rw [he, mul_left_comm, C_mul_apply, mul_comm P F, gam_comm, Nat.cast_succ] at h
        rw [div_eq_iff (by positivity : (d : ℝ) + 1 ≠ 0)]
        linarith
      · simp [hk]

/-- The two spectral moments of the centered square, using only mean derivatives.
The first controls the excess fourth moment and the second is the variance of Γ. -/
theorem WienerChaos.square_mode_moments (hF : WienerChaos d F)
    (hv : gaussE n (F ^ 2) = 1) :
    let Q := F ^ 2 - 1
    let a := fun j : ℕ ↦ modePair (2 * (j + 1)) Q Q
    (d : ℝ) / 3 * (gaussE n (F ^ 4) - 3) =
        ∑ j ∈ Finset.range d, ((d : ℝ) - (j + 1)) * a j ∧
    gaussE n ((gam F F - C (d : ℝ)) ^ 2) =
        ∑ j ∈ Finset.range d, ((d : ℝ) - (j + 1)) ^ 2 * a j := by
  let Q := F ^ 2 - 1
  let G := gam F F - C (d : ℝ)
  let w := fun j : ℕ ↦ (d : ℝ) - (j + 1)
  have hE := gaussE_isGaussianExpectation n
  obtain ⟨Z, hz, heq⟩ := hF.centered_square_decomposition
  rw [hv, map_one] at heq
  have hL : ouL Q = 2 * G - C (2 * (d : ℝ)) * Q := by
    have h1 : ouL (1 : MvPolynomial (Fin n) ℝ) = 0 := by
      simpa using (ouL_C (ι := Fin n) 1)
    unfold Q G
    rw [map_sub, h1, sq, hF.ouL_sq, map_mul, map_ofNat, map_natCast]
    ring
  have hZ (j : ℕ) (hj : j ∈ Finset.range d) :
      ouL (Z j) = C (-2 * ((j : ℝ) + 1)) * Z j := by
    rw [(hz j hj).eig]
    simp only [map_mul, map_add, map_natCast, map_ofNat, map_neg, map_one, Nat.cast_add,
      Nat.cast_one, Nat.cast_mul, Nat.cast_ofNat]
    ring
  have hG : G = ∑ j ∈ Finset.range d, C (w j) * Z j := by
    have h : ouL Q = ∑ j ∈ Finset.range d, C (-2 * ((j : ℝ) + 1)) * Z j := by
      unfold Q
      rw [heq, map_sum]
      exact Finset.sum_congr rfl hZ
    have ht : 2 * G = 2 * ∑ j ∈ Finset.range d, C (w j) * Z j := by
      rw [show 2 * G = ouL Q + C (2 * (d : ℝ)) * Q by rw [hL]; ring, h, show Q = _ from heq, Finset.mul_sum,
        ← Finset.sum_add_distrib, Finset.mul_sum]
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      simp only [w, map_sub, map_mul, map_add, map_neg, map_ofNat, map_one]
      ring
    exact mul_left_cancel₀ (by norm_num : (2 : MvPolynomial (Fin n) ℝ) ≠ 0) ht
  have hp (j : ℕ) (hj : j ∈ Finset.range d) :
      modePair (2 * (j + 1)) Q Q = gaussE n (Z j * Q) := by
    conv_lhs => arg 2; rw [show Q = _ from heq]
    rw [modePair_sum, Finset.sum_eq_single_of_mem j hj]
    · simp only [(hz j hj).modePair_eq, ↓reduceIte]
    · intro k hk hkj
      rw [(hz k hk).modePair_eq, ite_eq_right (by omega)]
  have hg (j : ℕ) (hj : j ∈ Finset.range d) :
      gaussE n (Z j * G) = w j * gaussE n (Z j * Q) := by
    have h : gaussE n (Z j * ouL Q) = gaussE n (Q * ouL (Z j)) := by
      rw [hE.ibp_ouL, hE.ibp_ouL, gam_comm]
    rw [hL, hZ j hj, mul_sub, mul_left_comm (Z j) 2, mul_left_comm (Z j) (C _),
      mul_left_comm Q (C _), mul_comm Q (Z j), map_sub, ofNat_mul_apply,
      C_mul_apply, C_mul_apply] at h
    unfold w
    linarith
  have hs (P : MvPolynomial (Fin n) ℝ) :
      gaussE n (G * P) = ∑ j ∈ Finset.range d, w j * gaussE n (Z j * P) := by
    rw [hG, Finset.sum_mul, map_sum]
    simp only [mul_assoc, C_mul_apply]
  have hq : gaussE n (G * Q) = (d : ℝ) / 3 * (gaussE n (F ^ 4) - 3) := by
    rw [show G * Q = gam F F * F ^ 2 - gam F F - C (d : ℝ) * F ^ 2 + C (d : ℝ) by
      unfold G Q; ring, map_add, map_sub, map_sub, gamma_fourth hF, hF.gamma_mean hv,
      C_mul_apply, hv, hE.const]
    ring
  dsimp only
  constructor
  · rw [← hq, hs Q]
    exact Finset.sum_congr rfl fun j hj ↦ by rw [hp j hj]
  · rw [sq, hs G]
    exact Finset.sum_congr rfl fun j hj ↦ by rw [hp j hj, hg j hj, sq, mul_assoc]

/-- For quartics the sixth-order component cancels when subtracting the first moment.
The two remaining terms are contractions of mean Hessians and fourth derivatives. -/
theorem WienerChaos.gamma_variance_quartic {F : MvPolynomial (Fin n) ℝ}
    (hF : WienerChaos 4 F) (hv : gaussE n (F ^ 2) = 1) :
    let Q := F ^ 2 - 1
    gaussE n ((gam F F - C (4 : ℝ)) ^ 2) = 4 / 3 * (gaussE n (F ^ 4) - 3) +
      6 * modePair 2 Q Q + 2 * modePair 4 Q Q := by
  obtain ⟨h₁, h₂⟩ := hF.square_mode_moments hv
  norm_num [Finset.sum_range_succ] at h₁ h₂
  dsimp only
  linarith only [h₁, h₂]

end Chaos.Core
