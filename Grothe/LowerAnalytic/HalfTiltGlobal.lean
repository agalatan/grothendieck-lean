import Grothe.LowerAnalytic.Witness
import Grothe.Lower.Basic
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Exact quadratic bounds for the cubic witness with coefficient 7543/10000

The ten profile bands cover [0.795, 0.887].
The kernel checks the coverage and all quadratic maxima on these intervals.

Agent-ID: codex-4db8, #1241. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

/-- Transport a fixed linear trial to a new visible scale. Here `charge` is the
squared norm of the trial, `shell` the nonremote energy, `v` the remote energy
and `moduli` the sum of the two expected moduli before dilation. -/
theorem dilate_trial {m p p₀ v shell charge moduli benchmark : ℝ}
    (hm : 0 ≤ m) (hs : 0 ≤ shell) (hc : 0 ≤ charge)
    (hcost : charge ≤ 0.315 * shell)
    (hprice : 0.315 * max (m - 1) 0 ≤ p - p₀)
    (htrial : charge + moduli - p₀ * (v + shell) ≤ benchmark - p₀ * v) :
    m ^ 2 * charge + m * moduli - m * p * (v + shell) ≤ m * (benchmark - p * v) := by
  have hchange : (m - 1) * charge ≤ (p - p₀) * shell := by
    calc
      _ ≤ max (m - 1) 0 * charge := mul_le_mul_of_nonneg_right (le_max_left _ _) hc
      _ ≤ max (m - 1) 0 * (0.315 * shell) :=
        mul_le_mul_of_nonneg_left hcost (le_max_right _ _)
      _ = 0.315 * max (m - 1) 0 * shell := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_right hprice hs
  linarith only [mul_le_mul_of_nonneg_left htrial hm, mul_le_mul_of_nonneg_left hchange hm]

structure Band where
  lo : ℚ
  hi : ℚ
  c : ℚ
  b : ℚ
  a : ℚ
  center : ℚ
  step : ℚ
  peakPrice : ℚ

/-- Outward bounds for the coefficients of c + b t + a t², in amplitude order.
The last three columns give the midpoint, step and price for each Rice triple. -/
def bands : List Band := [
    ⟨0.795, 0.83, 1.378808740354, -1.632342944944, 1, 0.05242163, 0.001, 1.325026318⟩,
    ⟨0.83, 0.842, 1.408509113273, -1.667874208724, 1, 0.0440082, 0.0003, 1.351023347⟩,
    ⟨0.842, 0.84570277, 1.424318253365, -1.68663376, 1, 0.04030015, 0.0003, 1.373949551⟩,
    ⟨0.84570277, 0.84665845, 1.428609010936, -1.69170736, 1, 0.03855635, 0.00015, 1.373792669⟩,
    ⟨0.84665845, 0.84704163, 1.430255660031, -1.69365224, 1, 0.0378941, 0.0001, 1.373734377⟩,
    ⟨0.84704163, 0.84739239, 1.43097191843, -1.69449784, 1, 0.03760723, 0.0001, 1.373709353⟩,
    ⟨0.84739239, 0.84831926, 1.432405028441, -1.69618904, 1, 0.03703542, 0.00015, 1.37365989⟩,
    ⟨0.84831926, 0.85103655, 1.436780794909, -1.7013472, 1, 0.03530724, 0.0003, 1.37351372⟩,
    ⟨0.85103655, 0.8570592, 1.44973425206, -1.716568, 1, 0.03034436, 0.0005, 1.373122458⟩,
    ⟨0.8570592, 0.887, 1.475824505516, -1.7470096, 1, 0.02100935, 0.001, 1.372512289⟩]

/-- Every local estimate applies throughout its closed interval. -/
def LocalBounds (t value : ℝ) (rows : List Band) : Prop :=
  ∀ r ∈ rows, (r.lo : ℝ) ≤ t → t ≤ r.hi →
    value ≤ (r.c : ℝ) + r.b * t + r.a * t ^ 2

set_option maxHeartbeats 1600000 in
private theorem maxima : bands.all (fun r ↦
    decide (quadMax r.c r.b r.a r.lo r.hi ≤ 71314123/100000000)) = true := by
  decide +kernel

/-- Combine the profile bounds throughout the closed amplitude interval. -/
theorem profile_cap {t value : ℝ} (ht : 0.795 ≤ t) (hu : t ≤ 0.887)
    (h : LocalBounds t value bands) : value ≤ 71314123/100000000 := by
  have cov : chainTo Band.lo Band.hi (795/1000) (887/1000) bands = true := by
    decide +kernel
  obtain ⟨r, hr, hl, hh⟩ :=
    chainTo_sound Band.lo Band.hi _ _ _ cov t
      (by push_cast; linarith only [ht]) (by push_cast; linarith only [hu])
  have hv := of_decide_eq_true (List.all_eq_true.mp maxima r hr)
  refine (h r hr hl hh).trans ((quadVal_le_quadMax r.c r.b r.a r.lo r.hi t hl hh).trans ?_)
  have hcast : ((quadMax r.c r.b r.a r.lo r.hi : ℚ) : ℝ) ≤
      ((71314123/100000000 : ℚ) : ℝ) := Rat.cast_le.mpr hv
  push_cast at hcast
  exact hcast

end Grothe.LowerAnalytic.HalfTilt
