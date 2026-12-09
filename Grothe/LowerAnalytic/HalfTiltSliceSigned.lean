import Grothe.LowerAnalytic.HalfTiltSliceWeightsLaw
import Grothe.LowerAnalytic.HalfTiltSliceSign
import Grothe.LowerAnalytic.HalfTiltProjectionReflection
import Grothe.LowerAnalytic.HalfTiltProjectionCoord

/-!
# The two physical sign projections

Fubini is used twice for each weight, first for its marginal and
then for the signed weight. This establishes integrability of the
one-dimensional signed density before applying its primitive.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic Set MeasureTheory Real Filter

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

private theorem weighted_sign (h : P.Good) (p : Profile) (F : ℂ → ℝ) (W : ℝ → ℝ → ℝ)
    (hf : Measurable F) (hi : Integrable F gaussC)
    (hw : ∀ w : ℂ, F (w / (P.A (h.order.symm (Complex.normSq w)) : ℂ)) =
      W (h.order.symm (Complex.normSq w)) (w.im^2))
    (he : ∀ t, 0 ≤ t → h.weighted W t = p.ell t) (s : ℝ) :
    (∫ z, F z * Real.sign (P.coord z + s) ∂gaussC) = -2*s*p.h (s^2) := by
  have hc : Measurable (fun z => P.coord z + s) := by unfold coord A; fun_prop
  have hu := (h.weighted_law (φ := fun _ => 1) (W := W) hf hi
    (fun w => by rw [hw, mul_one])).1
  have hv := (h.weighted_law (φ := fun x => Real.sign (x+s)) (W := W)
    (hf.mul (projection_sign_measurable.comp hc)) (signed_int hi hc)
    (fun w => by rw [Pi.mul_apply, Function.comp_apply, hw, h.inverse_coord])).2
  have herr (x : ℝ) := he (x^2) (sq_nonneg _)
  simp only [herr, mul_one] at hu hv
  exact hv.trans (profile_sign p hu s)

theorem Good.projection₁ {a : TiltRow} (h : a.params.Good) (p : Profile)
    (he : ∀ t, 0 ≤ t → p.ell t = h.law₁ t) (s : ℝ) :
    projectionOne a s = -2*s*p.h (s^2) := by
  unfold projectionOne
  simp_rw [← a.coord_eq]
  exact weighted_sign h p _ weight₁ (by fun_prop) projection_one_weight_int
    (fun w => by rw [h.inverse_normSq]; rfl)
    (fun t ht => (h.weight₁_eq ht).trans (he t ht).symm) s

theorem Good.projection₂ {a : TiltRow} (h : a.params.Good) (p : Profile)
    (he : ∀ t, 0 ≤ t → p.ell t = h.law₂ t) (s : ℝ) :
    projectionTwo a s = -2*s*p.h (s^2) := by
  unfold projectionTwo
  simp_rw [← a.coord_eq]
  exact weighted_sign h p _ a.params.weight₂ (by fun_prop) (projection_two_weight_int a)
    h.inverse_weight₂ (fun t ht => (h.weight₂_eq ht).trans (he t ht).symm) s

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
