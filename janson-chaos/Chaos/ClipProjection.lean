import Chaos.ClipVariational
import Chaos.ClipAngle

/-!
# An angular majorant on a half-turn

The clipped cosine weight has explicit moments on one quadrant. Reflection
and periodicity turn its variational inequality into a rotation-invariant
estimate for a pair of real numbers.

Agent-ID: codex-a6e3 · #1251
-/

open MeasureTheory Real

noncomputable section

namespace Chaos.AngularClip

theorem A_pos : 0 < A := by unfold A; positivity

theorem B_pos : 0 < B := by
  unfold B
  rw [sub_pos, div_lt_iff₀ pi_pos]
  have h : √3 < (2 : ℝ) := by norm_num [Real.sqrt_lt' (by norm_num : (0 : ℝ) < 2)]
  linarith [Real.pi_gt_three]

private theorem angle_int {f : ℝ → ℝ} (hf : Continuous f) :
    Integrable f angle :=
  (hf.integrableOn_Icc (a := 0) (b := π / 2)).smul_measure ENNReal.ofReal_ne_top

/-- The angular weight `min 1 (2 * |cos θ|)` gives a completely explicit
bound on the first quadrant. -/
theorem cos_clipping {r : ℝ} (hr : 0 ≤ r) :
    B * clip r ≤ ∫ θ, clip (B / A * r * C θ) ∂angle :=
  angular_clipping A_pos hr u_mem (angle_int (continuous_C.mul continuous_u))
    (angle_int (continuous_u.pow 2)) (angle_int (by fun_prop)) integral_Cu integral_u_sq

private theorem half_turn (r : ℝ) :
    (∫ θ in (0 : ℝ)..π, clip (B / A * r * C θ)) =
      π * ∫ θ, clip (B / A * r * C θ) ∂angle := by
  let f (θ : ℝ) := clip (B / A * r * C θ)
  have hc : Continuous f := by unfold f; fun_prop
  have href : (∫ θ in (0 : ℝ)..π / 2, f θ) = ∫ θ in π / 2..π, f θ := by
    have h (θ : ℝ) : f θ = f (π - θ) := by simp [f, C, Real.cos_pi_sub]
    calc
      _ = ∫ θ in (0 : ℝ)..π / 2, f (π - θ) :=
        intervalIntegral.integral_congr fun θ _ ↦ h θ
      _ = _ := by
        rw [intervalIntegral.integral_comp_sub_left f π, sub_zero,
          show π - π / 2 = π / 2 by ring]
  change (∫ θ in (0 : ℝ)..π, f θ) = π * ∫ θ, f θ ∂angle
  rw [integral_angle, ← intervalIntegral.integral_add_adjacent_intervals
    (hc.intervalIntegrable 0 (π / 2)) (hc.intervalIntegrable (π / 2) π), ← href]
  field_simp
  ring

/-- Integrating real projections over any half-turn majorizes the radial clip.
The input pair has no symmetry or independence requirements. -/
theorem projection_clipping (x y t : ℝ) :
    π * (B * clip (√(x ^ 2 + y ^ 2))) ≤
      ∫ θ in (0 : ℝ)..π, clip (B / A * |cos (θ + t) * x - sin (θ + t) * y|) := by
  let z : ℂ := ⟨x, y⟩
  have hx : ‖z‖ * cos z.arg = x := Complex.norm_mul_cos_arg z
  have hy : ‖z‖ * sin z.arg = y := Complex.norm_mul_sin_arg z
  have hz : ‖z‖ = √(x ^ 2 + y ^ 2) := by
    rw [Complex.norm_def, Complex.normSq_mk]
    ring_nf
  let f (θ : ℝ) := clip (B / A * ‖z‖ * C θ)
  have hp : Function.Periodic f π := fun θ ↦ by simp [f, C, cos_add_pi]
  have he (θ : ℝ) :
      clip (B / A * |cos (θ + t) * x - sin (θ + t) * y|) = f (θ + (t + z.arg)) := by
    have hid : cos (θ + t) * x - sin (θ + t) * y = ‖z‖ * cos (θ + (t + z.arg)) := by
      rw [← add_assoc, Real.cos_add (θ + t) z.arg]
      linear_combination -cos (θ + t) * hx + sin (θ + t) * hy
    rw [hid, abs_mul, abs_of_nonneg (norm_nonneg _), ← mul_assoc]
    rfl
  have hshift := hp.intervalIntegral_add_eq (t + z.arg) 0
  rw [zero_add] at hshift
  simp_rw [he]
  rw [intervalIntegral.integral_comp_add_right f (t + z.arg), zero_add, add_comm π, hshift]
  unfold f
  rw [half_turn, ← hz]
  exact mul_le_mul_of_nonneg_left (cos_clipping (norm_nonneg z)) pi_pos.le

end Chaos.AngularClip
