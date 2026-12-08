import Grothe.LowerAnalytic.RowGaussian

/-!
# The cubic subspace independent of the visible coordinate

The constant fibre map carries remote Wick cubics into the full cubic chaos.
Its adjoint on bounded functions is extraction of the zeroth fibre coefficient.
Consequently the physical residual used in the row proof is the norm of the
orthogonal projection onto this subspace.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory

noncomputable section

variable {n : ℕ}

/-- The cubic chaos in all coordinates except the visible coordinate. -/
def remote (n : ℕ) : Submodule ℂ (L2G (n + 1)) := (H21 n).map (T n 0)

instance (n : ℕ) : FiniteDimensional ℂ (remote n) := by
  unfold remote
  infer_instance

instance (n : ℕ) : (remote n).HasOrthogonalProjection := by
  have := Submodule.isComplete_of_finiteDimensional (remote n)
  infer_instance

private theorem lift_wick (a b c : Fin n) :
    T n 0 (wickL n a b c) = wickL (n + 1) a.succ b.succ c.succ := by
  refine lp_eq_of_joinR (T_ae 0 _ (wickL_ae' n a b c)) (wickL_ae' _ _ _ _) fun z y ↦ ?_
  rw [wickFn_joinR, tensorFn_joinR]
  simp only [joinR_zc_succ, fibreB, Matrix.cons_val_zero, Fin.isValue, Fin.succ_inj, mul_one]
  simp only [wickFn, wc]

/-- Every remote cubic is a cubic in the full Gaussian space. -/
theorem remote_le (n : ℕ) : remote n ≤ H21 (n + 1) := by
  intro u hu
  obtain ⟨q, hq, rfl⟩ := Submodule.mem_map.mp hu
  obtain ⟨c, rfl⟩ := exists_wick_repr n hq
  rw [map_sum]
  refine Submodule.sum_mem _ fun p _ ↦ ?_
  rw [map_smul, lift_wick]
  exact Submodule.smul_mem _ _ (wickL_mem_H21 _ _ _ _)

private theorem norm_lift (q : L2G n) : ‖T n 0 q‖ = ‖q‖ := by
  rw [← Real.sqrt_sq (norm_nonneg (T n 0 q)), ← re_inner_self, inner_T, ite_eq_left rfl,
    mul_one, re_inner_self, Real.sqrt_sq (norm_nonneg _)]

/-- A nonempty remote coordinate set admits a unit cubic direction. -/
theorem remote_unit (hn : 0 < n) : ∃ q ∈ remote n, ‖q‖ = 1 := by
  let i : Fin n := ⟨0, hn⟩
  have hv : ‖vL n i‖ ≠ 0 := by
    intro hz
    have h := norm_vL_sq n i
    rw [hz] at h
    norm_num at h
  let u := ((‖vL n i‖ : ℂ)⁻¹) • vL n i
  have hu : u ∈ H21 n := (H21 n).smul_mem _ (vL_mem_H21 n i)
  refine ⟨T n 0 u, Submodule.mem_map.mpr ⟨u, hu, rfl⟩, ?_⟩
  rw [norm_lift]
  unfold u
  rw [norm_smul, norm_inv, Complex.norm_real, Real.norm_eq_abs, abs_norm, inv_mul_cancel₀ hv]

section residual

variable {ft gt : (Fin ((n + 1) + (n + 1)) → ℝ) → ℂ}
  (hfm : Measurable ft) (hgm : Measurable gt)
  (hfb : ∀ x, ‖ft x‖ ≤ 1) (hgb : ∀ x, ‖gt x‖ ≤ 1)
  (f g : L2G (n + 1))
  (hfa : ⇑f =ᵐ[stdGaussian ((n + 1) + (n + 1))] ft)
  (hga : ⇑g =ᵐ[stdGaussian ((n + 1) + (n + 1))] gt)

include hfa hga

/-- The remote projection is exactly the lift of the residual in the row calculation. -/
theorem remote_projection :
    (remote n).starProjection (kOf (n + 1) f g) = T n 0 (pres hfm hgm hfb hgb) := by
  refine Submodule.eq_starProjection_of_mem_orthogonal
    (Submodule.mem_map.mpr ⟨_, pres_mem hfm hgm hfb hgb, rfl⟩) ?_
  rw [Submodule.mem_orthogonal]
  intro u hu
  obtain ⟨q, hq, rfl⟩ := Submodule.mem_map.mp hu
  rw [inner_sub_right, inner_T_left (measurable_kt hfm hgm) (norm_kt_le hfb hgb) 0 q
    (kOf (n + 1) f g) (kOf_ae f g hfa hga), inner_T, ite_eq_left rfl, mul_one, sub_eq_zero]
  change inner ℂ q (cK hfm hgm hfb hgb 0) =
    inner ℂ q ((H21 n).starProjection (cK hfm hgm hfb hgb 0))
  rw [← Submodule.inner_starProjection_left_eq_right, Submodule.starProjection_eq_self_iff.mpr hq]

/-- The norm in the clipping argument is the remote scale of the Gaussian row. -/
theorem remote_norm :
    ‖(remote n).starProjection (kOf (n + 1) f g)‖ = ‖pres hfm hgm hfb hgb‖ := by
  rw [remote_projection hfm hgm hfb hgb f g hfa hga, norm_lift]

end residual

end

end Grothe.LowerAnalytic.HalfTilt
