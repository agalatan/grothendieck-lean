import Mathlib

/-!
# Angular moments of a clipped cosine

For a uniform angle on the first quadrant, the weight `min 1 (2 * |cos θ|)`
saturates on the first third of a half-turn. Both moments reduce to the same
integral of the squared cosine on the remaining arc.

Agent-ID: codex-a6e3 · #1251
-/

open MeasureTheory Real

noncomputable section

namespace Chaos.AngularClip

/-- Uniform probability on the first quadrant. -/
def angle : Measure ℝ :=
  ENNReal.ofReal (2 / π) • volume.restrict (Set.Icc 0 (π / 2))

instance : IsProbabilityMeasure angle where
  measure_univ := by
    rw [angle, smul_apply, Measure.restrict_apply_univ, Real.volume_Icc,
      sub_zero, smul_eq_mul, ← ENNReal.ofReal_mul (by positivity)]
    rw [show (2 : ℝ) / π * (π / 2) = 1 by field_simp, ENNReal.ofReal_one]

/-- Absolute projection of a unit vector onto the axis. -/
def C (θ : ℝ) : ℝ := |cos θ|

/-- Bounded angular weight. -/
def u (θ : ℝ) : ℝ := min 1 (2 * C θ)

/-- Mixed moment of the projection and the weight. -/
def A : ℝ := 1 / 3 + √3 / (2 * π)

/-- Second moment of the angular weight. -/
def B : ℝ := 4 / 3 - √3 / π

theorem C_nonneg (θ : ℝ) : 0 ≤ C θ := abs_nonneg _

theorem u_mem (θ : ℝ) : u θ ∈ Set.Icc (0 : ℝ) 1 :=
  ⟨le_min zero_le_one (mul_nonneg zero_le_two (C_nonneg θ)), min_le_left _ _⟩

@[fun_prop] theorem continuous_C : Continuous C := Real.continuous_cos.abs

@[fun_prop] theorem continuous_u : Continuous u :=
  continuous_const.min (continuous_const.mul continuous_C)

/-- Convert a uniform angular average to a normalized interval integral. -/
theorem integral_angle (f : ℝ → ℝ) :
    (∫ θ, f θ ∂angle) = 2 / π * ∫ θ in (0 : ℝ)..π / 2, f θ := by
  rw [angle, integral_smul_measure, ENNReal.toReal_ofReal (by positivity), smul_eq_mul,
    integral_Icc_eq_integral_Ioc, intervalIntegral.integral_of_le (by positivity)]

private lemma before {θ : ℝ} (h : θ ∈ Set.uIcc (0 : ℝ) (π / 3)) :
    C θ = cos θ ∧ u θ = 1 := by
  rw [Set.uIcc_of_le (by positivity)] at h
  have hc := cos_le_cos_of_nonneg_of_le_pi h.1 (by linarith [pi_pos]) h.2
  rw [cos_pi_div_three] at hc
  have he : C θ = cos θ := abs_of_nonneg (by linarith)
  exact ⟨he, min_eq_left (by rw [he]; linarith)⟩

private lemma after {θ : ℝ} (h : θ ∈ Set.uIcc (π / 3) (π / 2)) :
    C θ = cos θ ∧ u θ = 2 * cos θ := by
  rw [Set.uIcc_of_le (by linarith [pi_pos])] at h
  have hc := cos_le_cos_of_nonneg_of_le_pi (by positivity) (by linarith [h.2, pi_pos]) h.1
  rw [cos_pi_div_three] at hc
  have he : C θ = cos θ :=
    abs_of_nonneg (cos_nonneg_of_mem_Icc ⟨by linarith [h.1, pi_pos], h.2⟩)
  refine ⟨he, ?_⟩
  rw [u, he, min_eq_right (by linarith)]

private lemma split_angle {f : ℝ → ℝ} (hf : Continuous f) :
    (∫ θ, f θ ∂angle) = 2 / π *
      ((∫ θ in (0 : ℝ)..π / 3, f θ) + ∫ θ in π / 3..π / 2, f θ) := by
  rw [integral_angle, intervalIntegral.integral_add_adjacent_intervals
    (hf.intervalIntegrable _ _) (hf.intervalIntegrable _ _)]

/-- The angular correlation of the clipped weight with the absolute cosine. -/
theorem integral_Cu : (∫ θ, C θ * u θ ∂angle) = A := by
  have h₁ : ∀ θ ∈ Set.uIcc (0 : ℝ) (π / 3), C θ * u θ = cos θ := by
    intro θ h
    rw [(before h).1, (before h).2, mul_one]
  have h₂ : ∀ θ ∈ Set.uIcc (π / 3) (π / 2), C θ * u θ = 2 * cos θ ^ 2 := by
    intro θ h
    rw [(after h).1, (after h).2]
    ring
  rw [split_angle (f := fun θ ↦ C θ * u θ) (continuous_C.mul continuous_u),
    intervalIntegral.integral_congr h₁,
    intervalIntegral.integral_congr h₂, intervalIntegral.integral_const_mul,
    integral_cos, integral_cos_sq, sin_zero, cos_pi_div_two, cos_pi_div_three,
    sin_pi_div_three, A]
  field_simp
  ring

/-- The mean squared size of the clipped angular weight. -/
theorem integral_u_sq : (∫ θ, u θ ^ 2 ∂angle) = B := by
  have h₁ : ∀ θ ∈ Set.uIcc (0 : ℝ) (π / 3), u θ ^ 2 = 1 := by
    intro θ h
    rw [(before h).2, one_pow]
  have h₂ : ∀ θ ∈ Set.uIcc (π / 3) (π / 2), u θ ^ 2 = 4 * cos θ ^ 2 := by
    intro θ h
    rw [(after h).2]
    ring
  rw [split_angle (f := fun θ ↦ u θ ^ 2) (continuous_u.pow 2),
    intervalIntegral.integral_congr h₁,
    intervalIntegral.integral_congr h₂, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const, smul_eq_mul, integral_cos_sq, cos_pi_div_two,
    cos_pi_div_three, sin_pi_div_three, B]
  field_simp
  ring

end Chaos.AngularClip
