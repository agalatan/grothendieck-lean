import Grothe.LowerAnalytic.HalfTiltODEFit
import Grothe.LowerAnalytic.HalfTiltODEColumns

/-!
# Coverage of the reference panels

A row shares a single polynomial model. Every accepted fit is checked
against it, including at the endpoints shared by consecutive panels.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

def joins : ℚ → List Fit → Bool
  | _, [] => false
  | a, f :: fs => decide (f.lo ≤ a) && (decide (10 ≤ f.hi) || joins f.hi fs)

def panelsOK (d : Data) (ρ : ℚ) (fs : List Fit) : Bool :=
  let m := model ρ d.coeff
  aligned d.coeff && joins 0 fs && fs.all (fun f ↦ f.check m)

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
