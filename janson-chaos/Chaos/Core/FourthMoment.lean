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

/-- Pair the squared gradient with the square of a homogeneous chaos. -/
lemma gamma_fourth (hF : WienerChaos d F) :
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

/-- Removing the component along an eigenvector preserves the even spectral support.
Only summands with the same eigenvalue can have a nonzero component along it. -/
private lemma EvenModes.perp {G : MvPolynomial (Fin n) ℝ} {a : ℝ} (hG : EvenModes d G)
    (hF : ouL F = C a * F) :
    EvenModes d (G - C (gaussE n (F * G)) * F) := by
  obtain ⟨Z, hZ, rfl⟩ := hG
  refine ⟨fun j ↦ Z j - C (gaussE n (F * Z j)) * F, ?_, ?_⟩
  · intro j hj
    dsimp only
    by_cases h : a = -2 * ((j : ℝ) + 1)
    · rw [map_sub, ouL_C_mul, hF, h, hZ j hj]
      ring
    · rw [(gaussE_isGaussianExpectation n).ortho_eigen h hF (hZ j hj), map_zero, zero_mul,
        sub_zero, hZ j hj]
  · rw [Finset.mul_sum, map_sum, map_sum, Finset.sum_mul, Finset.sum_sub_distrib]

/-- The inner product of the centered squared gradient with `F` is `d E[F³] / 2`. -/
theorem WienerChaos.gamma_third (hF : WienerChaos d F) (hd : 0 < d) :
    gaussE n (F * (gam F F - C (d : ℝ))) = (d : ℝ) / 2 * gaussE n (F ^ 3) := by
  have hE := gaussE_isGaussianExpectation n
  have heig : ouL F = C (-(d : ℝ)) * F := by rw [hF.eig, map_neg, map_natCast, neg_mul]
  have h0 := hE.ouL_eq_zero F
  rw [heig, C_mul_apply] at h0
  have hz := (mul_eq_zero.mp h0).resolve_left (neg_ne_zero.mpr (by exact_mod_cast hd.ne'))
  have h := hE.ibp_ouL (F * F) F
  rw [heig, show F * F * (C (-(d : ℝ)) * F) = C (-(d : ℝ)) * F ^ 3 by ring,
    C_mul_apply, gam_mul_left, map_add] at h
  rw [mul_sub, map_sub, mul_comm F (C _), C_mul_apply, hz]
  linarith

/-- After projecting away `F`, the fourth-moment estimate uses only the part of the
fourth cumulant left after subtracting the skewness contribution. -/
theorem WienerChaos.gamma_perp_variance_le (hF : WienerChaos d F) (hd : 0 < d)
    (hV : gaussE n (F ^ 2) = 1) :
    gaussE n ((gam F F - C (d : ℝ) - C ((d : ℝ) / 2 * gaussE n (F ^ 3)) * F) ^ 2) ≤
      (d : ℝ) * (d - 1) * ((gaussE n (F ^ 4) - 3) / 3 - gaussE n (F ^ 3) ^ 2 / 2) := by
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
  let D := ((k + 1 : ℕ) : ℝ)
  let m := gaussE n (F ^ 3)
  let G := gam F F - C D
  let Q := F ^ 2 - 1
  have heig : ouL F = C (-D) * F := by rw [hF.eig, map_neg, map_natCast, neg_mul]
  have hFG : gaussE n (F * G) = D / 2 * m := hF.gamma_third hd
  have hFQ : gaussE n (F * Q) = m := by
    have hz := (gaussE_isGaussianExpectation n).ouL_eq_zero F
    rw [heig, C_mul_apply] at hz
    have h0 := (mul_eq_zero.mp hz).resolve_left (neg_ne_zero.mpr (show D ≠ 0 by
      unfold D; positivity))
    rw [show F * Q = F ^ 3 - F by unfold Q; ring, map_sub, h0, sub_zero]
  have hGQ : gaussE n (G * Q) = D * ((gaussE n (F ^ 4) - 3) / 3) := by
    unfold G Q D
    rw [show (gam F F - C ((k + 1 : ℕ) : ℝ)) * (F ^ 2 - 1) =
        gam F F * F ^ 2 - gam F F - C ((k + 1 : ℕ) : ℝ) * F ^ 2 + C ((k + 1 : ℕ) : ℝ) by ring,
      map_add, map_sub, map_sub, gamma_fourth hF, hF.gamma_mean hV, C_mul_apply, hV,
      (gaussE_isGaussianExpectation n).const]
    ring
  have hp : EvenModes k (G - C (D / 2 * m) * F) := by
    rw [← hFG]
    exact hG.perp heig
  have hpL : ouL (Q - C m * F) =
      2 * (G - C (D / 2 * m) * F) - C (2 * ((k : ℝ) + 1)) * (Q - C m * F) := by
    have h2 : (2 : MvPolynomial (Fin n) ℝ) * C (D / 2 * m) = C D * C m := by
      rw [← map_ofNat C 2, ← map_mul, ← map_mul]
      congr 1
      ring
    rw [map_sub, ouL_C_mul, heig, hL, mul_sub 2 G, ← mul_assoc 2 (C _) F, h2]
    unfold G Q D
    simp only [map_mul, map_add, map_neg, map_ofNat, map_natCast, map_one, Nat.cast_succ]
    ring
  refine (hp.variance_le hpL).trans_eq ?_
  rw [show (G - C (D / 2 * m) * F) * (Q - C m * F) =
      G * Q - C m * (F * G) - C (D / 2 * m) * (F * Q) + C (D / 2 * m * m) * F ^ 2 by
        rw [map_mul C (D / 2 * m) m]; ring,
    map_add, map_sub, map_sub, C_mul_apply, C_mul_apply, C_mul_apply, hGQ, hFG, hFQ, hV]
  unfold m D
  push_cast
  ring

/-- Skewness correction to the squared-gradient variance estimate, in any positive order. -/
theorem WienerChaos.gamma_variance_le_skew (hF : WienerChaos d F) (hd : 0 < d)
    (hV : gaussE n (F ^ 2) = 1) :
    gaussE n ((gam F F - C (d : ℝ)) ^ 2) ≤
      (d : ℝ) * (d - 1) / 3 * (gaussE n (F ^ 4) - 3) -
      d * ((d : ℝ) - 2) / 4 * gaussE n (F ^ 3) ^ 2 := by
  let G := gam F F - C (d : ℝ)
  let b := (d : ℝ) / 2 * gaussE n (F ^ 3)
  have h := hF.gamma_perp_variance_le hd hV
  rw [show (G - C b * F) ^ 2 = G ^ 2 - C (2 * b) * (F * G) + C (b ^ 2) * F ^ 2 by
      rw [map_mul C 2 b, map_ofNat, map_pow]; ring,
    map_add, map_sub, C_mul_apply, C_mul_apply, hV, hF.gamma_third hd] at h
  unfold G b at h
  linarith only [h]

/-- Fourth moment estimate for the variance of the squared gradient in every positive degree. -/
theorem WienerChaos.gamma_variance_le (hF : WienerChaos d F) (hd : 0 < d)
    (hV : gaussE n (F ^ 2) = 1) :
    gaussE n ((gam F F - C (d : ℝ)) ^ 2) ≤
      (d : ℝ) * (d - 1) / 3 * (gaussE n (F ^ 4) - 3) := by
  by_cases h : 2 ≤ d
  · refine (hF.gamma_variance_le_skew hd hV).trans (sub_le_self _ ?_)
    have hd' : (2 : ℝ) ≤ d := by exact_mod_cast h
    exact mul_nonneg (div_nonneg (mul_nonneg (by positivity) (sub_nonneg.mpr hd'))
      (by norm_num)) (sq_nonneg _)
  · have ho : Odd d := by rw [show d = 1 by omega]; exact odd_one
    have hz : gaussE n (F ^ 3) = 0 := by
      rw [gaussE_apply]
      simpa only [map_pow] using hF.integral_pow_odd_eq_zero ho (show Odd 3 by decide)
    simpa only [hz, zero_pow, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true,
      mul_zero, sub_zero] using hF.gamma_variance_le_skew hd hV

end

end Chaos.Core
