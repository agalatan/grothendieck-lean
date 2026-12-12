import Grothe.LowerAnalytic.Witness
import Grothe.Lower.Basic
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Exact quadratic bounds for the cubic witness with coefficient 7553/10000

Twelve profiles and one mixed interval cover [0.799, 0.887].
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

/-- Both of these profiles are valid from t = .842 onward. On the first
part of their overlap we keep both prices until after mixing. -/
def beforePeak : Band :=
  ⟨0.83, 0.842, 1.410945929061, -1.6707630289158, 1, 0.04377104, 0.0001, 1.350999551⟩

def firstPeak : Band :=
  ⟨0.842, 0.845214, 1.42609759873, -1.6887409952, 1, 0.04034466, 0.0001, 1.373953526⟩

/-- Outward bounds for the coefficients of c + b t + a t², in amplitude order.
The last three columns give the midpoint, step and price for each Rice triple. -/
def bands : List Band := [
    ⟨0.799, 0.83, 1.381187238179, -1.6351702236648, 1, 0.05217758, 0.0004, 1.32499714⟩,
    beforePeak,
    firstPeak,
    ⟨0.845214, 0.845521, 1.427461271093, -1.6903544, 1, 0.03978813, 0.0001, 1.373902919⟩,
    ⟨0.845521, 0.845671, 1.428033249002, -1.69103088, 1, 0.03955549, 0.00009, 1.373881907⟩,
    ⟨0.845671, 0.845817, 1.428405100757, -1.691470592, 1, 0.0394045, 0.00008, 1.373868315⟩,
    ⟨0.845817, 0.846042, 1.428905756825, -1.692062512, 1, 0.03920152, 0.00009, 1.373850104⟩,
    ⟨0.846042, 0.846613, 1.429821486038, -1.69314488, 1, 0.03883118, 0.0001, 1.373817046⟩,
    ⟨0.846613, 0.847941, 1.432470300566, -1.6962736, 1, 0.03776662, 0.00015, 1.373723255⟩,
    ⟨0.847941, 0.851104, 1.438206450608, -1.7030384, 1, 0.0354949, 0.0002, 1.373529301⟩,
    ⟨0.851104, 0.856912, 1.452600314781, -1.7199504, 1, 0.02999182, 0.0004, 1.373096211⟩,
    ⟨0.856912, 0.887, 1.475787669468, -1.7470096, 1, 0.02169181, 0.001, 1.372550992⟩]

/-- Every local estimate applies throughout its closed interval. -/
def LocalBounds (t value : ℝ) (rows : List Band) : Prop :=
  ∀ r ∈ rows, (r.lo : ℝ) ≤ t → t ≤ r.hi →
    value ≤ (r.c : ℝ) + r.b * t + r.a * t ^ 2

private def Band.start (b : Band) : ℚ := if b.lo = 842/1000 then 8435/10000 else b.lo

set_option maxHeartbeats 1600000 in
private theorem maxima : bands.all (fun r ↦
    decide (quadMax r.c r.b r.a r.start r.hi ≤ 713137/1000000)) = true := by
  decide +kernel

/-- Combine the profile bounds throughout the closed amplitude interval. -/
theorem profile_cap {t value : ℝ} (ht : 0.799 ≤ t) (hu : t ≤ 0.887)
    (hm : 0.842 ≤ t → t ≤ 0.8435 → value ≤ 713137/1000000)
    (h : LocalBounds t value bands) : value ≤ 713137/1000000 := by
  have cov : chainTo Band.lo Band.hi (799/1000) (887/1000) bands = true := by
    decide +kernel
  obtain ⟨r, hr, hl, hh⟩ :=
    chainTo_sound Band.lo Band.hi _ _ _ cov t
      (by push_cast; linarith only [ht]) (by push_cast; linarith only [hu])
  have hv := of_decide_eq_true (List.all_eq_true.mp maxima r hr)
  have hs : (r.start : ℝ) ≤ t ∨ (0.842 ≤ t ∧ t ≤ 0.8435) := by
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
