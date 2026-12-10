import Grothe.LowerAnalytic.Witness
import Grothe.Lower.Basic
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Exact quadratic bounds for the cubic witness with coefficient 94/125

The eight profile bands cover [0.789, 0.887].
The kernel checks the coverage and all quadratic maxima on these intervals.

Agent-ID: codex-4db8, #1241.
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

/-- Outward bounds for the coefficients of c + b t + a t², in amplitude order.
The profile inequalities give these coefficients on the indicated intervals. -/
def bands : List Band := [
    ⟨789/1000, 83/100, 1373310136567/1000000000000, -2032259/1250000, 1⟩,
    ⟨83/100, 21/25, 701439277537/500000000000, -8305981/5000000, 1⟩,
    ⟨21/25, 84713273/100000000, 1421225826297/1000000000000, -39544484/23496875, 1⟩,
    ⟨84713273/100000000, 84944093/100000000, 143268871757/100000000000, -199312148/117484375, 1⟩,
    ⟨84944093/100000000, 85054671/100000000, 717781124349/500000000000, -39941916/23496875, 1⟩,
    ⟨85054671/100000000, 8520237/10000000, 1438439520519/1000000000000, -200107012/117484375, 1⟩,
    ⟨8520237/10000000, 1717/2000, 22588206111/15625000000, -201100592/117484375, 1⟩,
    ⟨1717/2000, 887/1000, 295223244787/200000000000, -205273628/117484375, 1⟩]

/-- Every local estimate applies throughout its closed interval. -/
def LocalBounds (t value : ℝ) (rows : List Band) : Prop :=
  ∀ r ∈ rows, (r.lo : ℝ) ≤ t → t ≤ r.hi →
    value ≤ (r.c : ℝ) + r.b * t + r.a * t ^ 2

set_option maxHeartbeats 1600000 in
private theorem maxima : bands.all (fun r ↦
    decide (quadMax r.c r.b r.a r.lo r.hi ≤ 891453589/1250000000)) = true := by
  decide +kernel

/-- Combine the profile bounds throughout the closed amplitude interval. -/
theorem profile_cap {t value : ℝ} (ht : 0.789 ≤ t) (hu : t ≤ 0.887)
    (h : LocalBounds t value bands) : value ≤ 891453589/1250000000 := by
  have cov : chainTo Band.lo Band.hi (789/1000) (887/1000) bands = true := by
    decide +kernel
  obtain ⟨r, hr, hl, hh⟩ :=
    chainTo_sound Band.lo Band.hi _ _ _ cov t
      (by push_cast; linarith only [ht]) (by push_cast; linarith only [hu])
  have hv := of_decide_eq_true (List.all_eq_true.mp maxima r hr)
  refine (h r hr hl hh).trans ((quadVal_le_quadMax r.c r.b r.a r.lo r.hi t hl hh).trans ?_)
  have hcast : ((quadMax r.c r.b r.a r.lo r.hi : ℚ) : ℝ) ≤
      ((891453589/1250000000 : ℚ) : ℝ) := Rat.cast_le.mpr hv
  push_cast at hcast
  exact hcast

end Grothe.LowerAnalytic.HalfTilt
