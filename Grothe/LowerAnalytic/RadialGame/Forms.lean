import Mathlib.Data.Rat.Defs

/-!
# Three estimates for the energy of the half-difference

A price is D - 2at + bz - cτ - r(t²+q). The orthogonal projection
bound has r = 1. The two radial tests use r = 0.

Agent-ID: codex-4db8, #1373.
-/

namespace Grothe.LowerAnalytic.RadialGame

inductive Method where
  | projection
  | small
  | middle
  deriving DecidableEq

structure Plane where
  D : ℚ
  a : ℚ
  b : ℚ
  c : ℚ
  r : ℚ

def plane : Method → Plane
  | .projection => ⟨1, 0, 0, 0, 1⟩
  | .small => ⟨1.82756571, 0.8811, 0.3065, 0.05565, 0⟩
  | .middle => ⟨1.80259648, 0.857, 0.292, 0.097, 0⟩

end Grothe.LowerAnalytic.RadialGame
