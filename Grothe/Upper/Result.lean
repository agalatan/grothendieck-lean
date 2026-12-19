import Grothe.Statement
import Grothe.Upper.Weighted.Cert.Final

/-! # The upper bound for the complex Grothendieck constant

A three-channel weighted-$L^2$ projected Gaussian rounding mixture gives the transfer factor
`10^24 / 712087102812007067291547` for every finite complex matrix; rounded upward,
`K_G^ℂ ≤ 1.4043225837`. The quartic channel (`Grothe/Upper/Weighted/QuarticChannel.lean`) uses
degree-`(480, 420)` odd polynomial preprocessors on a refitted 4-sine smoothed algebraic unit-disk
Cayley cell map at head cutoff `1920` with depth-10 Estrin Taylor-model contours and projected-mode
residual credit; the two reflected channels (`Grothe/Upper/Weighted/ReflChannel.lean`) use
bivariate reflected cubics `(-R_{99977/100000}, R_{92900/100000})` and
`(-R_{99977/100000}, R_{92901/100000})` on a direct 82-mode 32-bit Fejér–Riesz SOS wide dyadic cell
map at head cutoff `10000` and weighted-$L^2$ Wick projection degree `19600`.
-/

set_option warningAsError true

namespace Grothe.Upper

/-- Admissibility at the exact transfer endpoint of the mixture, for every finite complex matrix. -/
theorem bound : Statement.IsBound ((10 : ℝ) ^ 24 / 712087102812007067291547) :=
  Grothe.Upper.Weighted.Cert.weighted_isBound_exact

/-- The upper bound rounded upward to ten decimal places. -/
theorem constant_le : Statement.complexGrothendieckConstant ≤ 14043225837 / 10000000000 :=
  (csInf_le Grothe.Upper.Optima.bounds_bddBelow bound).trans (by norm_num)

end Grothe.Upper
