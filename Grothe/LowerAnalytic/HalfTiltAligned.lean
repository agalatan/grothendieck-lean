import Grothe.Lower.HalfTiltGrid
import Grothe.LowerAnalytic.HalfTiltFourth
import Grothe.LowerAnalytic.HalfTiltRemote
import Grothe.LowerAnalytic.HalfTiltReprice
import Grothe.LowerAnalytic.HalfTiltTrial

/-!
# Fixed-radius modulus tests for the middle-amplitude grid

All tests use the same visible profile. Their radii and prices are independent
of the unimodular pair. The distance to the specified sphere accounts for
the linear and quadratic terms in the actual remote norm.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower

noncomputable section

variable {n : ℕ}

def visible (n : ℕ) (l b : ℝ) : L2G (n+1) :=
  (l : ℂ) • zeta0 n + (b : ℂ) • vL (n+1) 0

def factor : ℝ := 7519/7520

/-- Only fixed-radius tests on cubics, with no reference to the witness or its inputs. -/
def SphereComparison : Prop :=
  ∀ (n : ℕ), 0 < n → ∀ j ∈ gridTrials, ∀ G ∈ H21 (n+1),
    ‖(remote n).starProjection G‖ = factor * (j.w : ℝ) →
    ∃ ξ ∈ H10 (n+1), ‖ξ‖^2 +
      trialModuli (visible n (factor * 0.8129036) (factor * 0.1346442)) (G - ξ) -
      ‖G‖^2 / 0.7519 ≤ factor * ((j.B : ℝ) - (j.w : ℝ)^2 / 0.752)

theorem aligned_inner {h : L2G (n+1)}
    (hP : (H10 (n+1)).starProjection h = (‖(H10 (n+1)).starProjection h‖ : ℂ) • zeta0 n) :
    (inner ℂ (zeta0 n) h).re = ‖(H10 (n+1)).starProjection h‖ := by
  have heq : inner ℂ (zeta0 n) ((H10 (n+1)).starProjection h) = inner ℂ (zeta0 n) h := by
    rw [← Submodule.inner_starProjection_left_eq_right,
      Submodule.starProjection_eq_self_iff.2 zeta0_mem]
  conv_lhs => rw [← heq, hP, inner_smul_right, Complex.re_ofReal_mul, re_inner_self, norm_zeta0]
  ring

