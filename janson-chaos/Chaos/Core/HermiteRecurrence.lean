import Chaos.GaussianHilbertCompat.HermitePolynomials

/-! # Squared norms of dilated probabilists' Hermite polynomials

Gaussian integration by parts introduces a mixed product with the derivative.
The three-term polynomial recurrence eliminates it without dividing by the scale.
-/

open Chaos.GaussianHilbertCompat MeasureTheory ProbabilityTheory Polynomial

namespace Chaos.Core.Hermite

/-- The squared Gaussian norm of the degree-$n$ Hermite polynomial at scale $r$. -/
noncomputable def square (r : ℝ) (n : ℕ) :=
  ∫ x : ℝ, hermiteEval n (r * x) ^ 2 ∂(gaussianReal 0 1)

private noncomputable def H (n : ℕ) := (hermite n).map (Int.castRingHom ℝ)

private lemma H_succ (n : ℕ) : H (n + 1) = X * H n - derivative (H n) := by
  simp only [H, hermite_succ, Polynomial.map_sub, Polynomial.map_mul, map_X, derivative_map]

private lemma H_deriv (n : ℕ) : derivative (H (n + 1)) = C ((n : ℝ) + 1) * H n := by
  unfold H
  rw [derivative_map, hermite_derivative, Polynomial.map_mul, Polynomial.map_natCast]
  simp

private lemma integrable_scaled (r : ℝ) (p : Polynomial ℝ) :
    Integrable (fun x ↦ p.eval (r * x)) (gaussianReal 0 1) := by
  refine (integrable_poly_eval_gaussianReal (p.comp (C r * X))).congr
    (Filter.Eventually.of_forall fun x ↦ ?_)
  dsimp only
  rw [eval_comp, eval_mul, eval_C, eval_X]

private noncomputable def E (r : ℝ) : Polynomial ℝ →ₗ[ℝ] ℝ where
  toFun p := ∫ x : ℝ, p.eval (r * x) ∂(gaussianReal 0 1)
  map_add' p q := by
    simp only [eval_add]
    exact integral_add (integrable_scaled r p) (integrable_scaled r q)
  map_smul' a p := by simp [smul_eq_C_mul, integral_const_mul]

private lemma E_C (r a : ℝ) (p : Polynomial ℝ) : E r (C a * p) = a * E r p := by
  rw [← smul_eq_C_mul, map_smul, smul_eq_mul]

private lemma E_X (r : ℝ) (p : Polynomial ℝ) : E r (X * p) = r ^ 2 * E r (derivative p) := by
  let q := p.comp (C r * X)
  have h := stein_scalar_gaussianReal (f := fun x ↦ q.eval x)
    (f' := fun x ↦ (derivative q).eval x)
    (fun x ↦ by simpa [aeval_def] using q.hasDerivAt x)
    (integrable_poly_eval_gaussianReal _) (integrable_poly_eval_gaussianReal _)
    ((integrable_poly_eval_gaussianReal (X * q)).congr
      (Filter.Eventually.of_forall fun x ↦ by simp only [eval_mul, eval_X]))
  simp only [q, derivative_comp, derivative_C_mul_X, eval_mul, eval_C, eval_comp, eval_X,
    integral_const_mul] at h
  simp only [E, LinearMap.coe_mk, AddHom.coe_mk, eval_mul, eval_X, mul_assoc,
    integral_const_mul, h, sq]

private lemma square_eq (r : ℝ) (n : ℕ) : square r n = E r (H n * H n) := by
  simp [square, E, H, hermiteEval, sq]

private lemma step (r : ℝ) (n : ℕ) :
    square r (n + 1) = r ^ 2 * ((n : ℝ) + 1) * square r n +
      (r ^ 2 - 1) * E r (derivative (H n) * H (n + 1)) := by
  calc
    _ = E r (X * (H n * H (n + 1)) - derivative (H n) * H (n + 1)) := by
      rw [square_eq, ← mul_assoc, ← sub_mul, ← H_succ]
    _ = _ := by
      rw [map_sub, E_X, derivative_mul, map_add, H_deriv, mul_left_comm (H n), E_C, square_eq]
      ring

private lemma cross (r : ℝ) (n : ℕ) :
    E r (H n * H (n + 2)) = square r (n + 1) + E r (derivative (H n) * H (n + 1)) -
      ((n : ℝ) + 1) * square r n := by
  rw [square_eq, square_eq, ← E_C, ← map_add, ← map_sub]
  congr 1
  rw [H_succ (n + 1), H_deriv, H_succ n]
  ring

/-- The constant Hermite has unit norm at every scale. -/
theorem square_zero (r : ℝ) : square r 0 = 1 := by
  simp [square, hermiteEval, hermite_zero]

/-- The linear Hermite has squared norm equal to the variance of the input. -/
theorem square_one (r : ℝ) : square r 1 = r ^ 2 := by
  simpa [square_zero, H, hermite_zero] using step r 0

/-- Three-term recurrence for the squared norms, including at the degenerate scale zero. -/
theorem square_succ (r : ℝ) (n : ℕ) :
    square r (n + 2) = (2 * (n : ℝ) + 3) * r ^ 2 * square r (n + 1) -
      ((n : ℝ) + 1) ^ 2 * (2 * r ^ 2 - 1) * square r n := by
  rw [step r (n + 1), H_deriv, mul_assoc (C _), E_C, cross]
  push_cast
  linear_combination -((n : ℝ) + 1) * step r n

end Chaos.Core.Hermite
