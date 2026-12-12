import Grothe.LowerAnalytic.Witness
import Grothe.Lower.Basic
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Exact quadratic bounds for the cubic witness with coefficient 3019/4000

The eleven profile bands cover [0.797, 0.887].
The kernel checks the coverage and all quadratic maxima on these intervals.

Agent-ID: codex-4db8, #1241. Retuned by codex-c71e, #1309 and codex-6832, #1367.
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
    ⟨0.797, 0.83, 1.379875310427, -1.63361107456, 1, 0.0523132, 0.0006, 1.325013049⟩,
    ⟨0.83, 0.8424, 1.409602145948, -1.66916994176, 1, 0.04390282, 0.0003, 1.351012805⟩,
    ⟨0.8424, 0.84539423, 1.425060779542, -1.687513184, 1, 0.040344, 0.0002, 1.3739535⟩,
    ⟨0.84539423, 0.84604767, 1.42760570021, -1.69052352, 1, 0.03930679, 0.00012, 1.373859548⟩,
    ⟨0.84604767, 0.84637002, 1.429122386167, -1.692316192, 1, 0.03869303, 0.00007, 1.373804765⟩,
    ⟨0.84637002, 0.8465481, 1.429609055696, -1.6928912, 1, 0.03849679, 0.00006, 1.373787377⟩,
    ⟨0.8465481, 0.84687215, 1.430210362195, -1.693601504, 1, 0.03825478, 0.00007, 1.373766023⟩,
    ⟨0.84687215, 0.84770023, 1.431613947765, -1.69525888, 1, 0.03769188, 0.00012, 1.373716728⟩,
    ⟨0.84770023, 0.85009196, 1.435341387383, -1.699656, 1, 0.03621041, 0.0003, 1.373589531⟩,
    ⟨0.85009196, 0.85634366, 1.446842791503, -1.7131856, 1, 0.03175951, 0.0005, 1.373229646⟩,
    ⟨0.85634366, 0.887, 1.475807759123, -1.7470096, 1, 0.02131615, 0.001, 1.372529565⟩]

/-- Every local estimate applies throughout its closed interval. -/
def LocalBounds (t value : ℝ) (rows : List Band) : Prop :=
  ∀ r ∈ rows, (r.lo : ℝ) ≤ t → t ≤ r.hi →
    value ≤ (r.c : ℝ) + r.b * t + r.a * t ^ 2

set_option maxHeartbeats 1600000 in
private theorem maxima : bands.all (fun r ↦
    decide (quadMax r.c r.b r.a r.lo r.hi ≤ 71313892/100000000)) = true := by
  decide +kernel

/-- Combine the profile bounds throughout the closed amplitude interval. -/
theorem profile_cap {t value : ℝ} (ht : 0.797 ≤ t) (hu : t ≤ 0.887)
    (h : LocalBounds t value bands) : value ≤ 71313892/100000000 := by
  have cov : chainTo Band.lo Band.hi (797/1000) (887/1000) bands = true := by
    decide +kernel
  obtain ⟨r, hr, hl, hh⟩ :=
    chainTo_sound Band.lo Band.hi _ _ _ cov t
      (by push_cast; linarith only [ht]) (by push_cast; linarith only [hu])
  have hv := of_decide_eq_true (List.all_eq_true.mp maxima r hr)
  refine (h r hr hl hh).trans ((quadVal_le_quadMax r.c r.b r.a r.lo r.hi t hl hh).trans ?_)
  have hcast : ((quadMax r.c r.b r.a r.lo r.hi : ℚ) : ℝ) ≤
      ((71313892/100000000 : ℚ) : ℝ) := Rat.cast_le.mpr hv
  push_cast at hcast
  exact hcast

end Grothe.LowerAnalytic.HalfTilt
