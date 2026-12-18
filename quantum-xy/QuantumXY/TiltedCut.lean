import QuantumXY.TiltedPacking
import QuantumXY.CutPacking

/-! Specialize the cut packing theorem to the planar correlations. -/
noncomputable section
namespace QuantumXY.Refined

variable {V H R : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup R] [InnerProductSpace ℝ R]

theorem tilted_pack (P : Pauli V H) (G : Graph V) {ψ : H} (hψ : ‖ψ‖ = 1)
    {v : V → R} (hv : ∀ i, ‖v i‖ = 1) (σ : V → V → ℝ) {d : Matching G}
    (best : ∀ b : Matching G, b.profit σ ≤ d.profit σ) :
    G.arc (fun i j => tiltShare (corr v i j) (G.localX v i) (G.localX v j)
      (G.q i j) (G.q j i) * ((1+P.z ψ i j)/2) * σ i j) ≤ d.profit σ := by
  have h := P.cut_pack G hψ (fun i j => 100-89*corr v i j) (tiltWeight_pos hv) σ best
  refine le_trans (le_of_eq ?_) h
  congr 1
  funext i j
  have hsym : corr v j i = corr v i j := by unfold corr; rw [real_inner_comm]
  unfold cutRate tiltShare
  rw [tilt_mean, tilt_mean]
  simp only [hsym]

end QuantumXY.Refined
