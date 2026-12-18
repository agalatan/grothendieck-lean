import QuantumXY.FixedPairs

/-! Transfer dual scores to the matching actually computed from the primal
vectors. Every vertex pays a residual fee at most once in the matching. -/
noncomputable section
namespace QuantumXY.Refined
variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  (G : Graph V) (y : V → ℝ) (v : V → R)

def dualScore (i j : V) :=
  score (corr v i j) (G.q i j) (G.q j i) (y i) (y j)

lemma dualScore_symm (i j : V) : dualScore G y v i j = dualScore G y v j i := by
  unfold dualScore score bid corr
  rw [real_inner_comm (v i),add_comm (cost (y i) / G.q i j)]

private lemma cost_shift (hv : ∀ i, ‖v i‖ = 1) (k : Fin 261) (i j : V) :
    lossK k * (cost (G.localX v i)/G.q i j - cost (y i)/G.q i j) ≤
      δ * (G.err y v i/G.q i j) := by
  have he : 0 ≤ G.err y v i := norm_nonneg _
  have hc : cost (G.localX v i)-cost (y i) ≤ G.err y v i := by
    unfold cost α δ
    linarith only [G.row_le y hv i,he]
  rw [← sub_div]
  exact (mul_le_mul_of_nonneg_left (div_le_div_of_nonneg_right hc (G.q0 i j))
    (lossK_bounds k).1).trans
    (mul_le_mul_of_nonneg_right (lossK_bounds k).2 (div_nonneg he (G.q0 i j)))

private lemma score_shift (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    dualScore G y v i j ≤ Matching.net G v i j +
      δ * (G.err y v i/G.q i j + G.err y v j/G.q j i) := by
  unfold dualScore score
  apply Finset.sup'_le
  intro k _
  have hk : bid k (corr v i j) (G.q i j) (G.q j i) (G.localX v i) (G.localX v j) ≤
      Matching.net G v i j := bid_le _ _ _ _ _ _
  unfold bid at hk ⊢
  linarith only [hk,cost_shift G y v hv k i j,cost_shift G y v hv k j i]

/-- Comparison with an arbitrary matching evaluated at the dual scores. -/
theorem score_transfer (b d : Matching G) (loopless : ∀ i, G.q i i = 0)
    (hv : ∀ i, ‖v i‖ = 1)
    (best : ∀ a : Matching G, a.profit (Matching.net G v) ≤ b.profit (Matching.net G v)) :
    d.profit (dualScore G y v) ≤ b.profit (Matching.net G v) + 2*δ*mean G.μ (G.err y v) := by
  let fee := fun i j ↦ d.flag i j * (G.err y v i/G.q i j)
  have he : G.arc fee ≤ mean G.μ (G.err y v) := by
    refine mean_mono G.μ0 fun i ↦ ?_
    have hi : mean (G.q i) (fee i) = d.degree i * G.err y v i := by
      unfold mean fee Matching.degree
      rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      by_cases h : G.q i j = 0
      · simp [d.supported i j h]
      field_simp
    rw [hi]
    exact mul_le_of_le_one_left (norm_nonneg _) (d.degree_le loopless i)
  have hs (i j : V) : d.flag i j * dualScore G y v i j ≤
      d.flag i j * Matching.net G v i j + δ * (fee i j + fee j i) := by
    unfold fee
    rw [← d.symm i j]
    linarith only [mul_le_mul_of_nonneg_left (score_shift G y v hv i j) (d.nonneg i j)]
  have h := G.arc_mono hs
  rw [Graph.arc_add,Graph.arc_mul,Graph.arc_add,G.swap fee,
    ← d.profit_eq (dualScore_symm G y v),← d.profit_eq (Matching.net_symm G v)] at h
  linarith only [h,best d,mul_le_mul_of_nonneg_left he (by norm_num [δ] : 0 ≤ δ)]

end QuantumXY.Refined
