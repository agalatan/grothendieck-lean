import Grothe.LowerAnalytic.HalfTiltTrial
import Grothe.LowerAnalytic.HalfTiltGlobal

/-!
# The eleven Gaussian profile bands

The bound on the remote projection places the actual trial inside each
profile ball. Before dilation, row 6 uses the same squared radius 0.098 as the grid. The
positive cubic square therefore costs zero throughout these bands.

Agent-ID: codex-4db8, #1245. Retuned by codex-c71e, #1309 and codex-6832, #1367.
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
    (3019/4000 : ℚ)^2 * (314159265358979323847/10^20 / 4 - b.lo^2) ≤ b.limit

private instance (b : Band) : Decidable b.valid := by unfold Band.valid; infer_instance

private theorem valid_profiles :
    bands.all (fun b ↦ decide b.valid) = true := by decide +kernel

variable {n : ℕ}

noncomputable section

private abbrev coeff : ℝ := 3019/4000

/-- A Gaussian profile estimate at a prescribed remote radius. The inequality
concerns arbitrary cubics in the ball, independently of the original response.
-/
def ModulusEstimate (b : Band) (h : L2G n) (R : Submodule ℂ (L2G n))
    [R.HasOrthogonalProjection] : Prop :=
  ∃ A B : L2G n, B ∈ H21 n ∧
    -(b.b : ℝ) * ‖(H10 n).starProjection h‖ ≤ 2 * (inner ℂ A h).re ∧
    ∀ G ∈ H21 n, ‖R.starProjection G‖ ≤ Real.sqrt b.limit →
      ∃ ξ ∈ H10 n, ‖B‖ ^ 2 / coeff + ‖ξ‖ ^ 2 + trialModuli (A + B) (G - ξ)
        - ‖G‖ ^ 2 / coeff ≤ (b.c : ℝ)

private lemma radius_le {b : Band} (hb : b.valid) {t x : ℝ}
    (hl : (b.lo : ℝ) ≤ t) (hx : x^2 ≤ coeff^2 * (Real.pi/4 - t^2)) :
    x ≤ Real.sqrt b.limit := by
  obtain ⟨hl₀, _, hu, hc⟩ := hb
  have hl' : (0 : ℝ) ≤ b.lo := by exact_mod_cast hl₀
  have hu' : (0 : ℝ) ≤ b.limit := by exact_mod_cast hu
  have hc' := (Rat.cast_le (K := ℝ)).mpr hc
  push_cast at hc'
  apply le_of_sq_le_sq _ (by positivity)
  rw [Real.sq_sqrt hu']
  unfold coeff at hx
  linarith only [hx, pow_le_pow_left₀ hl' hl 2, Real.pi_lt_d20, hc']

/-- The expected-modulus comparison, with the geometric radius estimate,
implies the actual local quadratic bound for any unimodular pair. -/
theorem profile_bound {b : Band} (hb : b ∈ bands) {h k : L2G n}
    (hf : h + k ∈ Unimod (stdGaussian (n + n))) (hg : h - k ∈ Unimod (stdGaussian (n + n)))
    (hl : (b.lo : ℝ) ≤ ‖(H10 n).starProjection h‖)
    (R : Submodule ℂ (L2G n)) [R.HasOrthogonalProjection] (hR : R ≤ H21 n)
    (hrad : ‖R.starProjection k‖ ^ 2 + ‖(H10 n).starProjection h‖ ^ 2 ≤ Real.pi / 4)
    (hm : ModulusEstimate b h R) :
    (inner ℂ (h + k) (witness n (3019/4000) 0 (h - k))).re ≤
      (b.c : ℝ) + b.b * ‖(H10 n).starProjection h‖ + b.a * ‖(H10 n).starProjection h‖ ^ 2 := by
  have hv := of_decide_eq_true (List.all_eq_true.mp valid_profiles b hb)
  have he : 0 < coeff := by norm_num [coeff]
  let G₀ := (coeff : ℂ) • (H21 n).starProjection k
  have hG₀ : G₀ ∈ H21 n := (H21 n).smul_mem _ ((H21 n).starProjection_apply_mem _)
  have hp : R.starProjection G₀ = (coeff : ℂ) • R.starProjection k := by
    unfold G₀
    rw [map_smul, ← ContinuousLinearMap.comp_apply, Submodule.starProjection_comp_starProjection_of_le hR]
  have hr : ‖R.starProjection G₀‖ ≤ Real.sqrt b.limit := by
    apply radius_le hv hl
    rw [hp, norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos he, mul_pow]
    exact mul_le_mul_of_nonneg_left (le_sub_iff_add_le.mpr hrad) (sq_nonneg _)
  obtain ⟨A, B, hB, hA, hmod⟩ := hm
  obtain ⟨ξ, hξ, hc⟩ := hmod G₀ hG₀ hr
  have ht := trial_bound he hf hg A hB hG₀ hξ
  rw [hv.2.1, Rat.cast_one, one_mul]
  unfold G₀ at hc ht
  rw [sub_self, norm_zero, zero_pow (by decide : 2 ≠ 0), zero_div, add_zero] at ht
  change (inner ℂ (h + k) (witness n coeff 0 (h - k))).re ≤ _
  linarith only [hc, ht, hA]

end

end Grothe.LowerAnalytic.HalfTilt
