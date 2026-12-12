import Grothe.LowerAnalytic.Witness
import Grothe.Lower.Basic
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Exact quadratic bounds for the cubic witness with coefficient 755406/1000000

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

/-- Both of these profiles are valid from t = .842 onward. On the first
part of their overlap we keep both prices until after mixing. -/
def beforePeak : Band :=
  ⟨0.836, 0.842, 1.418286741041, -1.6794826992666822, 1, 0.04083757, 0.000125, 1.3507135428⟩

def firstPeak : Band :=
  ⟨0.842, 0.8452, 1.426297446612, -1.6889776498896, 1, 0.04034478, 0.0001, 1.37395353629⟩

/-- Outward bounds for the coefficients of c + b t + a t², in amplitude order.
The last three columns give the midpoint, step and price for each Rice triple. -/
def bands : List Band := [
    ⟨0.799, 0.836, 1.381439597265, -1.6354702468738736, 1, 0.05215311, 0.000175, 1.32499400074⟩,
    beforePeak,
    firstPeak,
    ⟨0.8452, 0.8455029, 1.427732938366, -1.6906760002832, 1, 0.0397591, 0.00011, 1.37390029444⟩,
    ⟨0.8455029, 0.8456498, 1.42812450508, -1.6911391218736, 1, 0.03959984, 0.00005, 1.37388589933⟩,
    ⟨0.8456498, 0.8459362, 1.428502052691, -1.691585585144, 1, 0.0394465, 0.00005, 1.37387208716⟩,
    ⟨0.8459362, 0.8472799, 1.429885273345, -1.6932207353936, 1, 0.03888645, 0.00011, 1.37382196854⟩,
    ⟨0.8472799, 0.8543223, 1.436994181783, -1.7016110474944, 1, 0.03605062, 0.0002, 1.37357596003⟩,
    ⟨0.8543223, 0.887, 1.475267374381, -1.7464106158576, 1, 0.0219416, 0.00035, 1.37256424121⟩]

/-- Every local estimate applies throughout its closed interval. -/
def LocalBounds (t value : ℝ) (rows : List Band) : Prop :=
  ∀ r ∈ rows, (r.lo : ℝ) ≤ t → t ≤ r.hi →
    value ≤ (r.c : ℝ) + r.b * t + r.a * t ^ 2

private def Band.start (b : Band) : ℚ := if b.lo = 842/1000 then 84395/100000 else b.lo

set_option maxHeartbeats 1600000 in
private theorem maxima : bands.all (fun r ↦
    decide (quadMax r.c r.b r.a r.start r.hi ≤ 713136632/1000000000)) = true := by
  decide +kernel

/-- Combine the profile bounds throughout the closed amplitude interval. -/
theorem profile_cap {t value : ℝ} (ht : 0.799 ≤ t) (hu : t ≤ 0.887)
    (hm : 0.842 ≤ t → t ≤ 0.84395 → value ≤ 713136632/1000000000)
    (h : LocalBounds t value bands) : value ≤ 713136632/1000000000 := by
  have cov : chainTo Band.lo Band.hi (799/1000) (887/1000) bands = true := by
    decide +kernel
  obtain ⟨r, hr, hl, hh⟩ :=
    chainTo_sound Band.lo Band.hi _ _ _ cov t
      (by push_cast; linarith only [ht]) (by push_cast; linarith only [hu])
  have hv := of_decide_eq_true (List.all_eq_true.mp maxima r hr)
  have hs : (r.start : ℝ) ≤ t ∨ (0.842 ≤ t ∧ t ≤ 0.84395) := by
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
