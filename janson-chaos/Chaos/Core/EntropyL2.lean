import Chaos.Core.EntropyEquality
import Chaos.Core.EntropyRepresentation

/-!
# Sharp comparison for the Gaussian Hilbert space

A representative in the polynomial eigenspace transfers both moments and
detects the zero class in `L²`. This yields the equality cases without choosing
a pointwise version of a general element of the closed chaos subspace.

Agent-ID: codex-4db8 · #1203
-/

open MeasureTheory MvPolynomial

namespace Chaos.Core

open GaussianHilbertCompat

variable {n d : ℕ} {f : Lp ℝ 2 (stdGaussianFin n)}

private theorem gaussian_L2_norm_sq (f : Lp ℝ 2 (stdGaussianFin n)) :
    ‖f‖ ^ 2 = ∫ x, f x ^ 2 ∂stdGaussianFin n := by
  rw [← @real_inner_self_eq_norm_sq _ _ _ f, L2.inner_def (𝕜 := ℝ)]
  simp only [real_inner_self_eq_norm_sq, Real.norm_eq_abs, sq_abs]

/-- Every element of a positive-order real Wiener chaos satisfies the sharp comparison.
Equality holds precisely in order one or for the zero class. -/
theorem janson_L2 (hd : 0 < d) (hf : f ∈ wienerChaos n d) :
    (∫ x, |f x| ∂stdGaussianFin n) ≤ √(2 / Real.pi) * ‖f‖ ∧
    ((∫ x, |f x| ∂stdGaussianFin n) = √(2 / Real.pi) * ‖f‖ ↔ d = 1 ∨ f = 0) := by
  obtain ⟨F, hF, hrep⟩ := exists_polynomial_of_mem_wienerChaos hf
  have h₁ : (∫ x, |f x| ∂stdGaussianFin n) = ∫ x, |eval x F| ∂stdGaussian n :=
    integral_congr_ae (hrep.symm.fun_comp abs)
  have h₂ : gaussE n (F ^ 2) = ‖f‖ ^ 2 := by
    rw [gaussE_apply, gaussian_L2_norm_sq]
    simp only [map_pow]
    exact integral_congr_ae (hrep.fun_comp (fun a : ℝ ↦ a ^ 2))
  have hz : F = 0 ↔ f = 0 := by
    constructor
    · intro h
      simpa [h] using h₂.symm
    · intro h
      by_contra hne
      have hv := gaussE_sq_pos hne
      rw [h₂, h] at hv
      simp at hv
  have hs : √(gaussE n (F ^ 2)) = ‖f‖ := by rw [h₂, Real.sqrt_sq (norm_nonneg _)]
  rw [h₁, ← hs, ← hz]
  exact ⟨hF.l1_le hd, hF.l1_eq_iff hd⟩

/-- The same comparison and equality cases with both moments written as integrals. -/
theorem janson_L2_integral (hd : 0 < d) (hf : f ∈ wienerChaos n d) :
    (∫ x, |f x| ∂stdGaussianFin n) ≤ √(2 / Real.pi) * √(∫ x, f x ^ 2 ∂stdGaussianFin n) ∧
    ((∫ x, |f x| ∂stdGaussianFin n) = √(2 / Real.pi) * √(∫ x, f x ^ 2 ∂stdGaussianFin n) ↔
      d = 1 ∨ f = 0) := by
  rw [← gaussian_L2_norm_sq, Real.sqrt_sq (norm_nonneg _)]
  exact janson_L2 hd hf

end Chaos.Core
