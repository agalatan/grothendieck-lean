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
  | .small => ⟨1.84593202, 0.88948, 0.31256, 0.0698, 0⟩
  | .middle => ⟨1.80484848, 0.83773, 0.29088, 0.17249, 0⟩

end Grothe.LowerAnalytic.RadialGame
