import Grothe.LowerAnalytic.HalfTiltReflect
import Grothe.LowerAnalytic.HalfTiltSectorBall
import Grothe.LowerAnalytic.HalfTiltSliceChange

/-!
# Polar coordinates centred at the translated pole

Use the visible cubic as a change of variables, translate, and only then
pass to polar coordinates. The radial Jacobian cancels the inverse norm
in the remainder estimate. The resulting price is regular at the pole,
including when the translation is zero.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set Grothe.Lower

noncomputable section

def pairedRemainder (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) : ℝ :=
  let x := translated a (d 0) z
  (excess x (expansion (perturb a d 1) z) + excess x (expansion (perturb a d (-1)) z)) / 2

private theorem remainder_measurable (a : TiltRow) (d : Fin 6 → ℂ) :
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

private theorem excess_nonneg {x : ℂ} (hx : 0 < ‖x‖) (d : ℂ) : 0 ≤ excess x d := by
  apply nonneg_of_mul_nonneg_left _ hx
  rw [excess, sub_mul, mul_assoc, div_mul_cancel₀ _ hx.ne']
  have hh := (le_abs_self _).trans (abs_hre_le x (x+d))
  rw [show hre x (x+d) = ‖x‖^2 + hre x d by
    rw [← hre_self, hre, hre, hre, mul_add, Complex.add_re]] at hh
  linarith only [hh]

def ballField (a : TiltRow) (d : Fin 6 → ℂ) (x z : ℂ) (g : ℝ) : ℝ :=
  (ballPrice g ‖x‖ (hre x (expansion (perturb a d 1) z))
      (‖expansion (perturb a d 1) z‖^2) +
    ballPrice g ‖x‖ (hre x (expansion (perturb a d (-1)) z))
      (‖expansion (perturb a d (-1)) z‖^2)) / 2

def polarBall {P : SliceParam} (h : P.Good) (a : TiltRow) (d : Fin 6 → ℂ)
    (g : ℝ × ℝ → ℝ) (p : ℝ × ℝ) : ℝ :=
  let x := Complex.polarCoord.symm p
  let w := x - d 0
  h.planeWeight w * ballField a d x (h.preimage w) (g p)

/-- The price is evaluated with the radial Jacobian already cancelled.
Both the cap and the matrix integral are nonsingular at the translated pole. -/
theorem sector_of_polarBall {P : SliceParam} (h : P.Good) {a : TiltRow} (d : Fin 6 → ℂ)
    (ha : P = ⟨a.l-2*a.β, a.β, a.ρ⟩) (g : ℝ × ℝ → ℝ)
    (hc : ∀ p ∈ Complex.polarCoord.target,
      let x := Complex.polarCoord.symm p
      let z := h.preimage (x - d 0)
      0 ≤ g p ∧ g p * (‖x‖^2 + ‖expansion (perturb a d 1) z‖^2) ≤ 1 ∧
        g p * (‖x‖^2 + ‖expansion (perturb a d (-1)) z‖^2) ≤ 1)
    (hi : IntegrableOn (polarBall h a d g) Complex.polarCoord.target)
    (hb : (∫ p in Complex.polarCoord.target, polarBall h a d g p) ≤ allowance a d) :
    sectionCost a d ≤ reference a (d 0) + 2*variation a (d 0) (d 1) (d 2) + allowance a d := by
  obtain ⟨hf,he⟩ := pairedRemainder_integral a d
  rw [h.shifted_polar (d 0) (remainder_measurable a d) hf] at he
  suffices hh : sectionCost a d - reference a (d 0) - 2*variation a (d 0) (d 1) (d 2) ≤
      allowance a d by linarith only [hh]
  rw [← he]
  refine le_trans (integral_mono_of_nonneg ?_ hi ?_) hb
  · filter_upwards [ae_restrict_mem Complex.polarCoord.open_target.measurableSet] with p hp
    have hr : 0 < p.1 := hp.1
    have hx : 0 < ‖Complex.polarCoord.symm p‖ := by
      rw [Complex.norm_polarCoord_symm, abs_of_pos hr]
      exact hr
    dsimp only [Pi.zero_apply, pairedRemainder]
    rw [h.translated_preimage ha]
    exact mul_nonneg (h.planeWeight_nonneg _) (mul_nonneg hr.le
      (div_nonneg (add_nonneg (excess_nonneg hx _) (excess_nonneg hx _)) (by norm_num)))
  · filter_upwards [ae_restrict_mem Complex.polarCoord.open_target.measurableSet] with p hp
    have hr : 0 < p.1 := hp.1
    have hn : ‖Complex.polarCoord.symm p‖ = p.1 := by
      rw [Complex.norm_polarCoord_symm, abs_of_pos hr]
    have hx : 0 < ‖Complex.polarCoord.symm p‖ := hr.trans_eq hn.symm
    obtain ⟨hg,hp',hm'⟩ := hc p hp
    have hd := add_le_add (excess_ballPrice hx hg hp') (excess_ballPrice hx hg hm')
    rw [← add_div, le_div_iff₀ hx, hn] at hd
    dsimp only [pairedRemainder, polarBall, ballField]
    rw [h.translated_preimage ha, hn, ← mul_div_assoc, mul_comm p.1]
    exact mul_le_mul_of_nonneg_left (div_le_div_of_nonneg_right hd (by norm_num))
      (h.planeWeight_nonneg _)

end

end Grothe.LowerAnalytic.HalfTilt
