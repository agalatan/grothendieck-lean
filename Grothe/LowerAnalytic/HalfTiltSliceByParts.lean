import Grothe.LowerAnalytic.HalfTiltSliceSegment

/-!
# Removing the averaged marginal from angular integrals

Differentiating sin θ cos θ J((w cos θ)²) replaces the segment
average by the marginal itself. No derivative estimate on J and
no division by w is needed, even for zero translation.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic Set MeasureTheory Real Filter

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

set_option maxHeartbeats 650000 in
private theorem angular_deriv (p : Profile) (w x : ℝ) :
    HasDerivAt (fun t => sin t * cos t * p.h ((w*cos t)^2))
      (cos x ^ 2 * p.h ((w*cos x)^2) -
       sin x ^ 2 * (p.h ((w*cos x)^2) + 2*(w*cos x)^2*p.d ((w*cos x)^2))) x := by
  have hc := Real.hasDerivAt_cos x
  have hw : HasDerivAt (fun z => (w*cos z)^2) (2*(w*cos x)*(w * -sin x)) x := by
    simpa only [Nat.cast_ofNat, Nat.reduceSub, pow_one] using! (hc.const_mul w).pow 2
  have hd := (p.first ((w*cos x)^2)).comp x hw
  refine (((Real.hasDerivAt_sin x).mul hc).mul hd).congr_deriv ?_
  simp only [Function.comp_apply, Pi.mul_apply]
  ring

theorem Good.marginal_angle (h : P.Good) (p : Profile)
    (hp : ∀ v, 0 ≤ v → p.h v + 2*v*p.d v = h.marginal v) (w : ℝ) :
    (∫ x in Ioc (0 : ℝ) π, cos x ^ 2 * p.h ((w*cos x)^2)) =
      ∫ x in Ioc (0 : ℝ) π, sin x ^ 2 * h.marginal ((w*cos x)^2) := by
  have hc : Continuous p.h := continuous_iff_continuousAt.mpr fun t => (p.first t).continuousAt
  have hd := p.cont_d
  have hu : Continuous (fun x => cos x ^ 2 * p.h ((w*cos x)^2)) := by fun_prop
  have hv : Continuous (fun x => sin x ^ 2 *
      (p.h ((w*cos x)^2) + 2*(w*cos x)^2*p.d ((w*cos x)^2))) := by fun_prop
  have he := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := π)
    (fun x _ => angular_deriv p w x) ((hu.sub hv).intervalIntegrable _ _)
  rw [intervalIntegral.integral_of_le pi_pos.le, integral_sub
    (hu.integrableOn_Icc.mono_set Ioc_subset_Icc_self)
    (hv.integrableOn_Icc.mono_set Ioc_subset_Icc_self)] at he
  simp only [sin_pi, sin_zero, zero_mul, sub_zero, hp _ (sq_nonneg _)] at he
  exact sub_eq_zero.mp he

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
