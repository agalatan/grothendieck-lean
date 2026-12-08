import Chaos.Core.Gaussian

/-!
# Fourth moment bound for the carré du champ in every degree

For a variance-one chaos polynomial of degree `d`, the variance of its squared gradient is
bounded by `d(d−1)/3` times its fourth cumulant. We construct the even spectral decomposition of
the centered square by induction on `d`. Only finite-dimensional polynomial identities and
Gaussian integration by parts are used.
-/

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

private lemma gamma_fourth (hF : WienerChaos d F) :
    gaussE n (gam F F * F ^ 2) = (d : ℝ) / 3 * gaussE n (F ^ 4) := by
  have h := (gaussE_isGaussianExpectation n).ibp_ouL (F * F * F) F
  rw [hF.eig, gam_mul_left, gam_mul_left,
    show F * F * F * -((d : MvPolynomial (Fin n) ℝ) * F) =
      -(C (d : ℝ) * F ^ 4) by simp only [map_natCast]; ring,
    show F * F * gam F F + F * (F * gam F F + F * gam F F) =
      3 * (gam F F * F ^ 2) by ring, map_neg, C_mul_apply, ofNat_mul_apply] at h
  linarith

/-- A sum of eigenvectors with eigenvalues −2, −4, …, −2d. -/
private def EvenModes (d : ℕ) (P : MvPolynomial (Fin n) ℝ) : Prop :=
  ∃ Z : ℕ → MvPolynomial (Fin n) ℝ,
    (∀ j ∈ Finset.range d, ouL (Z j) = C (-2 * ((j : ℝ) + 1)) * Z j) ∧
    P = ∑ j ∈ Finset.range d, Z j

