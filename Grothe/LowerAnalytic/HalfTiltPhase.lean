import Grothe.LowerAnalytic.HalfTiltCoercive
import Grothe.LowerAnalytic.FibreRot

/-!
# Rotation of the six fibre coefficients

The change of variable `z ↦ c*z` followed by multiplication by `conj c`
fixes the visible polynomial. It preserves the two moduli, the first
variation and both quadratic forms, so the remote coefficient may be
placed on the positive real axis.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower
open scoped ComplexConjugate

noncomputable section

def turn (c : ℂ) (d : Fin 6 → ℂ) : Fin 6 → ℂ :=
  ![conj c * d 0, conj c * d 1, c * d 2, d 3, d 4, conj c ^ 2 * d 5]

private theorem turn_linear (c : ℂ) (a : TiltRow) (d : Fin 6 → ℂ) :
    evenLinear a (turn c d) = conj c * evenLinear a d := by
  simp [evenLinear, turn]
  ring

theorem turn_power {c : ℂ} (hc : ‖c‖ = 1) (a : TiltRow) (d : Fin 6 → ℂ) :
    power a (turn c d) = power a d := by
  simp only [power, perturb, turn_linear]
  simp [Fin.sum_univ_six, turn, norm_pow, hc]

private theorem turn_allowance {c : ℂ} (hc : ‖c‖ = 1) (a : TiltRow) (d : Fin 6 → ℂ) :
    allowance a (turn c d) = allowance a d := by
  simp only [allowance, turn_linear]
  simp [Fin.sum_univ_six, turn, norm_pow, hc]

private def evenPart (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) : ℂ :=
  d 1 * fB1 z + d 2 * fB2 z + evenLinear a d / 2

private theorem turn_even {c : ℂ} (hc : ‖c‖ = 1) (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) :
    evenPart a (turn c d) z = conj c * evenPart a d (c*z) := by
  unfold evenPart
  rw [turn_linear, fB1_rot hc, fB2_rot]
  change conj c * d 1 * fB1 z + c * d 2 * fB2 z + conj c * evenLinear a d / 2 = _
  linear_combination -(c * d 2 * fB2 z) * conj_mul_self_of_norm hc

private theorem section_decomp (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) :
    sectionTrial a d z = d 0 + evenPart a d z +
      (d 3 - ((a.α : ℝ) : ℂ) * d 4) * z + d 4 * fB4 z + d 5 * conj z := by
  simp [sectionTrial, Fin.sum_univ_six, fibreB, evenPart, evenLinear]
  ring

private theorem turn_trial {c : ℂ} (hc : ‖c‖ = 1) (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) :
    sectionTrial a (turn c d) z = conj c * sectionTrial a d (c*z) := by
  rw [section_decomp, section_decomp, turn_even hc, fB4_rot hc, map_mul]
  change conj c * d 0 + conj c * evenPart a d (c*z) +
    (d 3 - ((a.α : ℝ) : ℂ) * d 4) * z + d 4 * fB4 z + conj c ^ 2 * d 5 * conj z = _
  linear_combination -((d 3 - ((a.α : ℝ) : ℂ) * d 4) * z + d 4 * fB4 z) *
    conj_mul_self_of_norm hc

private theorem turn_visible {c : ℂ} (hc : ‖c‖ = 1) (a : TiltRow) (z : ℂ) :
    Lf a.l a.β z = conj c * Lf a.l a.β (c*z) := by
  rw [Lf_rot hc, ← mul_assoc, conj_mul_self_of_norm hc, one_mul]

private theorem turn_integral {c : ℂ} (hc : ‖c‖ = 1) {f g : ℂ → ℝ}
    (h : ∀ z, f z = g (c*z)) : (∫ z, f z ∂gaussC) = ∫ z, g z ∂gaussC :=
  (integral_congr_ae (Filter.Eventually.of_forall h)).trans (integral_rot_gaussC c hc g)

private theorem turn_cost {c : ℂ} (hc : ‖c‖ = 1) (a : TiltRow) (d : Fin 6 → ℂ) :
    sectionCost a (turn c d) = sectionCost a d := by
  unfold sectionCost
  refine congrArg₂ (· + ·) (turn_integral hc ?_) (turn_integral hc ?_)
  · intro z
    rw [turn_visible hc a z, turn_trial hc, ← mul_add, norm_mul, Complex.norm_conj, hc, one_mul]
  · intro z
    rw [turn_visible hc a z, turn_trial hc, ← mul_sub, norm_mul, Complex.norm_conj, hc, one_mul]

private theorem turn_base {c : ℂ} (hc : ‖c‖ = 1) (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) :
    Lf a.l a.β z + turn c d 0 = conj c * (Lf a.l a.β (c*z) + d 0) := by
  rw [turn_visible hc a z, mul_add]
  rfl

private theorem turn_reference {c : ℂ} (hc : ‖c‖ = 1) (a : TiltRow) (d : Fin 6 → ℂ) :
    reference a (turn c d 0) = reference a (d 0) := by
  unfold reference
  refine congrArg (2 * ·) (turn_integral hc ?_)
  intro z
  rw [turn_base hc, norm_mul, Complex.norm_conj, hc, one_mul]

private theorem turn_variation {c : ℂ} (hc : ‖c‖ = 1) (a : TiltRow) (d : Fin 6 → ℂ) :
    variation a (turn c d 0) (turn c d 1) (turn c d 2) = variation a (d 0) (d 1) (d 2) := by
  unfold variation
  refine turn_integral hc ?_
  intro z
  change hre (Lf a.l a.β z + turn c d 0) (evenPart a (turn c d) z) /
    ‖Lf a.l a.β z + turn c d 0‖ =
    hre (Lf a.l a.β (c*z) + d 0) (evenPart a d (c*z)) / ‖Lf a.l a.β (c*z) + d 0‖
  rw [turn_base hc, turn_even hc, hre_conj_mul hc, norm_mul, Complex.norm_conj, hc, one_mul]

theorem turn_sector {c : ℂ} (hc : ‖c‖ = 1) (a : TiltRow) (d : Fin 6 → ℂ) :
    (sectionCost a (turn c d) ≤ reference a (turn c d 0) +
      2 * variation a (turn c d 0) (turn c d 1) (turn c d 2) + allowance a (turn c d)) ↔
    (sectionCost a d ≤ reference a (d 0) + 2 * variation a (d 0) (d 1) (d 2) + allowance a d) := by
  rw [turn_cost hc, turn_reference hc, turn_variation hc, turn_allowance hc]

end

end Grothe.LowerAnalytic.HalfTilt
