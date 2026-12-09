-- Grothe/LowerAnalytic/Rows.lean
import Grothe.RealOpaque
import Mathlib.Analysis.InnerProductSpace.Basic

/-!
# The retained-square inequality

A row `(ℓ, β, C)` at the witness parameter `ε` is the retained-square inequality

  `V ≤ t² − 2ℓt + C − ε ‖Qh + (β/ε) v‖²`   (`RowHolds`)

for the common data `V, t, Qh, v` of the Gaussian reduction, with `‖v‖² = 2`.
-/

namespace Grothe.LowerAnalytic

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- The retained-square inequality of a row `(ℓ, β, C)` at parameter `ε`. -/
def RowHolds (ε ℓ β C V t : ℝ) (Qh v : E) : Prop :=
  V ≤ t ^ 2 - 2 * ℓ * t + C - ε * ‖Qh + (β / ε) • v‖ ^ 2

end Grothe.LowerAnalytic
