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
  | .small => ⟨1.78347424, 0.8592, 0.3045, 0.0258, 0⟩
  | .middle => ⟨1.76348508, 0.8383, 0.2913, 0.0663, 0⟩

end Grothe.LowerAnalytic.RadialGame
