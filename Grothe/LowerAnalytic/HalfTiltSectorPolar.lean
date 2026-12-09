import Grothe.LowerAnalytic.HalfTiltReflect
import Grothe.LowerAnalytic.HalfTiltSectorBall
import Grothe.LowerAnalytic.HalfTiltSliceChange

/-!
# Polar coordinates centred at the translated pole

After pairing the two signed remainders, change variables by the
visible cubic and translate the origin to the pole. The radial Jacobian
cancels the inverse norm in the remainder estimate.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set Grothe.Lower

noncomputable section

def pairedRemainder (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) : ℝ :=
  let x := translated a (d 0) z
  (excess x (expansion (perturb a d 1) z) + excess x (expansion (perturb a d (-1)) z)) / 2

theorem remainder_measurable (a : TiltRow) (d : Fin 6 → ℂ) :
    Measurable (pairedRemainder a d) := by
  have hx : Continuous (translated a (d 0)) := (continuous_Lf _ _).add continuous_const
  have hs (s : ℂ) : Continuous (expansion (perturb a d s)) :=
    continuous_finsetSum _ fun j _ ↦ continuous_const.mul (continuous_fibreB j)
  have he (s : ℂ) : Measurable (fun z ↦
      excess (translated a (d 0) z) (expansion (perturb a d s) z)) := by
    have hh := Complex.continuous_re.comp ((Complex.continuous_conj.comp hx).mul (hs s))
    exact ((measurable_const.mul (hx.add (hs s)).norm.measurable).sub
      (measurable_const.mul hx.norm.measurable)).sub
        (measurable_const.mul (hh.measurable.div hx.norm.measurable))
  exact ((he 1).add (he (-1))).div_const 2

theorem pairedRemainder_integral (a : TiltRow) (d : Fin 6 → ℂ) :
    Integrable (pairedRemainder a d) gaussC ∧
    (∫ z, pairedRemainder a d z ∂gaussC) =
      sectionCost a d - reference a (d 0) - 2*variation a (d 0) (d 1) (d 2) := by
  have hx := translated_int a (d 0)
  have hi (s : ℂ) := excess_int hx (expansion_int (perturb a d s))
  refine ⟨((hi 1).add (hi (-1))).div_const 2, ?_⟩
  unfold pairedRemainder
  rw [integral_div, integral_add (hi 1) (hi (-1)),
    excess_integral hx (expansion_int (perturb a d 1)),
    excess_integral hx (expansion_int (perturb a d (-1))),
    ← signedCost_sum, ← signedLin_sum]
  unfold signedCost signedLin reference translated
  ring

namespace SliceParam

variable {P : SliceParam}

def Good.preimage (h : P.Good) (w : ℂ) : ℂ :=
  w / (P.A (h.order.symm (Complex.normSq w)) : ℂ)

def Good.planeWeight (h : P.Good) (w : ℂ) : ℝ :=
  let t := h.order.symm (Complex.normSq w)
  π⁻¹ * exp (-t) * P.jac t

theorem Good.planeWeight_nonneg (h : P.Good) (w : ℂ) : 0 ≤ h.planeWeight w := by
  have ha := h.A_pos (h.inverse_nonneg w)
  have hb := h.B_pos (h.inverse_nonneg w)
  unfold planeWeight jac
  positivity

theorem Good.shifted_polar (h : P.Good) (q : ℂ) {F : ℂ → ℝ}
    (hm : Measurable F) (hi : Integrable F gaussC) :
    (∫ z, F z ∂gaussC) = ∫ p in Complex.polarCoord.target,
      let w := Complex.polarCoord.symm p - q
      h.planeWeight w * (p.1 * F (h.preimage w)) := by
  let T (w : ℂ) := h.planeWeight w * F (h.preimage w)
  have he : (∫ z, F z ∂gaussC) = ∫ w, T w := (h.integral_change hm hi).2
  rw [he, ← integral_sub_right_eq_self T q, ← Complex.integral_comp_polarCoord_symm]
  refine integral_congr_ae (Filter.Eventually.of_forall fun p ↦ ?_)
  dsimp only [T]
  rw [smul_eq_mul, mul_left_comm]

theorem Good.translated_preimage (h : P.Good) {a : TiltRow}
    (ha : P = ⟨a.l-2*a.β, a.β, a.ρ⟩) (q w : ℂ) :
    translated a q (h.preimage (w-q)) = w := by
  have hA (t : ℝ) : (a.l : ℝ) + (a.β : ℝ)*(t-2) = P.A t := by
    rw [ha, A]
    push_cast
    ring
  have hn : (P.A (h.order.symm (Complex.normSq (w-q))) : ℂ) ≠ 0 := by
    exact_mod_cast (h.A_pos (h.inverse_nonneg (w-q))).ne'
  rw [translated, Lf, preimage, h.inverse_normSq, hA, div_mul_cancel₀ _ hn, sub_add_cancel]

end SliceParam

end

end Grothe.LowerAnalytic.HalfTilt
