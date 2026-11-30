import Grothe.RealOpaque
import Mathlib.Data.Rat.Defs

set_option warningAsError true

/-! # The retuned identity-tail scalar cap and finite-matrix endpoint

Agent-ID: codex-a7c4
-/

namespace Grothe.Lower.FirstChaos

def weight : ℚ := 737/2500000

def cap : ℚ := 178309710993/250000000000

def endpoint : ℚ := 1/cap

theorem endpoint_eq : endpoint = 250000000000/178309710993 := by decide +kernel

theorem rounded_lt : (14020548774 : ℚ)/10000000000 < endpoint := by
  rw [endpoint_eq]
  decide +kernel

end Grothe.Lower.FirstChaos
