import Grothe.LowerAnalytic.HalfTiltExcess
import Grothe.LowerAnalytic.HalfTiltSectorEnergy

/-!
# Large values of the allowance

For an allowance of at least 23, a single choice of the three parameters
in the energy bound suffices for all three profiles.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower

noncomputable section

/-- In coordinates normalized by the allowance it suffices to cover
amplitudes below the square root of 23. -/
theorem sector_allowance_exterior {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ)
    (h : 23 ≤ allowance a d) :
    sectionCost a d ≤ reference a (d 0) + 2 * variation a (d 0) (d 1) (d 2) + allowance a d := by
  have he : 0 ≤ evenEnergy d := by unfold evenEnergy; positivity
  have ho : 0 ≤ oddEnergy a d := by unfold oddEnergy; positivity
  have hc := sector_energy_bound ha d (t := 6.55) (r := 3.22) (s := 6.55)
    (by norm_num) (by norm_num) (by norm_num)
  norm_num [div_eq_mul_inv] at hc
  linarith only [h, hc, allowance_split ha d, he, ho]

end

end Grothe.LowerAnalytic.HalfTilt
