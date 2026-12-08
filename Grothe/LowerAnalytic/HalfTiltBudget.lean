import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# Scalar moment budgets for the joint half-tilt comparison

The first budget uses the averaged Wick pairing for a unit linear direction. The second uses
the fourth and sixth moments of the normalized complex cubic and the corresponding scalar
mass identities for the Janson interpolation. Both bounds include zero energy and zero excess.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

/-- The averaged cost of the weight `19/20 + v/5` is at most one. Here `energy` is the
squared norm of the directional derivative of the unit real cubic. Integrating the Wick
pairing against `2r dr` replaces its factor `1 + r²` by `1 + 1/2`. -/
theorem direction_budget {u energy cost : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 8 / 125)
    (he : energy ≤ 3) (hcost : cost = 19 / 20 + (u / 2) * (3 + (1 + 1 / 2) * energy) / 5) :
    cost ≤ 1 := by
  linarith only [hcost, hu', mul_le_mul_of_nonneg_left he hu]

/-- The unscaled first moment is at most 91 times the mass. The variables `m₄` and `m₆`
are the radial moments of the unit complex cubic. The proof never divides by its excess. -/
theorem sixth_excess_le {m₄ m₆ : ℝ} (hlo : 2 ≤ m₄) (hhi : m₄ ≤ 44)
    (h₆ : m₆ ≤ 9 * m₄ - 12 + 4045313 / 100000 * (m₄ - 2) ^ ((3 : ℝ) / 2)) :
    m₆ - 6 ≤ 273 * (m₄ - 2) := by
  have hx : 0 ≤ m₄ - 2 := sub_nonneg.mpr hlo
  have hs : Real.sqrt (m₄ - 2) ≤ 13 / 2 := by
    rw [Real.sqrt_le_left (by norm_num)]
    linarith
  rw [show (3 : ℝ) / 2 = 1 + 1 / 2 by norm_num, Real.rpow_add' hx (by norm_num),
    Real.rpow_one, ← Real.sqrt_eq_rpow] at h₆
  linarith only [h₆, hx, mul_le_mul_of_nonneg_left hs hx]

/-- The first moment of the interpolation measure in the physical variable `v = (u/2)s`
is at most `73/25` times its mass. The mass identities include the angular averages of
the fourth and sixth powers of the standardized real projection. -/
theorem measure_budget {u m₄ m₆ mass moment : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 8 / 125)
    (hlo : 2 ≤ m₄) (hhi : m₄ ≤ 44)
    (h₆ : m₆ ≤ 9 * m₄ - 12 + 4045313 / 100000 * (m₄ - 2) ^ ((3 : ℝ) / 2))
    (hmass : mass = 3 * (3 * (m₄ - 2) / 2) / 6)
    (hmoment : moment = u / 2 * (3 * (5 * (m₆ - 6) / 2) / 30)) :
    moment ≤ 73 / 25 * mass := by
  have h := mul_le_mul_of_nonneg_left (sixth_excess_le hlo hhi h₆) hu
  have hu₄ := mul_le_mul_of_nonneg_right hu' (sub_nonneg.mpr hlo)
  linarith only [hmass, hmoment, hlo, h, hu₄]

end Grothe.LowerAnalytic.HalfTilt
