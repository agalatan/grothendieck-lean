import Grothe.LowerAnalytic.HalfTiltSlicePlane
import Grothe.LowerAnalytic.HalfTiltSlicePotential

/-!
# The scalar potential for the deficit interpolation

The density of the real coordinate x is the marginal at x². Its
continuity and evenness determine the first two derivatives of the
absolute-value potential, including at the origin.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open MeasureTheory Set Real

variable {P : SliceParam} {c : ℝ}

theorem coord_measurable (P : SliceParam) : Measurable P.coord := by
  unfold coord A
  fun_prop

theorem Good.marginal_integrable (h : P.Good) (hi : Integrable P.coord gaussC) :
    Integrable (fun x : ℝ => h.marginal (x^2)) ∧
    Integrable (fun x : ℝ => h.marginal (x^2) * x) := by
  have he := h.marginal_law (φ := fun _ => 1) measurable_const (integrable_const 1)
  exact ⟨by simpa only [mul_one] using he.1, (h.marginal_law (φ := id) P.coord_measurable hi).1⟩

theorem Good.potential_derivatives (h : P.Good) (hi : Integrable P.coord gaussC) (hc : 0 < c) :
    ∃ D : ℝ → ℝ, D 0 = 0 ∧
      (∀ y : ℝ, HasDerivAt (fun x => -(∫ z, |P.coord z / c + x| ∂gaussC)) (D y) y) ∧
      ∀ y : ℝ, HasDerivAt D (-2*c*h.marginal (c^2*y^2)) y := by
  let f := fun x : ℝ => h.marginal (x^2)
  have he (y : ℝ) : f (-y) = f y := by simp [f]
  have hcont : Continuous f := by
    have hu : ContinuousOn h.marginal (Ici 0) :=
      fun _ hx => (h.marginal_deriv hx).continuousWithinAt
    exact hu.comp_continuous (by fun_prop : Continuous (fun x : ℝ => x^2))
      (fun x => sq_nonneg x)
  obtain ⟨hi₀,hi₁⟩ := h.marginal_integrable hi
  refine ⟨fun y => imbalance f (-c*y), ?_, ?_, ?_⟩
  · simpa only [mul_zero] using imbalance_zero hi₀ he
  · intro y
    have hp : (fun x => -(∫ z, |P.coord z / c + x| ∂gaussC)) = potential f c := by
      funext x
      have ha := h.marginal_law (φ := fun z => |z/c+x|)
        ((P.coord_measurable.div_const c).add measurable_const).abs
        (((hi.div_const c).add (integrable_const x)).abs)
      exact congrArg Neg.neg ha.2
    rw [hp]
    exact potential_deriv hcont hi₀ hi₁ hc y
  · intro y
    have hd := imbalance_deriv hcont hi₀ c y
    simpa only [f, mul_pow, neg_sq] using hd

end Grothe.LowerAnalytic.HalfTilt.SliceParam
