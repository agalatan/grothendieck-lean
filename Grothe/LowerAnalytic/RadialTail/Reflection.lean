import Mathlib.MeasureTheory.Group.Integral
import Mathlib.MeasureTheory.Constructions.BorelSpace.Complex
import Mathlib.Tactic.Linarith

/-!
# A uniform inverse moment by reflection

Exchanging z and d-z pairs the two inverse radii with the radial densities in
both orders. The larger density and the larger inverse radius go together at
the origin. This also proves integrability at every translated singularity.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialTail

open MeasureTheory MeasureTheory.Measure Set

variable {μ : Measure ℂ} [IsNegInvariant μ] [IsAddLeftInvariant μ] [NullSingletonClass μ]

private lemma cross {a b : ℝ} (ha : 0 < a) (hb : 0 < b) {p : ℝ → ℝ}
    (hp : AntitoneOn p (Ici 0)) :
    p a*b⁻¹ + p b*a⁻¹ ≤ p a*a⁻¹ + p b*b⁻¹ := by
  rcases le_total a b with h | h
  · linarith only [mul_nonneg (sub_nonneg.mpr (hp ha.le hb.le h))
      (sub_nonneg.mpr (inv_anti₀ ha h))]
  · linarith only [mul_nonneg (sub_nonneg.mpr (hp hb.le ha.le h))
      (sub_nonneg.mpr (inv_anti₀ hb h))]

theorem inverse_moment {p : ℝ → ℝ} (hp : AntitoneOn p (Ici 0))
    (hm : Measurable p) (hn : ∀ s, 0 ≤ s → 0 ≤ p s)
    (hi : Integrable (fun z : ℂ ↦ p ‖z‖ * ‖z‖⁻¹) μ) (d : ℂ) :
    Integrable (fun z ↦ p ‖z‖ * ‖d-z‖⁻¹) μ ∧
    (∫ z, p ‖z‖ * ‖d-z‖⁻¹ ∂μ) ≤ ∫ z, p ‖z‖ * ‖z‖⁻¹ ∂μ := by
  let f (z : ℂ) := p ‖z‖ * ‖z‖⁻¹
  let g (z : ℂ) := p ‖z‖ * ‖d-z‖⁻¹
  have hh : ∀ᵐ z ∂μ, g z + g (d-z) ≤ f z + f (d-z) := by
    filter_upwards [μ.ae_ne 0, μ.ae_ne d] with z h₁ h₂
    dsimp only [g,f]
    rw [sub_sub_cancel]
    exact cross (norm_pos_iff.mpr h₁) (norm_pos_iff.mpr (sub_ne_zero.mpr h₂.symm)) hp
  have hg : Integrable g μ := by
    refine (hi.add (hi.comp_sub_left d)).mono' (by dsimp only [g]; fun_prop) ?_
    have h₀ (z : ℂ) : 0 ≤ g z := mul_nonneg (hn _ (norm_nonneg _)) (by positivity)
    filter_upwards [hh] with z hz
    rw [Real.norm_eq_abs, abs_of_nonneg (h₀ z)]
    exact (le_add_of_nonneg_right (h₀ _)).trans hz
  change Integrable f μ at hi
  have h := integral_mono_ae (hg.add (hg.comp_sub_left d)) (hi.add (hi.comp_sub_left d)) hh
  erw [integral_add hg (hg.comp_sub_left d), integral_add hi (hi.comp_sub_left d),
    integral_sub_left_eq_self g μ d, integral_sub_left_eq_self f μ d] at h
  refine ⟨hg, ?_⟩
  change (∫ z, g z ∂μ) ≤ ∫ z, f z ∂μ
  linarith only [h]

end Grothe.LowerAnalytic.RadialTail
