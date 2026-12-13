import Grothe.LowerAnalytic.HalfTiltSectorNormalize
import Grothe.LowerAnalytic.HalfTiltCore
import Grothe.LowerAnalytic.HalfTiltSectorLocal

/-!
# A compact two-parameter domain and a fixed unit sphere

The one-coordinate comparison only needs a real translation in
[0,10] and a scale in [0,4.8]. The allowance pays 0.99953 times the square of that
scale for every direction, including mixtures of the two blocks.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open MeasureTheory Grothe.Lower Real
open scoped ComplexConjugate

noncomputable section

def rectangleClaim (a : TiltRow) (w s : ℝ) : Prop :=
  ∀ x : Fin 10 → ℝ, (∑ i, x i ^ 2) = 1 →
    let d := rebuild a w s x
    sectionCost a d ≤ reference a w + 2 * variation a w (d 1) (d 2) + 0.99953*s^2

theorem sector_of_rectangles
    (H : ∀ a ∈ profiles, ∀ w ∈ Set.Icc (0 : ℝ) 10, ∀ s ∈ Set.Icc (0 : ℝ) 4.8,
      rectangleClaim a w s) : SectorComparison := by
  apply sector_iff_core.mpr
  intro a ha d h₀ hw _ _
  rcases le_total 23 (allowance a d) with he | he
  · exact sector_allowance_exterior ha d he
  obtain ⟨s,x,hs,hx,hb,hc⟩ := normalize ha d
  have ht : s ≤ 4.8 := by nlinarith only [hc, he]
  have hp := H a ha ‖d 0‖ ⟨norm_nonneg _,hw⟩ s ⟨hs,ht⟩ x hx
  dsimp only at hp
  rw [← h₀, hb] at hp
  exact hp.trans (add_le_add le_rfl hc)

end

end Grothe.LowerAnalytic.HalfTilt.Sector
