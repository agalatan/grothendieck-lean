import Grothe.Statement
import Grothe.Upper.Bivariate.Bound

/-! # The upper bound for the complex Grothendieck constant

A mixture of Gaussian rounding channels gives the transfer factor
`10^30 / 712015485019288593189226509130` for every finite complex matrix; rounded upward,
`K_G^ℂ ≤ 1.4044638369`. The bivariate channels (`Grothe/Upper/Bivariate/`) combine
polynomial preprocessors `(p(t), q(t))` on a single 22-bit 4-sine sixth-order-loss quartic
unit-disk Cayley cell smoothed table (`cayleyTCellRows` at `K_cut = 402`, verified in four
parallel shards) and on a 15-bit 3-harmonic phase-corrected 82-mode wide dyadic reflected-tiger
vortex map (`wideTigMuList`, verified in four parallel shards), with kernel-checked sub-arc
Taylor-Hardy contours.
-/

set_option warningAsError true

namespace Grothe.Upper

/-- Admissibility at the exact transfer endpoint of the mixture, for every finite complex matrix. -/
theorem bound : Statement.IsBound ((10 : ℝ) ^ 30 / 712015485019288593189226509130) :=
  Grothe.Upper.Bivariate.isBound

/-- The upper bound rounded upward to ten decimal places. -/
theorem constant_le : Statement.complexGrothendieckConstant ≤ 14044638369 / 10000000000 :=
  (csInf_le Grothe.Upper.Optima.bounds_bddBelow bound).trans (by norm_num)

end Grothe.Upper
