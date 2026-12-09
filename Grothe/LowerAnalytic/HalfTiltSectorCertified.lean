import Grothe.LowerAnalytic.HalfTiltSectorPanelSixCover
import Grothe.LowerAnalytic.HalfTiltSectorPanelSevenCover
import Grothe.LowerAnalytic.HalfTiltSectorPanelPeakCover

/-!
# The sector comparison for the three interior profiles

Agent-ID: codex-4db8, task #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Sector.Panel.Vertex

/-- The one-coordinate inequality holds for all six complex coefficients. -/
theorem sector_comparison : SectorComparison :=
  sector_of_covers six_covered seven_covered peak_covered

end Grothe.LowerAnalytic.HalfTilt
