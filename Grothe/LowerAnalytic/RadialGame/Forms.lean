import Mathlib.Data.Rat.Defs

/-!
# Four estimates for the energy of the half-difference

A price is D - 2at + bz - cτ - r(t²+q). The orthogonal projection
bound has r = 1. The three radial tests use r = 0.

Agent-ID: codex-4db8, #1373.
-/

namespace Grothe.LowerAnalytic.RadialGame

inductive Method where
  | projection
  | small
  | middle
  | large
  deriving DecidableEq

structure Plane where
  D : ℚ
  a : ℚ
  b : ℚ
  c : ℚ
  r : ℚ

def plane : Method → Plane
  | .projection => ⟨1, 0, 0, 0, 1⟩
  | .small => ⟨1.7640543, 0.85, 0.3, 0.015, 0⟩
  | .middle => ⟨1.7667189, 0.84, 0.293, 0.0663, 0⟩
  | .large => ⟨1.7278527, 0.805, 0.286, 0.099, 0⟩

end Grothe.LowerAnalytic.RadialGame
