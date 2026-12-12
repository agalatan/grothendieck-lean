import Grothe.LowerAnalytic.Witness
import Grothe.Lower.Basic
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Exact quadratic bounds for the cubic witness with coefficient 75636/100000

Ten intervals cover [0.8012, 0.887]. In six of them two dilation
estimates share the same nonremote energy. Their weighted coefficient
is nonpositive even if one of the two coefficients is positive.
The kernel checks the coverage and all quadratic maxima on these intervals.

Agent-ID: codex-4db8, #1241 and #1373. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

/-- Transport a fixed linear trial to a new visible scale. Here `charge` is the
squared norm of the trial, `shell` the nonremote energy, `v` the remote energy
and `moduli` the sum of the two expected moduli before dilation. Retain the
signed cost δ of the nonremote energy at physical scale. -/
theorem dilate_trial {m p p₀ δ v shell charge moduli benchmark : ℝ}
    (hm : 0 ≤ m) (hs : 0 ≤ shell) (hc : 0 ≤ charge)
    (hcost : charge ≤ 0.315 * shell)
    (hprice : 0.315 * max (m - 1) 0 ≤ p - p₀ + m*δ)
    (htrial : charge + moduli - p₀ * (v + shell) ≤ benchmark - p₀ * v) :
    m ^ 2 * charge + m * moduli - m * p * (v + shell) ≤ m * (benchmark - p * v) + δ * (m^2 * shell) := by
  have hchange : (m - 1) * charge ≤ (p - p₀ + m*δ) * shell := by
    calc
      _ ≤ max (m - 1) 0 * charge := mul_le_mul_of_nonneg_right (le_max_left _ _) hc
      _ ≤ max (m - 1) 0 * (0.315 * shell) :=
        mul_le_mul_of_nonneg_left hcost (le_max_right _ _)
      _ = 0.315 * max (m - 1) 0 * shell := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_right hprice hs
  linarith only [mul_le_mul_of_nonneg_left htrial hm, mul_le_mul_of_nonneg_left hchange hm]

/-- Parameters of one dilated profile and its three Rice samples. -/
structure Band where
  row : ℕ
  scale : ℚ
  center : ℚ
  step : ℚ
  peakPrice : ℚ

def Band.lo (b : Band) : ℚ := if b.row = 6 then 8012/10000 else 837/1000

def Band.baseLinear (b : Band) : ℚ :=
  if b.row = 6 then 8129036/10000000
  else if b.row = 7 then 8305981/10000000 else 8456/10000

def Band.baseCubic (b : Band) : ℚ :=
  if b.row = 6 then 1346442/10000000
  else if b.row = 7 then 1395547/10000000 else 1432/10000

def Band.price (b : Band) : ℚ := if b.row = 8 then 10000/7564 else 1000/752

def Band.linear (b : Band) : ℚ := b.scale * b.baseLinear

def Band.cubic (b : Band) : ℚ := b.scale * b.baseCubic

def Band.cost (b : Band) : ℚ := b.scale * b.peakPrice

/-- Coefficient of the squared norm off the remote subspace, after dilation. -/
def Band.residual (b : Band) : ℚ :=
  (b.price + 315/1000 * max (b.scale - 1) 0) / b.scale - 100000/75636

/-- Both trials apply on the same closed interval and see the same cubic. -/
structure Interval where
  lo : ℚ
  hi : ℚ
  weight : ℚ
  first : Band
  second : Band

private def single (lo hi : ℚ) (b : Band) : Interval := ⟨lo, hi, 1, b, b⟩

