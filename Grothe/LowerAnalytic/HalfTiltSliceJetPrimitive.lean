import Grothe.LowerAnalytic.HalfTiltSliceMarginal

/-!
# A primitive for the averaged density derivative

At s > 0 put t = level⁻¹(z²s). The derivative of
1 − exp(−t)(1 + z²s jac(t)) is s² times the dilated density
integrand. The value at z = 1 gives exactly the nonsingular divided
difference used in both probe columns.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set MeasureTheory

variable {P : SliceParam} {s t : ℝ}

noncomputable section

def divided (P : SliceParam) (t : ℝ) : ℝ :=
  (sliceJet t + 2 * P.b * exp (-t) / P.B t) / P.A t ^ 4

def Good.primitive (h : P.Good) (s z : ℝ) : ℝ :=
  let t := h.order.symm (z^2*s)
  1 - exp (-t) * (1 + z^2*s*P.jac t)

def Good.dilated (h : P.Good) (s z : ℝ) : ℝ :=
  z^3 * (P.values 0 (h.order.symm (z^2*s))).density

private theorem primitive_algebra (u z d r e : ℝ) :
    -(e * -(d * (2*z*u)) * (1 + z^2*u*d) +
      e * ((2*z*u)*d + z^2*u * (((1-r)*d)*(d * (2*z*u))))) =
      u^2 * (z^3 * (-2 * (e * (-r*d*d)))) := by ring

theorem Good.primitive_deriv (h : P.Good) (hs : 0 ≤ s) (z : ℝ) :
    HasDerivAt (h.primitive s) (s^2 * h.dilated s z) z := by
  let t := h.order.symm (z^2*s)
  have ht : 0 ≤ t := by
    rw [← h.level_strict.le_iff_le, level_zero]
    exact (show 0 ≤ z^2*s by positivity).trans_eq (h.order.apply_symm_apply _).symm
  have hw : HasDerivAt (fun x : ℝ => x^2*s) (2*z*s) z := by
    simpa using (hasDerivAt_pow 2 z).mul_const s
  have hr := (h.deriv_inverse (v := z^2*s) (by positivity)).comp z hw
  have hd := ((hr.neg.exp).mul ((hw.mul ((h.jac_deriv ht).comp z hr)).const_add 1)).const_sub 1
  refine hd.congr_deriv ?_
  simp only [Function.comp_apply, Pi.neg_apply, Pi.mul_apply, dilated, density_eq, slope]
  exact primitive_algebra s z (P.jac t) (P.score t) (exp (-t))

theorem Good.primitive_one (h : P.Good) (hs : 0 < s) :
    h.primitive s 1 = s^2 * P.divided (h.order.symm s) := by
  let t := h.order.symm s
  have ht : 0 < t := by
    rw [← h.level_strict.lt_iff_lt, level_zero]
    exact hs.trans_eq (h.order.apply_symm_apply _).symm
  have he : s = t * P.A t^2 := by
    have hh : P.level t = s := h.order.apply_symm_apply s
    rw [level, max_eq_left ht.le] at hh
    exact hh.symm
  simp only [primitive, one_pow, one_mul]
  change 1 - exp (-t) * (1 + s*P.jac t) = s^2 * P.divided t
  rw [he, divided, sliceJet_eq ht.ne', jac]
  have ha := (h.A_pos ht.le).ne'
  have hb := (h.B_pos ht.le).ne'
  field_simp
  unfold A B
  ring

theorem Good.dilated_integral (h : P.Good) (hs : 0 < s) :
    (∫ z in Ioc (0 : ℝ) 1, h.dilated s z) = P.divided (h.order.symm s) := by
  have hc : Continuous (h.dilated s) := by
    have he (z : ℝ) : 0 ≤ h.order.symm (z^2*s) := by
      rw [← h.level_strict.le_iff_le, level_zero]
      exact (show 0 ≤ z^2*s by positivity).trans_eq (h.order.apply_symm_apply _).symm
    obtain ⟨_,_,hd⟩ := P.slope_raw.derivative h
    have ht : Continuous (fun z : ℝ => h.order.symm (z^2*s)) := h.order.symm.continuous.comp
      (by fun_prop : Continuous (fun z : ℝ => z^2*s))
    have hc : Continuous (fun z : ℝ => P.slope (h.order.symm (z^2*s))) :=
      continuous_iff_continuousAt.mpr fun z => (hd _ (he z)).continuousAt.comp (f := fun z : ℝ => h.order.symm (z^2*s)) (x := z) ht.continuousAt
    unfold dilated
    simp_rw [density_eq]
    exact (continuous_id'.pow 3).mul (continuous_const.mul (ht.neg.rexp.mul hc))
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt
    (a := 0) (b := 1) (fun z _ => h.primitive_deriv hs.le z)
    ((continuous_const.mul hc).intervalIntegrable 0 1)
  have hz : h.order.symm 0 = 0 := h.order.injective (by
    rw [h.order.apply_symm_apply]; exact P.level_zero.symm)
  have h₀ : h.primitive s 0 = 0 := by simp [primitive, hz]
  rw [intervalIntegral.integral_of_le zero_le_one, integral_const_mul,
    h.primitive_one hs, h₀, sub_zero] at hi
  exact mul_left_cancel₀ (by positivity : s^2 ≠ 0) hi

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
