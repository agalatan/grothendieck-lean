import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul

/-!
# Differentiating a dominated family on the closed half-line

Continuing by the tangent line on the left allows the ordinary
dominated derivative theorem to be applied even at the boundary.
Only the functions on the nonnegative axis need to be controlled.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Set Filter MeasureTheory Topology

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}

private noncomputable def tangent (F G : ℝ → Ω → ℝ) (s : ℝ) (y : Ω) : ℝ :=
  if 0 ≤ s then F s y else F 0 y + s * G 0 y

omit [MeasurableSpace Ω] in
private theorem tangent_deriv {F G : ℝ → Ω → ℝ} (y : Ω)
    (hd : ∀ s, 0 ≤ s → HasDerivWithinAt (fun x => F x y) (G s y) (Ici 0) s) (s : ℝ) :
    HasDerivAt (fun x => tangent F G x y) (G (max s 0) y) s := by
  have hr (hs : 0 ≤ s) :
      HasDerivWithinAt (fun x => tangent F G x y) (G (max s 0) y) (Ici 0) s := by
    rw [max_eq_left hs]
    exact (hd s hs).congr (fun _ hx => ite_eq_left hx) (ite_eq_left hs)
  have hl (hs : s ≤ 0) :
      HasDerivWithinAt (fun x => tangent F G x y) (G (max s 0) y) (Iic 0) s := by
    rw [max_eq_right hs]
    have he (x : ℝ) (hx : x ≤ 0) : tangent F G x y = F 0 y + x * G 0 y := by
      rcases hx.eq_or_lt with rfl | hx
      · simp [tangent]
      · exact ite_eq_right hx.not_ge
    have hu := ((hasDerivAt_id' s).mul_const (G 0 y)).const_add (F 0 y)
    rw [one_mul] at hu
    exact hu.hasDerivWithinAt.congr (fun x hx => he x hx) (he s hs)
  rcases lt_trichotomy s 0 with hs | hs | hs
  · exact (hl hs.le).hasDerivAt (Iic_mem_nhds hs)
  · have hu : Ici (0 : ℝ) ∪ Iic 0 = univ := Set.eq_univ_of_forall (fun x => le_total 0 x)
    rw [← hasDerivWithinAt_univ, ← hu]
    exact (hr hs.ge).union (hl hs.le)
  · exact (hr hs.le).hasDerivAt (Ici_mem_nhds hs)

theorem half_integral_deriv {F G : ℝ → Ω → ℝ} {M : Ω → ℝ}
    (hi : ∀ s, 0 ≤ s → Integrable (F s) μ)
    (hm : ∀ s, 0 ≤ s → AEStronglyMeasurable (G s) μ)
    (hM : Integrable M μ) (hb : ∀ᵐ y ∂μ, ∀ s, 0 ≤ s → |G s y| ≤ M y)
    (hd : ∀ᵐ y ∂μ, ∀ s, 0 ≤ s → HasDerivWithinAt (fun x => F x y) (G s y) (Ici 0) s)
    {s : ℝ} (hs : 0 ≤ s) :
    HasDerivWithinAt (fun x => ∫ y, F x y ∂μ) (∫ y, G s y ∂μ) (Ici 0) s := by
  have ht (x : ℝ) (hx : 0 ≤ x) : tangent F G x = F x := funext (fun _ => ite_eq_left hx)
  have ht' (x : ℝ) : AEStronglyMeasurable (tangent F G x) μ := by
    by_cases hx : 0 ≤ x
    · rw [ht x hx]
      exact (hi x hx).1
    rw [show tangent F G x = (fun y => F 0 y + x * G 0 y) from funext (fun _ => ite_eq_right hx)]
    exact (hi 0 le_rfl).1.add ((hm 0 le_rfl).const_mul x)
  have he := hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (F := tangent F G) (F' := fun x => G (max x 0)) (x₀ := s) (μ := μ)
    (s := univ) (bound := M) univ_mem (Eventually.of_forall ht')
    (by rw [ht s hs]; exact hi s hs) (hm _ (le_max_right _ _))
    (hb.mono fun y hy x _ => by rw [Real.norm_eq_abs]; exact hy _ (le_max_right _ _)) hM
    (hd.mono fun y hy x _ => tangent_deriv y hy x)
  rw [max_eq_left hs] at he
  exact he.2.hasDerivWithinAt.congr (fun x hx => by rw [ht x hx]) (by rw [ht s hs])

end Grothe.LowerAnalytic.HalfTilt.SliceParam
