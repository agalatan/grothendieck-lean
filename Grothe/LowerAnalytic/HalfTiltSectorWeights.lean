import Mathlib.Basic.Real.Basic

/-!
# Scalar coefficients for the two-node modulus majorant

The index is the power of the squared modulus. There are four coefficients.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

noncomputable section

def W (j : ℕ) (m n : ℝ) : ℝ :=
  let Z := m*n*(m+n)^3
  match j with
  | 0 => m - m^4*(m*n + 2*n^2)/Z
  | 1 => 1/m + m^2*(m^2 + 2*m*n + 4*n^2)/Z
  | 2 => -(2*m^2 + m*n + 2*n^2)/Z
  | 3 => 1/Z
  | _ => 0

end

end Grothe.LowerAnalytic.HalfTilt.Sector