set_option maxHeartbeats 1000000 in
theorem grid_trials (hs : SphereComparison) (hn : 0 < n) (f g : L2G (n+1))
    (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1)))) (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n) :
    GridTrials (tOf (n+1) f g) (‖PkOf (n+1) f g‖ ^ 2) (‖QkOf (n+1) f g‖ ^ 2)
      (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re
      ‖(remote n).starProjection (kOf (n+1) f g)‖ := by
  intro j hj
  let e : ℝ := 0.7519
  have he : 0 < e := by norm_num [e]
  let k := kOf (n+1) f g
  let G₀ := (e : ℂ) • (H21 (n+1)).starProjection k
  have hG₀ : G₀ ∈ H21 (n+1) := (H21 _).smul_mem _ ((H21 _).starProjection_apply_mem _)
  have hr := mul_nonneg (show 0 ≤ factor by norm_num [factor]) (gridTrial_range hj).1.le
  obtain ⟨G, hG, hnorm, hdist⟩ :=
    exists_exact_cubic (remote n) (remote_le n) (remote_unit hn) hr hG₀
  obtain ⟨ξ, hξ, hcost⟩ := hs n hn j hj G hG hnorm
  have hp : ‖(remote n).starProjection G₀‖ = e * ‖(remote n).starProjection k‖ := by
    unfold G₀
    rw [map_smul, ← ContinuousLinearMap.comp_apply,
      Submodule.starProjection_comp_starProjection_of_le (remote_le n),
      norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos he]
  have h := raw_trial he (h := hOf (n+1) f g) (k := kOf (n+1) f g)
    (by rwa [hOf_add_kOf]) (by rwa [hOf_sub_kOf])
    (visible n (factor * 0.8129036) (factor * 0.1346442)) hG hξ
  rw [hp] at hdist
  have hl : (inner ℂ (visible n (factor * 0.8129036) (factor * 0.1346442))
      (hOf (n+1) f g)).re = factor * 0.8129036 * tOf (n+1) f g +
        factor * 0.1346442 * (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re := by
    rw [visible, inner_add_left, inner_smul_left, inner_smul_left, Complex.conj_ofReal,
      Complex.conj_ofReal, Complex.add_re, Complex.re_ofReal_mul, Complex.re_ofReal_mul,
      aligned_inner hP]
    rfl
  unfold G₀ k at hdist
  rw [hl, hdist] at h
  unfold QkOf PkOf
  norm_num [e, factor] at h hcost ⊢
  linarith only [h, hcost]

theorem visible_sq_le (h : L2G (n+1)) :
    (inner ℂ (vL (n+1) 0) h).re ^ 2 ≤ 2 * ‖(H21 (n+1)).starProjection h‖ ^ 2 := by
  have hv := vL_mem_H21 (n+1) 0
  have hi : inner ℂ (vL (n+1) 0) h =
      inner ℂ (vL (n+1) 0) ((H21 (n+1)).starProjection h) := by
    rw [← Submodule.inner_starProjection_left_eq_right,
      Submodule.starProjection_eq_self_iff.mpr hv]
  rw [hi]
  have hn := (Complex.abs_re_le_norm _).trans
    (norm_inner_le_norm (𝕜 := ℂ) (vL (n+1) 0) ((H21 (n+1)).starProjection h))
  have hs := pow_le_pow_left₀ (abs_nonneg _) hn 2
  rwa [sq_abs, mul_pow, norm_vL_sq] at hs

theorem shoulder_bound (hcaps : TailNodeCaps (nuHat (47/2000)))
    (hs : SphereComparison) (hn : 0 < n) (f g : L2G (n+1))
    (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1)))) (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    (hl : 0.7588 ≤ tOf (n+1) f g) (hu : tOf (n+1) f g ≤ 0.7963)
    (hrad : ‖(remote n).starProjection (kOf (n+1) f g)‖ ^ 2 + tOf (n+1) f g ^ 2 ≤ Real.pi/4) :
    VOf (n+1) (7519/10000) 0 f g ≤ 713164237/1000000000 := by
  have hfm : Measurable (trunc ⇑f) := measurable_trunc (Lp.stronglyMeasurable f).measurable
  have hgm : Measurable (trunc ⇑g) := measurable_trunc (Lp.stronglyMeasurable g).measurable
  have hfb := norm_trunc_le ⇑f
  have hgb := norm_trunc_le ⇑g
  have h3 := row03_repriced hfm hgm hfb hgb hcaps f g hf hg (trunc_ae hf) (trunc_ae hg) hP
  rw [← remote_norm hfm hgm hfb hgb f g (trunc_ae hf) (trunc_ae hg)] at h3
  have hp := normSq_starProjection_add_le (H10 _) (H21 _) (H21_le_orthogonal _) (hOf (n+1) f g)
  change tOf (n+1) f g ^ 2 + ‖QhOf (n+1) f g‖ ^ 2 ≤ _ at hp
  have hk : ‖kOf (n+1) f g‖ ^ 2 ≤ 1 - tOf (n+1) f g ^ 2 - ‖QhOf (n+1) f g‖ ^ 2 := by
    linarith only [hp, normSq_hOf_add_normSq_kOf (n+1) hf hg]
  have ht : ‖(remote n).starProjection (kOf (n+1) f g)‖ ≤ 0.458 := by
    apply le_of_sq_le_sq _ (by norm_num)
    linarith only [hrad, pow_le_pow_left₀ (by norm_num) hl 2, Real.pi_lt_d20]
  have hb := grid_bound hl hu (norm_nonneg _) ht (sq_nonneg ‖PkOf (n+1) f g‖)
    (visible_sq_le (hOf (n+1) f g)) hk h3 (row04_plane hcaps hn f g hf hg hP)
    (grid_trials hs hn f g hf hg hP)
  rw [VOf_zero]
  unfold QhOf
  linarith only [hb]

end

end Grothe.LowerAnalytic.HalfTilt
