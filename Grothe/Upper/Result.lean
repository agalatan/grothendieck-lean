import Grothe.Statement
import Grothe.Upper.Bivariate.Bound

/-! # The upper bound for the complex Grothendieck constant

A mixture of Gaussian rounding channels gives the transfer factor `10^30 / 711971541341811014386385764712` for every
finite complex matrix; rounded upward, `K_G^ℂ ≤ 1.404550522`. The cell and phase channels
(`Grothe/Upper/Certificate/`) use their certified heads and Hardy tails; the bivariate channels
(`Grothe/Upper/Bivariate/`) add polynomial preprocessors `(p(t), q(t))` on the same certified cell, phase and
reflected maps, with kernel-checked Taylor-Hardy contours.
-/

set_option warningAsError true

namespace Grothe.Upper

/-- Admissibility at the exact transfer endpoint of the mixture, for every finite complex matrix. -/
theorem bound : Statement.IsBound ((10 : ℝ) ^ 30 / 711971541341811014386385764712) :=
  Grothe.Upper.Bivariate.isBound

/-- The upper bound rounded upward to nine decimal places. -/
theorem constant_le : Statement.complexGrothendieckConstant ≤ 1404550522 / 1000000000 := by
  have h : Statement.complexGrothendieckConstant ≤ (10 : ℝ) ^ 30 / 711971541341811014386385764712 :=
    csInf_le Grothe.Upper.Optima.bounds_bddBelow bound
  exact h.trans (by norm_num)

end Grothe.Upper
