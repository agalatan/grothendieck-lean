import Grothe.Statement
import Grothe.Upper.Bivariate.Bound

/-! # The upper bound for the complex Grothendieck constant

A mixture of Gaussian rounding channels gives the transfer factor
`10^30 / 712015075591756400846852324528` for every finite complex matrix; rounded upward,
`K_G^ℂ ≤ 1.4044646445`. The bivariate channels (`Grothe/Upper/Bivariate/`) combine
polynomial preprocessors `(p(t), q(t))` on a 22-bit 4-sine sixth-order-loss quartic unit-disk
Cayley cell map (`cayleyTCellRows` and `cayleyTCellRows2` at `K_cut = 354`) and on a 15-bit
3-harmonic phase-corrected 82-mode wide dyadic reflected-tiger vortex map (`wideTigMuList`),
with kernel-checked sub-arc Taylor-Hardy contours.
-/

set_option warningAsError true

namespace Grothe.Upper

/-- Admissibility at the exact transfer endpoint of the mixture, for every finite complex matrix. -/
theorem bound : Statement.IsBound ((10 : ℝ) ^ 30 / 712015075591756400846852324528) :=
  Grothe.Upper.Bivariate.isBound

/-- The upper bound rounded upward to ten decimal places. -/
theorem constant_le : Statement.complexGrothendieckConstant ≤ 14044646445 / 10000000000 :=
  (csInf_le Grothe.Upper.Optima.bounds_bddBelow bound).trans (by norm_num)

end Grothe.Upper
