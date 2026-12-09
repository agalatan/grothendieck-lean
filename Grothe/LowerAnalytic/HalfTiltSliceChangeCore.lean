import Grothe.LowerAnalytic.HalfTiltSliceDerivative
import Mathlib.Analysis.Calculus.FDeriv.Mul
import Mathlib.LinearAlgebra.Complex.Determinant
import Mathlib.MeasureTheory.Function.Jacobian
import Mathlib.MeasureTheory.Measure.Lebesgue.Complex

/-!
# Real Jacobian of the visible cubic

The map multiplies a complex input of squared radius t by A(t). Its real derivative
has radial eigenvalue B(t) and tangential eigenvalue A(t), including at zero.
The area formula transports integrability and the integral together.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open MeasureTheory Set

noncomputable section

variable {P : SliceParam}

private def forward (P : SliceParam) (z : ℂ) : ℂ := P.A (Complex.normSq z) • z

private def differential (P : SliceParam) (z : ℂ) : ℂ →L[ℝ] ℂ :=
  P.A (Complex.normSq z) • ContinuousLinearMap.id ℝ ℂ +
    ((P.b : ℝ) • (z.re • Complex.reCLM + z.re • Complex.reCLM +
      (z.im • Complex.imCLM + z.im • Complex.imCLM))).smulRight z

private theorem forward_deriv (P : SliceParam) (z : ℂ) :
    HasFDerivAt P.forward (P.differential z) z := by
  have hr : HasFDerivAt Complex.re Complex.reCLM z := Complex.reCLM.hasFDerivAt
  have hi : HasFDerivAt Complex.im Complex.imCLM z := Complex.imCLM.hasFDerivAt
  have hn := (hr.mul hr).add (hi.mul hi)
  exact ((hn.const_mul (P.b : ℝ)).const_add (P.a : ℝ)).smul (hasFDerivAt_id (𝕜 := ℝ) z)

private theorem differential_det (P : SliceParam) (z : ℂ) :
    (P.differential z).det = P.A (Complex.normSq z) * P.B (Complex.normSq z) := by
  rw [ContinuousLinearMap.det, ← LinearMap.det_toMatrix Complex.basisOneI, Matrix.det_fin_two]
  simp [LinearMap.toMatrix_apply, Complex.coe_basisOneI, Complex.coe_basisOneI_repr,
    differential, Complex.normSq_apply, A, B]
  ring

theorem Good.inverse_nonneg (h : P.Good) (w : ℂ) :
    0 ≤ h.order.symm (Complex.normSq w) := by
  rw [← h.level_strict.le_iff_le, level_zero]
  exact (Complex.normSq_nonneg w).trans_eq (h.order.apply_symm_apply _).symm

theorem Good.inverse_normSq (h : P.Good) (w : ℂ) :
    Complex.normSq (w / (P.A (h.order.symm (Complex.normSq w)) : ℂ)) =
      h.order.symm (Complex.normSq w) := by
  let t := h.order.symm (Complex.normSq w)
  have ht : 0 ≤ t := h.inverse_nonneg w
  have he : Complex.normSq w = t * P.A t ^ 2 := by
    have hh : P.level t = Complex.normSq w := h.order.apply_symm_apply _
    rw [level, max_eq_left ht] at hh
    exact hh.symm
  have ha := h.A_pos ht
  change Complex.normSq (w / (P.A t : ℂ)) = t
  rw [Complex.normSq_div, Complex.normSq_ofReal, he]
  field_simp

private theorem inverse_forward (h : P.Good) (z : ℂ) :
    h.order.symm (Complex.normSq (P.forward z)) = Complex.normSq z := by
  have he : Complex.normSq (P.forward z) = h.order (Complex.normSq z) := by
    change Complex.normSq (P.forward z) = P.level (Complex.normSq z)
    rw [forward, Complex.real_smul, Complex.normSq_mul, Complex.normSq_ofReal,
      level, max_eq_left (Complex.normSq_nonneg z)]
    unfold A
    ring
  rw [he, h.order.symm_apply_apply]

private theorem forward_bijective (h : P.Good) : Function.Bijective P.forward := by
  let G (w : ℂ) := w / (P.A (h.order.symm (Complex.normSq w)) : ℂ)
  have hl : Function.LeftInverse G P.forward := by
    intro z
    have ha := h.A_pos (Complex.normSq_nonneg z)
    dsimp only [G]
    rw [inverse_forward h, forward, Complex.real_smul, mul_div_cancel_left₀]
    exact_mod_cast ha.ne'
  have hr : Function.RightInverse G P.forward := by
    intro w
    have ha := h.A_pos (h.inverse_nonneg w)
    dsimp only [G, forward]
    rw [h.inverse_normSq, Complex.real_smul, mul_div_cancel₀]
    exact_mod_cast ha.ne'
  exact ⟨hl.injective, hr.surjective⟩

/-- Substitution by the visible cubic in planar Lebesgue measure. -/
theorem Good.volume_change (h : P.Good) {G : ℂ → ℝ} (hi : Integrable G) :
    let T := fun w : ℂ ↦
      let t := h.order.symm (Complex.normSq w)
      P.jac t * G (w / (P.A t : ℂ))
    Integrable T ∧ (∫ z, G z) = ∫ w, T w := by
  intro T
  have hd : ∀ z ∈ (univ : Set ℂ), HasFDerivWithinAt P.forward (P.differential z) univ z :=
    fun z _ ↦ (P.forward_deriv z).hasFDerivWithinAt
  obtain ⟨hinj, hsurj⟩ := forward_bijective h
  have he (z : ℂ) : |(P.differential z).det| • T (P.forward z) = G z := by
    have ha := h.A_pos (Complex.normSq_nonneg z)
    have hb := h.B_pos (Complex.normSq_nonneg z)
    have ha' : (P.A (Complex.normSq z) : ℂ) ≠ 0 := by exact_mod_cast ha.ne'
    dsimp only [T]
    rw [inverse_forward h, differential_det, abs_of_pos (mul_pos ha hb), forward,
      Complex.real_smul, mul_div_cancel_left₀ _ ha', jac, smul_eq_mul, mul_inv_cancel_left₀
        (mul_pos ha hb).ne']
  have hi' := integrableOn_image_iff_integrableOn_abs_det_fderiv_smul volume
    MeasurableSet.univ hd hinj.injOn T
  have he' := integral_image_eq_integral_abs_det_fderiv_smul volume
    MeasurableSet.univ hd hinj.injOn T
  simp only [image_univ, hsurj.range_eq, integrableOn_univ, Measure.restrict_univ, he] at hi' he'
  exact ⟨hi'.mpr hi, he'.symm⟩

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
