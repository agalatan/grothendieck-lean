import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-!
# Two moments of the squared hinge

The integrand vanishes above `|x|²`. On the remaining interval the
substitution `z = t²` reduces each moment to a polynomial integral.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Set

private theorem hinge_cut (x : ℝ) (w : ℝ → ℝ) :
    (fun z => w z * (max (|x| - Real.sqrt z) 0)^2) =
      (Iic (|x|^2)).indicator (fun z => w z * (|x| - Real.sqrt z)^2) := by
  funext z
  by_cases hz : z ∈ Iic (|x|^2)
  · have hs : Real.sqrt z ≤ |x| := Real.sqrt_le_iff.mpr ⟨abs_nonneg _, hz⟩
    rw [indicator_of_mem hz, max_eq_left (sub_nonneg.mpr hs)]
  · have hs : |x| ≤ Real.sqrt z := le_of_not_ge fun h => hz (Real.sqrt_le_iff.mp h).2
    rw [indicator_of_notMem hz, max_eq_right (sub_nonpos.mpr hs), zero_pow (by decide), mul_zero]

private theorem hinge_int (x : ℝ) {w : ℝ → ℝ} (hw : Continuous w) :
    IntegrableOn (fun z => w z * (max (|x| - Real.sqrt z) 0)^2) (Ioi (0 : ℝ)) := by
  rw [hinge_cut, integrableOn_indicator_iff measurableSet_Iic.nullMeasurableSet,
    inter_comm, Ioi_inter_Iic]
  exact Continuous.integrableOn_Ioc (by fun_prop)

theorem hinge_mass_integrable (x : ℝ) :
    IntegrableOn (fun z => (max (|x| - Real.sqrt z) 0)^2) (Ioi (0 : ℝ)) := by
  simpa only [one_mul] using hinge_int x (continuous_const (y := (1 : ℝ)))

theorem hinge_first_integrable (x : ℝ) :
    IntegrableOn (fun z => z * (max (|x| - Real.sqrt z) 0)^2) (Ioi (0 : ℝ)) :=
  hinge_int x continuous_id

private theorem hinge_interval (x : ℝ) {w : ℝ → ℝ} (hw : Continuous w) :
    (∫ z in Ioi (0 : ℝ), w z * (max (|x| - Real.sqrt z) 0)^2) =
      ∫ t in (0 : ℝ)..|x|, w (t^2) * (|x| - t)^2 * (2*t) := by
  rw [hinge_cut, setIntegral_indicator measurableSet_Iic, Ioi_inter_Iic,
    ← intervalIntegral.integral_of_le (sq_nonneg |x|)]
  have hs := intervalIntegral.integral_comp_mul_deriv
    (a := 0) (b := |x|) (f := fun t => t^2) (f' := fun t => 2*t)
    (g := fun z => w z * (|x| - Real.sqrt z)^2)
    (fun t _ => by simpa using hasDerivAt_pow 2 t) (by fun_prop) (by fun_prop)
  rw [zero_pow (by decide : 2 ≠ 0)] at hs
  rw [← hs]
  apply intervalIntegral.integral_congr
  intro t ht
  rw [uIcc_of_le (abs_nonneg x)] at ht
  simp only [Function.comp_apply, Real.sqrt_sq ht.1]

theorem hinge_mass (x : ℝ) :
    (∫ z in Ioi (0 : ℝ), (max (|x| - Real.sqrt z) 0)^2) = x^4/6 := by
  have h := hinge_interval x (continuous_const (y := (1 : ℝ)))
  simp only [one_mul] at h
  rw [h, intervalIntegral.integral_eq_sub_of_hasDerivAt
    (f := fun t : ℝ => |x|^2*t^2 - (4/3*|x|)*t^3 + t^4/2)]
  · rw [show x^4 = (x^2)^2 by ring, ← sq_abs x]
    ring
  · intro t _
    convert! (((((hasDerivAt_id' t).pow 2).const_mul (|x|^2)).sub
      (((hasDerivAt_id' t).pow 3).const_mul (4/3*|x|))).add
      (((hasDerivAt_id' t).pow 4).div_const 2)) using 1
    ring
  · exact Continuous.intervalIntegrable (by fun_prop) _ _

theorem hinge_first (x : ℝ) :
    (∫ z in Ioi (0 : ℝ), z * (max (|x| - Real.sqrt z) 0)^2) = x^6/30 := by
  rw [hinge_interval x (w := fun z => z) continuous_id,
    intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun t : ℝ => (|x|^2/2)*t^4 - (4/5*|x|)*t^5 + t^6/3)]
  · rw [show x^6 = (x^2)^3 by ring, ← sq_abs x]
    ring
  · intro t _
    convert! (((((hasDerivAt_id' t).pow 4).const_mul (|x|^2/2)).sub
      (((hasDerivAt_id' t).pow 5).const_mul (4/5*|x|))).add
      (((hasDerivAt_id' t).pow 6).div_const 3)) using 1
    ring
  · exact Continuous.intervalIntegrable (by fun_prop) _ _

end Grothe.LowerAnalytic.HalfTilt
