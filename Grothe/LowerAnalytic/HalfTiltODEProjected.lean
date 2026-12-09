import Grothe.LowerAnalytic.HalfTiltODEReference
import Grothe.LowerAnalytic.HalfTiltSliceByParts
import Grothe.LowerAnalytic.HalfTiltSliceThreshold

/-!
# The angular reference and both first variations

The unknown segment primitive occurs in all three projections. Integrating
the same cosine-squared term by parts replaces it everywhere by the
sine-squared marginal. This leaves exactly the four certified weights.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open MeasureTheory Holomorphic SliceParam Real Set

noncomputable section

variable {P : SliceParam}

def traced (h : P.Good) (w : ℝ) (i : Axis) (x : ℝ) :=
  weight i x / π * target h i ((w*cos x)^2)

private theorem traced_int (h : P.Good) (w : ℝ) (i : Axis) :
    IntegrableOn (traced h w i) (Ioc 0 π) := by
  have hc := (target_continuous h i).comp_continuous
    (by fun_prop : Continuous (fun x ↦ (w*cos x)^2)) (fun x ↦ mem_Ici.mpr (sq_nonneg (w*cos x)))
  have hw : Continuous (fun x ↦ weight i x) := by cases i <;> simp only [weight] <;> fun_prop
  exact ((hw.div_const π).mul hc).integrableOn_Icc.mono_set Ioc_subset_Icc_self

theorem projected_value (h : P.Good) (hi : Integrable P.coord gaussC)
    (w u v : ℝ) (p q j : Profile)
    (hj : ∀ t, 0 ≤ t → j.h t + 2*t*j.d t = h.marginal t)
    (hp : ∀ t, 0 ≤ t → p.h t = h.project P.invSq t / π - j.h t/2)
    (hq : ∀ t, 0 ≤ t → q.h t = √2 * h.transverse P.widthWeight t / π - P.rho*j.h t/2) :
    (∫ x in Ioc (0 : ℝ) π, ∫ z, |P.coord z + w*cos x| ∂gaussC) +
    (∫ x in Ioc (0 : ℝ) π, cos x * (u * (-2*(w*cos x)*p.h ((w*cos x)^2)) +
      v * (-2*(w*cos x)*q.h ((w*cos x)^2)))) = referenceValue h w u v := by
  let J := fun x ↦ cos x^2 * j.h ((w*cos x)^2)
  have hc : Continuous j.h := continuous_iff_continuousAt.mpr fun t ↦ (j.first t).continuousAt
  have hJ : IntegrableOn J (Ioc (0 : ℝ) π) :=
    (show Continuous J by unfold J; fun_prop).integrableOn_Icc.mono_set Ioc_subset_Icc_self
  have he : (∫ x in Ioc (0 : ℝ) π, J x) = 2 * ∫ x in Ioc (0 : ℝ) π, traced h w .sin x := by
    rw [show (∫ x in Ioc (0 : ℝ) π, J x) = _ from h.marginal_angle j hj w, ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
    simp only [traced, weight, target, Good.marginal]
    ring
  let a := 2*w*(u/2+v*P.rho/2)
  let b := -2*w*u
  let c := -2*w*v*√2
  have h₀ (x : ℝ) : (∫ z, |P.coord z + w*cos x| ∂gaussC) =
      2 * traced h w .mass x + (2*w^2) * J x := by
    rw [h.absolute_eq hi j hj]
    simp only [traced, weight, target, Good.edgeMass, J]
    ring
  have h₁ (x : ℝ) :
      cos x * (u * (-2*(w*cos x)*p.h ((w*cos x)^2)) + v * (-2*(w*cos x)*q.h ((w*cos x)^2))) =
      (a * J x + b * traced h w .cos x) + c * traced h w .second x := by
    rw [hp _ (sq_nonneg _), hq _ (sq_nonneg _)]
    simp only [traced, weight, target, J, a, b, c]
    ring
  have hb := (traced_int h w .cos).const_mul b
  have hab : IntegrableOn (fun x ↦ a * J x + b * traced h w .cos x) (Ioc 0 π) :=
    (hJ.const_mul a).add hb
  simp_rw [h₀, h₁]
  rw [integral_add ((traced_int h w .mass).const_mul 2) (hJ.const_mul (2*w^2)),
    integral_add hab ((traced_int h w .second).const_mul c), integral_add (hJ.const_mul a) hb]
  simp only [integral_const_mul, he]
  change _ = 2 * (∫ x in Ioc (0 : ℝ) π, traced h w .mass x) +
    4*w^2 * (∫ x in Ioc (0 : ℝ) π, traced h w .sin x) +
    u * (2*w*((∫ x in Ioc (0 : ℝ) π, traced h w .sin x) -
      ∫ x in Ioc (0 : ℝ) π, traced h w .cos x)) +
    v * (2*w*(P.rho*(∫ x in Ioc (0 : ℝ) π, traced h w .sin x) -
      √2 * ∫ x in Ioc (0 : ℝ) π, traced h w .second x))
  dsimp only [a,b,c]
  ring

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
