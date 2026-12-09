import Grothe.LowerAnalytic.HalfTiltSliceDeficit
import Grothe.LowerAnalytic.HalfTiltSliceMoments
import Grothe.LowerAnalytic.HalfTiltSliceSegment

/-!
# Absolute moment of a translated real projection

The first moment beyond a moving threshold has a particularly simple
boundary term. The derivative of the visible cubic cancels its own
Jacobian. This removes the absolute value before angular averaging.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic Set MeasureTheory Real Filter

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

open scoped Topology

private theorem project_decay (h : P.Good) :
    Tendsto (fun x : ℝ => h.project (fun _ => 1) (x^2)) atTop (𝓝 0) := by
  obtain ⟨M,hi,hb⟩ := h.majorant (.scalar 1)
  have he (y : ℝ) : Tendsto (fun x : ℝ => h.eval (fun _ => 1) (x^2) y) atTop (𝓝 0) := by
    have hu : Tendsto (fun x : ℝ => x^2+y^2) atTop atTop :=
      tendsto_atTop_mono (fun x => le_add_of_nonneg_right (sq_nonneg y))
        (tendsto_pow_atTop (by decide : (2 : ℕ) ≠ 0))
    have hr : Tendsto (fun x : ℝ => h.radius (x^2) y) atTop atTop :=
      h.order.symm.tendsto_atTop.comp hu
    simp only [Good.eval, mul_one]
    exact Real.tendsto_exp_atBot.comp (tendsto_neg_atTop_atBot.comp hr)
  have hc := tendsto_integral_filter_of_dominated_convergence
    (F := fun x : ℝ => h.eval (fun _ => 1) (x^2)) (f := fun _ => 0)
    (μ := volume.restrict (Ioi 0)) (l := atTop) M
    (Eventually.of_forall fun x => (h.eval_integrable (.scalar 1) (sq_nonneg x)).1)
    (Eventually.of_forall fun x => Eventually.of_forall fun y => by
      rw [Real.norm_eq_abs]
      exact hb y _ (sq_nonneg x)) hi (Eventually.of_forall he)
  simpa only [integral_zero, Good.project] using hc

def Good.edgeMass (h : P.Good) (v : ℝ) : ℝ := h.project (fun _ => 1) v / π

theorem Good.edgeMass_deriv (h : P.Good) (x : ℝ) :
    HasDerivAt (fun z : ℝ => -h.edgeMass (z^2)) (h.marginal (x^2)*x) x := by
  have h₀ : P.RationalPart (fun _ => (-1 : ℝ)) := .scalar _
  have hd : P.Decays (fun _ => 1) (fun t => -1 * P.jac t) := by
    intro t _
    exact ⟨_, hasDerivAt_const _ _, by ring⟩
  have hp := h.project_deriv (.scalar 1) (h₀.mul .jac) hd (sq_nonneg x)
  have hx := (hp.comp_hasDerivAt (h := fun z : ℝ => z^2) x (hasDerivAt_pow 2 x)
    (Eventually.of_forall fun y => sq_nonneg y)).neg.div_const π
  have he : h.project (fun t => -1 * P.jac t) (x^2) = -h.project P.jac (x^2) := by
    unfold project eval
    simp only [neg_one_mul, mul_neg, integral_neg]
  simp only [he, Nat.cast_ofNat, Nat.reduceSub, pow_one, Function.comp_def] at hx
  rw [show (fun z : ℝ => -h.edgeMass (z^2)) = (fun z : ℝ => -h.project (fun _ => 1) (z^2) / π)
    from funext fun _ => (neg_div _ _).symm]
  refine hx.congr_deriv ?_
  unfold marginal
  ring

theorem Good.edgeMass_tail (h : P.Good) (hi : Integrable P.coord gaussC) (s : ℝ) :
    imbalance (fun x => h.marginal (x^2)*x) (-s) = -2*h.edgeMass (s^2) := by
  let f := fun x : ℝ => h.marginal (x^2)*x
  have hj : Integrable f := (h.marginal_integrable hi).2
  have hz : (∫ x, f x) = 0 := by
    have hh := integral_neg_eq_self f volume
    simp only [f, neg_sq, mul_neg, integral_neg] at hh
    unfold f
    linarith only [hh]
  have ht : Tendsto (fun z : ℝ => -h.edgeMass (z^2)) atTop (𝓝 0) := by
    simpa only [edgeMass, zero_div, neg_zero] using
      ((project_decay h).div_const π).neg
  have he := integral_Ioi_of_hasDerivAt_of_tendsto'
    (fun x (_ : x ∈ Ici (-s)) => h.edgeMass_deriv x) hj.integrableOn ht
  have ha := intervalIntegral.integral_Iic_add_Ioi (b := -s) hj.integrableOn hj.integrableOn
  rw [hz] at ha
  change 2 * (∫ x in Iic (-s), f x) - (∫ x, f x) = _
  rw [hz]
  simp only [neg_sq, sub_neg_eq_add, zero_add] at he
  unfold f at ha ⊢
  linarith only [ha, he]

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
