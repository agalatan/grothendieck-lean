import Chaos.Core.Radial

/-!
# A nonzero phase amplitude in every nonlinear order

The radial gradient identity supplies a real witness. Rescaling its real
coordinates puts it on any positive-scale slice, with zero imaginary inputs.

Agent-ID: codex-8b2f · #1210
-/

open MeasureTheory ProbabilityTheory MvPolynomial

namespace Chaos.Core
noncomputable section

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

/-- The squared gradient of a unit nonlinear chaos differs from its mean somewhere. -/
theorem WienerChaos.exists_gamma_ne (hF : WienerChaos d F) (hd : 1 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    ∃ x : Fin n → ℝ, eval x (gam F F) ≠ (d : ℝ) := by
  by_contra! h
  have heig : ouL F = C (-(d : ℝ)) * F := by rw [hF.eig, map_neg, map_natCast, neg_mul]
  have hm := (Radial.shift_moments n).1
  rw [Radial.shifted, map_sub, (gaussE_isGaussianExpectation n).const] at hm
  have hp : gaussE n (Radial.radius n * gam F F) = gaussE n (C (d : ℝ) * Radial.radius n) := by
    simp only [gaussE_apply, map_mul, eval_C, h, mul_comm (d : ℝ)]
  rw [Radial.radial_gradient heig, ← sq, hv, C_mul_apply, sub_eq_zero.mp hm] at hp
  have hd' : (1 : ℝ) < d := by exact_mod_cast hd
  nlinarith only [hp, hd']

/-- Evaluation on the paired real Gaussian inputs. -/
def phaseSlice (A : (Fin n → ℂ) → ℂ) (a b : ℝ)
    (p : (Fin n → ℝ) × (Fin n → ℝ)) : ℂ :=
  A fun i ↦ (a * p.1 i : ℝ) + Complex.I * (b * p.2 i : ℝ)

/-- Only the real slice is prescribed. Every continuous extension works, even
if the imaginary scale vanishes. -/
theorem WienerChaos.phase_support_pos (hF : WienerChaos d F) (hd : 1 < d)
    (hv : gaussE n (F ^ 2) = 1) {A : (Fin n → ℂ) → ℂ} (hA : Continuous A)
    (hr : ∀ x : Fin n → ℝ, A (fun i ↦ (x i : ℂ)) = ((eval x (gam F F) - (d : ℝ) : ℝ) : ℂ))
    {a : ℝ} (ha : a ≠ 0) (b : ℝ) :
    0 < ((stdGaussian n).prod (stdGaussian n)) (Function.support (phaseSlice A a b)) := by
  let _ : Measure.IsOpenPosMeasure (gaussianReal 0 1) :=
    (gaussianReal_absolutelyContinuous' 0 one_ne_zero).isOpenPosMeasure
  let _ : Measure.IsOpenPosMeasure (stdGaussian n) := by unfold stdGaussian; infer_instance
  have hc : Continuous (phaseSlice A a b) := by unfold phaseSlice; fun_prop
  refine hc.isOpen_support.measure_pos ((stdGaussian n).prod (stdGaussian n)) ?_
  obtain ⟨x, hx⟩ := hF.exists_gamma_ne hd hv
  refine ⟨(fun i ↦ x i / a, 0), ?_⟩
  have he : phaseSlice A a b (fun i ↦ x i / a, 0) = A (fun i ↦ (x i : ℂ)) := by
    unfold phaseSlice
    congr 1
    funext i
    simp only [Pi.zero_apply, mul_zero, Complex.ofReal_zero, add_zero, mul_div_cancel₀ _ ha]
  rw [Function.mem_support, he, hr]
  exact_mod_cast sub_ne_zero.mpr hx

/-- Positive amplitude support persists under integration over any nonzero
scale measure. The real scale need only be nonzero almost everywhere. -/
theorem WienerChaos.phase_support_prod_pos (hF : WienerChaos d F) (hd : 1 < d)
    (hv : gaussE n (F ^ 2) = 1) {A : (Fin n → ℂ) → ℂ} (hA : Continuous A)
    (hr : ∀ x : Fin n → ℝ, A (fun i ↦ (x i : ℂ)) = ((eval x (gam F F) - (d : ℝ) : ℝ) : ℂ))
    {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [NeZero μ]
    {a : Ω → ℝ} (ha : ∀ᵐ q ∂μ, a q ≠ 0) (b : Ω → ℝ) :
    0 < (μ.prod ((stdGaussian n).prod (stdGaussian n)))
      (Function.support fun p ↦ phaseSlice A (a p.1) (b p.1) p.2) := by
  by_contra! h
  have hz : ∀ᵐ p ∂μ.prod ((stdGaussian n).prod (stdGaussian n)),
      phaseSlice A (a p.1) (b p.1) p.2 = 0 := by
    rw [ae_iff]
    exact nonpos_iff_eq_zero.mp h
  obtain ⟨q, hq, hzero⟩ := (ha.and (Measure.ae_ae_of_ae_prod hz)).exists
  exact (hF.phase_support_pos hd hv hA hr hq (b q)).ne' (ae_iff.mp hzero)

end
end Chaos.Core
