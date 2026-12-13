import Grothe.LowerAnalytic.HalfTiltAligned
import Grothe.LowerAnalytic.HalfTiltProfiles

/-!
# The three fixed visible polynomials for the upper profile bands

The direction, radius and intercept depend only on a row of the table.
The comparison does not quantify over a unimodular pair.

Agent-ID: codex-4db8, #1245 and #1373. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower MeasureTheory ProbabilityTheory

def ProfileComparison : Prop :=
  ∀ (n : ℕ), 0 < n → ∀ b ∈ bands, ∀ G ∈ H21 (n+1),
    ‖(remote n).starProjection G‖ ≤ Real.sqrt b.limit →
    ∃ ξ ∈ H10 (n+1), ‖ξ‖^2 +
      trialModuli (visible n b.linear b.cubic) (G - ξ) - ‖G‖^2 / (756372/1000000) ≤
          (b.cost : ℝ) + b.residual * (‖G‖^2 - ‖(remote n).starProjection G‖^2)

/-- All profiles use the same physical trial, so its nonremote energy is shared. -/
noncomputable def shellEnergy {n : ℕ} (k : L2G (n+1)) : ℝ :=
  let G := (profileCoeff : ℂ) • (H21 (n+1)).starProjection k
  ‖G‖^2 - ‖(remote n).starProjection G‖^2

theorem shellEnergy_nonneg {n : ℕ} (k : L2G (n+1)) : 0 ≤ shellEnergy k :=
  sub_nonneg.mpr (pow_le_pow_left₀ (norm_nonneg _)
    (Submodule.norm_starProjection_apply_le (remote n) _) 2)

/-- Retain the visible cubic pairing and the exact nonremote energy. -/
theorem aligned_profile (hp : ProfileComparison) {n : ℕ} (hn : 0 < n)
    {f g : L2G (n+1)} (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    (hrad : ‖(remote n).starProjection (kOf (n+1) f g)‖^2 + tOf (n+1) f g ^ 2 ≤ Real.pi / 4)
    (b : Band) (hb : b ∈ bands) (hl : (b.lo : ℝ) ≤ tOf (n+1) f g) :
    RawProfile b (tOf (n+1) f g) (‖QhOf (n+1) f g‖^2)
      (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re
      (shellEnergy (kOf (n+1) f g)) (VOf (n+1) (756372/1000000) 0 f g) := by
  let e : ℝ := 756372/1000000
  have he : 0 < e := by norm_num [e]
  let k := kOf (n+1) f g
  let G := (e : ℂ) • (H21 (n+1)).starProjection k
  have hG : G ∈ H21 (n+1) := (H21 _).smul_mem _ ((H21 _).starProjection_apply_mem _)
  have hr : ‖(remote n).starProjection G‖ ≤ Real.sqrt b.limit := by
    apply profile_radius hb hl
    unfold G
    rw [map_smul, ← ContinuousLinearMap.comp_apply,
      Submodule.starProjection_comp_starProjection_of_le (remote_le n), norm_smul,
      Complex.norm_real, Real.norm_eq_abs, abs_of_pos he, mul_pow]
    exact mul_le_mul_of_nonneg_left (le_sub_iff_add_le.mpr hrad) (sq_nonneg e)
  obtain ⟨ξ, hξ, hcost⟩ := hp n hn b hb G hG hr
  have hm := raw_trial he (h := hOf (n+1) f g) (k := k)
    (by unfold k; rwa [hOf_add_kOf]) (by unfold k; rwa [hOf_sub_kOf])
    (visible n b.linear b.cubic) hG hξ
  have hl' : (inner ℂ (visible n b.linear b.cubic) (hOf (n+1) f g)).re =
      (b.linear : ℝ)*tOf (n+1) f g +
      b.cubic*(inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re := by
    rw [visible, inner_add_left, inner_smul_left, inner_smul_left, Complex.conj_ofReal,
      Complex.conj_ofReal, Complex.add_re, Complex.re_ofReal_mul, Complex.re_ofReal_mul,
      aligned_inner hP]
    rfl
  rw [hl'] at hm
  change _ ≤ _ + ‖G - G‖ ^ 2 / e at hm
  rw [sub_self, norm_zero, zero_pow (by decide : 2 ≠ 0), zero_div, add_zero] at hm
  rw [VOf_zero]
  unfold RawProfile shellEnergy profileCoeff QkOf PkOf
  dsimp only [G, k, e] at hm hcost ⊢
  linarith only [hm, hcost]

end Grothe.LowerAnalytic.HalfTilt
