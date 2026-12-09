import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals

/-!
# Tail integrals for the half-tilt kernel

The arctangent primitive gives the exact mass of a positive slice. Away from the origin,
comparison with the inverse fourth power gives a bound uniform in the slice parameter.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set Filter
open scoped Topology

/-- Exact mass of a positive slice of the inverse-square kernel. -/
theorem slice_mass {v : ℝ} (hv : 0 < v) :
    IntegrableOn (fun y : ℝ ↦ ((v + y ^ 2)⁻¹) ^ 2) (Ioi 0) ∧
    (∫ y : ℝ in Ioi 0, ((v + y ^ 2)⁻¹) ^ 2) = π / (4 * v * √v) := by
  let F (y : ℝ) := (y / (v + y ^ 2) + arctan (y / √v) / √v) / (2 * v)
  have hs : 0 < √v := sqrt_pos.2 hv
  have hd : ∀ y ∈ Ici (0 : ℝ), HasDerivAt F (((v + y ^ 2)⁻¹) ^ 2) y := by
    intro y _
    have hy := hasDerivAt_id' y
    have hp : 0 < v + y ^ 2 := by positivity
    have ha : HasDerivAt (fun x ↦ arctan (x / √v) / √v) (1 / (v + y ^ 2)) y := by
      convert (hy.div_const √v).arctan.div_const √v using 1
      rw [show 1 + (y / √v) ^ 2 = (v + y ^ 2) / v by
        rw [div_pow, sq_sqrt hv.le, add_div, div_self hv.ne']]
      field_simp
      nlinarith [sq_sqrt hv.le]
    convert ((hy.div ((hasDerivAt_pow 2 y).const_add v) hp.ne').add ha).div_const
      (2 * v) using 1
    field_simp
    ring
  have hlim : Tendsto F atTop (𝓝 ((0 + (π / 2) / √v) / (2 * v))) := by
    have hr : Tendsto (fun y : ℝ ↦ y / (v + y ^ 2)) atTop (𝓝 0) := by
      refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds
        tendsto_inv_atTop_zero ?_ ?_
      · filter_upwards [eventually_gt_atTop (0 : ℝ)] with y hy
        exact div_nonneg hy.le (by positivity)
      · filter_upwards [eventually_gt_atTop (0 : ℝ)] with y hy
        change y / (v + y ^ 2) ≤ y⁻¹
        field_simp
        nlinarith
    have ha := (tendsto_nhds_of_tendsto_nhdsWithin tendsto_arctan_atTop).comp
      (tendsto_id.atTop_div_const hs)
    exact (hr.add (ha.div_const √v)).div_const (2 * v)
  have hi := integrableOn_Ioi_deriv_of_nonneg' hd (fun _ _ ↦ sq_nonneg _) hlim
  refine ⟨hi, ?_⟩
  rw [integral_Ioi_of_hasDerivAt_of_tendsto' hd hi hlim]
  simp only [F, zero_div, arctan_zero]
  ring

/-- A rational upper bound for the mass of a positive slice. -/
theorem slice_mass_le {v : ℝ} (hv : 0 < v) :
    (∫ y : ℝ in Ioi 0, ((v + y ^ 2)⁻¹) ^ 2) ≤ 1 / (v * √v) := by
  rw [(slice_mass hv).2]
  field_simp
  exact pi_le_four

/-- Tail bound independent of the nonnegative slice parameter. -/
theorem slice_tail {v w : ℝ} (hv : 0 ≤ v) (hw : 0 < w) :
    IntegrableOn (fun y : ℝ ↦ ((v + y ^ 2)⁻¹) ^ 2) (Ioi w) ∧
    (∫ y : ℝ in Ioi w, ((v + y ^ 2)⁻¹) ^ 2) ≤ 1 / (3 * w ^ 3) := by
  have hd : ∀ y ∈ Ici w, HasDerivAt (fun x : ℝ ↦ -(x ^ 3)⁻¹ / 3) ((y ^ 4)⁻¹) y := by
    intro y hy
    have h : 0 < y := hw.trans_le hy
    convert ((hasDerivAt_pow 3 y).inv (by positivity)).neg.div_const 3 using 1
    field_simp
    ring
  have hp := tendsto_pow_atTop (α := ℝ) (by decide : (3 : ℕ) ≠ 0)
  have ht := hp.inv_tendsto_atTop.neg.div_const (3 : ℝ)
  have hi := integrableOn_Ioi_deriv_of_nonneg' hd (fun _ _ ↦ by positivity) ht
  have hb : ∀ y ∈ Ioi w, ((v + y ^ 2)⁻¹) ^ 2 ≤ (y ^ 4)⁻¹ := by
    intro y hy
    have hy' := hw.trans hy
    rw [inv_pow]
    exact inv_anti₀ (by positivity) (by nlinarith [mul_nonneg hv (sq_nonneg y)])
  have hmain : IntegrableOn (fun y : ℝ ↦ ((v + y ^ 2)⁻¹) ^ 2) (Ioi w) := by
    refine hi.mono' (by fun_prop) ?_
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with y hy
    rw [Real.norm_of_nonneg (sq_nonneg _)]
    exact hb y hy
  refine ⟨hmain, (setIntegral_mono_on hmain hi measurableSet_Ioi hb).trans_eq ?_⟩
  rw [integral_Ioi_of_hasDerivAt_of_tendsto' hd hi ht]
  ring

end Grothe.LowerAnalytic.HalfTilt
