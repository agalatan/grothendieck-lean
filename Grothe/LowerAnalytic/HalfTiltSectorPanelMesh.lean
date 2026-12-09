import Grothe.LowerAnalytic.HalfTiltSectorPanelTree

/-!
# Dyadic meshes for vertex prices

Split radially first. The radial grid always contains the breakpoint
3/8 near the origin and all subsequent multiples of 3/4. The coarser
outer annuli have correspondingly fewer angular panels. The two
exponents may be selected independently at each vertex.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex

private def offset (r : ℚ) : ℕ :=
  if r < 2.25 then 0 else if r < 3 then 1 else if r < 3.75 then 2 else
  if r < 4.5 then 3 else 4

/-- A radial split is true and an angular split is false. Starting at
the root, max kr 4 + max ka 1 levels suffice to reach every leaf. -/
def split (kr ka : ℕ) (c : Cell) : Option Bool :=
  let k := offset c.lo
  let nr := 2 ^ max (if c.lo < 0.75 then 4 else 3) (kr-k)
  let na := 2 ^ max 1 (ka-k-(if c.hi ≤ 0.375 then 1 else 0))
  if 6 < (c.hi-c.lo)*(nr : ℕ) then some true
  else if c.N < na then some false else none

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex
