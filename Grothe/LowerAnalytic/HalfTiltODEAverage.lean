import Grothe.LowerAnalytic.HalfTiltODELift

/-!
# Integrating the signed errors over the projection angle

Keep the zeroth angular moment of each weight in its error bound. In
particular, the two complementary projections share a single mass budget.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Real Set MeasureTheory

noncomputable section

def weight : Axis → ℝ → ℝ
  | .mass, _ => 1
  | .sin, x => sin x^2
  | .cos, x | .second, x => cos x^2

def verticalMoment : Axis → ℝ → ℕ → ℝ
  | .second => secondColumn
  | _ => column

def sample (j : Axis) (w : ℝ) (k : ℕ) (x : ℝ) : ℝ :=
  weight j x / π * verticalMoment j ((w*cos x)^2) k

def average (j : Axis) (w : ℝ) (f : ℝ → ℝ) : ℝ :=
  ∫ x in Ioc (0 : ℝ) π, weight j x / π * f ((w*cos x)^2)

theorem sample_moment (j : Axis) (w : ℝ) (k : ℕ) :
    IntegrableOn (sample j w k) (Ioc 0 π) ∧
    (∫ x in Ioc (0 : ℝ) π, sample j w k x) = moment j w k := by
  have hc : Continuous (fun x ↦ ratio ((w*cos x)^2)) := angle_cont w
  constructor
  · have hh : Continuous (sample j w k) := by
      cases j <;> unfold sample <;>
        simp only [weight, verticalMoment, column, secondColumn] <;> fun_prop
    exact hh.integrableOn_Icc.mono_set Ioc_subset_Icc_self
  cases j
  · have he : sample .mass w k = fun x ↦ 2 * (beta k : ℝ) / π * angle w x^(k+1) := by
      funext x
      simp only [sample, weight, verticalMoment, column, angle]
      ring
    rw [he, integral_const_mul, moment, C]
    ring
  · have he : sample .sin w k = fun x ↦
        2 * (beta k : ℝ) / π * (sin x^2 * angle w x^(k+1)) := by
      funext x
      simp only [sample, weight, verticalMoment, column, angle]
      ring
    rw [he, integral_const_mul, moment, S]
    ring
  · have he : sample .cos w k = fun x ↦
        2 * (beta k : ℝ) / π * (cos x^2 * angle w x^(k+1)) := by
      funext x
      simp only [sample, weight, verticalMoment, column, angle]
      ring
    rw [he, integral_const_mul, moment, ← cos_angle_integral]
    ring
  · have he : sample .second w k = fun x ↦
        8 * (beta k : ℝ) / π / (2*(k : ℝ)+3) * (cos x^2 * angle w x^(k+1)) := by
      funext x
      simp only [sample, weight, verticalMoment, secondColumn, angle]
      ring
    rw [he, integral_const_mul, moment, ← cos_angle_integral]
    ring

private theorem factor_out (j : Axis) (w x : ℝ) (p : Coeff) (k : ℕ) :
    blend (fun i ↦ sample j w i x) p k =
      weight j x / π * blend (verticalMoment j ((w*cos x)^2)) p k := by
  induction p generalizing k with
  | nil => simp [blend]
  | cons a p ih => rw [blend, ih, blend, sample]; ring

theorem average_error (j : Axis) (w : ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f (Ici 0))
    {p : Coeff} {ε : ℝ} (h : ∀ v, 0 ≤ v →
      |f v - blend (verticalMoment j v) p 0| ≤ ε * verticalMoment j v 0) :
    |average j w f - blend (moment j w) p 0| ≤ ε * moment j w 0 := by
  have hc := hf.comp_continuous (by fun_prop : Continuous (fun x ↦ (w*cos x)^2))
    (fun x ↦ mem_Ici.mpr (sq_nonneg (w*cos x)))
  have hw : Continuous (fun x ↦ weight j x) := by cases j <;> simp only [weight] <;> fun_prop
  have hi : Continuous (fun x ↦ weight j x / π * f ((w*cos x)^2)) :=
    (hw.div_const π).mul hc
  apply blend_error (sample j w) (moment j w) (sample_moment j w)
    (hi.integrableOn_Icc.mono_set Ioc_subset_Icc_self)
  intro x
  have hx : 0 ≤ weight j x / π := by cases j <;> simp only [weight] <;> positivity
  rw [factor_out, ← mul_sub, abs_mul, abs_of_nonneg hx, sample, mul_left_comm ε]
  exact mul_le_mul_of_nonneg_left (h _ (sq_nonneg _)) hx

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
