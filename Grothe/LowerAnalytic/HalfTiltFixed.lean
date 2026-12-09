import Grothe.LowerAnalytic.HalfTiltAligned
import Grothe.LowerAnalytic.HalfTiltProfiles

/-!
# The three fixed visible polynomials for the upper profile bands

The direction, radius and intercept depend only on a row of the table.
The comparison does not quantify over a unimodular pair.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

def Band.linear (b : Band) : ℚ := -b.b/2

def Band.cubic (b : Band) : ℚ :=
  if b.lo < 83/100 then 1346442/10000000
  else if b.lo < 21/25 then 1395547/10000000
  else b.linear / (8456/10000) * (1432/10000)

def ProfileComparison : Prop :=
  ∀ (n : ℕ), 0 < n → ∀ b ∈ bands, ∀ G ∈ H21 (n+1),
    ‖(remote n).starProjection G‖ ≤ Real.sqrt b.limit →
    ∃ ξ ∈ H10 (n+1), 2 * (b.cubic : ℝ)^2 / (94/125) + ‖ξ‖^2 +
      trialModuli (visible n b.linear b.cubic) (G - ξ) - ‖G‖^2 / (94/125) ≤ (b.c : ℝ)

theorem aligned_profile (hp : ProfileComparison) {n : ℕ} (hn : 0 < n)
    {h : L2G (n+1)}
    (hP : (H10 (n+1)).starProjection h = (‖(H10 (n+1)).starProjection h‖ : ℂ) • zeta0 n)
    {b : Band} (hb : b ∈ bands) : ModulusEstimate b h (remote n) := by
  refine ⟨((b.linear : ℝ) : ℂ) • zeta0 n, ((b.cubic : ℝ) : ℂ) • vL (n+1) 0,
    (H21 _).smul_mem _ (vL_mem_H21 _ _), ?_, ?_⟩
  · rw [inner_smul_left, Complex.conj_ofReal, Complex.re_ofReal_mul, aligned_inner hP,
      ← mul_assoc]
    simp only [Band.linear, Rat.cast_div, Rat.cast_neg, Rat.cast_ofNat]
    exact le_of_eq (by ring)
  intro G hG hnorm
  obtain ⟨ξ, hξ, hcost⟩ := hp n hn b hb G hG hnorm
  refine ⟨ξ, hξ, ?_⟩
  rw [norm_smul, mul_pow, Complex.norm_real, Real.norm_eq_abs, sq_abs, norm_vL_sq, mul_comm _ (2 : ℝ)]
  exact hcost

end Grothe.LowerAnalytic.HalfTilt
