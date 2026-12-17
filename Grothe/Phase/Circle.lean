-- Grothe/Phase/Circle.lean
import Mathlib.Analysis.SpecialFunctions.Complex.CircleMap
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic

/-!
# Sharp two-term phase average

Write `S = ‖a‖² + ‖b‖²`, `C = 2 ‖a‖ ‖b‖`. After a translation in the angle,
the squared modulus of the sum is `S - C + C u²`, where `u = √2 |cos t|`.
The chord of the square root gives `S - C + C u ≤ √S √(S - C + C u²)`.
This is exact when the moduli agree, the worst case for the lower bound.
-/

namespace Grothe.Phase

open Real intervalIntegral

private lemma integral_abs_cos_shift (d : ℝ) :
    (∫ t in (0 : ℝ)..π, |cos (t + d)|) = 2 := by
  have hp : Function.Periodic (fun t => |cos t|) π := fun t => by
    simp only [cos_add_pi, abs_neg]
  rw [integral_comp_add_right (fun x => |cos x|) d, zero_add, add_comm π d,
    hp.intervalIntegral_add_eq d (-(π / 2)), show -(π / 2) + π = π / 2 by ring]
  calc
    _ = ∫ t in -(π / 2)..π / 2, cos t := by
      apply integral_congr
      intro t ht
      rw [Set.uIcc_of_le (by linarith [pi_pos] : -(π / 2) ≤ π / 2)] at ht
      exact abs_of_nonneg (cos_nonneg_of_mem_Icc ht)
    _ = 2 := by rw [integral_cos, sin_neg, sin_pi_div_two]; norm_num

private lemma circle_sq (a b : ℂ) (t : ℝ) :
    ‖a * Complex.exp ((t : ℂ) * Complex.I) + b * Complex.exp (-(t : ℂ) * Complex.I)‖ ^ 2 =
      ‖a‖ ^ 2 + ‖b‖ ^ 2 - 2 * ‖a‖ * ‖b‖ +
        2 * ‖a‖ * ‖b‖ * (√2 * |cos (t + (a.arg - b.arg) / 2)|) ^ 2 := by
  have shift (z : ℂ) (u : ℝ) : circleMap 0 ‖z‖ (z.arg + u) =
      z * Complex.exp ((u : ℂ) * Complex.I) := by
    rw [circleMap_zero, Complex.ofReal_add, add_mul, Complex.exp_add, ← mul_assoc,
      Complex.norm_mul_exp_arg_mul_I]
  have neg : circleMap 0 (-‖b‖) (b.arg + -t) =
      -(b * Complex.exp (-(t : ℂ) * Complex.I)) := by
    simpa only [circleMap_zero, Complex.ofReal_neg, neg_mul] using
      congrArg Neg.neg (shift b (-t))
  rw [← sub_neg_eq_add, ← neg, ← shift, norm_circleMap_sub_circleMap_sq,
    show a.arg + t - (b.arg + -t) = 2 * (t + (a.arg - b.arg) / 2) by ring,
    cos_two_mul, mul_pow, sq_sqrt (by norm_num : (0 : ℝ) ≤ 2), sq_abs]
  ring

private lemma chord {S C u x : ℝ} (hC : 0 ≤ C) (hCS : C ≤ S) (hx : 0 ≤ x)
    (h : x ^ 2 = S - C + C * u ^ 2) : S - C + C * u ≤ √S * x := by
  apply le_of_sq_le_sq _ (mul_nonneg (sqrt_nonneg _) hx)
  rw [mul_pow, sq_sqrt (hC.trans hCS), h]
  linarith only [mul_nonneg (mul_nonneg hC (sub_nonneg.mpr hCS)) (sq_nonneg (u - 1))]

/-- Sharp lower estimate for the mean modulus of two counter-rotating phases. -/
theorem circle_lower (a b : ℂ) :
    (2 * √2 / π) * √(‖a‖ ^ 2 + ‖b‖ ^ 2) ≤
      π⁻¹ * ∫ t in (0 : ℝ)..π,
        ‖a * Complex.exp ((t : ℂ) * Complex.I) + b * Complex.exp (-(t : ℂ) * Complex.I)‖ := by
  let S := ‖a‖ ^ 2 + ‖b‖ ^ 2
  let C := 2 * ‖a‖ * ‖b‖
  let d := (a.arg - b.arg) / 2
  let f (t : ℝ) := ‖a * Complex.exp ((t : ℂ) * Complex.I) +
      b * Complex.exp (-(t : ℂ) * Complex.I)‖
  have hC : 0 ≤ C := by unfold C; positivity
  have hCS : C ≤ S := by unfold S C; linarith [sq_nonneg (‖a‖ - ‖b‖)]
  have hπ : 2 * √2 ≤ π := by
    linarith [sin_le (by positivity : 0 ≤ π / 4), sin_pi_div_four]
  have hm : (∫ t in (0 : ℝ)..π, S - C + C * (√2 * |cos (t + d)|)) ≤
      ∫ t in (0 : ℝ)..π, √S * f t := by
    apply integral_mono_on pi_pos.le
    · exact Continuous.intervalIntegrable (by fun_prop) _ _
    · exact Continuous.intervalIntegrable (by unfold f; fun_prop) _ _
    · exact fun t _ => chord hC hCS (norm_nonneg _) (circle_sq a b t)
  rw [integral_add intervalIntegrable_const (Continuous.intervalIntegrable (by fun_prop) _ _),
    integral_const, smul_eq_mul, sub_zero, integral_const_mul, integral_const_mul,
    integral_abs_cos_shift, integral_const_mul] at hm
  rcases (hC.trans hCS).eq_or_lt with h | h
  · have hs : √S = 0 := by rw [← h, sqrt_zero]
    change 2 * √2 / π * √S ≤ _
    rw [hs, mul_zero]
    exact mul_nonneg (by positivity) (integral_nonneg_of_forall pi_pos.le (fun _ => norm_nonneg _))
  · change 2 * √2 / π * √S ≤ π⁻¹ * ∫ t in (0 : ℝ)..π, f t
    rw [div_mul_eq_mul_div, ← div_eq_inv_mul, div_le_div_iff_of_pos_right pi_pos]
    apply (mul_le_mul_iff_right₀ (sqrt_pos.mpr h)).mp
    rw [← mul_assoc, mul_comm (√S) (2 * √2), mul_assoc, ← sq, sq_sqrt h.le]
    linarith only [hm, mul_nonneg (sub_nonneg.mpr hπ) (sub_nonneg.mpr hCS)]

