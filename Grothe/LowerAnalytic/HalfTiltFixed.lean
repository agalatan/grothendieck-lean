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

def Band.linear (b : Band) : ℚ :=
  if b.lo < 83/100 then 7519/7520 * (8129036/10000000)
  else if b.lo < 21/25 then 7519/7520 * (8305981/10000000)
  else -b.b/2

def Band.cubic (b : Band) : ℚ :=
  if b.lo < 83/100 then 7519/7520 * (1346442/10000000)
  else if b.lo < 21/25 then 7519/7520 * (1395547/10000000)
  else b.linear / (8456/10000) * (1432/10000)

private theorem linear_checked :
    (bands.drop 12).all (fun b => decide (-b.b ≤ 2 * b.linear)) = true := by decide +kernel

/-- Only the maximal distance has to be paid, and only on the boundary. -/
noncomputable def Band.rim (b : Band) (r : ℝ) : ℝ :=
  if r = Real.sqrt b.limit then ((b.stretch : ℝ) - 1) * Real.sqrt b.limit else 0

def ProfileComparison : Prop :=
  ∀ (n : ℕ), 0 < n → ∀ b ∈ bands.drop 12, ∀ G ∈ H21 (n+1),
    ‖(remote n).starProjection G‖ ≤ Real.sqrt b.limit →
    ∃ ξ ∈ H10 (n+1), 2 * (b.cubic : ℝ)^2 / (7519/10000) + ‖ξ‖^2 +
      trialModuli (visible n b.linear b.cubic) (G - ξ) - ‖G‖^2 / (7519/10000) +
      (b.rim ‖(remote n).starProjection G‖)^2 / (7519/10000) ≤ (b.c : ℝ)

theorem aligned_profile (hp : ProfileComparison) {n : ℕ} (hn : 0 < n)
    {h : L2G (n+1)}
    (hP : (H10 (n+1)).starProjection h = (‖(H10 (n+1)).starProjection h‖ : ℂ) • zeta0 n)
    {b : Band} (hb : b ∈ bands.drop 12) : ModulusEstimate b h (remote n) := by
  refine ⟨((b.linear : ℝ) : ℂ) • zeta0 n, ((b.cubic : ℝ) : ℂ) • vL (n+1) 0,
    (H21 _).smul_mem _ (vL_mem_H21 _ _), ?_, ?_⟩
  · rw [inner_smul_left, Complex.conj_ofReal, Complex.re_ofReal_mul, aligned_inner hP,
      ← mul_assoc]
    have hs := Rat.cast_le (K := ℝ) |>.mpr
      (of_decide_eq_true (List.all_eq_true.mp linear_checked b hb))
    push_cast at hs
    exact mul_le_mul_of_nonneg_right hs (norm_nonneg _)
  intro G hG hnorm
  obtain ⟨ξ, hξ, hcost⟩ := hp n hn b hb G hG hnorm
  refine ⟨ξ, hξ, ?_⟩
  intro d hd hd' hedge
  have he : d^2 ≤ (b.rim ‖(remote n).starProjection G‖)^2 := by
    rcases hd.eq_or_lt with hz | hz
    · rw [← hz, zero_pow (by decide : 2 ≠ 0)]
      exact sq_nonneg _
    · simp only [Band.rim, hedge hz, ↓reduceIte]
      exact pow_le_pow_left₀ hd hd' 2
  rw [norm_smul, mul_pow, Complex.norm_real, Real.norm_eq_abs, sq_abs, norm_vL_sq, mul_comm _ (2 : ℝ)]
  exact le_trans (add_le_add le_rfl (div_le_div_of_nonneg_right he
    (by norm_num : (0 : ℝ) ≤ 7519/10000))) hcost

end Grothe.LowerAnalytic.HalfTilt
