import Grothe.LowerAnalytic.HalfTiltSliceChange
import Grothe.LowerAnalytic.HalfTiltSliceMarginal
import Mathlib.MeasureTheory.Measure.Lebesgue.Integral

/-!
# Projection onto a visible real coordinate

For an even weight on each vertical fibre, the real projection has
a density given by a half-line slice. Fubini simultaneously supplies
the integrability of the projected expression.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set MeasureTheory

variable {P : SliceParam}

noncomputable section

def coord (P : SliceParam) (z : ℂ) : ℝ := P.A (Complex.normSq z) * z.re

theorem Good.inverse_coord (h : P.Good) (w : ℂ) :
    P.coord (w / (P.A (h.order.symm (Complex.normSq w)) : ℂ)) = w.re := by
  rw [coord, h.inverse_normSq, Complex.div_ofReal_re]
  exact mul_div_cancel₀ _ (h.A_pos (h.inverse_nonneg w)).ne'

def Good.weighted (h : P.Good) (W : ℝ → ℝ → ℝ) (v : ℝ) :=
  2 * (∫ y in Ioi 0, h.eval P.jac v y * W (h.radius v y) (y^2)) / π

theorem Good.weighted_law (h : P.Good) {G : ℂ → ℝ} {W : ℝ → ℝ → ℝ} {φ : ℝ → ℝ}
    (hm : Measurable G) (hi : Integrable G gaussC)
    (he : ∀ w : ℂ, G (w / (P.A (h.order.symm (Complex.normSq w)) : ℂ)) =
      W (h.order.symm (Complex.normSq w)) (w.im^2) * φ w.re) :
    Integrable (fun x : ℝ => h.weighted W (x^2) * φ x) ∧
    (∫ z, G z ∂gaussC) = ∫ x : ℝ, h.weighted W (x^2) * φ x := by
  let T := fun w : ℂ =>
    let t := h.order.symm (Complex.normSq w)
    π⁻¹ * exp (-t) * P.jac t * G (w / (P.A t : ℂ))
  have hi' : Integrable T := (h.integral_change hm hi).1
  have he' : (∫ z, G z ∂gaussC) = ∫ w, T w := (h.integral_change hm hi).2
  have hp := Complex.volume_preserving_equiv_real_prod.symm
  have hem := Complex.measurableEquivRealProd.symm.measurableEmbedding
  have hi'' := (hp.integrable_comp_emb hem).mpr hi'
  rw [← hp.integral_comp hem, Measure.volume_eq_prod] at he'
  rw [Measure.volume_eq_prod] at hi''
  have hs : (fun x : ℝ => ∫ y : ℝ, T ⟨x,y⟩) =
      fun x : ℝ => h.weighted W (x^2) * φ x := by
    funext x
    let row := fun y : ℝ => h.eval P.jac (x^2) y * W (h.radius (x^2) y) (y^2)
    have eq (y : ℝ) : T ⟨x,y⟩ = π⁻¹ * row |y| * φ x := by
      dsimp only [T]
      rw [he]
      dsimp only [row, eval, radius, Complex.normSq_apply]
      rw [sq_abs, sq x, sq y]
      ring
    simp_rw [eq]
    rw [integral_mul_const, integral_const_mul, integral_comp_abs, weighted]
    dsimp only [row]
    ring
  rw [← hs]
  exact ⟨hi''.integral_prod_left, he'.trans (integral_prod _ hi'')⟩

theorem Good.marginal_law (h : P.Good) {φ : ℝ → ℝ}
    (hm : Measurable (fun z => φ (P.coord z))) (hi : Integrable (fun z => φ (P.coord z)) gaussC) :
    Integrable (fun x : ℝ => h.marginal (x^2) * φ x) ∧
    (∫ z, φ (P.coord z) ∂gaussC) = ∫ x : ℝ, h.marginal (x^2) * φ x := by
  have he := h.weighted_law (φ := φ) (W := fun _ _ => 1) hm hi
    (fun w => by rw [h.inverse_coord, one_mul])
  simpa only [weighted, marginal, project, mul_one] using he

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