/-- Unit coefficients attain the lower bound for every choice of arguments. -/
theorem circle_unit {a b : ℂ} (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) :
    (∫ t in (0 : ℝ)..π,
      ‖a * Complex.exp ((t : ℂ) * Complex.I) + b * Complex.exp (-(t : ℂ) * Complex.I)‖) = 4 := by
  calc
    _ = ∫ t in (0 : ℝ)..π, 2 * |cos (t + (a.arg - b.arg) / 2)| := by
      apply integral_congr
      intro t _
      apply (sq_eq_sq₀ (norm_nonneg _) (by positivity)).mp
      rw [circle_sq, ha, hb, mul_pow (√2), sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
      ring
    _ = 4 := by rw [integral_const_mul, integral_abs_cos_shift]; norm_num

private lemma integral_circle_sq (a b : ℂ) :
    (∫ t in (0 : ℝ)..π,
      ‖a * Complex.exp ((t : ℂ) * Complex.I) + b * Complex.exp (-(t : ℂ) * Complex.I)‖ ^ 2)
        = π * (‖a‖ ^ 2 + ‖b‖ ^ 2) := by
  have hc (d : ℝ) : (∫ t in (0 : ℝ)..π, cos (t + d) ^ 2) = π / 2 := by
    rw [integral_comp_add_right (fun x => cos x ^ 2) d, integral_cos_sq, zero_add,
      add_comm π d, cos_add_pi, sin_add_pi]
    ring
  simp_rw [circle_sq, mul_pow (√2), sq_sqrt (by norm_num : (0 : ℝ) ≤ 2), sq_abs]
  rw [integral_add intervalIntegrable_const (Continuous.intervalIntegrable (by fun_prop) _ _),
    integral_const, smul_eq_mul, sub_zero, integral_const_mul, integral_const_mul, hc]
  ring

/-- The matching upper estimate follows by subtracting the square of the mean. -/
theorem circle_upper (a b : ℂ) :
    (π⁻¹ * ∫ t in (0 : ℝ)..π,
      ‖a * Complex.exp ((t : ℂ) * Complex.I) + b * Complex.exp (-(t : ℂ) * Complex.I)‖) ≤
        √(‖a‖ ^ 2 + ‖b‖ ^ 2) := by
  let f (t : ℝ) := ‖a * Complex.exp ((t : ℂ) * Complex.I) +
      b * Complex.exp (-(t : ℂ) * Complex.I)‖
  let m := π⁻¹ * ∫ t in (0 : ℝ)..π, f t
  have hmean : π * m = ∫ t in (0 : ℝ)..π, f t := by
    unfold m
    rw [← mul_assoc, mul_inv_cancel₀ pi_pos.ne', one_mul]
  have h : (∫ t in (0 : ℝ)..π, (2 * m) * f t) ≤ ∫ t in (0 : ℝ)..π, f t ^ 2 + m ^ 2 := by
    have hf : Continuous f := by unfold f; fun_prop
    apply integral_mono_on pi_pos.le
    · exact Continuous.intervalIntegrable (by fun_prop) _ _
    · exact Continuous.intervalIntegrable (by fun_prop) _ _
    · intro t _
      linarith [sq_nonneg (m - f t)]
  have hs : (∫ t in (0 : ℝ)..π, f t ^ 2) = π * (‖a‖ ^ 2 + ‖b‖ ^ 2) :=
    integral_circle_sq a b
  rw [integral_const_mul, ← hmean, integral_add
    (Continuous.intervalIntegrable (by unfold f; fun_prop) _ _) intervalIntegrable_const,
    hs, integral_const, smul_eq_mul, sub_zero] at h
  change m ≤ _
  apply le_of_sq_le_sq _ (sqrt_nonneg _)
  rw [sq_sqrt (by positivity)]
  apply (mul_le_mul_iff_right₀ pi_pos).mp
  linarith only [h]

end Grothe.Phase
