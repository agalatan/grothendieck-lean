import Grothe.LowerAnalytic.HalfTiltGram
import Grothe.LowerAnalytic.HalfTiltCoercive

/-!
# Reflection of the two section costs

Reflect the visible Gaussian in the second modulus. Both moduli then
have the same translated reference field. The odd perturbations cancel
in the sum of their normalized real pairings, including at a zero of
the reference field.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower

noncomputable section

def translated (a : TiltRow) (q : ℂ) (z : ℂ) : ℂ := Lf a.l a.β z + q

def signedCost (a : TiltRow) (d : Fin 6 → ℂ) (s : ℂ) : ℝ :=
  ∫ z, ‖translated a (d 0) z + expansion (perturb a d s) z‖ ∂gaussC

def signedLin (a : TiltRow) (d : Fin 6 → ℂ) (s : ℂ) : ℝ :=
  ∫ z, hre (translated a (d 0) z) (expansion (perturb a d s) z) /
    ‖translated a (d 0) z‖ ∂gaussC

theorem translated_int (a : TiltRow) (q : ℂ) : Integrable (translated a q) gaussC :=
  (integrable_Lf a.l a.β).add (integrable_const q)

private theorem trial_pos (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) :
    sectionTrial a d z = d 0 + expansion (perturb a d 1) z := by
  simp [sectionTrial, expansion, perturb, Fin.sum_univ_six, evenLinear,
    show fibreB 0 z = 1 from rfl, show fibreB 3 z = z from rfl]
  ring

private theorem reflected (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) :
    expansion (perturb a d 1) (-z) = expansion (perturb a d (-1)) z := by
  simp [expansion, perturb, Fin.sum_univ_six, fibreB, fB1, fB2, fB4]
  ring

/-- The reflected sum recovers the original two expected moduli. -/
theorem signedCost_sum (a : TiltRow) (d : Fin 6 → ℂ) :
    signedCost a d 1 + signedCost a d (-1) = sectionCost a d := by
  unfold signedCost sectionCost
  refine congrArg₂ (· + ·) ?_ ?_
  · refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only
    rw [translated, add_assoc, trial_pos]
  · rw [← integral_rot_gaussC (-1) (by simp) (fun z ↦ ‖Lf a.l a.β z - sectionTrial a d z‖)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only
    rw [Lf_rot (by simp : ‖(-1 : ℂ)‖ = 1), neg_one_mul, neg_one_mul, trial_pos, reflected,
      show -Lf a.l a.β z - (d 0 + expansion (perturb a d (-1)) z) =
        -(translated a (d 0) z + expansion (perturb a d (-1)) z) by unfold translated; ring,
      norm_neg]

private theorem perturb_sum (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) :
    expansion (perturb a d 1) z + expansion (perturb a d (-1)) z =
      (d 1 * fibreB 1 z + d 2 * fibreB 2 z + evenLinear a d / 2) +
      (d 1 * fibreB 1 z + d 2 * fibreB 2 z + evenLinear a d / 2) := by
  simp [expansion, perturb, Fin.sum_univ_six, show fibreB 0 z = 1 from rfl]
  ring

/-- Adding the two linear terms retains exactly twice the even first variation. -/
theorem signedLin_sum (a : TiltRow) (d : Fin 6 → ℂ) :
    signedLin a d 1 + signedLin a d (-1) = 2 * variation a (d 0) (d 1) (d 2) := by
  have hi (s : ℂ) := normalized_int (translated_int a (d 0)) (expansion_int (perturb a d s))
  have hadd (u v w : ℂ) : hre u (v + w) = hre u v + hre u w := by
    rw [hre, mul_add, Complex.add_re]
    rfl
  unfold signedLin variation
  rw [← integral_add (hi 1) (hi (-1)), ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
  dsimp only
  rw [← add_div, ← hadd, perturb_sum, hadd, add_div, two_mul]
  rfl

end

end Grothe.LowerAnalytic.HalfTilt
