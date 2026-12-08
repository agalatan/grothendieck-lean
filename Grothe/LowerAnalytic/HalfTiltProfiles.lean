import Grothe.LowerAnalytic.HalfTiltTrial
import Grothe.LowerAnalytic.HalfTiltGlobal

/-!
# From bounded cubic tests to the nine Gaussian profile bands

The pointwise input concerns the two expected moduli at a bounded trial.
The remote projection of the actual response can exceed that bound.
The proof constructs a clipped trial and pays the distance only at the rim.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

/-- Squared radius in physical coordinates. The first three bands use rows
6 and 7. On the peak ray the slope is exactly minus twice the scaled price. -/
def Band.limit (b : Band) : ℚ :=
  if b.lo < 83/100 then (7519/7520)^2 * (72/1000)
  else if b.lo < 21/25 then (7519/7520)^2 * (64/1000)
  else (b.b / (-2 * (8456/10000)))^2 * (64/1000)

/-- Only the first band needs an enlarged radius before clipping. -/
def Band.stretch (b : Band) : ℚ :=
  if b.lo < 203/250 then 218025590909/200000000000 else 1

private def Band.valid (b : Band) : Prop :=
  0 ≤ b.lo ∧ b.a = 1 ∧ 0 ≤ b.limit ∧ 1 ≤ b.stretch ∧
    (7519/10000 : ℚ)^2 * (314159265358979323847/10^20 / 4 - b.lo^2) ≤
      b.stretch^2 * b.limit

private instance (b : Band) : Decidable b.valid := by unfold Band.valid; infer_instance

private theorem valid_profiles :
    (bands.drop 12).all (fun b ↦ decide b.valid) = true := by decide +kernel

variable {n : ℕ}

noncomputable section

private abbrev coeff : ℝ := 7519/10000

/-- A Gaussian profile estimate at a prescribed remote radius. The inequality
concerns arbitrary cubics in the ball, independently of the original response.
At the boundary it additionally reserves the worst squared clipping error. -/
def ModulusEstimate (b : Band) (h : L2G n) (R : Submodule ℂ (L2G n))
    [R.HasOrthogonalProjection] : Prop :=
  ∃ A B : L2G n, B ∈ H21 n ∧
    -(b.b : ℝ) * ‖(H10 n).starProjection h‖ ≤ 2 * (inner ℂ A h).re ∧
    ∀ G ∈ H21 n, ‖R.starProjection G‖ ≤ Real.sqrt b.limit →
      ∃ ξ ∈ H10 n, ∀ d : ℝ, 0 ≤ d → d ≤ ((b.stretch : ℝ) - 1) * Real.sqrt b.limit →
        (0 < d → ‖R.starProjection G‖ = Real.sqrt b.limit) →
        ‖B‖ ^ 2 / coeff + ‖ξ‖ ^ 2 + trialModuli (A + B) (G - ξ)
          - ‖G‖ ^ 2 / coeff + d ^ 2 / coeff ≤ (b.c : ℝ)

private lemma radius_le {b : Band} (hb : b.valid) {t x : ℝ}
    (hl : (b.lo : ℝ) ≤ t) (hx : x^2 ≤ coeff^2 * (Real.pi/4 - t^2)) :
    x ≤ (b.stretch : ℝ) * Real.sqrt b.limit := by
  obtain ⟨hl₀, _, hu, hr, hc⟩ := hb
  have hl' : (0 : ℝ) ≤ b.lo := by exact_mod_cast hl₀
  have hu' : (0 : ℝ) ≤ b.limit := by exact_mod_cast hu
  have hr' : (1 : ℝ) ≤ b.stretch := by exact_mod_cast hr
  have hc' := (Rat.cast_le (K := ℝ)).mpr hc
  push_cast at hc'
  have hr₀ : (0 : ℝ) ≤ b.stretch := zero_le_one.trans hr'
  apply le_of_sq_le_sq _ (by positivity)
  rw [mul_pow, Real.sq_sqrt hu']
  unfold coeff at hx
  linarith only [hx, pow_le_pow_left₀ hl' hl 2, Real.pi_lt_d20, hc']

/-- The expected-modulus comparison, with the geometric radius estimate,
implies the actual local quadratic bound for any unimodular pair. -/
theorem profile_bound {b : Band} (hb : b ∈ bands.drop 12) {h k : L2G n}
    (hf : h + k ∈ Unimod (stdGaussian (n + n))) (hg : h - k ∈ Unimod (stdGaussian (n + n)))
    (hl : (b.lo : ℝ) ≤ ‖(H10 n).starProjection h‖)
    (R : Submodule ℂ (L2G n)) [R.HasOrthogonalProjection] (hR : R ≤ H21 n)
    (hrad : ‖R.starProjection k‖ ^ 2 + ‖(H10 n).starProjection h‖ ^ 2 ≤ Real.pi / 4)
    (hm : ModulusEstimate b h R) :
    (inner ℂ (h + k) (witness n (7519/10000) 0 (h - k))).re ≤
      (b.c : ℝ) + b.b * ‖(H10 n).starProjection h‖ + b.a * ‖(H10 n).starProjection h‖ ^ 2 := by
  have hv := of_decide_eq_true (List.all_eq_true.mp valid_profiles b hb)
  have he : 0 < coeff := by norm_num [coeff]
  let G₀ := (coeff : ℂ) • (H21 n).starProjection k
  have hG₀ : G₀ ∈ H21 n := (H21 n).smul_mem _ ((H21 n).starProjection_apply_mem _)
  have hp : R.starProjection G₀ = (coeff : ℂ) • R.starProjection k := by
    unfold G₀
    rw [map_smul, ← ContinuousLinearMap.comp_apply, Submodule.starProjection_comp_starProjection_of_le hR]
  have hr : ‖R.starProjection G₀‖ ≤ (b.stretch : ℝ) * Real.sqrt b.limit := by
    apply radius_le hv hl
    rw [hp, norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos he, mul_pow]
    exact mul_le_mul_of_nonneg_left (le_sub_iff_add_le.mpr hrad) (sq_nonneg _)
  obtain ⟨G, hG, _, hnorm, hdist⟩ :=
    exists_clipped_cubic R hR (Real.sqrt_nonneg b.limit) hG₀
  obtain ⟨A, B, hB, hA, hmod⟩ := hm
  obtain ⟨ξ, hξ, hcost⟩ := hmod G hG (hnorm.trans_le (min_le_right _ _))
  have hs : (1 : ℝ) ≤ b.stretch := by exact_mod_cast hv.2.2.2.1
  have hd : ‖G - G₀‖ ≤ ((b.stretch : ℝ) - 1) * Real.sqrt b.limit := by
    rw [hdist]
    exact max_le (by linarith only [hr]) (mul_nonneg (sub_nonneg.mpr hs) (Real.sqrt_nonneg _))
  have hedge : 0 < ‖G - G₀‖ → ‖R.starProjection G‖ = Real.sqrt b.limit := by
    rw [hdist, hnorm]
    intro hpos
    exact min_eq_right (sub_pos.mp ((lt_max_iff.mp hpos).resolve_right (lt_irrefl _))).le
  have hc := hcost _ (norm_nonneg _) hd hedge
  have ht := trial_bound he hf hg A hB hG hξ
  rw [hv.2.1, Rat.cast_one, one_mul]
  unfold G₀ at hc
  change (inner ℂ (h + k) (witness n coeff 0 (h - k))).re ≤ _
  linarith only [hc, ht, hA]

end

end Grothe.LowerAnalytic.HalfTilt
