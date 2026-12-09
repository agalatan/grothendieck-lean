import Grothe.LowerAnalytic.CapTables
import Mathlib.Analysis.Complex.ExponentialBounds

/-!
# A uniform bound for the translated inverse distance on the Gaussian tail

Outside the unit disk centred at the pole, the sixth Gaussian moment
bounds the integrand. Inside the disk we bound the weighted density by
its value at squared radius ten. The radial Jacobian then cancels the
inverse distance exactly.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set

noncomputable section

def farWeight (u z : ℂ) : ℝ :=
  if 10 ≤ Complex.normSq z then Complex.normSq z ^ 3 / ‖z-u‖ else 0

private def diskKernel (z : ℂ) : ℝ := if ‖z‖ ≤ 1 then ‖z‖⁻¹ else 0

private theorem disk_integral : (∫ z, diskKernel z) = 2 * π := by
  rw [← Complex.integral_comp_polarCoord_symm, polarCoord_target]
  have hpt : ∀ p ∈ Ioi (0 : ℝ) ×ˢ Ioo (-π) π,
      p.1 • diskKernel (Complex.polarCoord.symm p) =
      (Ioc (0 : ℝ) 1).indicator (fun _ ↦ (1 : ℝ)) p.1 * (fun _ : ℝ ↦ (1 : ℝ)) p.2 := by
    intro p hp
    have hr : 0 < p.1 := hp.1
    rw [smul_eq_mul, diskKernel, norm_polarCoord_symm_of_mem hp, mul_one]
    by_cases h : p.1 ≤ 1
    · rw [ite_eq_left h, mul_inv_cancel₀ hr.ne', indicator_of_mem (show p.1 ∈ Ioc 0 1 from ⟨hr, h⟩)]
    · rw [ite_eq_right h, mul_zero, indicator_of_notMem (show p.1 ∉ Ioc 0 1 from fun hx ↦ h hx.2)]
  rw [setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) hpt]
  refine (setIntegral_target_mul ((Ioc (0 : ℝ) 1).indicator (fun _ ↦ (1 : ℝ)))
    (fun _ ↦ (1 : ℝ))).trans ?_
  have hr : (∫ r in Ioi (0 : ℝ), (Ioc (0 : ℝ) 1).indicator (fun _ ↦ (1 : ℝ)) r) = 1 := by
    rw [← integral_indicator measurableSet_Ioi, indicator_indicator,
      inter_eq_right.mpr Ioc_subset_Ioi_self, integral_indicator measurableSet_Ioc,
      ← intervalIntegral.integral_of_le (by norm_num : (0 : ℝ) ≤ 1)]
    simp
  rw [hr, one_mul, ← integral_Ioc_eq_integral_Ioo,
    ← intervalIntegral.integral_of_le (by linarith [pi_pos] : -π ≤ π),
    intervalIntegral.integral_const, smul_eq_mul]
  ring

/-- This majorant cancels the Gaussian factor on the unit disk. -/
private def localWeight (u z : ℂ) : ℝ := exp (Complex.normSq z) * diskKernel (z-u)

private theorem local_integral (u : ℂ) : (∫ z, localWeight u z ∂gaussC) = 2 := by
  have hm : Measurable diskKernel := Measurable.ite
    (measurableSet_le measurable_norm measurable_const) measurable_norm.inv measurable_const
  have hf : Measurable (localWeight u) :=
    Complex.continuous_normSq.measurable.exp.mul (hm.comp (measurable_id.sub measurable_const))
  have he (z : ℂ) : π⁻¹ * exp (-Complex.normSq z) * localWeight u z = π⁻¹ * diskKernel (z-u) := by
    rw [localWeight, mul_assoc, ← mul_assoc (exp _), ← exp_add, neg_add_cancel, exp_zero, one_mul]
  rw [integral_gaussC_eq_volume _ hf]
  simp_rw [he]
  rw [integral_const_mul, integral_sub_right_eq_self diskKernel u, disk_integral]
  field_simp

private theorem sixth_tail :
    (∫ z, tailInd (√10) z * ‖z‖^6 ∂gaussC) = 1366 * exp (-10) := by
  have hr : 0 < √10 := by positivity
  have h := integral_tail (fun _ => 1) measurable_const 6 hr
  simp only [mul_one, intervalIntegral.integral_const, smul_eq_mul] at h
  rw [h, show π⁻¹ * (∫ r in Ioi (√10), r ^ (6+1 : ℕ) * exp (-r^2)) * (π - -π) =
      tailI (√10) 6 by rw [tailI_eq]; field_simp; ring]
  change CapTab.tailJ (√10) (5+2) = _
  rw [CapTab.tailJ_rec hr 5, CapTab.tailJ_rec hr 3, CapTab.tailJ_rec hr 1, CapTab.tailJ_one hr]
  have hs : (√10)^2 = 10 := Real.sq_sqrt (by norm_num)
  norm_num [show (√10)^6 = 1000 by rw [show (√10)^6 = ((√10)^2)^3 by ring, hs]; norm_num,
    show (√10)^4 = 100 by rw [show (√10)^4 = ((√10)^2)^2 by ring, hs]; norm_num, hs]
  ring

