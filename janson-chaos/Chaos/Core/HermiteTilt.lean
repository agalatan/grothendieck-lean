import Chaos.GaussianHilbertCompat.HermitePolynomials

/-!
# A Gaussian tilt for the absolute Hermite moment

Under the substitution `x ↦ r * x`, the density ratio has a computable second
moment. Completing a square gives the corresponding Cauchy–Schwarz bound.

Agent-ID: codex-8dc2 · #1062
-/

open Chaos.GaussianHilbertCompat MeasureTheory ProbabilityTheory

namespace Chaos.Core.Hermite

private noncomputable def weight (r x : ℝ) : ℝ :=
  r * Real.exp ((1 - r ^ 2) * x ^ 2 / 2)

private lemma rescale {r : ℝ} (hr : 0 < r) (f : ℝ → ℝ) :
    (∫ x, weight r x * f (r * x) ∂gaussianReal 0 1) = ∫ x, f x ∂gaussianReal 0 1 := by
  have hd (x : ℝ) : gaussianPDFReal 0 1 x * weight r x = r * gaussianPDFReal 0 1 (r * x) := by
    simp only [gaussianPDFReal, NNReal.coe_one, mul_one, sub_zero, weight]
    rw [mul_mul_mul_comm, ← Real.exp_add,
      show -(x ^ 2) / 2 + (1 - r ^ 2) * x ^ 2 / 2 = -((r * x) ^ 2) / 2 by ring]
    ring
  rw [integral_gaussianReal_eq_integral_smul one_ne_zero,
    integral_gaussianReal_eq_integral_smul one_ne_zero]
  simp only [smul_eq_mul, ← mul_assoc, hd]
  simp_rw [mul_assoc r (gaussianPDFReal 0 1 _)]
  rw [integral_const_mul, Measure.integral_comp_mul_left
    (fun x ↦ gaussianPDFReal 0 1 x * f x) r, smul_eq_mul, abs_of_pos (inv_pos.mpr hr),
    mul_inv_cancel_left₀ hr.ne']

private lemma weight_sq {r : ℝ} (hr : r ^ 2 = 9 / 14) :
    (∫ x, weight r x ^ 2 ∂gaussianReal 0 1) = 9 / (2 * √14) := by
  let a := √14 / 7
  have ha : 0 < a := by unfold a; positivity
  have ha2 : a ^ 2 = 2 / 7 := by
    unfold a
    rw [div_pow, Real.sq_sqrt (by norm_num)]
    norm_num
  have he (x : ℝ) : weight r x ^ 2 = 9 / (2 * √14) * weight a x := by
    unfold weight
    rw [mul_pow, hr, ha2, ← Real.exp_nat_mul]
    push_cast
    rw [show (2 : ℝ) * ((1 - 9 / 14) * x ^ 2 / 2) = (1 - 2 / 7) * x ^ 2 / 2 by ring]
    unfold a
    field_simp
    norm_num
  have hi : (∫ x, weight a x ∂gaussianReal 0 1) = 1 := by
    simpa using rescale ha (fun _ ↦ 1)
  simp_rw [he]
  rw [integral_const_mul, hi, mul_one]

/-- Compare the Gaussian mean of a nonnegative function with its second moment
at variance `9 / 14`. -/
theorem tilt_function (r : ℝ) (hr : r ^ 2 = 9 / 14) (hp : 0 < r) (f : ℝ → ℝ)
    (hf : ∀ x, 0 ≤ f x) (hi : Integrable (fun x ↦ f (r * x) ^ 2) (gaussianReal 0 1)) :
    (∫ x, f x ∂gaussianReal 0 1) ^ 2 ≤
      9 / (2 * √14) * (∫ x, f (r * x) ^ 2 ∂gaussianReal 0 1) := by
  let A := 9 / (2 * √14)
  let m := ∫ x, f x ∂gaussianReal 0 1
  have hA : 0 < A := by unfold A; positivity
  have hm : 0 ≤ m := integral_nonneg hf
  have iw := Integrable.of_integral_ne_zero ((weight_sq hr).trans_ne hA.ne')
  have h : (∫ x, 2 * (A * m) * (weight r x * f (r * x)) ∂gaussianReal 0 1) ≤
      ∫ x, m ^ 2 * weight r x ^ 2 + A ^ 2 * f (r * x) ^ 2 ∂gaussianReal 0 1 := by
    refine integral_mono_of_nonneg (ae_of_all _ fun x ↦ ?_)
      ((iw.const_mul _).add (hi.const_mul _)) (ae_of_all _ fun x ↦ ?_)
    · exact mul_nonneg (by positivity) (mul_nonneg (by unfold weight; positivity) (hf _))
    · linarith only [sq_nonneg (m * weight r x - A * f (r * x))]
  rw [integral_const_mul, rescale hp f, integral_add (iw.const_mul _) (hi.const_mul _),
    integral_const_mul, weight_sq hr, integral_const_mul] at h
  apply le_of_mul_le_mul_left _ hA
  dsimp only [A, m] at *
  linarith only [h]

/-- Every rescaled Hermite polynomial has a finite Gaussian second moment. -/
lemma integrable_square (r : ℝ) (n : ℕ) :
    Integrable (fun x ↦ hermiteEval n (r * x) ^ 2) (gaussianReal 0 1) := by
  let p := (Polynomial.hermite n).map (Int.castRingHom ℝ)
  let q := p.comp (Polynomial.C r * Polynomial.X)
  simpa only [q, p, hermiteEval, sq, Polynomial.eval_mul, Polynomial.eval_comp,
    Polynomial.eval_C, Polynomial.eval_X] using integrable_poly_eval_gaussianReal (q * q)

/-- Compare the absolute Hermite moment with the second moment at variance `9 / 14`. -/
theorem tilt (r : ℝ) (hr : r ^ 2 = 9 / 14) (hp : 0 < r) (n : ℕ) :
    (∫ x : ℝ, |hermiteEval n x| ∂gaussianReal 0 1) ^ 2 ≤
      9 / (2 * √14) * (∫ x : ℝ, hermiteEval n (r * x) ^ 2 ∂gaussianReal 0 1) := by
  simpa only [sq_abs] using tilt_function r hr hp (fun x ↦ |hermiteEval n x|)
    (fun _ ↦ abs_nonneg _) (by simpa only [sq_abs] using integrable_square r n)

end Chaos.Core.Hermite
