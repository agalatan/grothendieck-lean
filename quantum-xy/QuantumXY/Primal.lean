import QuantumXY.Diagonal
import QuantumXY.Perturb
import QuantumXY.Series

/-! An optimum and its complementary dual exist on every loopless graph
with positive vertex masses. Only primal accuracy is needed for the score. -/
noncomputable section
namespace QuantumXY.Graph
variable {V : Type*} [Fintype V] (G : Graph V)

/-- The graph and the desired tolerance determine this predicate without
reference to any quantum state, dual certificate or rounding outcome. -/
def Primal (v : V → EuclideanSpace ℝ V) (ε : ℝ) : Prop :=
  (∀ i, ‖v i‖ = 1) ∧ ∀ u : V → EuclideanSpace ℝ V, (∀ i, ‖u i‖ = 1) →
    G.arc (corr u) - G.arc (corr v) ≤ ε

theorem exists_dual (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0) :
    ∃ w : V → EuclideanSpace ℝ V, G.Dual (G.localX w) w := by
  obtain ⟨w,hw,best⟩ := G.exists_max
  exact ⟨w,G.psd_dual hμ loopless hw (G.optimal_psd hw best)⟩

theorem exists_primal {ε : ℝ} (hε : 0 ≤ ε) : ∃ v, G.Primal v ε := by
  obtain ⟨w,hw,best⟩ := G.exists_max
  exact ⟨w,hw,fun v hv => (sub_nonpos.mpr (best v hv)).trans hε⟩

end QuantumXY.Graph
