import Grothe.LowerAnalytic.RadialTail.Table

/-!
# Numerical certificate for the angular estimate

This checks 2001 pairs of angular bounds, 20000 radial bins and 389 nodes.
The proof that the finite inequalities imply the estimate is separate.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialTail.Angle.Table

theorem checked : Valid data := by native_decide

end Grothe.LowerAnalytic.RadialTail.Angle.Table
