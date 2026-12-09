import Grothe.LowerAnalytic.HalfTiltSectorPanelAction
import Grothe.LowerAnalytic.HalfTiltSectorPair

/-!
# Four Fourier operators for the paired panel price

Each operator determines one complex kernel under a common tree of prices.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

structure Ops where
  a : Op
  b : Op
  c : Op
  d : Op

noncomputable def Ops.apply (p : Ops) (t : Tree) (w : ℝ) (z : ℂ) : Kernels :=
  ⟨kernel t p.a w z, kernel t p.b w z, kernel t p.c w z, kernel t p.d w z⟩

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
