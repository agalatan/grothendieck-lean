import Grothe.LowerAnalytic.HalfTiltHolomorphicPotential
import Grothe.LowerAnalytic.HalfTiltNormal

/-!
# Real Gaussian integration by parts for the radial potential

The boundary is quadratically bounded and its primitive grows at most
cubically. Coordinatewise integration by parts therefore applies both
to the polynomial chaos and to a standard normal. The argument adapts
the scalar insertion in `janson-chaos/Chaos/Core/Stein.lean`.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory ProbabilityTheory MvPolynomial Filter

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Profile

variable (p : Profile) {n : ℕ}

private theorem abs_le (x : ℝ) : |x| ≤ 1 + x^2 := by
  rw [_root_.abs_le]
  constructor <;> nlinarith [sq_nonneg (x-1), sq_nonneg (x+1)]

private theorem poly_int {g : ℝ → ℝ} (hc : Continuous g)
    (hb : ∀ t, |g t| ≤ p.bound * (1+t^2)^2) (P F : MvPolynomial (Fin n) ℝ) :
    Integrable (fun x ↦ eval x P * g (eval x F)) (stdGaussian n) := by
  refine integrable_of_abs_le_eval
    ((continuous_eval P).mul (hc.comp (continuous_eval F))).aestronglyMeasurable
    ((1+P^2)*(C p.bound * (1+F^2)^2)) fun x ↦ ?_
  simp only [map_mul, map_add, map_one, map_pow, eval_C, abs_mul]
  exact mul_le_mul (abs_le _) (hb _) (abs_nonneg _) (by positivity)

theorem J_int (P F : MvPolynomial (Fin n) ℝ) :
    Integrable (fun x ↦ eval x P * p.J (eval x F)) (stdGaussian n) := by
  refine p.poly_int p.J_cont (fun t ↦ (p.J_bound t).trans ?_) P F
  have hn := (abs_nonneg _).trans (p.b₀ 0)
  rw [sq (1+t^2), ← mul_assoc]
  exact mul_le_mul_of_nonneg_left (abs_le _) (by positivity)

theorem B_int (P F : MvPolynomial (Fin n) ℝ) :
    Integrable (fun x ↦ eval x P * p.primitive.boundary (eval x F)) (stdGaussian n) := by
  refine p.poly_int p.boundary_cont (fun t ↦ (p.boundary_bound t).trans ?_) P F
  have hn := (abs_nonneg _).trans (p.b₀ 0)
  exact mul_le_mul_of_nonneg_left (by nlinarith [sq_nonneg (t^2)]) hn

private theorem coord (P F : MvPolynomial (Fin n) ℝ) (j : Fin n) :
    (∫ x, eval x (X j * P) * p.J (eval x F) ∂stdGaussian n) =
      ∫ x, eval x (pderiv j P) * p.J (eval x F) +
        eval x (P * pderiv j F) * p.primitive.boundary (eval x F) ∂stdGaussian n := by
  have hxP : Integrable (fun x ↦ x j * (eval x P * p.J (eval x F))) (stdGaussian n) :=
    (p.J_int (X j * P) F).congr (Eventually.of_forall fun x ↦ by
      simp only [map_mul, eval_X]; ring)
  have he := stein_coordinate j (fun x ↦ eval x P * p.J (eval x F))
    (fun x ↦ eval x (pderiv j P) * p.J (eval x F) +
      eval x (P * pderiv j F) * p.primitive.boundary (eval x F))
    (p.J_int P F) ((p.J_int (pderiv j P) F).fun_add (p.B_int (P * pderiv j F) F)) hxP
    fun x ↦ by
      have hp := hasDerivAt_eval_update P x j (x j)
      have hf := hasDerivAt_eval_update F x j (x j)
      rw [Function.update_eq_self] at hp hf
      refine (hp.mul ((p.J_deriv _).comp (x j) hf)).congr_deriv ?_
      dsimp only [Function.comp_apply]
      rw [Function.update_eq_self]
      simp only [map_mul]
      ring
  rw [he]
  exact integral_congr_ae (Eventually.of_forall fun x ↦ by
    simp only [map_mul, eval_X]; ring)

