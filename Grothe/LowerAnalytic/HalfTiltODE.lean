import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Tactic.Linarith

/-!
# Uniform errors from a scalar differential equation

A constant barrier controls the error globally. Its derivative is strictly
larger than that of any error reaching the barrier from below. This only uses a
right derivative at the origin and does not require a uniform damping rate.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open Set

private theorem le_barrier {u v : ℝ → ℝ} {ε t : ℝ}
    (hu : ∀ x, 0 ≤ x → HasDerivWithinAt u (v x) (Ici 0) x)
    (h₀ : u 0 ≤ ε) (h : ∀ x, 0 ≤ x → ε < u x → v x < 0)
    (ht : 0 ≤ t) : u t ≤ ε := by
  by_contra! hbad
  obtain ⟨m, hm, hmt⟩ := exists_between hbad
  have hc : ContinuousOn u (Icc 0 t) :=
    fun x hx ↦ (hu x hx.1).continuousWithinAt.mono Icc_subset_Ici_self
  have hd : ∀ x ∈ Ico 0 t, HasDerivWithinAt u (v x) (Ici x) x :=
    fun x hx ↦ (hu x hx.1).mono (Ici_subset_Ici.mpr hx.1)
  exact hmt.not_ge (image_le_of_deriv_right_lt_deriv_boundary
    (B := fun _ ↦ m) (B' := fun _ ↦ 0) hc hd (h₀.trans hm.le)
    (fun x ↦ hasDerivAt_const x m) (fun x hx he ↦ h x hx.1 (hm.trans_eq he.symm))
    (show t ∈ Icc 0 t from ⟨ht, le_rfl⟩))

/-- If the residual of `p` is bounded by the damping rate times `ε`, the
solution of `f' = -d * f` stays within `ε` of `p` throughout the half-line. -/
theorem abs_sub_le_of_ode {f p p' d : ℝ → ℝ} {ε t : ℝ}
    (hf : ∀ x, 0 ≤ x → HasDerivWithinAt f (-(d x) * f x) (Ici 0) x)
    (hp : ∀ x, 0 ≤ x → HasDerivWithinAt p (p' x) (Ici 0) x)
    (hd : ∀ x, 0 ≤ x → 0 < d x)
    (h₀ : |f 0 - p 0| ≤ ε)
    (hr : ∀ x, 0 ≤ x → |p' x + d x * p x| ≤ d x * ε)
    (ht : 0 ≤ t) : |f t - p t| ≤ ε := by
  obtain ⟨ha,hb⟩ := abs_le.mp h₀
  refine abs_le.mpr ⟨?_, ?_⟩
  · have h : p t - f t ≤ ε := by
      refine le_barrier (u := p - f) (v := fun x ↦ p' x - (-(d x) * f x))
        (fun x hx ↦ (hp x hx).sub (hf x hx)) ?_ ?_ ht
      · change p 0 - f 0 ≤ ε
        linarith only [ha]
      · intro x hx he
        change ε < p x - f x at he
        linarith only [(abs_le.mp (hr x hx)).2, mul_lt_mul_of_pos_left he (hd x hx)]
    linarith only [h]
  · refine le_barrier (u := f - p) (v := fun x ↦ -(d x) * f x - p' x)
      (fun x hx ↦ (hf x hx).sub (hp x hx)) hb ?_ ht
    intro x hx he
    change ε < f x - p x at he
    linarith only [(abs_le.mp (hr x hx)).1, mul_lt_mul_of_pos_left he (hd x hx)]

end Grothe.LowerAnalytic.HalfTilt.Sector
