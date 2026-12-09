import Grothe.LowerAnalytic.HalfTiltHolomorphicInverse

/-!
# Recovering the potential from the second insertion

Let J′(x) = b(x²) with J(0) = 0. For R(x) = xJ(x) − b(x²)
the inversion formula gives R″(x) = 2h(x²) − 2T(h)(0). Thus R is the
desired even potential up to an additive constant and a quadratic term.
Both disappear when comparing probability laws of unit second moment.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory
open scoped Interval

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Profile

variable (p : Profile)

def J (x : ℝ) : ℝ := ∫ t in (0 : ℝ)..x, p.primitive.boundary t

def R (x : ℝ) : ℝ := x*p.J x - p.primitive.boundary x

def R' (x : ℝ) : ℝ := p.J x + x*p.primitive.boundary x - 2*x*p.b' (x^2)

theorem boundary_cont : Continuous p.primitive.boundary :=
  continuous_iff_continuousAt.mpr fun x ↦ (p.boundary_deriv x).continuousAt

theorem J_deriv (x : ℝ) : HasDerivAt p.J (p.primitive.boundary x) x :=
  intervalIntegral.integral_hasDerivAt_right (p.boundary_cont.intervalIntegrable 0 x)
    (p.boundary_cont.stronglyMeasurableAtFilter _ _) p.boundary_cont.continuousAt

theorem J_cont : Continuous p.J :=
  continuous_iff_continuousAt.mpr fun x ↦ (p.J_deriv x).continuousAt

theorem J_bound (x : ℝ) : |p.J x| ≤ p.bound * (1+x^2) * |x| := by
  have hn := (abs_nonneg _).trans (p.b₀ 0)
  have he (t : ℝ) (ht : t ∈ Ι 0 x) : ‖p.primitive.boundary t‖ ≤ p.bound * (1+x^2) := by
    have hs : t^2 ≤ x^2 := by
      rcases le_total 0 x with hx | hx
      · rw [Set.uIoc_of_le hx] at ht
        exact pow_le_pow_left₀ ht.1.le ht.2 _
      · rw [Set.uIoc_of_ge hx] at ht
        nlinarith [ht.1, ht.2]
    rw [Real.norm_eq_abs]
    exact (p.boundary_bound t).trans (mul_le_mul_of_nonneg_left (by linarith) hn)
  simpa only [Real.norm_eq_abs, sub_zero, J] using
    intervalIntegral.norm_integral_le_of_norm_le_const he

theorem R_deriv (x : ℝ) : HasDerivAt p.R (p.R' x) x := by
  refine (((hasDerivAt_id' x).mul (p.J_deriv x)).sub (p.boundary_deriv x)).congr_deriv ?_
  simp only [R', one_mul]

theorem R_second (x : ℝ) : HasDerivAt p.R' (2*p.h (x^2) - 2*smooth p.h 0) x := by
  refine (((p.J_deriv x).add ((hasDerivAt_id' x).mul (p.boundary_deriv x))).sub
    (((hasDerivAt_id' x).const_mul 2).mul
      ((p.b'_deriv _).comp x (hasDerivAt_pow 2 x)))).congr_deriv ?_
  rw [p.boundary_eq]
  norm_num
  linear_combination 2 * p.b_identity (x^2)

private theorem eq_diff {f g h : ℝ → ℝ} (hf : ∀ x, HasDerivAt f (h x) x)
    (hg : ∀ x, HasDerivAt g (h x) x) (x : ℝ) :
    f x - g x = f 0 - g 0 := by
  have hd (t : ℝ) : HasDerivAt (fun u ↦ f u - g u) 0 t := by
    simpa only [sub_self] using (hf t).fun_sub (hg t)
  exact is_const_of_deriv_eq_zero (fun t ↦ (hd t).differentiableAt)
    (fun t ↦ (hd t).deriv) x 0

theorem R_potential (Φ D : ℝ → ℝ) (h₀ : D 0 = 0)
    (h₁ : ∀ y, HasDerivAt Φ (D y) y) (h₂ : ∀ y, HasDerivAt D (2*p.h (y^2)) y) (x : ℝ) :
    Φ x = p.R x + smooth p.h 0 * x^2 + (Φ 0 - p.R 0) := by
  have hd (y : ℝ) : HasDerivAt (fun t ↦ D t - 2*smooth p.h 0*t)
      (2*p.h (y^2) - 2*smooth p.h 0) y := by
    simpa only [mul_one] using (h₂ y).fun_sub ((hasDerivAt_id' y).const_mul (2*smooth p.h 0))
  have he (y : ℝ) : D y - 2*smooth p.h 0*y = p.R' y := by
    have h := eq_diff hd p.R_second y
    simpa only [h₀, R', J, intervalIntegral.integral_same, mul_zero, zero_mul,
      sub_zero, add_zero, sub_eq_zero] using h
  have hi (y : ℝ) : HasDerivAt (fun t ↦ Φ t - smooth p.h 0*t^2) (p.R' y) y := by
    refine ((h₁ y).sub ((hasDerivAt_pow 2 y).const_mul (smooth p.h 0))).congr_deriv ?_
    rw [← he y]
    norm_num
    ring
  have ht := eq_diff hi p.R_deriv x
  linarith

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Profile
