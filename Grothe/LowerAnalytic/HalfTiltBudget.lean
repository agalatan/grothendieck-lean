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

/-- Parameters of a positive affine weight and its scalar kernel comparison.
The two budget conditions control the averaged Wick pairing and the sixth moment. -/
structure Budget where
  limit : ℝ
  offset : ℝ
  slope : ℝ
  mean : ℝ
  factor : ℝ
  correction : ℝ
  offset_pos : 0 < offset
  slope_nonneg : 0 ≤ slope
  correction_nonneg : 0 ≤ correction
  direction : offset + slope * limit * (15 / 4) ≤ 1
  moment : 91 * limit / 2 ≤ mean

noncomputable section

/-- The comparison up to energy .064 for all three profiles. -/
def Budget.standard : Budget :=
  ⟨0.064, 0.95, 0.2, 2.92, 0.26, 0.001, by norm_num, by norm_num, by norm_num,
    by norm_num, by norm_num⟩

/-- The extended comparison for Row 6 up to energy .072. -/
def Budget.row6 : Budget :=
  ⟨0.072, 0.963, 0.135, 3.28, 0.274, 0.00045, by norm_num, by norm_num, by norm_num,
    by norm_num, by norm_num⟩

/-- The extended factor is strictly smaller than the six-sector cost for Row 6. -/
theorem Budget.row6_factor_lt : Budget.row6.factor < 0.22 * (1 + 0.5092 ^ 2) := by
  norm_num [Budget.row6]

/-- Weight in the Cauchy inequality for the linear probe. -/
def Budget.weight (b : Budget) (v : ℝ) : ℝ := b.offset + b.slope * v

theorem Budget.weight_pos (b : Budget) {v : ℝ} (hv : 0 ≤ v) : 0 < b.weight v :=
  add_pos_of_pos_of_nonneg b.offset_pos (mul_nonneg b.slope_nonneg hv)

end

/-- The averaged weight costs at most one. Here `energy` is the squared norm of the
directional derivative of the unit real cubic. Integrating the Wick pairing against
`2r dr` replaces its factor `1 + r²` by `1 + 1/2`. -/
theorem direction_budget (b : Budget) {u energy cost : ℝ} (hu : 0 ≤ u) (hu' : u ≤ b.limit)
    (he : energy ≤ 3) (hcost : cost = b.weight (u / 2 * (3 + (1 + 1 / 2) * energy))) :
    cost ≤ 1 := by
  rw [hcost, Budget.weight]
  have hv : u / 2 * (3 + (1 + 1 / 2) * energy) ≤ b.limit * (15 / 4) := by
    linarith only [hu', mul_le_mul_of_nonneg_left he hu]
  linarith only [b.direction, mul_le_mul_of_nonneg_left hv b.slope_nonneg]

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
is at most the specified mean times its mass. The mass identities include the angular averages of
the fourth and sixth powers of the standardized real projection. -/
theorem measure_budget (b : Budget) {u m₄ m₆ mass moment : ℝ} (hu : 0 ≤ u) (hu' : u ≤ b.limit)
    (hlo : 2 ≤ m₄) (hhi : m₄ ≤ 44)
    (h₆ : m₆ ≤ 9 * m₄ - 12 + 4045313 / 100000 * (m₄ - 2) ^ ((3 : ℝ) / 2))
    (hmass : mass = 3 * (3 * (m₄ - 2) / 2) / 6)
    (hmoment : moment = u / 2 * (3 * (5 * (m₆ - 6) / 2) / 30)) :
    moment ≤ b.mean * mass := by
  have h := mul_le_mul_of_nonneg_left (sixth_excess_le hlo hhi h₆) hu
  have hu₄ : 91 * u / 2 ≤ b.mean := by linarith only [hu', b.moment]
  rw [hmass, hmoment]
  linarith only [h, mul_le_mul_of_nonneg_right hu₄ (sub_nonneg.mpr hlo)]

end Grothe.LowerAnalytic.HalfTilt
