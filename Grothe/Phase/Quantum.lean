-- Grothe/Phase/Quantum.lean
import Grothe.Phase.Columns
import Grothe.Phase.Unitary

/-!
# Equality of the commuting and scalar bounds

The payoff uses the first mixed moment of two phase outcomes. For Alice's
two settings, the commuting-operator and scalar models have the same upper
bounds. A scalar strategy is already a strategy on the complex line.
-/

namespace Grothe.Phase

open scoped ComplexConjugate

/-- The commuting-operator payoff is bounded by the scalar optimum.
This also holds for matrix coefficients between distinct unit vectors. -/
theorem quantum_le {n : ℕ} (A : Fin 2 → Fin n → ℂ)
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (U : Fin 2 → H ≃ₗᵢ[ℂ] H) (B : Fin n → H ≃ₗᵢ[ℂ] H)
    (hc : ∀ i j, Function.Commute (U i) (B j))
    (x y : H) (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    ‖∑ i, ∑ j, A i j * inner ℂ (U i x) (B j y)‖ ≤ Statement.scalarOpt A := by
  rw [Fin.sum_univ_two, ← Finset.sum_add_distrib]
  refine commuting_bound (A 0) (A 1) ?_ (U 0) (U 1) B (hc 0) (hc 1) x y hx hy
  intro w hw
  simpa only [mul_one] using columns A (u := 1) norm_one hw

private noncomputable def rotation (z : ℂ) (hz : ‖z‖ = 1) : ℂ ≃ₗᵢ[ℂ] ℂ where
  toFun x := z * x
  invFun x := conj z * x
  left_inv x := by
    change conj z * (z * x) = x
    rw [← mul_assoc, mul_comm (conj z), Complex.mul_conj', hz]; simp
  right_inv x := by
    change z * (conj z * x) = x
    rw [← mul_assoc, Complex.mul_conj', hz]; simp
  map_add' x y := mul_add z x y
  map_smul' c x := mul_left_comm z c x
  norm_map' x := by change ‖z * x‖ = ‖x‖; rw [norm_mul, hz, one_mul]

/-- Every scalar bound is a commuting-operator bound and conversely.
No dimension, completeness, or same-party commutation hypothesis is imposed. -/
theorem commuting_iff {n : ℕ} (A : Fin 2 → Fin n → ℂ) (C : ℝ) :
    Statement.scalarOpt A ≤ C ↔
      ∀ (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H]
        (U : Fin 2 → H ≃ₗᵢ[ℂ] H) (B : Fin n → H ≃ₗᵢ[ℂ] H),
        (∀ i j, Function.Commute (U i) (B j)) →
        ∀ ψ : H, ‖ψ‖ = 1 → ‖∑ i, ∑ j, A i j * inner ℂ (U i ψ) (B j ψ)‖ ≤ C := by
  constructor
  · intro h H _ _ U B hc ψ hψ
    exact (quantum_le A U B hc ψ ψ hψ hψ).trans h
  · intro h
    refine csSup_le (scalarSet_nonempty A) ?_
    rintro _ ⟨ε, δ, hε, hδ, rfl⟩
    have hc (i j) : Function.Commute (rotation (ε i) (hε i)) (rotation (δ j) (hδ j)) :=
      fun x => mul_left_comm (ε i) (δ j) x
    have h₁ := h ℂ (fun i => rotation (ε i) (hε i)) (fun j => rotation (δ j) (hδ j))
      hc 1 norm_one
    have rot (z : ℂ) (hz : ‖z‖ = 1) : rotation z hz 1 = z := mul_one z
    simpa only [rot, RCLike.inner_apply'] using h₁

end Grothe.Phase
