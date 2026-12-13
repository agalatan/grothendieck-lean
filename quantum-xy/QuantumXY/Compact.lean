import QuantumXY.SDP
import Mathlib.Analysis.InnerProductSpace.ProdL2

/-! Compact attainment of the vector program in dimension at most the number
of vertices. The span of any family of vectors fits in this space. -/
noncomputable section
namespace QuantumXY.Graph
open Module

variable {V H : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]

/-- Every finite Gram matrix can be realized in the fixed ambient space. -/
theorem compress (x : V → H) :
    ∃ z : V → EuclideanSpace ℝ V, (∀ i, ‖z i‖ = ‖x i‖) ∧
      ∀ i j, inner ℝ (z i) (z j) = inner ℝ (x i) (x j) := by
  classical
  let S := Submodule.span ℝ (Set.range x)
  let a : V → S := fun i => ⟨x i,Submodule.subset_span (Set.mem_range_self i)⟩
  have : FiniteDimensional ℝ S := FiniteDimensional.span_of_finite ℝ (Set.finite_range x)
  let b := stdOrthonormalBasis ℝ S
  have hd : finrank ℝ S ≤ Fintype.card V := finrank_range_le_card x
  obtain ⟨e⟩ := Function.Embedding.nonempty_of_card_le
    (show Fintype.card (Fin (finrank ℝ S)) ≤ Fintype.card V by simpa using hd)
  let u := (EuclideanSpace.basisFun V ℝ) ∘ e
  have hu : Orthonormal ℝ u := (EuclideanSpace.basisFun V ℝ).orthonormal.comp e e.injective
  let z := fun i => ∑ k, inner ℝ (b k) (a i) • u k
  have hz : ∀ i j, inner ℝ (z i) (z j) = inner ℝ (x i) (x j) := by
    intro i j
    unfold z
    rw [hu.inner_sum (fun k => inner ℝ (b k) (a i)) (fun k => inner ℝ (b k) (a j))]
    change _ = inner ℝ (a i) (a j)
    simpa only [conj_trivial, real_inner_comm (a i)] using b.sum_inner_mul_inner (a i) (a j)
  refine ⟨z,fun i => ?_,hz⟩
  have hh := hz i i
  rw [real_inner_self_eq_norm_sq,real_inner_self_eq_norm_sq] at hh
  nlinarith [norm_nonneg (z i),norm_nonneg (x i)]

variable (G : Graph V)

/-- The compact vector program attains its maximum. -/
theorem exists_max :
    ∃ w : V → EuclideanSpace ℝ V, (∀ i, ‖w i‖ = 1) ∧
      ∀ v : V → EuclideanSpace ℝ V, (∀ i, ‖v i‖ = 1) →
        G.arc (corr v) ≤ G.arc (corr w) := by
  let C := {v : V → EuclideanSpace ℝ V | ∀ i, ‖v i‖ = 1}
  have hc : IsCompact C := by
    simpa only [Metric.mem_sphere,dist_zero_right] using
      isCompact_pi_infinite (s := fun _ : V => Metric.sphere (0 : EuclideanSpace ℝ V) 1)
        (fun _ => isCompact_sphere _ _)
  have hn : C.Nonempty :=
    ⟨EuclideanSpace.basisFun V ℝ,(EuclideanSpace.basisFun V ℝ).orthonormal.1⟩
  have ht : Continuous (fun v : V → EuclideanSpace ℝ V => G.arc (corr v)) := by
    unfold arc mean corr
    fun_prop
  obtain ⟨w, hw, hmax⟩ := hc.exists_isMaxOn hn ht.continuousOn
  exact ⟨w,hw,fun v hv => hmax (show v ∈ C from hv)⟩

end QuantumXY.Graph
