import Grothe.Statement
import Grothe.Upper.Bivariate.Bound

/-! # The upper bound for the complex Grothendieck constant

A mixture of Gaussian rounding channels gives the transfer factor
`10^30 / 711980611173494524452439174984` for every finite complex matrix; rounded upward,
`K_G^ℂ ≤ 1.4045326296`. The cell and phase channels (`Grothe/Upper/Certificate/`) use their
certified heads and Hardy tails; the bivariate channels (`Grothe/Upper/Bivariate/`) add
polynomial preprocessors `(p(t), q(t))` on a resmoothed cell table (`customTCellRows`), on a
wide non-uniform dyadic reflected-tiger map (`wideTigMuList`), and on the certified phase map,
with kernel-checked sub-arc Taylor-Hardy contours.
-/

set_option warningAsError true

namespace Grothe.Upper

/-- Admissibility at the exact transfer endpoint of the mixture, for every finite complex matrix. -/
theorem bound : Statement.IsBound ((10 : ℝ) ^ 30 / 711980611173494524452439174984) :=
  Grothe.Upper.Bivariate.isBound

/-- The upper bound rounded upward to ten decimal places. -/
theorem constant_le : Statement.complexGrothendieckConstant ≤ 14045326296 / 10000000000 :=
  (csInf_le Grothe.Upper.Optima.bounds_bddBelow bound).trans (by norm_num)

end Grothe.Upper
