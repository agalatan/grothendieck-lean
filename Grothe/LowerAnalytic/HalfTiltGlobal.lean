import Grothe.LowerAnalytic.Witness
import Grothe.Lower.Basic
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Exact quadratic bounds for the cubic witness with coefficient 7556/10000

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

/-- Both of these profiles are valid from t = .84275 onward. On the first
part of their overlap we keep both prices until after mixing. -/
def beforePeak : Band :=
  ⟨0.836, 0.84275, 1.4182761777283, -1.6794693582, 1, 0.04098963, 0.000125, 1.3507280366⟩

def firstPeak : Band :=
  ⟨0.84275, 0.8451, 1.4266637261639, -1.68941138688, 1, 0.04034479, 0.0001, 1.3739535369⟩

/-- Outward bounds for the coefficients of c + b t + a t², in amplitude order.
The last three columns give the midpoint, step and price for each Rice triple. -/
def bands : List Band := [
    ⟨0.799, 0.836, 1.3819040578508, -1.6360221466376, 1, 0.0521032, 0.000175, 1.3249884039⟩,
    beforePeak,
    firstPeak,
    ⟨0.8451, 0.8453005, 1.4274687469329, -1.690363938368, 1, 0.04001605, 0.00008, 1.3739235816⟩,
    ⟨0.8453005, 0.8454472, 1.4277702969462, -1.690720680096, 1, 0.03989315, 0.00005, 1.3739124231⟩,
    ⟨0.8454472, 0.8459563, 1.4283410771997, -1.691395807136, 1, 0.03966088, 0.00005, 1.373891408⟩,
    ⟨0.8459563, 0.8485268, 1.4309489968632, -1.694478627968, 1, 0.03860554, 0.00011, 1.3737970132⟩,
    ⟨0.8485268, 0.8619691, 1.4445339985343, -1.710488846304, 1, 0.03326163, 0.00035, 1.3733471783⟩,
    ⟨0.8619691, 0.887, 1.4772308166035, -1.7487008, 1, 0.02139753, 0.00035, 1.372533012⟩]

/-- Every local estimate applies throughout its closed interval. -/
def LocalBounds (t value : ℝ) (rows : List Band) : Prop :=
  ∀ r ∈ rows, (r.lo : ℝ) ≤ t → t ≤ r.hi →
    value ≤ (r.c : ℝ) + r.b * t + r.a * t ^ 2

private def Band.start (b : Band) : ℚ := if b.lo = 84275/100000 then 84436/100000 else b.lo

set_option maxHeartbeats 1600000 in
private theorem maxima : bands.all (fun r ↦
    decide (quadMax r.c r.b r.a r.start r.hi ≤ 3565681/5000000)) = true := by
  decide +kernel

/-- Combine the profile bounds throughout the closed amplitude interval. -/
theorem profile_cap {t value : ℝ} (ht : 0.799 ≤ t) (hu : t ≤ 0.887)
    (hm : 0.84275 ≤ t → t ≤ 0.84436 → value ≤ 3565681/5000000)
    (h : LocalBounds t value bands) : value ≤ 3565681/5000000 := by
  have cov : chainTo Band.lo Band.hi (799/1000) (887/1000) bands = true := by
    decide +kernel
  obtain ⟨r, hr, hl, hh⟩ :=
    chainTo_sound Band.lo Band.hi _ _ _ cov t
      (by push_cast; linarith only [ht]) (by push_cast; linarith only [hu])
  have hv := of_decide_eq_true (List.all_eq_true.mp maxima r hr)
  have hs : (r.start : ℝ) ≤ t ∨ (0.84275 ≤ t ∧ t ≤ 0.84436) := by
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
