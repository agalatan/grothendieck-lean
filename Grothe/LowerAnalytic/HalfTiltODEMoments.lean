import Grothe.LowerAnalytic.HalfTiltODEAngle

/-!
# Recurrence for the angular moments

The differentiated primitive vanishes at both endpoints. The recurrence
contains no division by the shift and applies equally to zero shift.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Real MeasureTheory Set

theorem angle_pow_int (w : ℝ) (k : ℕ) :
    IntegrableOn (fun x ↦ angle w x^(k+1)) (Ioc (0 : ℝ) π) :=
  ((angle_cont w).pow (k+1)).integrableOn_Icc.mono_set Ioc_subset_Icc_self

theorem sin_angle_int (w : ℝ) (k : ℕ) :
    IntegrableOn (fun x ↦ sin x^2 * angle w x^(k+1)) (Ioc (0 : ℝ) π) :=
  ((continuous_sin.pow 2).mul ((angle_cont w).pow (k+1))).integrableOn_Icc.mono_set
    Ioc_subset_Icc_self

private theorem angle_deriv (w x : ℝ) :
    HasDerivAt (angle w) (w^2/2 * sin x * cos x * angle w x^2) x := by
  have hd : HasDerivAt (fun y ↦ 4+(w*cos y)^2) (2*(w*cos x)*(w * -sin x)) x := by
    simpa only [Nat.cast_ofNat, Nat.reduceSub, pow_one] using!
      (((hasDerivAt_cos x).const_mul w).pow 2).const_add 4
  refine ((hasDerivAt_const x (4 : ℝ)).fun_div hd (by dsimp; positivity)).congr_deriv ?_
  unfold angle ratio
  field_simp
  ring

private theorem moment_deriv (w : ℝ) (k : ℕ) (x : ℝ) :
    HasDerivAt (fun y ↦ sin y * cos y * angle w y^(k+1))
      (angle w x^(k+1) + 2*(k : ℝ) * (sin x^2 * angle w x^(k+1)) -
        (2*(k : ℝ)+2) * (sin x^2 * angle w x^(k+1+1))) x := by
  have ha : (4+(w*cos x)^2) * angle w x = 4 := by
    rw [angle, ratio, mul_div_cancel₀ _ (by positivity)]
  refine (((hasDerivAt_sin x).mul (hasDerivAt_cos x)).mul
    ((angle_deriv w x).pow (k+1))).congr_deriv ?_
  simp only [Pi.mul_apply, Pi.pow_apply, Nat.cast_succ, Nat.add_sub_cancel]
  linear_combination angle w x^(k+1) * sin_sq_add_cos_sq x +
    ((k : ℝ)+1)/2 * sin x^2 * angle w x^(k+1) * ha

theorem S_succ (w : ℝ) (k : ℕ) :
    S w (k+1) = (C w k + 2*(k : ℝ)*S w k) / (2*(k : ℝ)+2) := by
  have hu := (angle_cont w).pow (k+1)
  have hv := (continuous_sin.pow 2).mul hu
  have hw := (continuous_sin.pow 2).mul ((angle_cont w).pow (k+1+1))
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := π)
    (fun x _ ↦ moment_deriv w k x)
    (((hu.add (continuous_const.mul hv)).sub (continuous_const.mul hw)).intervalIntegrable _ _)
  have hf := angle_pow_int w k
  have hg := (sin_angle_int w k).const_mul (2*(k : ℝ))
  have hh := (sin_angle_int w (k+1)).const_mul (2*(k : ℝ)+2)
  have hfg : IntegrableOn (fun x ↦ angle w x^(k+1) +
      2*(k : ℝ) * (sin x^2 * angle w x^(k+1))) (Ioc (0 : ℝ) π) := hf.add hg
  rw [intervalIntegral.integral_of_le pi_pos.le, integral_sub hfg hh,
    integral_add hf hg, integral_const_mul, integral_const_mul, sin_pi, sin_zero, zero_mul,
    zero_mul, zero_mul, zero_mul, sub_zero] at hi
  unfold C S
  rw [eq_div_iff (by positivity)]
  linear_combination -1 / π * hi

theorem C_succ (w : ℝ) (k : ℕ) :
    C w (k+1) = ratio (w^2) * C w k + (1-ratio (w^2)) * S w (k+1) := by
  have he : (fun x ↦ angle w x^(k+1+1)) =
      (fun x ↦ ratio (w^2) * angle w x^(k+1) +
        (1-ratio (w^2)) * (sin x^2 * angle w x^(k+1+1))) := by
    funext x
    linear_combination angle w x^(k+1) * angle_eq w x
  unfold C S
  rw [he, integral_add ((angle_pow_int w k).const_mul (ratio (w^2)))
    ((sin_angle_int w (k+1)).const_mul (1-ratio (w^2))), integral_const_mul, integral_const_mul]
  ring

theorem cos_angle_integral (w : ℝ) (k : ℕ) :
    (∫ x in Ioc (0 : ℝ) π, cos x^2 * angle w x^(k+1)) / π = C w k - S w k := by
  have he : (fun x ↦ cos x^2 * angle w x^(k+1)) =
      (fun x ↦ angle w x^(k+1) - sin x^2 * angle w x^(k+1)) := by
    funext x
    linear_combination angle w x^(k+1) * sin_sq_add_cos_sq x
  unfold C S
  rw [he, integral_sub (angle_pow_int w k) (sin_angle_int w k), sub_div]

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
