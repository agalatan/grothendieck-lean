import Grothe.LowerAnalytic.Witness
import Grothe.Lower.Basic
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Exact quadratic bounds for the cubic witness with coefficient 756372/1000000

Thirteen intervals cover [0.8012, 0.887]. The second and third combine
two dilations with the same nonremote energy. Its weighted coefficient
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
  else if b.row = 7 then 8305981/10000000 else 8442/10000

def Band.baseCubic (b : Band) : ℚ :=
  if b.row = 6 then 1346442/10000000
  else if b.row = 7 then 1395547/10000000 else 1428161/10000000

def Band.price (b : Band) : ℚ := if b.row = 8 then 2500/1891 - 0.00059 else 1000/752

def Band.linear (b : Band) : ℚ := b.scale * b.baseLinear

def Band.cubic (b : Band) : ℚ := b.scale * b.baseCubic

def Band.cost (b : Band) : ℚ := b.scale * b.peakPrice

/-- Coefficient of the squared norm off the remote subspace, after dilation. -/
def Band.residual (b : Band) : ℚ :=
  (b.price + 315/1000 * max (b.scale - 1) 0) / b.scale - 1000000/756372

/-- Both trials apply on the same closed interval and see the same cubic. -/
structure Interval where
  lo : ℚ
  hi : ℚ
  weight : ℚ
  first : Band
  second : Band

private def single (lo hi : ℚ) (b : Band) : Interval := ⟨lo, hi, 1, b, b⟩

def intervals : List Interval := [
    single 0.8012 0.83707012 ⟨6, 1.007632274, 0.05191174, 0.0000023, 1.3249662858724⟩,
    ⟨0.83707012, 0.84303418, 0.605493544,
      ⟨7, 1.01054913, 0.04183493, 0.0000023, 1.3508092559231⟩,
      ⟨8, 0.996599864, 0.04298668, 0.0000023, 1.3720655000434⟩⟩,
    ⟨0.84303418, 0.84419875, 0.105586187,
      ⟨7, 1.013475727, 0.04017295, 0.0000023, 1.3506506080503⟩,
      ⟨8, 0.999444789, 0.04130742, 0.0000023, 1.3719069799746⟩⟩,
    single 0.84419875 0.84442048 ⟨8, 1.000129783, 0.04090626, 0.0000023, 1.3718697524382⟩,
    single 0.84442048 0.84446346 ⟨8, 1.000286583, 0.0408146, 0.0000023, 1.3718612818518⟩,
    single 0.84446346 0.84447248 ⟨8, 1.000317383, 0.0407966, 0.0000023, 1.3718596202189⟩,
    single 0.84447248 0.84447755 ⟨8, 1.000325783, 0.0407917, 0.0000023, 1.3718591671735⟩,
    single 0.84447755 0.84449548 ⟨8, 1.000339383, 0.04078375, 0.0000023, 1.3718584337869⟩,
    single 0.84449548 0.84458697 ⟨8, 1.000404183, 0.0407459, 0.0000023, 1.3718549413775⟩,
    single 0.84458697 0.84506137 ⟨8, 1.000739383, 0.04055028, 0.0000023, 1.3718369274478⟩,
    single 0.84506137 0.84752274 ⟨8, 1.00248, 0.03953916, 0.0000023, 1.3717447751925⟩,
    single 0.84752274 0.85732495 ⟨8, 1.01156, 0.03439047, 0.0000023, 1.3713012341808⟩,
    single 0.85732495 0.887 ⟨8, 1.03696, 0.02106111, 0.0000023, 1.3703744748023⟩]

/-- Extra trials for the identity perturbation. Each uses the peak profile. -/
def shoulderMix : Band := ⟨8, 0.99966, 0.04118124, 0.0000023, 1.371895244702⟩
def phaseLeft : Band := ⟨8, 1.00008, 0.04093537, 0.0000023, 1.3718724457701⟩
def phaseMid : Band := ⟨8, 1.000225, 0.0408506, 0.0000023, 1.3718646063981⟩
def phaseRight : Band := ⟨8, 1.00053, 0.04067244, 0.0000023, 1.3718481697025⟩
def upperEdge : Band := ⟨8, 1.0014, 0.0401656, 0.0000023, 1.3718016788117⟩

def phaseBands : List Band := [shoulderMix, phaseLeft, phaseMid, phaseRight, upperEdge]

def bands : List Band := phaseBands ++ intervals.flatMap fun i => [i.first, i.second]

theorem Interval.mem_bands {i : Interval} (hi : i ∈ intervals) :
    i.first ∈ bands ∧ i.second ∈ bands :=
  ⟨List.mem_append_right _ (List.mem_flatMap.mpr ⟨i, hi, by simp⟩),
   List.mem_append_right _ (List.mem_flatMap.mpr ⟨i, hi, by simp⟩)⟩

def Interval.mix (i : Interval) (f : Band → ℚ) : ℚ :=
  i.weight * f i.first + (1-i.weight) * f i.second

def Interval.intercept (i : Interval) : ℚ :=
  i.mix Band.cost + 2 * (i.mix Band.cubic)^2 / (756372/1000000)

def Interval.slope (i : Interval) : ℚ := -2 * i.mix Band.linear

private def Interval.valid (i : Interval) : Prop :=
  0 ≤ i.weight ∧ i.weight ≤ 1 ∧ i.first.lo ≤ i.lo ∧ i.second.lo ≤ i.lo ∧
  i.mix Band.residual ≤ 0 ∧ quadMax i.intercept i.slope 1 i.lo i.hi ≤ 17828386647/25000000000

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
    value ≤ 17828386647/25000000000 := by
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
