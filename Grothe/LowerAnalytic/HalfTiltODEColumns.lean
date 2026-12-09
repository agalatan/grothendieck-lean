import Grothe.LowerAnalytic.HalfTiltODEAverage
import Grothe.LowerAnalytic.HalfTiltRadialError
import Grothe.LowerAnalytic.HalfTiltSliceRadial
import Grothe.LowerAnalytic.HalfTiltSliceTransverse

/-!
# Projection errors at every translation

The inverse level function occurs only in the exact Gaussian integrals.
Its level identity turns the argument of every approximant into the
same rational function of the two squared slice coordinates.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open SliceParam Real Set

def Data.coeff (r : Data) : Axis → Coeff
  | .mass => r.mass
  | .sin => r.jac
  | .cos => r.inv
  | .second => r.width

variable {P : SliceParam}

noncomputable def target (h : P.Good) : Axis → ℝ → ℝ
  | .mass => h.project (fun _ ↦ 1)
  | .sin => h.project P.jac
  | .cos => h.project P.invSq
  | .second => h.transverse P.widthWeight

theorem target_continuous (h : P.Good) (j : Axis) : ContinuousOn (target h j) (Ici 0) := by
  cases j with
  | mass => exact h.project_continuous (.scalar 1)
  | sin => exact h.project_continuous .jac
  | cos => exact h.project_continuous P.inv_raw
  | second => exact fun _ hx ↦
      (h.transverse_deriv P.width_raw P.width'_raw h.width_decays hx).continuousWithinAt

private theorem approximation (h : P.Good) (i j k : ℕ) {p : Coeff}
    (hc : check P.a P.b i j (2*(k+1)+1) p tolerance = true) (f : ℝ → ℝ)
    (hf : ∀ t, f t = (P.A t^i*P.B t^j)⁻¹) {v : ℝ} (hv : 0 ≤ v) (y : ℝ) :
    |h.eval f v y - val p (ratio (v+y^2)) * basis v k y| ≤ (tolerance : ℝ) * basis v k y := by
  let t := h.radius v y
  have ht := h.radius_nonneg hv y
  have ha : 0 < P.a := lt_of_lt_of_le (by norm_num) h.1
  have hb : 0 < P.b := lt_of_lt_of_le (by norm_num) h.2.2.1
  have hz : z P.a P.b t = ratio (v+y^2) := by
    have hh := h.level_radius v y
    rw [level, max_eq_left ht] at hh
    unfold z den ratio
    rw [← hh]
  have he : basis v k y = (√(z P.a P.b t))^(2*(k+1)+1) := by
    rw [pow_succ, pow_mul, sq_sqrt (z_pos _ _ ht).le, hz, mul_comm, basis]
  rw [Good.eval, hf, he, ← hz, ← div_eq_mul_inv]
  exact error_of_check ha hb hc ht

theorem target_error (h : P.Good) (r : Data) (ha : r.a = P.a) (hb : r.b = P.b)
    (hr : r.valid = true) (w : ℝ) (j : Axis) :
    |average j w (target h j) - blend (moment j w) (r.coeff j) 0| ≤
      (tolerance : ℝ) * moment j w 0 := by
  simp only [Data.valid, Bool.and_eq_true, ha, hb] at hr
  obtain ⟨⟨⟨⟨_,h₀⟩,h₁⟩,h₂⟩,h₃⟩ := hr
  apply average_error j w _ (target_continuous h j)
  intro v hv
  cases j with
  | mass =>
    exact column_error hv (h.eval_integrable (.scalar 1) hv)
      (approximation h 0 0 0 h₀ _ (fun t ↦ by simp) hv)
  | sin =>
    exact column_error hv (h.eval_integrable .jac hv)
      (approximation h 1 1 0 h₁ _ (fun t ↦ by simp [jac]) hv)
  | cos =>
    exact column_error hv (h.eval_integrable P.inv_raw hv)
      (approximation h 2 0 0 h₂ _ (fun t ↦ by simp [invSq, sq]) hv)
  | second =>
    exact secondColumn_error hv (h.transverse_int P.width_raw hv)
      (approximation h 3 1 1 h₃ _ (fun t ↦ by
        simp only [widthWeight, invSq, jac, mul_inv, pow_one]
        ring) hv)

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
