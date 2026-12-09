import Grothe.LowerAnalytic.HalfTiltSlicePrimitives

/-!
# Derivatives of the two projected laws

Right derivatives determine the full derivatives of the chosen extensions
at every point of the positive half-line, including its endpoint.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic Set MeasureTheory Real Filter

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

private theorem on_ray {a b : ℝ} (hv : 0 ≤ v) (he : ∀ t, 0 ≤ t → f t = g t)
    (hf : HasDerivAt f a v) (hg : HasDerivWithinAt g b (Ici 0) v) : a = b :=
  (uniqueDiffOn_Ici _ _ hv).eq_deriv _ hf.hasDerivWithinAt
    (hg.congr (fun t ht => he t ht) (he v hv))

theorem Good.law₁_derivs (h : P.Good) (p : Profile) (he : ∀ t, 0 ≤ t → p.ell t = h.law₁ t)
    (hv : 0 ≤ v) :
    p.ell' v = (2*h.project P.radialWeight' v - h.project P.slope v) / π ∧
    p.ell'' v = (2*h.project P.radialWeight'' v - h.project P.curvature v) / π := by
  have hd (t : ℝ) (ht : 0 ≤ t) :
      p.ell' t = (2*h.project P.radialWeight' t - h.project P.slope t) / π :=
    on_ray ht he (p.ell_deriv t)
      ((((h.project_deriv P.radial_raw P.radial'_raw h.radial_decays ht).const_mul 2).sub
        (h.project_deriv .jac P.slope_raw h.jac_decays ht)).div_const π)
  exact ⟨hd v hv, on_ray hv hd (p.ell'_deriv v)
    ((((h.project_deriv P.radial'_raw P.radial''_raw h.radial'_decays hv).const_mul 2).sub
      (h.project_deriv P.slope_raw P.curvature_raw h.slope_decays hv)).div_const π)⟩

theorem Good.law₂_derivs (h : P.Good) (q : Profile) (he : ∀ t, 0 ≤ t → q.ell t = h.law₂ t)
    (hv : 0 ≤ v) :
    q.ell' v = ((2*h.project P.radialWeight' v + 2*h.project P.widthWeight v)/√2 +
      P.rho*h.project P.slope v) / π ∧
    q.ell'' v = ((2*h.project P.radialWeight'' v + 2*h.project P.widthWeight' v)/√2 +
      P.rho*h.project P.curvature v) / π := by
  have hd (t : ℝ) (ht : 0 ≤ t) :
      q.ell' t = ((2*h.project P.radialWeight' t + 2*h.project P.widthWeight t)/√2 +
        P.rho*h.project P.slope t) / π := by
    refine on_ray ht he (q.ell_deriv t) ?_
    have hw := (h.project_deriv P.radial_raw P.radial'_raw h.radial_decays ht).const_mul 2
    have hy := (h.transverse_deriv P.width_raw P.width'_raw h.width_decays ht).const_mul 4
    have hm := (h.project_deriv .jac P.slope_raw h.jac_decays ht).const_mul (P.rho : ℝ)
    refine ((((hw.sub hy).div_const (√2)).add hm).div_const π).congr_deriv ?_
    rw [h.transverse_ibp P.width_raw P.width'_raw h.width_decays ht]
    ring
  have hw := (h.project_deriv P.radial'_raw P.radial''_raw h.radial'_decays hv).const_mul 2
  have hy := (h.project_deriv P.width_raw P.width'_raw h.width_decays hv).const_mul 2
  have hm := (h.project_deriv P.slope_raw P.curvature_raw h.slope_decays hv).const_mul (P.rho : ℝ)
  exact ⟨hd v hv, on_ray hv hd (q.ell'_deriv v) ((((hw.add hy).div_const (√2)).add hm).div_const π)⟩

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
