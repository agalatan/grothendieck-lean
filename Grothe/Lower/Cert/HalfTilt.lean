import Grothe.RealOpaque
import Mathlib.Data.Rat.Defs

/-!
# Exact endpoint and strict decimal rounding for the half-tilt witness

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.Lower.HalfTilt

def cap : ℚ := 891453589/1250000000

def endpoint : ℚ := 1/cap

theorem endpoint_eq : endpoint = 1250000000/891453589 := by decide +kernel

theorem rounded_lt : (14022042374 : ℚ)/10000000000 < endpoint := by
  rw [endpoint_eq]
  decide +kernel

end Grothe.Lower.HalfTilt
