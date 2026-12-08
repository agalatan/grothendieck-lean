import Chaos.Core.Gaussian

/-!
# A radial bound for every order of Wiener chaos

Under the probability measure with density `F² / E[F²]`, the mean squared radius
increases by twice the chaos order. Bounding its variance under both measures
controls their affinity `E[|F|] / √E[F²]`. This yields the sharp Gaussian
comparison in a range of dimensions that grows with the chaos order.
-/

open MeasureTheory MvPolynomial

namespace Chaos.Core

noncomputable section

namespace Radial

variable {n : ℕ}

/-- Real polynomials in the ambient Gaussian coordinates. -/
abbrev Poly (n : ℕ) := MvPolynomial (Fin n) ℝ

/-- Squared Euclidean radius. -/
def radius (n : ℕ) : Poly n := ∑ i : Fin n, X i * X i

/-- Squared radius centered at `b`. -/
def shifted (n : ℕ) (b : ℝ) : Poly n := radius n - C b

private def dil (P : Poly n) : Poly n := ∑ i : Fin n, X i * pderiv i P

/-- Polynomial Laplacian. -/
def lap (P : Poly n) : Poly n := ∑ i : Fin n, pderiv i (pderiv i P)

private lemma dil_mul (P Q : Poly n) :
    dil (P * Q) = P * dil Q + Q * dil P := by
  simp only [dil, pderiv_mul, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

private lemma dil_eig {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    dil F = C k * F + lap F := by
  rw [ouL_apply, Finset.sum_sub_distrib, map_neg, neg_mul] at h
  change lap F - dil F = -(C k * F) at h
  linear_combination -h

private lemma lap_eig {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    ouL (lap F) = C (-(k - 2)) * lap F := by
  rw [lap, map_sum, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [ouL_pderiv, ouL_pderiv, h, pderiv_C_mul, map_add, pderiv_C_mul]
  rw [map_neg, map_neg, map_sub, map_ofNat]
  ring

private lemma radius_deriv (i : Fin n) : pderiv i (radius n) = 2 * X i := by
  simp [radius, pderiv_X, Pi.single_apply, two_mul, Finset.sum_add_distrib]

private lemma dil_shifted (b : ℝ) : dil (shifted n b) = 2 * radius n := by
  simp only [dil, shifted, map_sub, pderiv_C, sub_zero, radius_deriv]
  rw [radius, Finset.mul_sum]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

private lemma ibp (P : Poly n) (b : ℝ) :
    gaussE n (shifted n b * P) = ((n : ℝ) - b) * gaussE n P + gaussE n (dil P) := by
  rw [shifted, sub_mul, map_sub, C_mul_apply]
  have h : gaussE n (radius n * P) = n * gaussE n P + gaussE n (dil P) := by
    rw [radius, Finset.sum_mul, map_sum, dil, map_sum]
    have hterm (i : Fin n) : gaussE n (X i * X i * P) =
        gaussE n P + gaussE n (X i * pderiv i P) := by
      rw [mul_assoc, (gaussE_isGaussianExpectation n).ibp, pderiv_mul, pderiv_X_self,
        one_mul, map_add]
    simp [hterm, Finset.sum_add_distrib]
  rw [h]
  ring

private lemma ortho {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    gaussE n (F * lap F) = 0 :=
  (gaussE_isGaussianExpectation n).ortho_eigen (by linarith : -k ≠ -(k - 2)) h (lap_eig h)

private lemma first {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    gaussE n (F * dil F) = k * gaussE n (F * F) := by
  rw [dil_eig h, mul_add, mul_left_comm F, map_add, C_mul_apply, ortho h, add_zero]

/-- The squared-chaos tilt centers the squared radius at the dimension plus twice the order. -/
lemma center {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    gaussE n (shifted n (n + 2 * k) * (F * F)) = 0 := by
  rw [ibp, dil_mul, map_add, first h]
  ring

private lemma radial_mean {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    gaussE n (radius n * (F * F)) = (n + 2 * k) * gaussE n (F * F) := by
  have hc := center h
  rwa [shifted, sub_mul, map_sub, C_mul_apply, sub_eq_zero] at hc

private lemma mixed {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    gaussE n (shifted n (n + 2 * k) * (F * lap F)) = gaussE n (lap F * lap F) := by
  have h4 : gaussE n (F * lap (lap F)) = 0 :=
    (gaussE_isGaussianExpectation n).ortho_eigen
      (by linarith : -k ≠ -(k - 2 - 2)) h (lap_eig (lap_eig h))
  rw [ibp, ortho h, dil_mul, dil_eig (lap_eig h), dil_eig h, mul_add, mul_add,
    mul_left_comm F, mul_left_comm (lap F), mul_comm (lap F) F,
    map_add, map_add, map_add, C_mul_apply, C_mul_apply, ortho h, h4]
  ring

/-- Under the squared-chaos tilt, the radial variance splits into a universal term
and a nonnegative correction from the Laplacian. -/
lemma variance {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    gaussE n (shifted n (n + 2 * k) ^ 2 * (F * F)) =
      2 * (n + 2 * k) * gaussE n (F * F) + 2 * gaussE n (lap F * lap F) := by
  let B := shifted n (n + 2 * k)
  have he : dil (B * (F * F)) =
      C 2 * (radius n * (F * F)) + C (2 * k) * (B * (F * F)) + C 2 * (B * (F * lap F)) := by
    rw [dil_mul, dil_mul, dil_eig h, dil_shifted, map_mul, map_ofNat]
    ring
  rw [sq, mul_assoc, ibp, he, map_add, map_add, C_mul_apply, C_mul_apply, C_mul_apply,
    radial_mean h, center h, mixed h]
  ring

/-- Second radial moment of the gradient energy of an OU eigenfunction. -/
lemma radial_gradient {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    gaussE n (radius n * gam F F) = (n + 2 * k - 2) * k * gaussE n (F * F) := by
  have hr : gam (radius n) F = C 2 * dil F := by
    simp only [gam, radius_deriv, map_ofNat, dil, Finset.mul_sum, mul_assoc]
  have hi := (gaussE_isGaussianExpectation n).ibp_ouL (radius n * F) F
  rw [h, gam_mul_left, hr, mul_left_comm F, map_add, C_mul_apply, first h,
    show radius n * F * (C (-k) * F) = C (-k) * (radius n * (F * F)) by ring,
    C_mul_apply, radial_mean h] at hi
  linarith

/-- Bound the Laplacian correction using the pointwise Cauchy–Schwarz inequality
`(x · ∇F)² ≤ |x|² |∇F|²` and the weighted gradient energy. -/
private lemma lap_bound {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    gaussE n (lap F * lap F) ≤ k * (n + k - 2) * gaussE n (F * F) := by
  have hd : gaussE n (dil F * dil F) ≤ gaussE n (radius n * gam F F) := by
    apply integral_mono (integrable_eval _) (integrable_eval _)
    intro x
    simp only [dil, gam, radius, map_mul, map_sum, map_pow, eval_X, ← sq]
    exact Finset.sum_mul_sq_le_sq_mul_sq Finset.univ x (fun i ↦ eval x (pderiv i F))
  have hs : dil F * dil F =
      C (k ^ 2) * (F * F) + C (2 * k) * (F * lap F) + lap F * lap F := by
    rw [dil_eig h, map_pow, map_mul, map_ofNat]
    ring
  rw [hs, map_add, map_add, C_mul_apply, C_mul_apply, ortho h, radial_gradient h] at hd
  linarith

private lemma variance_le {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    gaussE n (shifted n (n + 2 * k) ^ 2 * (F * F)) ≤
      (2 * n + 2 * k * (n + k)) * gaussE n (F * F) := by
  rw [variance h]
  linarith [lap_bound h]

/-- The centered squared radius has mean zero and variance twice the dimension. -/
lemma shift_moments (n : ℕ) :
    gaussE n (shifted n n) = 0 ∧ gaussE n (shifted n n ^ 2) = 2 * n := by
  have h : ouL (1 : Poly n) = C (-(0 : ℝ)) * 1 := by
    simp [ouL_apply]
  have hc := center h
  have hv := variance h
  simp only [lap, pderiv_one, map_zero, Finset.sum_const_zero,
    mul_zero, add_zero, mul_one, (gaussE_isGaussianExpectation n).one] at hc hv
  exact ⟨hc, hv⟩

/-- The first radial shift cannot bridge an eigenvalue gap of four. -/
private lemma mixed_lap_twice {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    gaussE n (shifted n (n + 2 * k) * (F * lap (lap F))) = 0 := by
  have he := gaussE_isGaussianExpectation n
  have h₂ := lap_eig (lap_eig h)
  have h4 := he.ortho_eigen (by linarith : -k ≠ -(k - 2 - 2)) h h₂
  have h6 := he.ortho_eigen (by linarith : -k ≠ -(k - 2 - 2 - 2)) h (lap_eig h₂)
  rw [ibp, h4, dil_mul, dil_eig h₂, dil_eig h, mul_add, mul_add,
    mul_left_comm F, mul_left_comm (lap (lap F)), mul_comm (lap (lap F)) F, map_add,
    map_add, map_add, C_mul_apply, C_mul_apply, h4, h6, mul_comm (lap (lap F)) (lap F),
    ortho (lap_eig h)]
  ring

private lemma mixed_second {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    gaussE n (shifted n (n + 2 * k) ^ 2 * (F * lap F)) = -4 * gaussE n (lap F * lap F) := by
  let B := shifted n (n + 2 * k)
  have he : dil (B * (F * lap F)) =
      C 2 * (radius n * (F * lap F)) + C (2 * k - 2) * (B * (F * lap F)) +
      B * (lap F * lap F) + B * (F * lap (lap F)) := by
    rw [dil_mul, dil_mul, dil_eig (lap_eig h), dil_eig h, dil_shifted]
    simp only [map_sub, map_mul, map_ofNat]
    ring
  rw [sq, mul_assoc, ibp, he, map_add, map_add, map_add, C_mul_apply, C_mul_apply,
    mixed_lap_twice h]
  unfold B shifted
  simp only [sub_mul, map_sub, C_mul_apply, ortho h, radial_mean (lap_eig h)]
  ring

/-- Under the squared-chaos tilt the third central moment of the squared radius
equals that of a chi-square variable with the same mean. The two Laplacian
corrections cancel even for nonharmonic polynomials. -/
lemma third_moment {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F) :
    gaussE n (shifted n (n + 2 * k) ^ 3 * (F * F)) =
      8 * (n + 2 * k) * gaussE n (F * F) := by
  let B := shifted n (n + 2 * k)
  have he : dil (B ^ 2 * (F * F)) =
      C 4 * (B ^ 2 * (F * F)) + C (4 * (n + 2 * k)) * (B * (F * F)) +
      C (2 * k) * (B ^ 2 * (F * F)) + C 2 * (B ^ 2 * (F * lap F)) := by
    rw [sq, dil_mul, dil_mul, dil_mul, dil_eig h, dil_shifted]
    unfold B shifted
    simp only [map_add, map_mul, map_ofNat, map_natCast]
    ring
  rw [pow_succ', mul_assoc, ibp, he, map_add, map_add, map_add, C_mul_apply, C_mul_apply,
    C_mul_apply, C_mul_apply, mixed_second h, center h, variance h]
  ring

/-- Third central moment of the squared Gaussian radius. -/
lemma shift_third (n : ℕ) : gaussE n (shifted n n ^ 3) = 8 * n := by
  have h : ouL (1 : Poly n) = C (-(0 : ℝ)) * 1 := by simp [ouL_apply]
  simpa only [mul_zero, add_zero, mul_one, (gaussE_isGaussianExpectation n).one] using
    third_moment h

/-- Fourth central moment of the squared Gaussian radius. -/
lemma shift_fourth (n : ℕ) :
    gaussE n (shifted n n ^ 4) = 12 * (n : ℝ) ^ 2 + 48 * n := by
  let A := shifted n n
  have he : dil (A ^ 3) = C 6 * A ^ 3 + C (6 * (n : ℝ)) * A ^ 2 := by
    rw [pow_succ, sq, dil_mul, dil_mul, dil_shifted]
    unfold A shifted
    simp only [map_mul, map_ofNat, map_natCast]
    ring
  rw [pow_succ', ibp, he, map_add, C_mul_apply, C_mul_apply, shift_third, (shift_moments n).2]
  ring

private def pairing (P F : Poly n) : ℝ := ∫ x, eval x P * |eval x F| ∂stdGaussian n

private lemma integrable_pairing (P F : Poly n) :
    Integrable (fun x ↦ eval x P * |eval x F|) (stdGaussian n) := by
  apply (integrable_eval (P * F)).mono
    (((continuous_eval P).mul (continuous_eval F).abs).aestronglyMeasurable)
  filter_upwards with x
  simp [Real.norm_eq_abs]

private lemma pairing_affine (P F : Poly n) (a b : ℝ) :
    pairing (C a * P + C b) F =
      a * pairing P F + b * (∫ x, |eval x F| ∂stdGaussian n) := by
  simp only [pairing, map_add, map_mul, eval_C, add_mul, mul_assoc]
  rw [integral_add ((integrable_pairing P F).const_mul a) ((integrable_eval F).abs.const_mul b),
    integral_const_mul, integral_const_mul]

private lemma pairing_le (P F Q : Poly n) (c : ℝ)
    (h : ∀ x, 2 * c * (eval x P * |eval x F|) ≤ eval x Q) :
    2 * c * pairing P F ≤ gaussE n Q := by
  rw [pairing, ← integral_const_mul]
  exact integral_mono ((integrable_pairing P F).const_mul _) (integrable_eval Q) h

/-- Center the radius under the original Gaussian measure. -/
private lemma covariance (F : Poly n) (hn : 0 < (n : ℝ)) :
    pairing (shifted n n) F ^ 2 ≤ 2 * n *
      (gaussE n (F * F) - (∫ x, |eval x F| ∂stdGaussian n) ^ 2) := by
  let A := shifted n n
  let q := pairing A F
  let m := ∫ x, |eval x F| ∂stdGaussian n
  let u := 2 * (n : ℝ)
  let P := C q * A + C (u * m)
  have he : P ^ 2 = C (q ^ 2) * A ^ 2 + C (2 * q * (u * m)) * A + C ((u * m) ^ 2) := by
    simp only [P, map_pow, map_mul, map_ofNat]
    ring
  have hi := pairing_le P F (P ^ 2 + C (u ^ 2) * (F * F)) u (fun x ↦ by
    simp only [map_add, map_mul, eval_C, map_pow]
    nlinarith only [show 0 ≤ (eval x P - u * |eval x F|) ^ 2 from sq_nonneg _,
      show (u * |eval x F|) ^ 2 = u ^ 2 * eval x F ^ 2 by rw [mul_pow, sq_abs]])
  rw [he, pairing_affine, map_add, map_add, map_add, C_mul_apply, C_mul_apply, C_mul_apply,
    (gaussE_isGaussianExpectation n).const, (shift_moments n).1, (shift_moments n).2] at hi
  apply le_of_mul_le_mul_left _ (show (0 : ℝ) < u by unfold u; positivity)
  dsimp only [q, A, u, m] at *
  linarith

/-- Center the radius under the squared-chaos tilt. A pointwise square gives
the covariance bound directly, including on the zero set of `F`. -/
private lemma weighted_covariance {F : Poly n} {k : ℝ} (h : ouL F = C (-k) * F)
    (hv : 0 < gaussE n (F * F)) {u : ℝ} (hu : 0 < u)
    (hvar : gaussE n (shifted n (n + 2 * k) ^ 2 * (F * F)) ≤ u * gaussE n (F * F)) :
    pairing (shifted n (n + 2 * k)) F ^ 2 ≤ u *
      (gaussE n (F * F) - (∫ x, |eval x F| ∂stdGaussian n) ^ 2) := by
  let B := shifted n (n + 2 * k)
  let q := pairing B F
  let m := ∫ x, |eval x F| ∂stdGaussian n
  let v := gaussE n (F * F)
  let P := C q * B + C (u * m)
  have he : P ^ 2 * (F * F) =
      C (q ^ 2) * (B ^ 2 * (F * F)) + C (2 * q * (u * m)) * (B * (F * F)) +
      C ((u * m) ^ 2) * (F * F) := by
    simp only [P, map_pow, map_mul, map_ofNat]
    ring
  have hi := pairing_le P F (P ^ 2 * (F * F) + C ((u * v) ^ 2)) (u * v) (fun x ↦ by
    simp only [map_add, map_mul, eval_C, map_pow]
    have hs := sq_nonneg (eval x P * |eval x F| - u * v)
    rw [sub_sq, mul_pow, sq_abs] at hs
    linarith)
  rw [he, pairing_affine, map_add, map_add, map_add, C_mul_apply, C_mul_apply, C_mul_apply,
    (gaussE_isGaussianExpectation n).const, center h] at hi
  have hb : q ^ 2 * gaussE n (B ^ 2 * (F * F)) ≤ q ^ 2 * (u * v) :=
    mul_le_mul_of_nonneg_left hvar (sq_nonneg q)
  apply le_of_mul_le_mul_left _ (mul_pos hu hv)
  change 2 * (u * v) * (q * q + u * m * m) ≤ q ^ 2 * gaussE n (B ^ 2 * (F * F)) +
    2 * q * (u * m) * 0 + (u * m) ^ 2 * v + (u * v) ^ 2 at hi
  change u * v * q ^ 2 ≤ u * v * (u * (v - m ^ 2))
  linarith

/-- The two centered pairings differ by exactly twice the order times the first
absolute moment. -/
private lemma pairing_shift (F : Poly n) (k : ℝ) :
    pairing (shifted n n) F - pairing (shifted n (n + 2 * k)) F =
      2 * k * (∫ x, |eval x F| ∂stdGaussian n) := by
  have he : shifted n (n + 2 * k) = C 1 * shifted n n + C (-(2 * k)) := by
    simp only [shifted, map_one, map_add, map_neg]
    ring
  rw [he, pairing_affine]
  ring

private lemma combine {a b u w t : ℝ} (hu : 0 < u) (hw : 0 ≤ w)
    (ha : a ^ 2 ≤ u * t) (hb : b ^ 2 ≤ w * t) :
    (a - b) ^ 2 ≤ (√u + √w) ^ 2 * t := by
  have ht := nonneg_of_mul_nonneg_right ((sq_nonneg a).trans ha) hu
  have ha' : |a| ≤ √u * √t := by
    rw [← Real.sqrt_mul hu.le, ← Real.sqrt_sq_eq_abs]
    exact Real.sqrt_le_sqrt ha
  have hb' : |b| ≤ √w * √t := by
    rw [← Real.sqrt_mul hw, ← Real.sqrt_sq_eq_abs]
    exact Real.sqrt_le_sqrt hb
  have hsum : |a - b| ≤ (√u + √w) * √t := by
    rw [add_mul]
    exact (abs_sub a b).trans (add_le_add ha' hb')
  simpa only [sq_abs, mul_pow, Real.sq_sqrt ht] using
    pow_le_pow_left₀ (abs_nonneg _) hsum 2

end Radial

open Radial

/-- Use any upper bound `w` on the variance of the squared radius under the
probability measure with density `F² / E[F²]`. -/
theorem WienerChaos.radial_l1_bound_of_variance {n k : ℕ} {F : MvPolynomial (Fin n) ℝ}
    (hF : WienerChaos k F) (hn : 0 < n) (hv : 0 < gaussE n (F * F)) {w : ℝ} (hw : 0 < w)
    (hvar : gaussE n (shifted n (n + 2 * (k : ℝ)) ^ 2 * (F * F)) ≤ w * gaussE n (F * F)) :
    (2 * (k : ℝ) * (∫ x, |eval x F| ∂stdGaussian n)) ^ 2 ≤
      (√(2 * (n : ℝ)) + √w) ^ 2 *
        (gaussE n (F * F) - (∫ x, |eval x F| ∂stdGaussian n) ^ 2) := by
  have h : ouL F = C (-(k : ℝ)) * F := by rw [hF.eig, map_neg, map_natCast, neg_mul]
  have hn' : 0 < (n : ℝ) := by exact_mod_cast hn
  rw [← pairing_shift]
  exact combine (by positivity) (by positivity) (covariance F hn')
    (weighted_covariance h hv hw hvar)

/-- A sufficient criterion in terms of the squared radius under the tilted law. -/
theorem WienerChaos.l1_lt_of_radial_variance {n k : ℕ} {F : MvPolynomial (Fin n) ℝ}
    (hF : WienerChaos k F) (hn : 0 < n) (hv : 0 < gaussE n (F * F)) {w : ℝ} (hw : 0 < w)
    (hvar : gaussE n (shifted n (n + 2 * (k : ℝ)) ^ 2 * (F * F)) ≤ w * gaussE n (F * F))
    (hreg : (Real.pi - 2) * (√(2 * (n : ℝ)) + √w) ^ 2 <
      8 * (k : ℝ) ^ 2) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) * √(gaussE n (F * F)) := by
  let s := (√(2 * (n : ℝ)) + √w) ^ 2
  let v := gaussE n (F * F)
  let m := ∫ x, |eval x F| ∂stdGaussian n
  have hs : 0 < s := by unfold s; positivity
  have hp := Real.pi_pos
  have haux : Real.pi * m ^ 2 < 2 * v := by
    apply lt_of_mul_lt_mul_left _ (show 0 ≤ 4 * (k : ℝ) ^ 2 + s by positivity)
    have h₁ : (2 * (k : ℝ) * m) ^ 2 ≤ s * (v - m ^ 2) := hF.radial_l1_bound_of_variance hn hv hw hvar
    have h₂ : (Real.pi - 2) * s < 8 * (k : ℝ) ^ 2 := hreg
    have hv' : 0 < v := hv
    linarith only [mul_le_mul_of_nonneg_left h₁ hp.le, mul_lt_mul_of_pos_right h₂ hv']
  apply lt_of_pow_lt_pow_left₀ 2 (by positivity)
  rw [mul_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt hv.le, div_mul_eq_mul_div]
  exact (lt_div_iff₀ hp).2 (by linarith)

/-- For every chaos order, the two standard deviations of the squared radius bound
the ratio of the first absolute moment to the standard deviation of `|F|`. -/
theorem WienerChaos.radial_l1_bound {n k : ℕ} {F : MvPolynomial (Fin n) ℝ}
    (hF : WienerChaos k F) (hn : 0 < n) (hv : 0 < gaussE n (F * F)) :
    (2 * (k : ℝ) * (∫ x, |eval x F| ∂stdGaussian n)) ^ 2 ≤
      (√(2 * (n : ℝ)) + √(2 * n + 2 * (k : ℝ) * (n + k))) ^ 2 *
        (gaussE n (F * F) - (∫ x, |eval x F| ∂stdGaussian n) ^ 2) := by
  have h : ouL F = C (-(k : ℝ)) * F := by rw [hF.eig, map_neg, map_natCast, neg_mul]
  exact hF.radial_l1_bound_of_variance hn hv (by positivity) (variance_le h)

/-- Janson's strict Gaussian comparison in every order satisfying the radial criterion. -/
theorem WienerChaos.l1_lt_of_radial {n k : ℕ} {F : MvPolynomial (Fin n) ℝ}
    (hF : WienerChaos k F) (hn : 0 < n) (hv : 0 < gaussE n (F * F))
    (hreg : (Real.pi - 2) * (√(2 * (n : ℝ)) + √(2 * n + 2 * (k : ℝ) * (n + k))) ^ 2 <
      8 * (k : ℝ) ^ 2) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) * √(gaussE n (F * F)) := by
  have h : ouL F = C (-(k : ℝ)) * F := by rw [hF.eig, map_neg, map_natCast, neg_mul]
  exact hF.l1_lt_of_radial_variance hn hv (by positivity) (variance_le h) hreg

/-- For harmonic polynomials the correction term in the radial variance vanishes.
The admissible dimension then grows quadratically with the order. -/
theorem WienerChaos.l1_lt_of_harmonic {n k : ℕ} {F : MvPolynomial (Fin n) ℝ}
    (hF : WienerChaos k F) (hn : 0 < n) (hv : 0 < gaussE n (F * F))
    (hlap : lap F = 0)
    (hreg : (Real.pi - 2) * (√(2 * (n : ℝ)) + √(2 * n + 4 * (k : ℝ))) ^ 2 <
      8 * (k : ℝ) ^ 2) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) * √(gaussE n (F * F)) := by
  have h : ouL F = C (-(k : ℝ)) * F := by rw [hF.eig, map_neg, map_natCast, neg_mul]
  refine hF.l1_lt_of_radial_variance hn hv (w := 2 * n + 4 * (k : ℝ)) (by positivity) ?_ hreg
  rw [Radial.variance h, hlap, zero_mul, map_zero]
  linarith

/-- An integer dimension criterion for the harmonic case, including multilinear chaos. -/
theorem WienerChaos.l1_lt_of_harmonic_dimension {n k : ℕ} {F : MvPolynomial (Fin n) ℝ}
    (hF : WienerChaos k F) (hn : 0 < n) (hv : 0 < gaussE n (F * F))
    (hlap : lap F = 0) (hreg : 8 * (n + k) ≤ 7 * k ^ 2) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) * √(gaussE n (F * F)) := by
  apply hF.l1_lt_of_harmonic hn hv hlap
  have hc : 8 * ((n : ℝ) + k) ≤ 7 * (k : ℝ) ^ 2 := by exact_mod_cast hreg
  let a := 2 * (n : ℝ)
  let b := 2 * n + 4 * (k : ℝ)
  have ha : 0 < a := by unfold a; positivity
  have hb : 0 ≤ b := by unfold b; positivity
  have hs : (√a + √b) ^ 2 ≤ 2 * a + 2 * b := by
    linarith only [sq_nonneg (√a - √b), Real.sq_sqrt ha.le, Real.sq_sqrt hb]
  have hw : 2 * a + 2 * b ≤ 7 * (k : ℝ) ^ 2 := by
    dsimp only [a, b]
    linarith
  calc
    _ < 8 / 7 * (√a + √b) ^ 2 :=
      mul_lt_mul_of_pos_right (by linarith [Real.pi_lt_d20]) (by positivity)
    _ ≤ _ := by linarith only [hs, hw]

/-- A rational sufficient condition for the radial comparison. For example, it holds
in dimensions `n ≤ k` whenever the order `k` is at least seven. -/
theorem WienerChaos.l1_lt_of_low_dimension {n k : ℕ} {F : MvPolynomial (Fin n) ℝ}
    (hF : WienerChaos k F) (hn : 0 < n) (hv : 0 < gaussE n (F * F))
    (hreg : 5 * n * (k + 5) ≤ 9 * k ^ 2) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) * √(gaussE n (F * F)) := by
  apply hF.l1_lt_of_radial hn hv
  have hc : 5 * (n : ℝ) * (k + 5) ≤ 9 * (k : ℝ) ^ 2 := by exact_mod_cast hreg
  let a := 2 * (n : ℝ)
  let b := 2 * n + 2 * (k : ℝ) * (n + k)
  have ha : 0 < a := by unfold a; positivity
  have hb : 0 ≤ b := by unfold b; positivity
  have hs : (√a + √b) ^ 2 ≤ 5 * a + 5 / 4 * b := by
    linarith only [sq_nonneg (4 * √a - √b), Real.sq_sqrt ha.le, Real.sq_sqrt hb]
  have hw : 5 * a + 5 / 4 * b ≤ 7 * (k : ℝ) ^ 2 := by
    dsimp only [a, b]
    linarith
  calc
    _ < 8 / 7 * (√a + √b) ^ 2 :=
      mul_lt_mul_of_pos_right (by linarith [Real.pi_lt_d20]) (by positivity)
    _ ≤ _ := by linarith only [hs, hw]

end

end Chaos.Core
