import Grothe.LowerAnalytic.HalfTiltSlicePotential
import Grothe.LowerAnalytic.HalfTiltHolomorphicSmooth

/-!
# The sign response of a radial primitive

The signed projected law may change sign. Computing its cumulative
integral only requires absolute integrability, evenness and a
derivative identity on the nonnegative half-line.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic Set MeasureTheory Real Filter

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

theorem sign_imbalance (hi : Integrable f) (s : ℝ) :
    (∫ x, f x * Real.sign (x+s)) = -imbalance f (-s) := by
  have he : (fun x => f x * Real.sign (x+s)) =ᵐ[volume]
      (fun x => f x - 2 * (Iic (-s)).indicator f x) := by
    filter_upwards [volume.ae_ne (-s)] with x hx
    rcases hx.lt_or_gt with hl | hr
    · rw [indicator_of_mem (mem_Iic.mpr hl.le), Real.sign_of_neg (by linarith only [hl])]
      ring
    rw [indicator_of_notMem (notMem_Iic.mpr hr), Real.sign_of_pos (by linarith only [hr])]
    ring
  rw [integral_congr_ae he, integral_sub hi ((hi.indicator measurableSet_Iic).const_mul _),
    integral_const_mul, integral_indicator measurableSet_Iic, imbalance, cumulative]
  ring

theorem profile_sign (p : Profile) (hi : Integrable (fun x : ℝ => p.ell (x^2))) (s : ℝ) :
    (∫ x : ℝ, p.ell (x^2) * Real.sign (x+s)) = -2*s*p.h (s^2) := by
  let D := fun x : ℝ => p.ell (x^2)
  have hc : Continuous D :=
    (continuous_iff_continuousAt.mpr fun t => (p.ell_deriv t).continuousAt).comp
      (continuous_id'.pow 2)
  have he (x : ℝ) : D (-x) = D x := by simp only [D, neg_sq]
  have hd (x : ℝ) :
      HasDerivAt (fun y => imbalance D (-1*y) - 2*y*p.h (y^2)) 0 x := by
    have hu := ((hasDerivAt_id' x).const_mul 2).mul ((p.first (x^2)).comp x (hasDerivAt_pow 2 x))
    refine ((imbalance_deriv hc hi 1 x).fun_sub hu).congr_deriv ?_
    simp only [neg_one_mul, D, neg_sq, Profile.ell, Function.comp_apply, Nat.cast_ofNat,
      Nat.reduceSub, pow_one]
    ring
  have hh := is_const_of_deriv_eq_zero (fun t => (hd t).differentiableAt)
    (fun t => (hd t).deriv) s 0
  have hz : imbalance D 0 = 0 := imbalance_zero hi he
  change imbalance D (-1*s) - 2*s*p.h (s^2) = imbalance D (-1*0) - 2*0*p.h (0^2) at hh
  rw [neg_one_mul, mul_zero, hz, mul_zero, zero_mul, sub_zero] at hh
  rw [sign_imbalance hi]
  change -imbalance D (-s) = _
  rw [sub_eq_zero.mp hh]
  ring

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
