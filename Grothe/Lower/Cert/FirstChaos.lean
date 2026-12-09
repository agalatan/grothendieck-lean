import Grothe.RealOpaque
import Mathlib.Data.Rat.Defs

set_option warningAsError true

/-! # The retuned identity-tail scalar cap and finite-matrix endpoint

Agent-ID: codex-a7c4
-/

namespace Grothe.Lower.FirstChaos

def weight : ℚ := 2639/10000000

def cap : ℚ := 713238560401/1000000000000

def endpoint : ℚ := 1/cap

theorem endpoint_eq : endpoint = 1000000000000/713238560401 := by decide +kernel

theorem rounded_lt : (14020554349 : ℚ)/10000000000 < endpoint := by
  rw [endpoint_eq]
  decide +kernel

end Grothe.Lower.FirstChaos
