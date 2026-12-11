import Grothe.LowerAnalytic.Witness
import Grothe.Lower.Basic
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Exact quadratic bounds for the cubic witness with coefficient 7523/10000

The ten profile bands cover [0.789, 0.887].
The kernel checks the coverage and all quadratic maxima on these intervals.

Agent-ID: codex-4db8, #1241. Retuned by codex-c71e, #1296.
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
    ⟨0.789, 0.83, 1.37412861501, -1.62678268432, 1, 0.05287798, 0.001, 1.325079355⟩,
    ⟨0.83, 0.84, 1.403717655388, -1.66219291772, 1, 0.04445169, 0.001, 1.351068939⟩,
    ⟨0.84, 0.84672128, 1.421034852611, -1.682744, 1, 0.04009828, 0.001, 1.373932188⟩,
    ⟨0.84672128, 0.84877112, 1.431058678683, -1.6945824, 1, 0.03606141, 0.0005, 1.373577118⟩,
    ⟨0.84877112, 0.84946797, 1.433929562164, -1.6979648, 1, 0.03493125, 0.0002, 1.373482507⟩,
    ⟨0.84946797, 0.84980769, 1.435007026571, -1.6992332, 1, 0.03451007, 0.0002, 1.373447892⟩,
    ⟨0.84980769, 0.8505046, 1.436084922696, -1.7005016, 1, 0.03409032, 0.0002, 1.373413697⟩,
    ⟨0.8505046, 0.85264167, 1.438961669285, -1.703884, 1, 0.03297794, 0.0005, 1.373324801⟩,
    ⟨0.85264167, 0.85822477, 1.449776576347, -1.716568, 1, 0.02889546, 0.001, 1.373017441⟩,
    ⟨0.85822477, 0.887, 1.475902311759, -1.7470096, 1, 0.01965197, 0.001, 1.372438292⟩]

/-- Every local estimate applies throughout its closed interval. -/
def LocalBounds (t value : ℝ) (rows : List Band) : Prop :=
  ∀ r ∈ rows, (r.lo : ℝ) ≤ t → t ≤ r.hi →
    value ≤ (r.c : ℝ) + r.b * t + r.a * t ^ 2

set_option maxHeartbeats 1600000 in
private theorem maxima : bands.all (fun r ↦
    decide (quadMax r.c r.b r.a r.lo r.hi ≤ 3565793481/5000000000)) = true := by
  decide +kernel

/-- Combine the profile bounds throughout the closed amplitude interval. -/
theorem profile_cap {t value : ℝ} (ht : 0.789 ≤ t) (hu : t ≤ 0.887)
    (h : LocalBounds t value bands) : value ≤ 3565793481/5000000000 := by
  have cov : chainTo Band.lo Band.hi (789/1000) (887/1000) bands = true := by
    decide +kernel
  obtain ⟨r, hr, hl, hh⟩ :=
    chainTo_sound Band.lo Band.hi _ _ _ cov t
      (by push_cast; linarith only [ht]) (by push_cast; linarith only [hu])
  have hv := of_decide_eq_true (List.all_eq_true.mp maxima r hr)
  refine (h r hr hl hh).trans ((quadVal_le_quadMax r.c r.b r.a r.lo r.hi t hl hh).trans ?_)
  have hcast : ((quadMax r.c r.b r.a r.lo r.hi : ℚ) : ℝ) ≤
      ((3565793481/5000000000 : ℚ) : ℝ) := Rat.cast_le.mpr hv
  push_cast at hcast
  exact hcast

end Grothe.LowerAnalytic.HalfTilt
