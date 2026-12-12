import Grothe.LowerAnalytic.Witness
import Grothe.Lower.Basic
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Exact quadratic bounds for the cubic witness with coefficient 7557/10000

Nine bands and one mixed interval cover [0.799, 0.887].
The kernel checks the coverage and all quadratic maxima on these intervals.

Agent-ID: codex-4db8, #1241 and #1373. Retuned by codex-c71e, #1309.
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

/-- Both of these profiles are valid from t = .84352 onward. On the first
part of their overlap we keep both prices until after mixing. -/
def beforePeak : Band :=
  ⟨0.8372, 0.84352, 1.4192567358566, -1.68063219554, 1, 0.04066823, 0.000085, 1.3506974363⟩

def firstPeak : Band :=
  ⟨0.84352, 0.84506, 1.426852522914, -1.68963496352, 1, 0.04034479, 0.000055, 1.3739535293⟩

/-- Outward bounds for the coefficients of c + b t + a t², in amplitude order.
The last three columns give the midpoint, step and price for each Rice triple. -/
def bands : List Band := [
    ⟨0.799, 0.8372, 1.3821448514331, -1.6363082887048, 1, 0.05207763, 0.000175, 1.3249854521⟩,
    beforePeak,
    firstPeak,
    ⟨0.84506, 0.8452156, 1.4273538303158, -1.690228168832, 1, 0.04014, 0.00008, 1.3739348545⟩,
    ⟨0.8452156, 0.8454731, 1.4277301091321, -1.69067336032, 1, 0.03998652, 0.00005, 1.3739208945⟩,
    ⟨0.8454731, 0.8465966, 1.4289053214747, -1.692063374512, 1, 0.03950847, 0.00008, 1.3738776692⟩,
    ⟨0.8465966, 0.8523973, 1.4347677594883, -1.698988128208, 1, 0.03715302, 0.0002, 1.3736700419⟩,
    ⟨0.8523973, 0.8832992, 1.4660556476493, -1.735693983744, 1, 0.02536925, 0.00035, 1.3727750936⟩,
    ⟨0.8832992, 0.887, 1.477227150155, -1.7487008, 1, 0.02146574, 0.00035, 1.3725368928⟩]

/-- Every local estimate applies throughout its closed interval. -/
def LocalBounds (t value : ℝ) (rows : List Band) : Prop :=
  ∀ r ∈ rows, (r.lo : ℝ) ≤ t → t ≤ r.hi →
    value ≤ (r.c : ℝ) + r.b * t + r.a * t ^ 2

private def Band.start (b : Band) : ℚ := if b.lo = 84352/100000 then 84456/100000 else b.lo

set_option maxHeartbeats 1600000 in
private theorem maxima : bands.all (fun r ↦
    decide (quadMax r.c r.b r.a r.start r.hi ≤ 28525441/40000000)) = true := by
  decide +kernel

/-- Combine the profile bounds throughout the closed amplitude interval. -/
theorem profile_cap {t value : ℝ} (ht : 0.799 ≤ t) (hu : t ≤ 0.887)
    (hm : 0.84352 ≤ t → t ≤ 0.84456 → value ≤ 28525441/40000000)
    (h : LocalBounds t value bands) : value ≤ 28525441/40000000 := by
  have cov : chainTo Band.lo Band.hi (799/1000) (887/1000) bands = true := by
    decide +kernel
  obtain ⟨r, hr, hl, hh⟩ :=
    chainTo_sound Band.lo Band.hi _ _ _ cov t
      (by push_cast; linarith only [ht]) (by push_cast; linarith only [hu])
  have hv := of_decide_eq_true (List.all_eq_true.mp maxima r hr)
  have hs : (r.start : ℝ) ≤ t ∨ (0.84352 ≤ t ∧ t ≤ 0.84456) := by
    unfold Band.start
    split
    next he =>
      rw [he] at hl
      norm_num at hl ⊢
      exact or_iff_not_imp_left.mpr fun hlt ↦ ⟨hl, (not_le.mp hlt).le⟩
    · exact Or.inl hl
  rcases hs with hs | ⟨ha,hb⟩
  · refine (h r hr hl hh).trans ((quadVal_le_quadMax r.c r.b r.a r.start r.hi t hs hh).trans ?_)
    have hcast := (Rat.cast_le (K := ℝ)).mpr hv
    push_cast at hcast
    exact hcast
  · exact hm ha hb

end Grothe.LowerAnalytic.HalfTilt
