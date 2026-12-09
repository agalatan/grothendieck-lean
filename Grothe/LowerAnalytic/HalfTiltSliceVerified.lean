import Grothe.LowerAnalytic.HalfTiltSliceCheck

/-!
# Replay of the radial cross-section certificate

The tests use only integer and rational arithmetic. The first two
checks also certify both domain covers before any quadrature is used.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

theorem verified : ordered 0 cuts = true ∧ adjacent 0 radialPairs = true ∧
    checkExtended = true ∧ checkStandard seven = true ∧ checkStandard peak = true := by
  native_decide

end Grothe.LowerAnalytic.HalfTilt.SliceParam
