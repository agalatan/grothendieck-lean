import Grothe.LowerAnalytic.HalfTiltODEVertical
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-!
# The angular normalizations

An elementary angle correction gives a single primitive on the whole
interval, including the point where the tangent changes sign at infinity.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Real MeasureTheory Set

noncomputable section

def angle (w x : ℝ) : ℝ := ratio ((w*cos x)^2)

def C (w : ℝ) (k : ℕ) : ℝ := (∫ x in Ioc (0 : ℝ) π, angle w x^(k+1)) / π
def S (w : ℝ) (k : ℕ) : ℝ := (∫ x in Ioc (0 : ℝ) π, sin x^2 * angle w x^(k+1)) / π

theorem angle_cont (w : ℝ) : Continuous (angle w) := by
  unfold angle ratio
  have hd : Continuous (fun x : ℝ ↦ 4+(w*cos x)^2) := by fun_prop
  exact (continuous_const (y := (4 : ℝ))).div hd
    (fun x ↦ (show 0 < 4+(w*cos x)^2 by positivity).ne')

theorem angle_eq (w x : ℝ) :
    angle w x = ratio (w^2) + (1-ratio (w^2)) * (sin x^2 * angle w x) := by
  have ha : (4+(w*cos x)^2) * angle w x = 4 := by
    rw [angle, ratio, mul_div_cancel₀ _ (by positivity)]
  have hw : (4+w^2) * ratio (w^2) = 4 := by
    rw [ratio, mul_div_cancel₀ _ (by positivity)]
  apply mul_left_cancel₀ (by positivity : 4+w^2 ≠ 0)
  linear_combination ha + (sin x^2 * angle w x - 1) * hw -
    w^2 * angle w x * sin_sq_add_cos_sq x

private def correction (a x : ℝ) :=
  x + arctan ((1-a)*(sin x*cos x)/(a*cos x^2 + sin x^2))

private theorem frac_deriv {d : ℝ} (hd : 0 < d) (n n' d' : ℝ) :
    1 + 1/(1+(n/d)^2) * ((n'*d - n*d')/d^2) =
      (d^2+n^2+n'*d-n*d')/(d^2+n^2) := by
  rw [div_pow, show 1+n^2/d^2 = (d^2+n^2)/d^2 by
    rw [add_div, div_self (by positivity)]]
  field_simp
  ring

private theorem correction_algebra {s c a : ℝ} (hc : s^2+c^2=1)
    (hd : 0 < a*c^2+s^2) :
    let n := (1-a)*(s*c)
    let d := a*c^2+s^2
    1 + 1/(1+(n/d)^2) * (((1-a)*(c^2-s^2)*d - n*(2*(1-a)*s*c))/d^2) =
      a / (a^2*c^2+s^2) := by
  intro n d
  rw [frac_deriv (show 0 < d from hd)]
  congr 1
  · unfold d n
    linear_combination a * (s^2+c^2+1) * hc
  · unfold d n
    linear_combination (a^2*c^2+s^2) * hc

private theorem correction_deriv {a w : ℝ} (ha : 1 ≤ a)
    (hw : a^2 = 1+w^2/4) (x : ℝ) :
    HasDerivAt (correction a) (a * angle w x) x := by
  have hs := hasDerivAt_sin x
  have hc := hasDerivAt_cos x
  have hd : 0 < a*cos x^2 + sin x^2 := by
    nlinarith [sin_sq_add_cos_sq x, mul_nonneg (sub_nonneg.mpr ha) (sq_nonneg (cos x))]
  have hn : HasDerivAt (fun y ↦ (1-a)*(sin y*cos y)) ((1-a)*(cos x^2-sin x^2)) x := by
    refine ((hs.mul hc).const_mul (1-a)).congr_deriv ?_
    ring
  have hm : HasDerivAt (fun y ↦ a*cos y^2+sin y^2) (2*(1-a)*sin x*cos x) x := by
    refine (((hc.pow 2).const_mul a).add (hs.pow 2)).congr_deriv ?_
    simp only [Nat.cast_ofNat, Nat.reduceSub, pow_one]
    ring
  refine ((hasDerivAt_id' x).add ((hn.fun_div hm hd.ne').arctan)).congr_deriv ?_
  rw [correction_algebra (sin_sq_add_cos_sq x) hd]
  rw [show a^2*cos x^2+sin x^2 = (4+(w*cos x)^2)/4 by
    linear_combination cos x^2 * hw + sin_sq_add_cos_sq x]
  rw [angle, ratio, div_div_eq_mul_div, mul_div_assoc]

