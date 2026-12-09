import Grothe.LowerAnalytic.HalfTiltSliceJetPrimitive
import Mathlib.MeasureTheory.Integral.Prod

/-!
# An exact identity for the divided-difference column

A dilation of the vertical coordinate converts the third power of z
in the primitive to the second power needed for differentiation of
the averaged marginal. The nonnegative density controls both orders
of integration, including the endpoint z = 0.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set MeasureTheory Filter

variable {P : SliceParam} {v z : ℝ}

private theorem stretch (h : P.Good) (hv : 0 ≤ v) (hz : 0 < z) :
    IntegrableOn (fun y : ℝ => h.dilated (v+y^2) z) (Ioi 0) ∧
    (∫ y in Ioi (0 : ℝ), h.dilated (v+y^2) z) = z^2 * h.density (z^2*v) := by
  let f := fun y => (P.values 0 (h.radius (z^2*v) y)).density
  have he : (fun y : ℝ => h.dilated (v+y^2) z) = fun y => z^3 * f (z*y) := by
    funext y
    dsimp only [Good.dilated, f, Good.radius]
    rw [mul_pow, mul_add]
  have hi : IntegrableOn (fun y => f (z*y)) (Ioi 0) := by
    rw [integrableOn_Ioi_comp_mul_left_iff f 0 hz, mul_zero]
    exact h.density_integrable (by positivity)
  rw [he]
  refine ⟨hi.const_mul _, ?_⟩
  rw [integral_const_mul, integral_comp_mul_left_Ioi f 0 hz, mul_zero, smul_eq_mul]
  change z^3 * (z⁻¹ * h.density (z^2*v)) = _
  field_simp

private theorem dilated_continuous (h : P.Good) (hv : 0 ≤ v) :
    Continuous (fun p : ℝ × ℝ => h.dilated (v+p.2^2) p.1) := by
  let T := fun p : ℝ × ℝ => h.order.symm (p.1^2 * (v+p.2^2))
  have ht : Continuous T := h.order.symm.continuous.comp (by fun_prop :
    Continuous (fun p : ℝ × ℝ => p.1^2 * (v+p.2^2)))
  have hn (p : ℝ × ℝ) : 0 ≤ T p := by
    rw [← h.level_strict.le_iff_le, level_zero]
    exact (show 0 ≤ p.1^2 * (v+p.2^2) by positivity).trans_eq (h.order.apply_symm_apply _).symm
  obtain ⟨_,_,hd⟩ := P.slope_raw.derivative h
  have hc : Continuous (fun p => P.slope (T p)) :=
    continuous_iff_continuousAt.mpr fun p => (hd _ (hn p)).continuousAt.comp ht.continuousAt
  unfold Good.dilated
  simp_rw [density_eq]
  exact (continuous_fst.pow 3).mul (continuous_const.mul (ht.neg.rexp.mul hc))

theorem Good.divided_integral (h : P.Good) (hv : 0 ≤ v) :
    IntegrableOn (fun y => P.divided (h.radius v y)) (Ioi 0) ∧
    (∫ y in Ioi 0, P.divided (h.radius v y)) = ∫ z in Ioc (0 : ℝ) 1, z^2 * h.density (z^2*v) := by
  let F := fun z y : ℝ => h.dilated (v+y^2) z
  have he : ∀ᵐ z ∂volume.restrict (Ioc (0 : ℝ) 1),
      (∫ y in Ioi 0, F z y) = z^2 * h.density (z^2*v) := by
    filter_upwards [ae_restrict_mem measurableSet_Ioc] with z hz
    exact (stretch h hv hz.1).2
  have hs : ∀ᵐ y ∂volume.restrict (Ioi (0 : ℝ)),
      (∫ z in Ioc 0 1, F z y) = P.divided (h.radius v y) := by
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with y hy
    have hy' := mem_Ioi.mp hy
    exact h.dilated_integral (by positivity)
  have hi : Integrable (Function.uncurry F)
      ((volume.restrict (Ioc 0 1)).prod (volume.restrict (Ioi 0))) := by
    refine (integrable_prod_iff (dilated_continuous h hv).aestronglyMeasurable).mpr ⟨?_, ?_⟩
    · filter_upwards [ae_restrict_mem measurableSet_Ioc] with z hz
      exact (stretch h hv hz.1).1
    have hc : Continuous (fun z : ℝ => z^2 * h.density (z^2*v)) :=
      (continuous_id'.pow 2).mul (h.density_continuous.comp_continuous
        (by fun_prop : Continuous (fun z : ℝ => z^2*v)) (fun _ => by exact mem_Ici.mpr (by positivity)))
    refine (hc.integrableOn_Icc.mono_set Ioc_subset_Icc_self).congr ?_
    filter_upwards [he, ae_restrict_mem measurableSet_Ioc] with z hz hmem
    rw [← hz]
    refine integral_congr_ae ?_
    filter_upwards with y
    have hz' : 0 < z := hmem.1
    have hn : 0 ≤ h.order.symm (z^2 * (v+y^2)) := by
      rw [← h.level_strict.le_iff_le, level_zero]
      exact (show 0 ≤ z^2 * (v+y^2) by positivity).trans_eq (h.order.apply_symm_apply _).symm
    exact (Real.norm_of_nonneg (mul_nonneg (pow_nonneg hz'.le 3) (h.density_nonneg hn 0))).symm
  exact ⟨hi.integral_prod_right.congr hs,
    (integral_congr_ae hs).symm.trans ((integral_integral_swap (f := F) hi).symm.trans
      (integral_congr_ae he))⟩

end Grothe.LowerAnalytic.HalfTilt.SliceParam
