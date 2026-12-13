import Grothe.LowerAnalytic.HalfTiltApprox
import Grothe.LowerAnalytic.HalfTiltInteger
import Grothe.LowerAnalytic.HalfTiltRice
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Soundness of the rational Rice price enclosure

The finite check verifies exact representability of all three inputs
before evaluating the integer rule. No bound on the magnitude of the
integer sum is required to round the normalizing constant outwards.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real

private theorem factor_bounds :
    81.243300030876 ≤ 144 / √π ∧ 144 / √π ≤ 81.243300030877 := by
  have hp := Real.sqrt_pos.mpr Real.pi_pos
  have hs := Real.sq_sqrt Real.pi_pos.le
  rw [le_div_iff₀ hp, div_le_iff₀ hp]
  constructor
  · apply le_of_sq_le_sq _ (by norm_num)
    rw [mul_pow, hs]
    linarith only [Real.pi_lt_d20]
  · apply le_of_sq_le_sq _ (by positivity)
    rw [mul_pow, hs]
    linarith only [Real.pi_gt_d20]

private lemma decode_price {l b v : ℚ} (h : validPrice l b v) :
    Window ((l:ℝ)-2*b) b v ∧
    (encode (l-2*b) : ℝ) / paramDen = (l:ℝ)-2*b ∧
    (encode b : ℝ) / paramDen = (b:ℝ) ∧ (encode v : ℝ) / paramDen = (v:ℝ) := by
  obtain ⟨hl, hl', hb, hb', hv, hv', he, hf, hg⟩ := h
  have m := (Rat.cast_le (K := ℝ)).mpr hl
  have M := (Rat.cast_le (K := ℝ)).mpr hl'
  have e := congrArg (fun x : ℚ => (x:ℝ)) he
  have f := congrArg (fun x : ℚ => (x:ℝ)) hf
  have g := congrArg (fun x : ℚ => (x:ℝ)) hg
  push_cast at m M e f g
  refine ⟨⟨m, M, ?_, ?_, ?_, ?_⟩, e, f, g⟩
  · exact_mod_cast hb
  · have hh := (Rat.cast_le (K := ℝ)).mpr hb'
    push_cast at hh
    exact hh
  · exact_mod_cast hv
  · have hh := (Rat.cast_le (K := ℝ)).mpr hv'
    push_cast at hh
    exact hh

private lemma estimate_error {l b v : ℚ} (h : validPrice l b v) :
    |sample l b v - 144 / √π * (estimate l b v : ℝ)| ≤ 26/10^13 := by
  obtain ⟨hw, ha, hb, hv⟩ := decode_price h
  have hg := grid_error hw ha hb hv
  have hr := rice_approx (l := (l:ℝ)) hw
  rw [rice_plane (by linarith only [hw.ha]) hw.hb hw.hv] at hr
  have hp : 0 ≤ 144 / √π := by positivity
  have he := mul_le_mul_of_nonneg_left (abs_le.mp hg).1 hp
  have hf := mul_le_mul_of_nonneg_left (abs_le.mp hg).2 hp
  unfold estimate sample
  rw [Rat.cast_div, Rat.cast_natCast, Rat.cast_natCast]
  rw [abs_le]
  constructor <;> linarith only [he, hf, (abs_le.mp hr).1, (abs_le.mp hr).2, factor_bounds.2]

/-- Every sample is trapped between the two executable rational endpoints. -/
theorem price_sound {l b v : ℚ} (h : validPrice l b v) :
    (lowerPrice l b v : ℝ) ≤ sample l b v ∧ sample l b v ≤ (upperPrice l b v : ℝ) := by
  have hp : 0 ≤ (estimate l b v : ℝ) := by
    unfold estimate
    positivity
  have hl := mul_le_mul_of_nonneg_right factor_bounds.1 hp
  have hh := mul_le_mul_of_nonneg_right factor_bounds.2 hp
  obtain ⟨hm, hM⟩ := abs_le.mp (estimate_error h)
  simp only [lowerPrice, upperPrice, enclosure]
  push_cast
  constructor <;> linarith only [hl, hh, hm, hM]

end Grothe.LowerAnalytic.HalfTilt