private theorem cubic_density {t : ℝ} (ht : 10 ≤ t) :
    t^3 ≤ 1000 * exp (-10) * exp t := by
  have h : t / 10 ≤ exp ((t-10)/3) := by linarith [Real.add_one_le_exp ((t-10)/3)]
  have he := pow_le_pow_left₀ (by linarith : 0 ≤ t/10) h 3
  rw [← exp_nat_mul, show ((3 : ℕ) : ℝ) * ((t-10)/3) = -10 + t by push_cast; ring,
    exp_add] at he
  linarith

private def majorant (u z : ℂ) : ℝ :=
  tailInd (√10) z * ‖z‖^6 + 1000 * exp (-10) * localWeight u z

private theorem majorant_integral (u : ℂ) :
    (∫ z, majorant u z ∂gaussC) = 3366 * exp (-10) := by
  have h₁ : Integrable (fun z => tailInd (√10) z * ‖z‖^6) gaussC := by
    apply Integrable.of_integral_ne_zero
    rw [sixth_tail]
    positivity
  have h₂ : Integrable (localWeight u) gaussC := by
    apply Integrable.of_integral_ne_zero
    rw [local_integral]
    norm_num
  unfold majorant
  rw [integral_add h₁ (h₂.const_mul _), sixth_tail, integral_const_mul, local_integral]
  ring

private theorem majorant_int (u : ℂ) : Integrable (majorant u) gaussC := by
  apply Integrable.of_integral_ne_zero
  rw [majorant_integral]
  positivity

private theorem farWeight_le (u z : ℂ) : |farWeight u z| ≤ majorant u z := by
  have hn := Complex.normSq_nonneg z
  have h₁ : 0 ≤ tailInd (√10) z * ‖z‖^6 := by unfold tailInd; split <;> positivity
  have h₂ : 0 ≤ 1000 * exp (-10) * localWeight u z := by
    unfold localWeight diskKernel
    split <;> positivity
  unfold farWeight majorant
  split
  next hz =>
    rw [abs_of_nonneg (by positivity : 0 ≤ Complex.normSq z ^ 3 / ‖z-u‖)]
    by_cases h : ‖z-u‖ ≤ 1
    · refine le_add_of_nonneg_of_le h₁ ?_
      rw [localWeight, diskKernel, ite_eq_left h, ← mul_assoc, div_eq_mul_inv]
      exact mul_le_mul_of_nonneg_right (cubic_density hz) (by positivity)
    · refine le_add_of_le_of_nonneg ?_ h₂
      rw [Complex.normSq_eq_norm_sq] at hz
      have hr := Real.sqrt_le_iff.mpr ⟨norm_nonneg z, hz⟩
      rw [tailInd, ite_eq_left hr, one_mul, Complex.normSq_eq_norm_sq, ← pow_mul]
      exact div_le_self (by positivity) (le_of_not_ge h)
  next => rw [abs_zero]; exact add_nonneg h₁ h₂

theorem farWeight_int (u : ℂ) : Integrable (farWeight u) gaussC := by
  have hm : Measurable (farWeight u) := by
    unfold farWeight
    refine Measurable.ite (measurableSet_le measurable_const Complex.continuous_normSq.measurable)
      ?_ measurable_const
    fun_prop
  exact (majorant_int u).mono' hm.aestronglyMeasurable
    (Filter.Eventually.of_forall fun z ↦ by rw [Real.norm_eq_abs]; exact farWeight_le u z)

theorem farWeight_bound (u : ℂ) : (∫ z, farWeight u z ∂gaussC) ≤ 1/5 := by
  have ht : exp (-10 : ℝ) ≤ 1 / 20000 := by
    rw [exp_neg, inv_eq_one_div, show (10 : ℝ) = (10 : ℕ) * (1 : ℝ) by norm_num,
      exp_nat_mul]
    exact one_div_le_one_div_of_le (by norm_num)
      (le_trans (by norm_num) (pow_le_pow_left₀ (by norm_num) Real.exp_one_gt_d9.le 10))
  refine (integral_mono (farWeight_int u) (majorant_int u)
    (fun z ↦ (le_abs_self _).trans (farWeight_le u z))).trans ?_
  rw [majorant_integral]
  linarith only [ht]

end

end Grothe.LowerAnalytic.HalfTilt
