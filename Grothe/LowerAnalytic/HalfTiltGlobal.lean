import Grothe.LowerAnalytic.Witness
import Grothe.Lower.Basic
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# A conditional global bound for the cubic witness with coefficient 7519/10000

The hypotheses give the amplitude range and local estimates after phase rotation.
The kernel checks their maxima and coverage. The analytic proofs, including
the use of the archived rows and the six-sector inequality, are in GLOBAL.txt
in research/conjecture-K/sources/half-tilt-codex-4db8.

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
The two global replays check each coefficient against the underlying estimates. -/
def bands : List Band := [
    ⟨0, 31/100, 5905408791/10000000000, 0, 1⟩,
    ⟨31/100, 9/25, 8229438433/10000000000, -333426881/500000000, 1⟩,
    ⟨9/25, 2/5, 8652390943/10000000000, -7852280693/10000000000, 1⟩,
    ⟨2/5, 27/50, 2342684991/2500000000, -966391827/1000000000, 1⟩,
    ⟨27/50, 127/200, 514069453/500000000, -2823923301/2500000000, 9931/10000⟩,
    ⟨127/200, 18/25, 361472329/312500000, -6659083439/5000000000, 9931/10000⟩,
    ⟨18/25, 759/1000, 6178681539/5000000000, -1801778841/1250000000, 396604423/400000000⟩,
    ⟨759/1000, 779/1000, 100807143/78125000, -1891778841/1250000000, 9915840239/10000000000⟩,
    ⟨779/1000, 391/500, 13071111557/10000000000, -15350135837/10000000000, 4958106891/5000000000⟩,
    ⟨391/500, 393/500, 206215151/156250000, -3878016167/2500000000, 9916269741/10000000000⟩,
    ⟨393/500, 159/200, 13324956647/10000000000, -15673993499/10000000000, 9916344319/10000000000⟩,
    ⟨159/200, 7963/10000, 1665603123/1250000000, -15673993499/10000000000, 4958255979/5000000000⟩,
    ⟨7963/10000, 203/250, 13735242841/10000000000, -8127955011/5000000000, 1⟩,
    ⟨203/250, 83/100, 13731275439/10000000000, -8127955011/5000000000, 1⟩,
    ⟨83/100, 21/25, 14026920419/10000000000, -8304876481/5000000000, 1⟩,
    ⟨21/25, 847/1000, 1421036883/1000000000, -210343/125000, 1⟩,
    ⟨847/1000, 4247/5000, 14324982179/10000000000, -1060171/625000, 1⟩,
    ⟨4247/5000, 1701/2000, 717685679/500000000, -212457/125000, 1⟩,
    ⟨1701/2000, 2131/2500, 449452581/312500000, -1064399/625000, 1⟩,
    ⟨2131/2500, 1717/2000, 3613632439/2500000000, -267421/156250, 1⟩,
    ⟨1717/2000, 887/1000, 3689800389/2500000000, -1091881/625000, 1⟩]

/-- Every local estimate applies throughout its closed interval. -/
def LocalBounds (t value : ℝ) (rows : List Band) : Prop :=
  ∀ r ∈ rows, (r.lo : ℝ) ≤ t → t ≤ r.hi →
    value ≤ (r.c : ℝ) + r.b * t + r.a * t ^ 2

private theorem coverage : chainTo Band.lo Band.hi 0 (887/1000) bands = true := by
  decide +kernel

set_option maxHeartbeats 1600000 in
private theorem maxima : bands.all (fun r ↦
    decide (quadMax r.c r.b r.a r.lo r.hi ≤ 713165/1000000)) = true := by
  decide +kernel

/-- Combine the local comparisons on the full physical amplitude range. -/
theorem global_bound {t value : ℝ} (ht : 0 ≤ t) (hu : t ≤ Real.sqrt Real.pi / 2)
    (h : LocalBounds t value bands) : value ≤ 713165/1000000 := by
  have hp : Real.sqrt Real.pi < 1.774 := by
    rw [Real.sqrt_lt' (by norm_num)]
    linarith [Real.pi_lt_d4]
  have htop : t ≤ ((887/1000 : ℚ) : ℝ) := by
    push_cast
    linarith
  obtain ⟨r, hr, hl, hh⟩ :=
    chainTo_sound Band.lo Band.hi bands 0 _ coverage t (by simpa using ht) htop
  have hv := of_decide_eq_true (List.all_eq_true.mp maxima r hr)
  refine (h r hr hl hh).trans ((quadVal_le_quadMax r.c r.b r.a r.lo r.hi t hl hh).trans ?_)
  have hcast : ((quadMax r.c r.b r.a r.lo r.hi : ℚ) : ℝ) ≤
      ((713165/1000000 : ℚ) : ℝ) := Rat.cast_le.mpr hv
  push_cast at hcast
  exact hcast

/-- Rotate the second function to make the pairing real and nonnegative.
The local estimates use the first-chaos amplitude of the rotated half-sum. -/
def GaussianBands : Prop :=
  ∀ (n : ℕ), 2 ≤ n → ∀ f g : L2G n,
    f ∈ Unimod (stdGaussian (n + n)) → g ∈ Unimod (stdGaussian (n + n)) →
    let w := inner ℂ f (witness n (7519/10000) 0 g)
    ∃ θ : ℂ, ‖θ‖ = 1 ∧ θ * w = (‖w‖ : ℂ) ∧
      let t := ‖(H10 n).starProjection ((2 : ℂ)⁻¹ • (f + θ • g))‖
      t ≤ Real.sqrt Real.pi / 2 ∧ LocalBounds t ‖w‖ bands

/-- Transfer the conditional scalar comparison to every complex Grothendieck bound. -/
theorem lower_of_gaussianBands (hb : GaussianBands) {K : ℝ} (hK : IsGrothendieckBound K) :
    1.4022 < K := by
  have hcap (n : ℕ) (hn : 2 ≤ n) : WitnessCap n (7519/10000) 0 (713165/1000000) := by
    intro f hf g hg
    obtain ⟨θ, _, _, hu, h⟩ := hb n hn f g hf hg
    exact global_bound (norm_nonneg _) hu h
  have hT := transferInputs_of_witnessCap (by norm_num) (by norm_num) 2 hcap
  exact lt_of_lt_of_le (by norm_num) (transfer_lower hT hK)

end Grothe.LowerAnalytic.HalfTilt
