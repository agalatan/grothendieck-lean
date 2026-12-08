import Grothe.LowerAnalytic.HalfTiltRemote

/-!
# The linear correction for the six cubic pieces

The second remote linear form appears conjugated in the coefficient of
`Z²/√2`. The constant coefficient of `Z(|Z|²−2)/√2` multiplies `Z` in the
correction. Orthogonality of the visible and remote coordinates separates
the costs of these two terms.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real

noncomputable section

variable {n : ℕ}

/-- The retained linear trial associated to the six coefficients of a cubic. -/
def correction (ρ α : ℝ) (r : Fin 6 → L2G n) : L2G (n + 1) :=
  T n 0 (((-1 / 2 : ℝ) : ℂ) • (r 1 + (ρ : ℂ) • conjL (r 2))) +
    (α : ℂ) • T n 3 (r 4)

private theorem norm_conjL (u : L2G n) : ‖conjL u‖ = ‖u‖ := by
  have he : inner ℂ (conjL u) (conjL u) = inner ℂ u u := by
    rw [inner_L2, inner_L2]
    refine integral_congr_ae ?_
    filter_upwards [conjL_ae u] with y hy
    rw [hy, Complex.conj_conj, mul_comm]
  rw [← Real.sqrt_sq (norm_nonneg (conjL u)), ← re_inner_self, he, re_inner_self,
    Real.sqrt_sq (norm_nonneg _)]

private theorem conj_mem {u : L2G n} (hu : u ∈ Kspace n 2) : conjL u ∈ H10 n := by
  apply (Submodule.mem_iff_norm_starProjection _ _).mpr
  rw [← Real.sqrt_sq (norm_nonneg ((H10 n).starProjection (conjL u))), ← norm_sq_proj_K2,
    Submodule.starProjection_eq_self_iff.mpr hu, Real.sqrt_sq (norm_nonneg _), norm_conjL]

private theorem lift_linear {u : L2G n} (hu : u ∈ H10 n) : T n 0 u ∈ H10 (n + 1) := by
  obtain ⟨c, rfl⟩ := (Submodule.mem_span_range_iff_exists_fun ℂ).mp hu
  rw [map_sum]
  refine Submodule.sum_mem _ fun i _ ↦ ?_
  have hi : T n 0 (zL n i) = zL (n + 1) i.succ := by
    refine lp_eq_of_joinR (T_ae 0 _ (zL_ae n i)) (zL_ae _ _) fun z y ↦ ?_
    rw [tensorFn_joinR, joinR_zc_succ]
    exact mul_one _
  rw [map_smul, hi]
  exact Submodule.smul_mem _ _ (zL_mem_H10 _ _)

private theorem visible_linear {u : L2G n} (hu : u ∈ Kspace n 4) :
    T n 3 u ∈ H10 (n + 1) := by
  change u ∈ Submodule.span ℂ {oneL n} at hu
  obtain ⟨c, rfl⟩ := Submodule.mem_span_singleton.mp hu
  have he : T n 3 (oneL n) = zeta0 n := by
    unfold zeta0
    refine lp_eq_of_joinR (T_ae 3 _ (oneL_ae n))
      ((Lp.coeFn_smul _ _).trans ((zL_ae (n + 1) 0).const_smul _)) fun z y ↦ ?_
    rw [tensorFn_joinR, Pi.smul_apply, smul_eq_mul, joinR_zc0, one_mul]
    exact (inv_mul_cancel_left₀ (by exact_mod_cast sqrt_two_ne : ((√2 : ℝ) : ℂ) ≠ 0) z).symm
  rw [map_smul, he]
  exact Submodule.smul_mem _ _ zeta0_mem

/-- The two remote linear coefficients and the visible linear term all lie in H₁,₀. -/
theorem correction_mem (ρ α : ℝ) {r : Fin 6 → L2G n} (hr : ∀ j, r j ∈ Kspace n j) :
    correction ρ α r ∈ H10 (n + 1) := by
  exact Submodule.add_mem _ (lift_linear (Submodule.smul_mem _ _
    (Submodule.add_mem _ (hr 1) (Submodule.smul_mem _ _ (conj_mem (hr 2))))))
    (Submodule.smul_mem _ _ (visible_linear (hr 4)))

private theorem norm_sq_piece (j : Fin 6) (u : L2G n) : ‖T n j u‖ ^ 2 = ‖u‖ ^ 2 := by
  rw [← re_inner_self, inner_T, ite_eq_left rfl, mul_one, re_inner_self]

/-- Exact cost before bounding the interaction of the two remote linear forms. -/
theorem norm_sq_correction (ρ α : ℝ) (r : Fin 6 → L2G n) :
    ‖correction ρ α r‖ ^ 2 =
      ‖r 1 + (ρ : ℂ) • conjL (r 2)‖ ^ 2 / 4 + α ^ 2 * ‖r 4‖ ^ 2 := by
  unfold correction
  rw [sq, norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero (𝕜 := ℂ)]
  · rw [← sq, ← sq, norm_sq_piece, norm_smul, norm_smul, mul_pow, mul_pow, norm_sq_piece,
      Complex.norm_real, Complex.norm_real, Real.norm_eq_abs, Real.norm_eq_abs, sq_abs, sq_abs]
    ring
  · rw [inner_smul_right, inner_T, ite_eq_right (by decide : (0 : Fin 6) ≠ 3), mul_zero, mul_zero]

/-- The correction costs at most 31.5 percent of the energy outside the remote cubic. -/
theorem norm_sq_correction_le {ρ α : ℝ} (r : Fin 6 → L2G n)
    (hρ : 1 + ρ ^ 2 ≤ 4 * 0.315) (hα : α ^ 2 ≤ 0.315) :
    ‖correction ρ α r‖ ^ 2 ≤ 0.315 * (‖∑ j, T n j (r j)‖ ^ 2 - ‖r 0‖ ^ 2) := by
  have hlin : ‖r 1 + (ρ : ℂ) • conjL (r 2)‖ ^ 2 ≤
      4 * 0.315 * (‖r 1‖ ^ 2 + ‖r 2‖ ^ 2) := by
    refine (pow_le_pow_left₀ (norm_nonneg _) (norm_add_le _ _) 2).trans ?_
    rw [norm_smul, Complex.norm_real, Real.norm_eq_abs, norm_conjL]
    refine le_trans ?_ (mul_le_mul_of_nonneg_right hρ (by positivity))
    rw [← sq_abs ρ]
    linarith only [sq_nonneg (|ρ| * ‖r 1‖ - ‖r 2‖)]
  rw [norm_sq_correction, norm_sq_sum_T, Fin.sum_univ_six]
  linarith only [hlin, mul_le_mul_of_nonneg_right hα (sq_nonneg ‖r 4‖),
    sq_nonneg ‖r 3‖, sq_nonneg ‖r 5‖]

end

end Grothe.LowerAnalytic.HalfTilt
