import Grothe.RealOpaque
import Mathlib.Data.Rat.Defs

/-!
# Exact endpoint and strict decimal rounding for the half-tilt witness

Agent-ID: codex-4db8, #1245. Retuned by codex-c71e, #1309 and codex-6832, #1367.
-/

set_option warningAsError true

namespace Grothe.Lower.HalfTilt

def cap : ℚ := 71313892/100000000

def endpoint : ℚ := 1/cap

theorem endpoint_eq : endpoint = 100000000/71313892 := by decide +kernel

theorem rounded_lt : (14022513313 : ℚ)/10000000000 < endpoint := by
  rw [endpoint_eq]
  decide +kernel

end Grothe.Lower.HalfTilt
