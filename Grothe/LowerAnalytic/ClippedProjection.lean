-- Grothe/LowerAnalytic/ClippedProjection.lean
import Grothe.Lower.ClippedLaw
import Grothe.LowerAnalytic.RowGaussian
import Grothe.LowerAnalytic.ThirdChaosBridge

/-!
# The cost of the cubic projection of a disk-valued function

Normalize the projection itself. The test can depend on all Gaussian
coordinates. In particular this applies to the whole difference of two
unimodular functions divided by two, without splitting off a coordinate.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory Real Grothe.Lower MvPolynomial
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic

/-- A stronger alternative to the projection contraction for large cubic mass. -/
theorem clipped_projection_mass (m : ℕ) (k : L2G m)
    (hk : ∀ᵐ y ∂(stdGaussian (m+m)), ‖k y‖ ≤ 1) :
    119/100 * ‖(H21 m).starProjection k‖ ^ 2 - 8433/100000 ≤ ‖k‖ ^ 2 := by
  let p := (H21 m).starProjection k
  change 119/100 * ‖p‖ ^ 2 - 8433/100000 ≤ ‖k‖ ^ 2
  rcases (norm_nonneg p).eq_or_lt with h | hp
  · rw [← h]
    linarith only [sq_nonneg ‖k‖]
  let u := ((‖p‖ : ℂ)⁻¹) • p
  have hu : u ∈ H21 m := (H21 m).smul_mem _ (Submodule.starProjection_apply_mem _ _)
  have h1 : ‖u‖ = 1 := by
    unfold u
    rw [norm_smul, norm_inv, Complex.norm_real, Real.norm_eq_abs,
      abs_norm, inv_mul_cancel₀ hp.ne']
  obtain ⟨A,B,hA,hcirc,hAA,hrep⟩ := law_of_unit_H21 m hu h1
  have hm := gaussian_moments A B hA hAA hcirc
  have hs := steinCut_of_inputs _ hm (gaussian_gramInputs A B hA hAA hcirc)
  have hmean : ∫ y, √(eval y (radU A B)) ∂(stdGaussian (m+m)) ≤ Clipped.meanCap := by
    have hπ : √Real.pi < 2 * (Clipped.meanCap : ℝ) :=
      (Real.sqrt_lt' (by norm_num [Clipped.meanCap])).mpr (by
        norm_num [Clipped.meanCap]
        linarith only [Real.pi_lt_d20])
    linarith only [hπ, first_moment_lt_sqrt_pi_div_two_unit A B hA hAA hcirc]
  have hi : Integrable (fun y => ‖k y‖ ^ 2) (stdGaussian (m+m)) :=
    (memLp_two_iff_integrable_sq_norm (Lp.aestronglyMeasurable _)).1 (Lp.memLp _)
  refine Clipped.mass (q := fun y => ‖k y‖) hm hs hmean (integrable_hre k u) hi ?_ ?_
    (norm_sq_eq_integral k).symm hp.le
    (pow_le_pow_left₀ hp.le ((H21 m).norm_starProjection_apply_le k) 2)
  · filter_upwards [hk, hrep] with y hky hy
    refine ⟨hky, ?_⟩
    have he : ‖u y‖ = √(eval y (radU A B)) := by
      rw [hy, ← Real.sqrt_sq (norm_nonneg _), Complex.sq_norm, Complex.normSq_mk, radU]
      simp only [map_add, map_mul]
    rw [← he, mul_comm]
    exact (Complex.re_le_norm (conj (k y) * u y)).trans_eq (by rw [norm_mul, Complex.norm_conj])
  · rw [← re_inner_eq_integral, show u = ((‖p‖ : ℂ)⁻¹) • p from rfl, inner_smul_right,
      ← Complex.ofReal_inv, Complex.re_ofReal_mul]
    have hkp : (inner ℂ k p).re = ‖p‖ ^ 2 := re_inner_starProjection (H21 m) k
    rw [hkp, sq, ← mul_assoc, inv_mul_cancel₀ hp.ne', one_mul]

end Grothe.LowerAnalytic
