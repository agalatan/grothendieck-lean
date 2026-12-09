import Grothe.LowerAnalytic.HalfTiltExcess

/-!
# The gap in a cubic bound for the modulus remainder

Write c for the real pairing and v for the squared perturbation.
The gap identity separates the three signs needed to justify the bound.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

noncomputable section

def ballPrice (g r c v : ℝ) : ℝ :=
  v - g*c^2 + g*c*(g*(2-g*r^2)*c^2 - v)

/-- The gap is a weighted sum of three squares. Here t is the change
of modulus and f is the modulus remainder times the reference norm. -/
theorem ballPrice_gap {g r c v t f : ℝ} (hf : f = 2*r*t-2*c) (hv : v = f+t^2) :
    ballPrice g r c v - f = (1-g*c)*(t-g*c*r)^2 + (g*c)^2*t^2 +
      g*c^2*(1-g*(r^2+v)) := by
  rw [hv, hf]
  unfold ballPrice
  ring

end

end Grothe.LowerAnalytic.HalfTilt
