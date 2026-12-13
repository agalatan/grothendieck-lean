import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

/-! Absolute moments of a uniform planar direction. -/
noncomputable section
namespace QuantumXY.Gaussian
open Real MeasureTheory Set

def circle (n : ℕ) := 2 / π * ∫ θ in (0 : ℝ)..π/2, cos θ ^ n

lemma circle_zero : circle 0 = 1 := by
  simp [circle]

lemma circle_one : circle 1 = 2/π := by
  simp [circle]

lemma circle_step (n : ℕ) :
    circle (n+2) = ((n:ℝ)+1)/(n+2)*circle n := by
  unfold circle
  rw [integral_cos_pow n]
  simp only [cos_pi_div_two,zero_pow (Nat.succ_ne_zero n),zero_mul,sin_zero,mul_zero,
    sub_zero,zero_div,zero_add]
  ring

lemma circle_eq (n : ℕ) :
    (∫ θ in Ioo (-π) π, |cos θ| ^ n) = 2*π*circle n := by
  let f := fun θ : ℝ => |cos θ| ^ n
  have hc : Continuous f := by unfold f; fun_prop
  have hi := hc.intervalIntegrable (μ := volume)
  have he : (∫ θ in (-π)..0, f θ) = ∫ θ in (0 : ℝ)..π, f θ := by
    simpa [f] using (intervalIntegral.integral_comp_neg (a := 0) (b := π) f).symm
  have hr : (∫ θ in π/2..π, f θ) = ∫ θ in (0 : ℝ)..π/2, f θ := by
    simpa only [f,Real.cos_pi_sub,abs_neg,sub_zero,show π-π/2 = π/2 by ring] using
      (intervalIntegral.integral_comp_sub_left (a := 0) (b := π/2) f π).symm
  have hq : (∫ θ in (0 : ℝ)..π/2, f θ) = ∫ θ in (0 : ℝ)..π/2, cos θ ^ n := by
    apply intervalIntegral.integral_congr
    intro θ hθ
    rw [uIcc_of_le (by positivity : 0 ≤ π/2)] at hθ
    exact congrArg (· ^ n) (abs_of_nonneg (Real.cos_nonneg_of_mem_Icc
      ⟨le_trans (by linarith [Real.pi_pos]) hθ.1,hθ.2⟩))
  change (∫ θ in Ioo (-π) π, f θ) = _
  rw [← integral_Ioc_eq_integral_Ioo,← intervalIntegral.integral_of_le (by linarith [Real.pi_pos] :
    -π ≤ π),← intervalIntegral.integral_add_adjacent_intervals (hi (-π) 0) (hi 0 π),he,
    ← intervalIntegral.integral_add_adjacent_intervals (hi 0 (π/2)) (hi (π/2) π),hr,hq]
  unfold circle
  field_simp
  ring

end QuantumXY.Gaussian
