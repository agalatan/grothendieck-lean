-- Grothe/Phase/Result.lean
import Grothe.Phase.Quantum
import Grothe.Phase.Rounding
import Grothe.Phase.Sharp

/-!
# Exact uniform loss of the vector relaxation for two-setting phase games

A bound tested against every pair of commuting families of unitaries implies
a bound on the vector optimum. The least possible conversion factor, uniform
in the number of columns, is π/(2√2). The Fourier matrices witness sharpness.
-/

namespace Grothe.Phase

open Real

/-- Conversion from a bound on the quantum score to one on the vector relaxation.
The same shared state is used at every pair of settings. -/
def IsPhaseBound (K : ℝ) : Prop :=
  ∀ (n : ℕ) (A : Fin 2 → Fin n → ℂ) (C : ℝ),
    (∀ (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H]
      (U : Fin 2 → H ≃ₗᵢ[ℂ] H) (B : Fin n → H ≃ₗᵢ[ℂ] H),
      (∀ i j, Function.Commute (U i) (B j)) →
      ∀ ψ : H, ‖ψ‖ = 1 → ‖∑ i, ∑ j, A i j * inner ℂ (U i ψ) (B j ψ)‖ ≤ C) →
    Statement.vectorOpt A ≤ K * C

/-- The factor is attained as a bound and no smaller uniform factor works. -/
theorem phase_relaxation_gap : IsLeast {K : ℝ | IsPhaseBound K} (π / (2 * √2)) := by
  constructor
  · intro n A C h
    exact (two_rows A).trans
      (mul_le_mul_of_nonneg_left ((commuting_iff A C).mpr h) (by positivity))
  · intro K h
    exact sharp fun n A => h n A _ ((commuting_iff A _).mp le_rfl)

end Grothe.Phase
