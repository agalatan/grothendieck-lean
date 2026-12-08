import Chaos.Core.ComplexTransfer

/-! # Norm moments of complex polynomials given by two real coordinates -/

open MeasureTheory MvPolynomial

namespace Chaos.Core

/-- Convert the complex norm and its second and fourth moments to real polynomial
expressions. The measure equality allows either standalone statement's Gaussian measure. -/
lemma pair_norm_integrals {d : ℕ} {μ : Measure (Fin d → ℝ)} (hμ : μ = stdGaussian d)
    {Q : (Fin d → ℝ) → ℂ} {a b : MvPolynomial (Fin d) ℝ}
    (hQ : ∀ x, Q x = ⟨eval x a, eval x b⟩) :
    (∫ x, ‖Q x‖ ∂μ = ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂stdGaussian d) ∧
    (∫ x, ‖Q x‖ ^ 2 ∂μ = gaussE d (a ^ 2 + b ^ 2)) ∧
    (∫ x, ‖Q x‖ ^ 4 ∂μ = gaussE d ((a ^ 2 + b ^ 2) ^ 2)) := by
  have hn : ∀ x, ‖Q x‖ ^ 2 = eval x (a ^ 2 + b ^ 2) := fun x ↦ by
    rw [hQ x, Complex.sq_norm, Complex.normSq_mk]
    simp only [map_add, map_mul, sq]
  subst μ
  refine ⟨?_, ?_, ?_⟩
  · simp only [hQ, Complex.norm_def, Complex.normSq_mk, sq]
  · simp only [hn, gaussE_apply]
  · simp only [show (4 : ℕ) = 2 * 2 from rfl, pow_mul, hn, gaussE_apply, map_pow]

end Chaos.Core
