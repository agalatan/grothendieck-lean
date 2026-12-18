import QuantumXY.MatchingGain

/-! Arc weights and the incidence relation for disjoint edges. -/
noncomputable section
namespace QuantumXY.Refined

def touch {V : Type*} (e a : V × V) : Prop :=
  a.1 = e.1 ∨ a.1 = e.2 ∨ a.2 = e.1 ∨ a.2 = e.2

variable {V : Type*} [Fintype V] (G : Graph V)

def weight (e : V × V) := G.μ e.1 * G.q e.1 e.2

lemma weight_nonneg (e : V × V) : 0 ≤ weight G e :=
  mul_nonneg (G.μ0 e.1) (G.q0 e.1 e.2)

lemma arc_sum (f : V → V → ℝ) :
    G.arc f = ∑ e : V × V, weight G e * f e.1 e.2 := by
  simp only [Graph.arc,mean,weight,Fintype.sum_prod_type,Finset.mul_sum,mul_assoc]

end QuantumXY.Refined
