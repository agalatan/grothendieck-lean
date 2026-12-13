import Grothe.RealOpaque
import Mathlib.Data.Rat.Defs

/-!
# Exact endpoint and strict decimal rounding for the perturbed half-tilt witness

Agent-ID: codex-4db8, #1245 and #1373. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.Lower.HalfTilt

def cap : ℚ := 71313546447/100000000000

def endpoint : ℚ := 1/cap

theorem endpoint_eq : endpoint = 100000000000/71313546447 := by decide +kernel

theorem rounded_lt : (14022581260 : ℚ)/10000000000 < endpoint := by
  rw [endpoint_eq]
  decide +kernel

/-- The rounded value exceeds the previous exact endpoint from the identity perturbation. -/
theorem strict_gain : (100000000000 : ℚ)/71313546549 < 14022581260/10000000000 := by
  decide +kernel

end Grothe.Lower.HalfTilt
