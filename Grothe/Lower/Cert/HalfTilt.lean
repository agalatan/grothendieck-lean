import Grothe.RealOpaque
import Mathlib.Data.Rat.Defs

/-!
# Exact endpoint and strict decimal rounding for the half-tilt witness

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.Lower.HalfTilt

def cap : ℚ := 713165/1000000

def endpoint : ℚ := 1/cap

theorem endpoint_eq : endpoint = 200000/142633 := by decide +kernel

theorem rounded_lt : (14022000518 : ℚ)/10000000000 < endpoint := by
  rw [endpoint_eq]
  decide +kernel

end Grothe.Lower.HalfTilt
