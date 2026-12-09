import Grothe.LowerAnalytic.HalfTiltSliceAbsolute

/-!
# The translated norm in terms of two smooth integrals

The segment primitive gives the zeroth signed moment and the boundary
term gives the first moment. Both uses of the same horizontal shift
are exact.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic Set MeasureTheory Real Filter

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

theorem Good.absolute_eq (h : P.Good) (hi : Integrable P.coord gaussC)
    (j : Profile) (hj : ∀ t, 0 ≤ t → j.h t + 2*t*j.d t = h.marginal t) (s : ℝ) :
    (∫ z, |P.coord z+s| ∂gaussC) = 2*h.edgeMass (s^2) + 2*s^2*j.h (s^2) := by
  let f := fun x : ℝ => h.marginal (x^2)
  have he (x : ℝ) : f (-x) = f x := by simp [f]
  have hc : Continuous f := by
    have hu : ContinuousOn h.marginal (Ici 0) :=
      fun _ hx => (h.marginal_deriv hx).continuousWithinAt
    exact hu.comp_continuous (by fun_prop : Continuous (fun x : ℝ => x^2)) (fun x => sq_nonneg x)
  obtain ⟨ha,hb⟩ := h.marginal_integrable hi
  have hd (x : ℝ) :
      HasDerivAt (fun y => imbalance f (-1*y) + 2*y*j.h (y^2)) 0 x := by
    have hw := ((hasDerivAt_id' x).const_mul 2).mul ((j.first (x^2)).comp x (hasDerivAt_pow 2 x))
    refine ((imbalance_deriv hc ha 1 x).fun_add hw).congr_deriv ?_
    simp only [neg_one_mul, f, Function.comp_apply, Nat.cast_ofNat, Nat.reduceSub, pow_one, neg_sq]
    linear_combination 2 * hj (x^2) (sq_nonneg _)
  have hh := is_const_of_deriv_eq_zero (fun t => (hd t).differentiableAt)
    (fun t => (hd t).deriv) s 0
  have hz : imbalance f 0 = 0 := imbalance_zero ha he
  change imbalance f (-1*s) + 2*s*j.h (s^2) = imbalance f (-1*0) + 2*0*j.h (0^2) at hh
  rw [neg_one_mul, mul_zero, hz, mul_zero, zero_mul, add_zero] at hh
  have ht := potential_eq ha hb zero_lt_one s
  rw [potential, neg_one_mul, h.edgeMass_tail hi, div_one] at ht
  simp only [div_one] at ht
  have hp := h.marginal_law (φ := fun z => |z+s|)
    ((P.coord_measurable.add measurable_const).abs) ((hi.add (integrable_const s)).abs)
  rw [hp.2]
  unfold f at hh
  linarith only [ht, congrArg (s * ·) hh]

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
