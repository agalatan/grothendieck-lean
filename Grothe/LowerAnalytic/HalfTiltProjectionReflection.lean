import Grothe.LowerAnalytic.HalfTiltProjectionAngle
import Grothe.LowerAnalytic.HalfTiltSectors
import Grothe.LowerAnalytic.ComplexGaussianSymmetry

/-!
# Reflection of the signed fibre

Conjugating the visible coordinate preserves the real reference projection.
The imaginary part of the quadratic weight changes sign, so it disappears
for every fixed choice of the remote coefficients.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real
open scoped ComplexConjugate

noncomputable section

def projectionOne (a : TiltRow) (s : ℝ) : ℝ :=
  ∫ z, (Complex.normSq z - 1/2) * Real.sign ((Lf a.l a.β z).re + s) ∂gaussC

def projectionTwo (a : TiltRow) (s : ℝ) : ℝ :=
  ∫ z, ((z^2).re / √2 + (a.ρ : ℝ)/2) * Real.sign ((Lf a.l a.β z).re + s) ∂gaussC

def projectionField (a : TiltRow) (u v z : ℂ) : ℂ :=
  u * fB1 z + v * fB2 z + (u + ((a.ρ : ℝ) : ℂ) * conj v) / 2

theorem signed_int {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    {F X : Ω → ℝ} (hi : Integrable F μ) (hm : Measurable X) :
    Integrable (fun z ↦ F z * Real.sign (X z)) μ := by
  refine hi.norm.mono' (hi.1.mul (projection_sign_measurable.comp hm).aestronglyMeasurable) ?_
  filter_upwards with z
  rw [Real.norm_eq_abs, Real.norm_eq_abs, abs_mul]
  exact mul_le_of_le_one_right (abs_nonneg _) (projection_sign_bound _)

theorem projection_one_weight_int :
    Integrable (fun z : ℂ ↦ Complex.normSq z - 1/2) gaussC := by
  convert integrable_fB1.re.add (integrable_const (1/2 : ℝ)) using 1
  funext z
  simp [fB1]
  ring

theorem projection_two_weight_int (a : TiltRow) :
    Integrable (fun z : ℂ ↦ (z^2).re / √2 + (a.ρ : ℝ)/2) gaussC := by
  have hb : Integrable (fun z ↦ (fB2 z).re) gaussC := integrable_fB2.re
  simp only [fB2, Complex.div_ofReal_re] at hb
  exact hb.add (integrable_const _)

theorem projection_reflection (a : TiltRow) (s : ℝ) (u v : ℂ) :
    (∫ z, (projectionField a u v z).re * Real.sign ((Lf a.l a.β z).re + s) ∂gaussC) =
      u.re * projectionOne a s + v.re * projectionTwo a s := by
  let X (z : ℂ) := (Lf a.l a.β z).re + s
  let D (z : ℂ) := (projectionField a u v z).re * Real.sign (X z)
  have hm : Measurable X :=
    ((Complex.continuous_re.comp (continuous_Lf _ _)).add continuous_const).measurable
  have hd : Integrable (projectionField a u v) gaussC :=
    ((integrable_fB1.const_mul u).add (integrable_fB2.const_mul v)).add (integrable_const _)
  have hi : Integrable D gaussC := signed_int hd.re hm
  have hc : MeasurePreserving (fun z : ℂ ↦ conj z) gaussC gaussC :=
    ⟨Complex.continuous_conj.measurable, gaussC_map_conj⟩
  have he : (∫ z, D (conj z) ∂gaussC) = ∫ z, D z ∂gaussC := by
    have hh := integral_map hc.measurable.aemeasurable
      (show AEStronglyMeasurable D (gaussC.map (fun z ↦ conj z)) by rw [gaussC_map_conj]; exact hi.1)
    rw [gaussC_map_conj] at hh
    exact hh.symm
  have h₁ := (signed_int projection_one_weight_int hm).const_mul u.re
  have h₂ := (signed_int (projection_two_weight_int a) hm).const_mul v.re
  change (∫ z, D z ∂gaussC) = _
  apply mul_left_cancel₀ (by norm_num : (2 : ℝ) ≠ 0)
  rw [two_mul]
  nth_rw 2 [← he]
  unfold projectionOne projectionTwo
  have hi' : Integrable (fun z ↦ D (conj z)) gaussC := hc.integrable_comp_of_integrable hi
  dsimp only [X] at h₁ h₂
  rw [← integral_add hi hi', ← integral_const_mul u.re, ← integral_const_mul v.re,
    ← integral_add h₁ h₂, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
  have hx : X (conj z) = X z := by simp [X, Lf]
  simp only [D, hx, projectionField, fB1, fB2, Complex.add_re,
    Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, Complex.div_ofNat_re, Complex.conj_re,
    Complex.normSq_conj, Complex.div_ofReal_re, Complex.div_ofReal_im, ← map_pow, Complex.conj_im]
  unfold X
  ring

end

end Grothe.LowerAnalytic.HalfTilt
