import Grothe.LowerAnalytic.HalfTiltSliceRegular
import Grothe.LowerAnalytic.HalfTiltSliceDeficit
import Grothe.LowerAnalytic.RadialTail.Flow

/-!
# Comparing the two tests on an actual cubic polynomial

The marginal and the rational probe use exactly the same reference flow.
The visible density derivative is the tail integral estimated in Kernel.
Only the marginal parameter and the two physical coefficients occur here.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail

open Real MeasureTheory MvPolynomial ProbabilityTheory
open Grothe.LowerAnalytic.HalfTilt Grothe.LowerAnalytic.HalfTilt.Holomorphic

variable {P : SliceParam} {v c : ℝ} {n : ℕ}

namespace Density

theorem radius_data (h : P.Good) (ha : (P.a:ℝ) = 0.5585678) (hb : (P.b:ℝ) = 0.1428161)
    (hv : 0 ≤ v) :
    Radius v (h.radius v) ∧ h.density v = tail (h.radius v) 0 := by
  have he (y : ℝ) : integrand (h.radius v y) = -2 * h.eval P.slope v y := by
    unfold integrand factor a b SliceParam.Good.eval SliceParam.slope SliceParam.score
      SliceParam.jac SliceParam.A SliceParam.B
    rw [ha,hb]
    simp only [div_eq_mul_inv,← inv_pow,mul_inv]
    ring
  refine ⟨⟨h.radius_nonneg hv,?_,?_⟩,?_⟩
  · intro y
    have hc := h.level_radius v y
    rw [SliceParam.level,max_eq_left (h.radius_nonneg hv y),ha,hb] at hc
    exact hc
  · simp_rw [he]
    exact (h.eval_integrable P.slope_raw hv).const_mul _
  · rw [h.density_project,tail,SliceParam.Good.project]
    simp_rw [he,integral_const_mul]

end Density

theorem coord_integrable (P : SliceParam) : Integrable P.coord gaussC := by
  refine (integrable_gaussC_iff _ P.coord_measurable.aestronglyMeasurable).mpr ?_
  let p : MvPolynomial (Fin 2) ℝ :=
    (C (P.a:ℝ) + C (P.b:ℝ)*Pn)*(X 0*C ((√2)⁻¹:ℝ))
  refine (integrable_eval p).congr (Filter.Eventually.of_forall fun x ↦ ?_)
  dsimp only [p,SliceParam.coord,SliceParam.A]
  rw [map_mul,map_add,map_mul,map_mul,eval_C,eval_C,eval_Pn,eval_X,eval_C]
  have he : (toC x).re = x 0 * (√2)⁻¹ := by
    rw [toC,Complex.div_ofReal_re]
    simp [div_eq_mul_inv]
  rw [he]

def gap (P : SliceParam) (c : ℝ) (F : MvPolynomial (Fin n) ℝ) : ℝ :=
  π*c*((∫ x, (∫ z, |P.coord z/c+x| ∂gaussC) ∂gaussianReal 0 1) -
    ∫ x, (∫ z, |P.coord z/c+eval x F| ∂gaussC) ∂stdGaussian n)

variable (F : MvPolynomial (Fin n) ℝ) (hF : ouL F = -(3*F))
  (hn : (∫ x, eval x F ^ 2 ∂stdGaussian n) = 1)

include hn in
theorem modulus_identity (h : P.Good) (hi : Integrable P.coord gaussC) (hc : 0 < c) :
    let r := Holomorphic.reference F hF
    Integrable (fun z ↦ h.density (r.argument c z)) r.sigma ∧
    gap P c F = c^4/3 * ∫ z, h.density (r.argument c z) ∂r.sigma := by
  obtain ⟨p,hp⟩ := h.marginal_profile
  obtain ⟨D,h₀,h₁,h₂⟩ := h.potential_derivatives hi hc
  have hd (y : ℝ) : HasDerivAt D (-2*c*p.h (c^2*y^2)) y := by
    rw [(hp _ (by positivity)).1]
    exact h₂ y
  obtain ⟨hm,he⟩ := deficit_identity F hF hn p c _ D h.density h₀ h₁ hd
    (fun s hs ↦ (hp s hs).2)
  refine ⟨hm, ?_⟩
  rw [integral_neg,integral_neg] at he
  unfold gap
  linarith only [he]

include hF hn in
theorem cubic_comparison (h : P.Good) (ha : (P.a:ℝ) = 0.5585678)
    (hb : (P.b:ℝ) = 0.1428161) (hc : 0 < c) :
    0 ≤ gap P c F ∧ Probe.expectation (2*c^2) - 690*gap P c F ≤
      ∫ x, Test.reward (c*eval x F) ∂stdGaussian n := by
  let r := Holomorphic.reference F hF
  obtain ⟨hm,hD⟩ := modulus_identity F hF hn h (coord_integrable P) hc
  obtain ⟨hg,hG⟩ := Test.combined_identity F hF hn hc
  have hS (z : Stage (n+1) × ℝ) : 0 ≤ r.argument c z := by
    unfold Flow.argument
    positivity
  have hρ (z : Stage (n+1) × ℝ) := Density.radius_data h ha hb (hS z)
  have he (z : Stage (n+1) × ℝ) : combined (r.argument c z) ≤ 690*h.density (r.argument c z) := by
    rw [(hρ z).2]
    exact Density.bound (hS z) (hρ z).1
  have hb' := integral_mono hg (hm.const_mul 690) he
  rw [integral_const_mul] at hb'
  have hn' : 0 ≤ c^4/3 := by positivity
  refine ⟨?_, ?_⟩
  · rw [hD]
    refine mul_nonneg hn' (integral_nonneg fun z ↦ ?_)
    rw [(hρ z).2]
    exact setIntegral_nonneg measurableSet_Ioi (fun y _ ↦ Density.nonneg ((hρ z).1.pos y))
  · rw [hD]
    linarith only [hG,mul_le_mul_of_nonneg_left hb' hn']

end Grothe.LowerAnalytic.RadialTail