private lemma EvenModes.sum (P : Fin n → MvPolynomial (Fin n) ℝ)
    (hP : ∀ i, EvenModes d (P i)) : EvenModes d (∑ i, P i) := by
  unfold EvenModes at hP
  choose Z hZ heq using hP
  refine ⟨fun j ↦ ∑ i, Z i j, ?_, ?_⟩
  · intro j hj
    rw [map_sum, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ ↦ hZ i j hj
  · simp_rw [heq]
    exact Finset.sum_comm

/-- Invert the shifted generator on the lower modes. The residual is the top eigenvector. -/
private lemma EvenModes.extend {P G : MvPolynomial (Fin n) ℝ} (hG : EvenModes d G)
    (hL : ouL P = 2 * G - C (2 * ((d : ℝ) + 1)) * P) : EvenModes (d + 1) P := by
  obtain ⟨Z, hZ, heq⟩ := hG
  let W (j : ℕ) := C (((d : ℝ) - j)⁻¹) * Z j
  let S := ∑ j ∈ Finset.range d, W j
  have hW (j : ℕ) (hj : j ∈ Finset.range d) :
      ouL (W j) = C (-2 * ((j : ℝ) + 1)) * W j := by
    dsimp only [W]
    rw [ouL_C_mul, hZ j hj]
    ring
  have hS : ouL S + C (2 * ((d : ℝ) + 1)) * S = 2 * G := by
    dsimp only [S]
    rw [map_sum, Finset.mul_sum, ← Finset.sum_add_distrib, heq, Finset.mul_sum]
    refine Finset.sum_congr rfl fun j hj ↦ ?_
    have hne : (d : ℝ) - j ≠ 0 := sub_ne_zero.mpr (ne_of_gt (by
      exact_mod_cast Finset.mem_range.mp hj))
    rw [hW j hj, ← add_mul, ← map_add]
    dsimp only [W]
    rw [← mul_assoc, ← map_mul, show (-2 * ((j : ℝ) + 1) + 2 * ((d : ℝ) + 1)) *
        ((d : ℝ) - j)⁻¹ = 2 by field_simp; ring, map_ofNat]
  have htop : ouL (P - S) = C (-2 * ((d : ℝ) + 1)) * (P - S) := by
    rw [map_sub, hL, ← hS, neg_mul, map_neg]
    ring
  refine ⟨fun j ↦ if j = d then P - S else W j, ?_, ?_⟩
  · intro j hj
    by_cases h : j = d
    · subst j
      simpa only [↓reduceIte] using htop
    · simpa only [h, ↓reduceIte] using
        hW j (Finset.mem_range.mpr (by have := Finset.mem_range.mp hj; omega))
  · simp only [Finset.sum_range_succ, ↓reduceIte]
    have hs : (∑ j ∈ Finset.range d, if j = d then P - S else W j) = S :=
      Finset.sum_congr rfl fun j hj ↦ by simp only [(Finset.mem_range.mp hj).ne, ↓reduceIte]
    rw [hs]
    ring

private lemma centered_gamma_modes
    (hF : WienerChaos (d + 1) F)
    (ih : ∀ {P : MvPolynomial (Fin n) ℝ}, WienerChaos d P →
      EvenModes d (P ^ 2 - C (gaussE n (P ^ 2)))) :
    EvenModes d (gam F F - C (gaussE n (gam F F))) := by
  have h := EvenModes.sum (d := d)
    (fun i ↦ pderiv i F ^ 2 - C (gaussE n (pderiv i F ^ 2)))
    (fun i ↦ ih (hF.pderiv i))
  simpa only [Finset.sum_sub_distrib, gam, map_sum, sq] using h

private lemma centered_square_modes (hF : WienerChaos d F) :
    EvenModes d (F ^ 2 - C (gaussE n (F ^ 2))) := by
  induction d generalizing F with
  | zero =>
    have h : F ^ 2 = C (constantCoeff F ^ 2) := by
      rw [map_pow, ← eq_C_of_totalDegree_eq_zero (Nat.eq_zero_of_le_zero hF.deg)]
    refine ⟨fun _ ↦ 0, by simp, ?_⟩
    rw [h, (gaussE_isGaussianExpectation n).const]
    simp
  | succ d ih =>
    apply (centered_gamma_modes hF ih).extend
    rw [map_sub, ouL_C, sub_zero, gamma_expectation hF, sq, hF.ouL_sq]
    simp only [map_mul, map_natCast, map_add, map_one, map_ofNat, Nat.cast_add, Nat.cast_one]
    ring

/-- The nonconstant components of the square lie in the even chaoses from 2 through 2d. -/
theorem WienerChaos.centered_square_decomposition (hF : WienerChaos d F) :
    ∃ Z : ℕ → MvPolynomial (Fin n) ℝ,
      (∀ j ∈ Finset.range d, WienerChaos (2 * (j + 1)) (Z j)) ∧
      F ^ 2 - C (gaussE n (F ^ 2)) = ∑ j ∈ Finset.range d, Z j := by
  obtain ⟨Z, hZ, heq⟩ := centered_square_modes hF
  refine ⟨Z, ?_, heq⟩
  intro j hj
  by_cases h : Z j = 0
  · rw [h]
    exact WienerChaos.zero _
  have heig : ouL (Z j) = -(((2 * (j + 1) : ℕ) : MvPolynomial (Fin n) ℝ) * Z j) := by
    rw [hZ j hj]
    simp only [map_mul, map_add, map_natCast, map_ofNat, map_neg, map_one, Nat.cast_add,
      Nat.cast_one, Nat.cast_mul, Nat.cast_ofNat]
    ring
  exact ⟨(totalDegree_eq_of_ouL_eig heig h).le, heig⟩

private lemma EvenModes.variance_le {Q G : MvPolynomial (Fin n) ℝ}
    (hG : EvenModes d G) (hL : ouL Q = 2 * G - C (2 * ((d : ℝ) + 1)) * Q) :
    gaussE n (G ^ 2) ≤ (d : ℝ) * gaussE n (G * Q) := by
  obtain ⟨Z, hZ, heq⟩ := hG
  have hE := gaussE_isGaussianExpectation n
  have hpair (j : ℕ) (hj : j ∈ Finset.range d) :
      gaussE n (Z j * G) = ((d : ℝ) - j) * gaussE n (Z j * Q) := by
    have h : gaussE n (Z j * ouL Q) = gaussE n (Q * ouL (Z j)) := by
      rw [hE.ibp_ouL, hE.ibp_ouL, gam_comm]
    rw [hL, hZ j hj,
      show Z j * (2 * G - C (2 * ((d : ℝ) + 1)) * Q) =
        2 * (Z j * G) - C (2 * ((d : ℝ) + 1)) * (Z j * Q) by ring,
      show Q * (C (-2 * ((j : ℝ) + 1)) * Z j) =
        C (-2 * ((j : ℝ) + 1)) * (Z j * Q) by ring,
      map_sub, ofNat_mul_apply, C_mul_apply, C_mul_apply] at h
    linarith
  have hnonneg (j : ℕ) (hj : j ∈ Finset.range d) : 0 ≤ gaussE n (Z j * G) := by
    rw [heq, Finset.mul_sum, map_sum, Finset.sum_eq_single_of_mem j hj]
    · exact gaussE_mul_self_nonneg _
    · intro k hk hkj
      apply hE.ortho_eigen _ (hZ j hj) (hZ k hk)
      intro he
      have hcast : (k : ℝ) = j := by linarith
      exact hkj (by exact_mod_cast hcast)
  calc
    gaussE n (G ^ 2) = ∑ j ∈ Finset.range d, gaussE n (Z j * G) := by
      rw [sq, ← map_sum, ← Finset.sum_mul, ← heq]
    _ ≤ ∑ j ∈ Finset.range d, (d : ℝ) * gaussE n (Z j * Q) := by
      refine Finset.sum_le_sum fun j hj ↦ ?_
      have h := hnonneg j hj
      rw [hpair j hj] at h ⊢
      have hpos : 0 < (d : ℝ) - j := sub_pos.mpr (by exact_mod_cast Finset.mem_range.mp hj)
      exact mul_le_mul_of_nonneg_right (sub_le_self _ (Nat.cast_nonneg _))
        (nonneg_of_mul_nonneg_right h hpos)
    _ = (d : ℝ) * gaussE n (G * Q) := by
      rw [← Finset.mul_sum, ← map_sum, ← Finset.sum_mul, ← heq]

/-- Fourth moment estimate for the variance of the squared gradient in every positive degree. -/
theorem WienerChaos.gamma_variance_le (hF : WienerChaos d F) (hd : 0 < d)
    (hV : gaussE n (F ^ 2) = 1) :
    gaussE n ((gam F F - C (d : ℝ)) ^ 2) ≤
      (d : ℝ) * (d - 1) / 3 * (gaussE n (F ^ 4) - 3) := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hd.ne'
  have hG := centered_gamma_modes hF (fun h ↦ centered_square_modes h)
  rw [hF.gamma_mean hV] at hG
  have hL : ouL (F ^ 2 - 1) = 2 * (gam F F - C ((k + 1 : ℕ) : ℝ)) -
      C (2 * ((k : ℝ) + 1)) * (F ^ 2 - 1) := by
    have h1 : ouL (1 : MvPolynomial (Fin n) ℝ) = 0 := by simpa using
      (ouL_C (ι := Fin n) 1)
    rw [map_sub, h1, sq, hF.ouL_sq]
    simp only [map_mul, map_add, map_natCast, map_ofNat, map_one, Nat.cast_succ]
    ring
  have h := hG.variance_le hL
  rw [show (gam F F - C ((k + 1 : ℕ) : ℝ)) * (F ^ 2 - 1) =
      gam F F * F ^ 2 - gam F F - C ((k + 1 : ℕ) : ℝ) * F ^ 2 + C ((k + 1 : ℕ) : ℝ) by ring,
    map_add, map_sub, map_sub, gamma_fourth hF, hF.gamma_mean hV, C_mul_apply, hV,
    (gaussE_isGaussianExpectation n).const] at h
  refine h.trans_eq ?_
  push_cast
  ring

end

end Chaos.Core
