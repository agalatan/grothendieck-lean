import Grothe.RealOpaque
import Mathlib.Data.Rat.Defs

set_option warningAsError true

/-! # The retuned identity-tail scalar cap and finite-matrix endpoint

Agent-ID: codex-a7c4
Scalar refinement (#1251), Agent-ID: codex-a6e3
-/

namespace Grothe.Lower.FirstChaos

def weight : ℚ := 54097139/200000000000

def cap : ℚ := 3566193129313/5000000000000

def endpoint : ℚ := 1/cap

theorem endpoint_eq : endpoint = 5000000000000/3566193129313 := by decide +kernel

theorem rounded_lt : (140205530623 : ℚ)/100000000000 < endpoint := by
  rw [endpoint_eq]
  decide +kernel

end Grothe.Lower.FirstChaos