theorem chaos_stein (F : MvPolynomial (Fin n) ℝ) (hF : ouL F = -(3 * F)) :
    (∫ x, (eval x (gam F F) - 3) * p.primitive.boundary (eval x F) ∂stdGaussian n) =
      3 * ∫ x, p.R (eval x F) ∂stdGaussian n := by
  have hi (j : Fin n) := (p.J_int (pderiv j (pderiv j F)) F).fun_add
    (p.B_int (pderiv j F * pderiv j F) F)
  have hj (j : Fin n) := p.J_int (X j * pderiv j F) F
  have hs : ∑ j : Fin n, ∫ x, eval x (pderiv j (pderiv j F)) * p.J (eval x F) +
      eval x (pderiv j F * pderiv j F) * p.primitive.boundary (eval x F) -
      eval x (X j * pderiv j F) * p.J (eval x F) ∂stdGaussian n = 0 := by
    refine Finset.sum_eq_zero fun j _ ↦ ?_
    rw [integral_sub (hi j) (hj j), p.coord, sub_self]
  rw [← integral_finsetSum Finset.univ (fun j _ ↦ (hi j).sub' (hj j))] at hs
  have hb : Integrable (fun x ↦ p.primitive.boundary (eval x F)) (stdGaussian n) := by
    simpa only [map_one, one_mul] using p.B_int 1 F
  have hg := (p.B_int (gam F F) F).sub' (hb.const_mul 3)
  have hr := ((p.J_int F F).sub' hb).const_mul 3
  simp only [sub_mul, R]
  rw [← integral_const_mul, ← sub_eq_zero, ← integral_sub hg hr]
  refine Eq.trans (integral_congr_ae (Eventually.of_forall fun x ↦ ?_)) hs
  have he := congrArg (eval x) hF
  rw [ouL_apply] at he
  simp only [map_sum, map_sub, map_mul, eval_X, map_neg, map_ofNat] at he
  have he' : (3:ℝ) * eval x F = -∑ j, (eval x (pderiv j (pderiv j F)) -
      x j * eval x (pderiv j F)) := by rw [he, neg_neg]
  simp only [gam, map_sum, map_mul, eval_X]
  rw [show (3:ℝ)*(eval x F*p.J (eval x F)-p.primitive.boundary (eval x F)) =
    3*eval x F*p.J (eval x F)-3*p.primitive.boundary (eval x F) by ring, he']
  rw [neg_mul, sub_sub_sub_cancel_right, sub_neg_eq_add, Finset.sum_mul, Finset.sum_mul,
    ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

theorem normal_stein : Integrable p.R (gaussianReal 0 1) ∧
    (∫ x, p.R x ∂gaussianReal 0 1) = 0 := by
  have hi : Integrable p.J (gaussianReal 0 1) := by
    refine ((((integrable_pow_gaussian 1).abs.fun_add
      (integrable_pow_gaussian 3).abs).const_mul p.bound)).mono'
      p.J_cont.aestronglyMeasurable (Eventually.of_forall fun x ↦ ?_)
    rw [Real.norm_eq_abs]
    refine (p.J_bound x).trans ?_
    rw [pow_one, show x^3 = x^2*x by ring, abs_mul, abs_of_nonneg (sq_nonneg x)]
    exact le_of_eq (by ring)
  have hj : Integrable p.primitive.boundary (gaussianReal 0 1) :=
    (((integrable_const 1).fun_add (integrable_pow_gaussian 2)).const_mul p.bound).mono'
      p.boundary_cont.aestronglyMeasurable (Eventually.of_forall fun x ↦ by
        rw [Real.norm_eq_abs]; exact p.boundary_bound x)
  have hk : Integrable (fun x ↦ x*p.J x) (gaussianReal 0 1) := by
    refine (((integrable_pow_gaussian 2).fun_add normal_four_int).const_mul p.bound).mono'
      (by have := p.J_cont; fun_prop) (Eventually.of_forall fun x ↦ ?_)
    rw [Real.norm_eq_abs, abs_mul]
    refine (mul_le_mul_of_nonneg_left (p.J_bound x) (abs_nonneg _)).trans ?_
    rw [← mul_assoc, mul_comm |x|, mul_assoc, ← sq, sq_abs]
    exact le_of_eq (by ring)
  refine ⟨hk.sub hj, ?_⟩
  unfold R
  rw [integral_sub hk hj, stein_scalar p.J_deriv hi hj hk, sub_self]

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Profile
