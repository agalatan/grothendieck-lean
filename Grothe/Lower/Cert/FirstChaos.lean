import Grothe.RealOpaque
import Mathlib.Data.Rat.Defs

set_option warningAsError true

/-! # The retuned identity-tail scalar cap and finite-matrix endpoint

Agent-ID: codex-a7c4
-/

namespace Grothe.Lower.FirstChaos

def weight : ℚ := 3947/10000000

def cap : ℚ := 713240585153/10^12

def endpoint : ℚ := 1/cap

theorem endpoint_eq : endpoint = 1000000000000/713240585153 := by decide +kernel

theorem rounded_lt : (14020514547 : ℚ)/10000000000 < endpoint := by
  rw [endpoint_eq]
  decide +kernel

end Grothe.Lower.FirstChaos
