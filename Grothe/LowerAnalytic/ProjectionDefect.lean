-- Grothe/LowerAnalytic/ProjectionDefect.lean
import Grothe.Lower.Blaschke
import Grothe.LowerAnalytic.BufferedCubicRadius
import Grothe.LowerAnalytic.Mixed.Pair

/-!
# Projection deficit for a disk-valued test

A Blaschke factor extracts the missing mass as a first Gaussian
coefficient. Applying the buffered third-chaos bound to the projection
and this new coefficient gives a quadratic gain at small visible norm.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory Real Grothe.Lower
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic

theorem projection_defect (n : ℕ) (k : L2G n)
    (hk : ∀ᵐ y ∂(stdGaussian (n+n)), ‖k y‖ ≤ 1) :
    ‖(H21 n).starProjection k‖ ^ 2 + π/4 * (1-‖k‖^2)^2 ≤ π/4 := by
  let ψ := (H21 n).starProjection k
  let σ := √π/2 * (1-‖k‖^2)
  let μ := stdGaussian (n+n)
  have hc := buffered_norm_H21_le_sqrt_pi_div_two n (ψ := ψ)
    (Submodule.starProjection_apply_mem _ _) σ
  have hi : Integrable (fun y => ‖k y‖^2) μ :=
    (memLp_two_iff_integrable_sq_norm (Lp.aestronglyMeasurable _)).1 (Lp.memLp _)
  have ht : Integrable (fun y => σ*(1-‖k y‖^2)*(√π/2)) μ :=
    (((integrable_const _).sub hi).const_mul _).mul_const _
  have hb : Integrable (fun y => ∫ z : ℂ, ‖ψ y + (σ : ℂ)*z‖ ∂gaussC) μ :=
    ((((Lp.memLp ψ).integrable one_le_two).comp_fst gaussC).add
      ((integrable_id.const_mul (σ : ℂ)).comp_snd μ)).norm.integral_prod_left
  have hh : ‖ψ‖^2 + σ^2 ≤ √π/2 * √(‖ψ‖^2 + σ^2) := by
    refine le_trans ?_ hc
    have h := integral_mono_ae ((integrable_hre k ψ).add ht) hb (by
      filter_upwards [hk] with y hy
      have h := Blaschke.translate (μ := gaussC) integral_rot_gaussC integrable_id hy (ψ y) σ
      rw [PhysicalRice.mean_norm] at h
      exact h)
    simp only [Pi.add_apply] at h
    rw [integral_add (integrable_hre k ψ) ht, ← re_inner_eq_integral,
      show (inner ℂ k ψ).re = ‖ψ‖^2 from re_inner_starProjection (H21 n) k,
      integral_mul_const, integral_const_mul, integral_sub (integrable_const _) hi,
      integral_const, probReal_univ, one_smul, ← norm_sq_eq_integral k] at h
    convert h using 1
    unfold σ
    ring
  have hsq : σ^2 = π/4 * (1-‖k‖^2)^2 := by
    unfold σ
    rw [mul_pow, div_pow, Real.sq_sqrt Real.pi_pos.le]
    ring
  change ‖ψ‖^2 + _ ≤ _
  rw [← hsq]
  have hp : 0 ≤ ‖ψ‖^2 + σ^2 := by positivity
  have hu : √(‖ψ‖^2 + σ^2) ≤ √π/2 := by
    nlinarith only [hh, Real.sq_sqrt hp, Real.sqrt_nonneg (‖ψ‖^2 + σ^2),
      show 0 ≤ √π/2 by positivity]
  nlinarith only [Real.sq_sqrt hp, Real.sq_sqrt Real.pi_pos.le,
    pow_le_pow_left₀ (Real.sqrt_nonneg _) hu 2]

namespace Joint

/-- At fixed mass loss d the visible square is at most min(.33²,d).
The tangent to the new quadratic at the intersection handles both sides. -/
theorem small_value {t d s : ℝ} (ht : t^2 ≤ (33/100)^2)
    (hd : t^2 ≤ d) (hd' : d ≤ 1) (hs : s + π/4*d^2 ≤ π/4) :
    t^2 + 7771536/10000000*s + 649264/10000000*(d-t^2) < 712933629/1000000000 := by
  have hd0 := (sq_nonneg t).trans hd
  have hπ : π ≤ 22/7 := by linarith only [Real.pi_lt_d20]
  have hm := mul_nonneg (sub_nonneg.mpr hπ)
    (sub_nonneg.mpr (show d^2 ≤ (1 : ℝ) by simpa using pow_le_pow_left₀ hd0 hd' 2))
  linarith only [hm,hs,ht,hd,sq_nonneg (d-(33/100)^2)]

/-- No G80 premise or coordinate alignment is needed on this band. -/
theorem small_mixed {n : ℕ} {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n)))
    (ht : tOf n f g ≤ 33/100) :
    MVOf n (7771536/10000000) (649264/10000000) f g < 712933629/1000000000 := by
  have hd : tOf n f g ^ 2 ≤ 1-‖kOf n f g‖^2 := by
    unfold tOf
    linarith only [normSq_hOf_add_normSq_kOf n hf hg,
      pow_le_pow_left₀ (norm_nonneg _) ((H10 n).norm_starProjection_apply_le (hOf n f g)) 2]
  have hp := small_value (pow_le_pow_left₀ (norm_nonneg _) ht 2) hd
    (sub_le_self _ (sq_nonneg _)) (projection_defect n _ (norm_kOf_le n hf hg))
  have hr := MVOf_le_relax n (e := 7771536/10000000) (j := 649264/10000000) (by norm_num) hf hg
  unfold QkOf tOf at hr
  linarith only [hr,hp,sq_nonneg ‖QhOf n f g‖,sq_nonneg ‖PkOf n f g‖,sq_nonneg ‖SkOf n f g‖]

end Joint
end Grothe.LowerAnalytic
