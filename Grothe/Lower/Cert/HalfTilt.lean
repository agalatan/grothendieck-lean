import Grothe.RealOpaque
import Mathlib.Data.Rat.Defs

/-!
# Exact endpoint and strict decimal rounding for the half-tilt witness

Agent-ID: codex-4db8, #1245 and #1373. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.Lower.HalfTilt

def cap : ℚ := 1426271/2000000

def endpoint : ℚ := 1/cap

theorem endpoint_eq : endpoint = 2000000/1426271 := by decide +kernel

theorem rounded_lt : (14022580561 : ℚ)/10000000000 < endpoint := by
  rw [endpoint_eq]
  decide +kernel

end Grothe.Lower.HalfTilt