theorem C_zero (w : ℝ) : C w 0 = √(ratio (w^2)) := by
  let a := √(1+w^2/4)
  have ha : 1 ≤ a := by
    simpa only [Real.sqrt_one] using! Real.sqrt_le_sqrt (show (1 : ℝ) ≤ 1+w^2/4 by linarith [sq_nonneg w])
  have ha' : 0 < a := zero_lt_one.trans_le ha
  have hw : a^2 = 1+w^2/4 := sq_sqrt (by positivity)
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := π)
    (fun x _ ↦ correction_deriv ha hw x) ((continuous_const.mul (angle_cont w)).intervalIntegrable _ _)
  rw [intervalIntegral.integral_of_le pi_pos.le, integral_const_mul] at hi
  simp only [correction, sin_pi, sin_zero, zero_mul, mul_zero, zero_div, arctan_zero,
    add_zero, sub_zero] at hi
  have hz : ratio (w^2) = (a^2)⁻¹ := by
    rw [hw, ratio]
    field_simp
  unfold C
  simp only [Nat.zero_add, pow_one, hz, sqrt_inv, Real.sqrt_sq ha'.le]
  rw [div_eq_iff pi_pos.ne', inv_mul_eq_div, eq_div_iff ha'.ne', mul_comm]
  exact hi

theorem S_zero (w : ℝ) : S w 0 = √(ratio (w^2)) / (1 + √(ratio (w^2))) := by
  by_cases hw : w = 0
  · subst w
    unfold S
    simp [angle, ratio]
    rw [← intervalIntegral.integral_of_le pi_pos.le, integral_sin_sq, sin_zero, sin_pi]
    field_simp
    ring
  have h : ratio (w^2) < 1 := by
    rw [ratio, div_lt_one (by positivity)]
    exact lt_add_of_pos_right _ (sq_pos_of_ne_zero hw)
  have hi : C w 0 = ratio (w^2) + (1-ratio (w^2)) * S w 0 := by
    have hc : Continuous (fun x ↦ (1-ratio (w^2)) * (sin x^2*angle w x)) :=
      continuous_const.mul ((continuous_sin.pow 2).mul (angle_cont w))
    have he := integral_congr_ae (μ := volume.restrict (Ioc (0 : ℝ) π))
      (show angle w =ᵐ[volume.restrict (Ioc (0 : ℝ) π)]
        (fun x ↦ ratio (w^2) + (1-ratio (w^2)) * (sin x^2*angle w x)) from
        Filter.Eventually.of_forall (angle_eq w))
    have hconst : (∫ _ in Ioc (0 : ℝ) π, ratio (w^2)) = π * ratio (w^2) := by
      rw [← intervalIntegral.integral_of_le pi_pos.le, intervalIntegral.integral_const,
        smul_eq_mul, sub_zero]
    rw [integral_add (integrableOn_const (by simp : volume (Ioc (0 : ℝ) π) ≠ ⊤))
      (hc.integrableOn_Icc.mono_set Ioc_subset_Icc_self), integral_const_mul, hconst] at he
    unfold C S
    simp only [Nat.zero_add, pow_one]
    rw [he, add_div, mul_div_cancel_left₀ _ pi_pos.ne', mul_div_assoc]
  rw [C_zero] at hi
  have hz := sq_sqrt (ratio_pos (sq_nonneg w)).le
  apply mul_left_cancel₀ (sub_pos.mpr h).ne'
  rw [show (1-ratio (w^2)) * (√(ratio (w^2))/(1+√(ratio (w^2)))) =
      √(ratio (w^2))-ratio (w^2) by
        field_simp
        linear_combination -hz]
  linarith only [hi]

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
