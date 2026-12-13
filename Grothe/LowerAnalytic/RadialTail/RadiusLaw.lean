import Grothe.LowerAnalytic.CapPolar
import Grothe.LowerAnalytic.RadialTail.Concavity

/-!
# The exponential law used in the angular comparison

The squared norm of the visible complex Gaussian has the unit exponential
distribution. A singleton of radii has probability zero, including the origin.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Set Real

private theorem radius_measure {S : Set ℝ} (hS : MeasurableSet S) :
    gaussC.real {z | ‖z‖ ∈ S} = (∫ r in Ioi (0:ℝ) ∩ S, r*exp (-r^2)) * 2 := by
  have hm : MeasurableSet {z : ℂ | ‖z‖ ∈ S} := measurable_norm hS
  have hf : Measurable ({z : ℂ | ‖z‖ ∈ S}.indicator (1 : ℂ → ℝ)) :=
    measurable_const.indicator hm
  rw [← integral_indicator_one hm, integral_gaussC_polar _ hf]
  have hpt : ∀ p ∈ Ioi (0:ℝ) ×ˢ Ioo (-π) π,
      p.1 * (π⁻¹ * exp (-p.1^2)) *
        ({z : ℂ | ‖z‖ ∈ S}.indicator 1 (Complex.polarCoord.symm p)) =
        S.indicator (fun r ↦ r*exp (-r^2)) p.1 * π⁻¹ := by
    intro p hp
    have he : Complex.polarCoord.symm p ∈ {z : ℂ | ‖z‖ ∈ S} ↔ p.1 ∈ S := by
      change ‖Complex.polarCoord.symm p‖ ∈ S ↔ _
      rw [norm_polarCoord_symm_of_mem hp]
    by_cases h : p.1 ∈ S
    · rw [indicator_of_mem (he.mpr h),indicator_of_mem h,Pi.one_apply]
      ring
    · rw [indicator_of_notMem (mt he.mp h),indicator_of_notMem h]
      ring
  rw [setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) hpt,
    setIntegral_target_mul _ (fun _ ↦ π⁻¹),setIntegral_indicator hS,setIntegral_const,
    Real.volume_real_Ioo_of_le (by linarith [Real.pi_pos] : -π ≤ π),smul_eq_mul]
  have hp := Real.pi_ne_zero
  field_simp
  ring

def energy (z : ℂ) : ℝ := ‖z‖^2

theorem energy_ne (y : ℝ) : ∀ᵐ z ∂gaussC, energy z ≠ y := by
  have hn : gaussC.real {z | ‖z‖ ∈ ({√y} : Set ℝ)} = 0 := by
    rw [radius_measure (measurableSet_singleton _)]
    have he : volume (Ioi (0:ℝ) ∩ {√y}) = 0 :=
      measure_mono_null inter_subset_right (measure_singleton _)
    rw [setIntegral_measure_zero _ he,zero_mul]
  have hz : ∀ᵐ z ∂gaussC, ‖z‖ ∉ ({√y} : Set ℝ) :=
    measure_eq_zero_iff_ae_notMem.mp ((measureReal_eq_zero_iff (measure_ne_top _ _)).mp hn)
  filter_upwards [hz] with z h
  intro he
  apply h
  rw [mem_singleton_iff,← he,energy,sqrt_sq (norm_nonneg _)]

theorem energy_pos : ∀ᵐ z ∂gaussC, 0 < energy z := by
  filter_upwards [energy_ne 0] with z hz
  exact lt_of_le_of_ne (sq_nonneg _) hz.symm

theorem energy_mass (s : ℝ) (hs : 0 ≤ s) : mass gaussC energy s = 1-exp (-s) := by
  have he : {z | energy z ≤ s} = {z : ℂ | ‖z‖ ∈ Iic (√s)} := by
    ext z
    exact (Real.le_sqrt (norm_nonneg _) hs).symm
  have hder (r : ℝ) : HasDerivAt (fun x : ℝ ↦ -exp (-x^2)/2) (r*exp (-r^2)) r := by
    convert ((((hasDerivAt_id' r).pow 2).neg.exp).neg.div_const 2) using 1
    simp only [Pi.pow_apply, Pi.neg_apply]
    ring
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := √s)
    (fun x _ ↦ hder x) (Continuous.intervalIntegrable (by fun_prop) _ _)
  rw [intervalIntegral.integral_of_le (sqrt_nonneg s),sq_sqrt hs] at hi
  rw [mass,he,radius_measure measurableSet_Iic,Ioi_inter_Iic,hi]
  norm_num
  ring

end Grothe.LowerAnalytic.RadialTail.Angle