def intervals : List Interval := [
    single 0.8012 0.8370849 ⟨6, 1.00761129, 0.05191472, 0.000024, 1.32496663042⟩,
    ⟨0.8370849, 0.843209, 0.67761,
      ⟨7, 1.01055511, 0.04182235, 0.000024, 1.35080804013⟩,
      ⟨8, 0.99530501, 0.04308313, 0.000024, 1.37420951482⟩⟩,
    ⟨0.843209, 0.8442551, 0.246831,
      ⟨7, 1.01375752, 0.04000498, 0.000024, 1.35063482167⟩,
      ⟨8, 0.99843596, 0.04123, 0.000024, 1.37403501679⟩⟩,
    ⟨0.8442551, 0.8444397, 0.165054,
      ⟨7, 1.01429416, 0.03970293, 0.000024, 1.35060654519⟩,
      ⟨8, 0.99895601, 0.04092469, 0.000024, 1.37400677331⟩⟩,
    ⟨0.8444397, 0.8444883, 0.149813,
      ⟨7, 1.01439208, 0.03964789, 0.000024, 1.35060140873⟩,
      ⟨8, 0.99905072, 0.04086917, 0.000024, 1.37400165227⟩⟩,
    ⟨0.8444883, 0.8445929, 0.139336,
      ⟨7, 1.01445909, 0.03961024, 0.000024, 1.35059789778⟩,
      ⟨8, 0.99911541, 0.04083126, 0.000024, 1.37399815843⟩⟩,
    ⟨0.8445929, 0.8451154, 0.097647,
      ⟨7, 1.01472238, 0.03946241, 0.000024, 1.35058413513⟩,
      ⟨8, 0.99936982, 0.04068227, 0.000024, 1.37398444945⟩⟩,
    single 0.8451154 0.8481891 ⟨8, 1.00124312, 0.0395904, 0.000024, 1.37388504445⟩,
    single 0.8481891 0.8644884 ⟨8, 1.01269912, 0.03310916, 0.000024, 1.37333490364⟩,
    single 0.8644884 0.887 ⟨8, 1.03599512, 0.02092307, 0.000024, 1.37250612862⟩]

def bands : List Band := intervals.flatMap fun i => [i.first, i.second]

def Interval.mix (i : Interval) (f : Band → ℚ) : ℚ :=
  i.weight * f i.first + (1-i.weight) * f i.second

def Interval.intercept (i : Interval) : ℚ :=
  i.mix Band.cost + 2 * (i.mix Band.cubic)^2 / (75636/100000)

def Interval.slope (i : Interval) : ℚ := -2 * i.mix Band.linear

private def Interval.valid (i : Interval) : Prop :=
  0 ≤ i.weight ∧ i.weight ≤ 1 ∧ i.first.lo ≤ i.lo ∧ i.second.lo ≤ i.lo ∧
  i.mix Band.residual ≤ 0 ∧ quadMax i.intercept i.slope 1 i.lo i.hi ≤ 891419347/1250000000

private instance (i : Interval) : Decidable i.valid := by unfold Interval.valid; infer_instance

set_option maxHeartbeats 3200000 in
private theorem checked_intervals :
    intervals.all (fun i ↦ decide i.valid) = true := by decide +kernel

/-- It suffices to control the shared square and the signed energy term
of two trials on a single interval. -/
theorem profile_cap {t value : ℝ} (ht : 0.8012 ≤ t) (hu : t ≤ 0.887)
    (h : ∀ i ∈ intervals, (i.lo : ℝ) ≤ t →
      0 ≤ (i.weight : ℝ) → (i.weight : ℝ) ≤ 1 →
      i.first.lo ≤ i.lo → i.second.lo ≤ i.lo → i.mix Band.residual ≤ 0 →
      value ≤ (i.intercept : ℝ) + i.slope * t + 1 * t ^ 2) :
    value ≤ 891419347/1250000000 := by
  have cov : chainTo Interval.lo Interval.hi (8012/10000) (887/1000) intervals = true := by
    decide +kernel
  obtain ⟨i, hi, hl, hr⟩ :=
    chainTo_sound Interval.lo Interval.hi _ _ _ cov t
      (by push_cast; linarith only [ht]) (by push_cast; linarith only [hu])
  obtain ⟨h0,h1,ha,hb,hδ,hmax⟩ :=
    of_decide_eq_true (List.all_eq_true.mp checked_intervals i hi)
  have he := h i hi hl (by exact_mod_cast h0) (by exact_mod_cast h1) ha hb hδ
  have hq := quadVal_le_quadMax i.intercept i.slope 1 i.lo i.hi t hl hr
  rw [Rat.cast_one] at hq
  refine he.trans (hq.trans ?_)
  have hrational := (Rat.cast_le (K := ℝ)).mpr hmax
  push_cast at hrational
  exact hrational

end Grothe.LowerAnalytic.HalfTilt
