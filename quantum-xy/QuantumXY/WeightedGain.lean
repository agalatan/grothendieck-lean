import QuantumXY.SpectralArc
import QuantumXY.Deficit

/-! Spectral lower bound on the profit of the matching chosen with
nonnegative scores. The retained edges have positive singlet excess. -/
noncomputable section
namespace QuantumXY.Pauli

variable {V H R : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup R] [InnerProductSpace ℝ R] (P : Pauli V H) (G : Graph V)
  {ψ : H} {g : V → R} {σ : V → V → ℝ} {b : Matching G}

/-- A maximum-profit matching dominates the mean score times the
positive singlet excess of any quantum state. -/
theorem singlet_profit (loopless : ∀ i, G.q i i = 0)
    (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g)
    (hn : ∀ i j, 0 ≤ σ i j) (hsym : ∀ i j, σ i j = σ j i)
    (best : ∀ a : Matching G, a.profit σ ≤ b.profit σ) :
    G.arc (fun i j ↦ σ i j * Refined.singlet (corr g i j) (P.z ψ i j)) ≤ b.profit σ := by
  let keep := fun i j ↦ if 0 < 2*corr g i j + P.z ψ i j - 1 then (1 : ℝ) else 0
  have sym (i j : V) : keep i j = keep j i := by
    unfold keep corr z
    rw [real_inner_comm (g i),real_inner_comm (P.J i ψ)]
  have bin (i j : V) : keep i j = 0 ∨ keep i j = 1 := by
    unfold keep
    split <;> simp
  have he (i j : V) : keep i j * σ i j * (-inner ℝ ψ (P.pair ψ i j) + P.z ψ i j - 1) =
      2 * (σ i j * Refined.singlet (corr g i j) (P.z ψ i j)) := by
    rw [P.expectation hg]
    unfold keep Refined.singlet
    split
    · rename_i h
      rw [max_eq_right (by linarith : 0 ≤ (2*corr g i j + P.z ψ i j - 1)/2)]
      ring
    · rename_i h
      rw [max_eq_left (by linarith : (2*corr g i j + P.z ψ i j - 1)/2 ≤ 0)]
      ring
  have h := P.spectral_profit G loopless hn hsym best hψ keep sym bin
  simp only [he,Graph.arc_mul] at h
  exact le_of_mul_le_mul_left h (by norm_num : (0 : ℝ) < 2)

end QuantumXY.Pauli
