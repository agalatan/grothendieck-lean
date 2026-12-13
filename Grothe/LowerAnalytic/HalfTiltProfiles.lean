import Grothe.LowerAnalytic.HalfTiltBlend
import Grothe.LowerAnalytic.HalfTiltTrial
import Grothe.LowerAnalytic.HalfTiltGlobal

/-!
# The Gaussian profile bands

The bound on the remote projection places the actual trial inside each
profile ball. Before dilation, row 6 uses the same squared radius 0.098 as the grid. The
distance from the optimal remote test therefore vanishes throughout these bands.
A convex combination retains both the visible cubic pairing and the nonremote energy.

Agent-ID: codex-4db8, #1245 and #1373. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

/-- Upper bound on the remote energy before dilation. -/
def Band.energy (b : Band) : ℚ := if b.lo < 83/100 then 98/1000 else 64/1000

/-- Squared radius after dilation of the profile. -/
def Band.limit (b : Band) : ℚ := b.scale^2 * b.energy

private def Band.valid (b : Band) : Prop :=
  0 ≤ b.lo ∧ b.row ∈ [6, 7, 8] ∧ 0 ≤ b.limit ∧
    (756372/1000000 : ℚ)^2 * (314159265358979323847/10^20 / 4 - b.lo^2) ≤ b.limit

private instance (b : Band) : Decidable b.valid := by unfold Band.valid; infer_instance

private theorem valid_profiles :
    bands.all (fun b ↦ decide b.valid) = true := by decide +kernel

noncomputable abbrev profileCoeff : ℝ := 756372/1000000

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

/-- The nonremote energy and the visible pairing are common to all these estimates. -/
def RawProfile (b : Band) (t q z shell value : ℝ) : Prop :=
  value ≤ t^2 - 2*(b.linear : ℝ)*t + b.cost -
    2*b.cubic*z - profileCoeff*q + b.residual*shell

/-- Cancel the signed cost off the remote subspace before completing the shared square. -/
theorem profile_bound {t q z shell value : ℝ} (ht : 0.8012 ≤ t) (hu : t ≤ 0.887)
    (hz : z^2 ≤ 2*q) (hs : 0 ≤ shell)
    (h : ∀ b ∈ bands, (b.lo : ℝ) ≤ t → RawProfile b t q z shell value) :
    value ≤ 17828386647/25000000000 := by
  apply profile_cap ht hu
  intro i hi hl h0 h1 ha hb hδ
  have hfirst := h i.first (List.mem_flatMap.mpr ⟨i,hi,by simp⟩)
    (le_trans (Rat.cast_le.mpr ha) hl)
  have hsecond := h i.second (List.mem_flatMap.mpr ⟨i,hi,by simp⟩)
    (le_trans (Rat.cast_le.mpr hb) hl)
  have hmix : value ≤ t^2 - 2*(i.mix Band.linear : ℝ)*t + i.mix Band.cost -
      2*i.mix Band.cubic*z - profileCoeff*q + i.mix Band.residual*shell := by
    unfold RawProfile at hfirst hsecond
    simp only [Interval.mix, Rat.cast_add, Rat.cast_mul, Rat.cast_sub, Rat.cast_one]
    linarith only [mul_le_mul_of_nonneg_left hfirst h0,
      mul_le_mul_of_nonneg_left hsecond (sub_nonneg.mpr h1)]
  have he : (i.mix Band.residual : ℝ) ≤ 0 := by exact_mod_cast hδ
  have hsq := blend_square (by norm_num [profileCoeff] : 0 < profileCoeff)
    hz (i.mix Band.cubic)
  unfold Interval.intercept Interval.slope
  push_cast
  unfold profileCoeff at hmix hsq
  linarith only [hmix, hsq, mul_nonpos_of_nonpos_of_nonneg he hs]

end Grothe.LowerAnalytic.HalfTilt
