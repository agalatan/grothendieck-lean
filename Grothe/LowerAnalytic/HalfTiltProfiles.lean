import Grothe.LowerAnalytic.HalfTiltBlend
import Grothe.LowerAnalytic.HalfTiltTrial
import Grothe.LowerAnalytic.HalfTiltGlobal

/-!
# The Gaussian profile bands

The bound on the remote projection places the actual trial inside each
profile ball. Before dilation, row 6 uses the same squared radius 0.098 as the grid. The
distance from the optimal remote test therefore vanishes throughout these bands.
At the crossing, a convex combination retains the common visible cubic pairing.

Agent-ID: codex-4db8, #1245 and #1373. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

def Band.baseLinear (b : Band) : ℚ :=
  if b.lo < 83/100 then 8129036/10000000
  else if b.lo < 21/25 then 8305981/10000000 else 8456/10000

def Band.baseCubic (b : Band) : ℚ :=
  if b.lo < 83/100 then 1346442/10000000
  else if b.lo < 21/25 then 1395547/10000000 else 1432/10000

/-- Upper bound on the remote energy before dilation. -/
def Band.energy (b : Band) : ℚ := if b.lo < 83/100 then 98/1000 else 64/1000

/-- Recover the dilation from the coefficient of t, including on rows 6 and 7. -/
def Band.scale (b : Band) : ℚ := b.b / (-2 * b.baseLinear)

/-- Squared radius after dilation of the profile. -/
def Band.limit (b : Band) : ℚ := b.scale^2 * b.energy

private def Band.valid (b : Band) : Prop :=
  0 ≤ b.lo ∧ b.a = 1 ∧ 0 ≤ b.limit ∧
    (7557/10000 : ℚ)^2 * (314159265358979323847/10^20 / 4 - b.lo^2) ≤ b.limit

private instance (b : Band) : Decidable b.valid := by unfold Band.valid; infer_instance

private theorem valid_profiles :
    bands.all (fun b ↦ decide b.valid) = true := by decide +kernel

def Band.linear (b : Band) : ℚ := -b.b/2

def Band.cubic (b : Band) : ℚ := b.scale * b.baseCubic

noncomputable abbrev profileCoeff : ℝ := 7557/10000

lemma profile_radius {b : Band} (hb : b ∈ bands) {t x : ℝ}
    (hl : (b.lo : ℝ) ≤ t) (hx : x^2 ≤ profileCoeff^2 * (Real.pi/4 - t^2)) :
    x ≤ Real.sqrt b.limit := by
  obtain ⟨hl₀, _, hu, hc⟩ := of_decide_eq_true (List.all_eq_true.mp valid_profiles b hb)
  have hl' : (0 : ℝ) ≤ b.lo := by exact_mod_cast hl₀
  have hu' : (0 : ℝ) ≤ b.limit := by exact_mod_cast hu
  have hc' := (Rat.cast_le (K := ℝ)).mpr hc
  push_cast at hc'
  apply le_of_sq_le_sq _ (by positivity)
  rw [Real.sq_sqrt hu']
  unfold profileCoeff at hx
  linarith only [hx, pow_le_pow_left₀ hl' hl 2, Real.pi_lt_d20, hc']

/-- A profile leaves the pairing z and cubic energy q untouched. -/
def RawProfile (b : Band) (t q z value : ℝ) : Prop :=
  value ≤ t^2 + (b.b : ℝ)*t + b.c -
    2*b.cubic*z - profileCoeff*q - 2*(b.cubic : ℝ)^2/profileCoeff

private theorem close_mix {t q z value : ℝ}
    (ht : 0.84352 ≤ t) (hu : t ≤ 0.84456) (hz : z^2 ≤ 2*q)
    (h₁ : RawProfile beforePeak t q z value) (h₂ : RawProfile firstPeak t q z value) :
    value ≤ 28525441/40000000 := by
  have hs := blend_square (by norm_num [profileCoeff] : 0 < profileCoeff) hz
    ((69*(beforePeak.cubic : ℝ)+331*firstPeak.cubic)/400)
  have he := mul_nonpos_of_nonneg_of_nonpos (sub_nonneg.mpr ht) (sub_nonpos.mpr hu)
  norm_num [RawProfile, Band.cubic, Band.scale, Band.baseLinear, Band.baseCubic, beforePeak,
    firstPeak, profileCoeff] at h₁ h₂ hs
  linarith only [h₁,h₂,hs,he,ht,hu]

/-- Price each band at its certified amplitude. On [.84352,.84456] the two
admissible profiles are mixed with weights 69/400 and 331/400 before paying for z. -/
theorem profile_bound {t q z value : ℝ} (ht : 0.799 ≤ t) (hu : t ≤ 0.887)
    (hz : z^2 ≤ 2*q)
    (h : ∀ b ∈ bands, (b.lo : ℝ) ≤ t → RawProfile b t q z value) :
    value ≤ 28525441/40000000 := by
  apply profile_cap ht hu
  · intro hl hr
    exact close_mix hl hr hz
      (h beforePeak (by simp [bands]) (by norm_num [beforePeak]; linarith only [hl]))
      (h firstPeak (by simp [bands]) (by norm_num [firstPeak] at hl ⊢; exact hl))
  intro b hb hl _
  have hv := of_decide_eq_true (List.all_eq_true.mp valid_profiles b hb)
  have hs := blend_square (by norm_num [profileCoeff] : 0 < profileCoeff) hz b.cubic
  have hm := h b hb hl
  rw [hv.2.1, Rat.cast_one, one_mul]
  unfold RawProfile at hm
  linarith only [hm, hs]

end Grothe.LowerAnalytic.HalfTilt
