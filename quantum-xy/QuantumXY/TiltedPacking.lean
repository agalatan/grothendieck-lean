import QuantumXY.Matching

/-! The two endpoint shares of a reweighted edge. Their minimum gives
a symmetric matrix whose row sums are at most one. -/
noncomputable section
namespace QuantumXY.Refined

def tiltShare (t a b q r : ℝ) : ℝ :=
  min (q*(100-89*t)/(100-89*a)) (r*(100-89*t)/(100-89*b))

variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  (G : Graph V) {v : V → R}

omit [Fintype V] in
lemma tiltWeight_pos (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    0 < 100-89*corr v i j := by linarith only [(corr_bounds hv i j).2]

lemma tilt_mean (i : V) :
    mean (G.q i) (fun j => 100-89*corr v i j) = 100-89*G.localX v i := by
  unfold Graph.localX
  rw [mean_sub, mean_const (G.row i), mean_mul]

lemma tiltShare_nonneg (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    0 ≤ tiltShare (corr v i j) (G.localX v i) (G.localX v j) (G.q i j) (G.q j i) := by
  have hd (k : V) : 0 ≤ 100-89*G.localX v k := by
    rw [← tilt_mean]
    exact Finset.sum_nonneg fun l _ => mul_nonneg (G.q0 _ _) (tiltWeight_pos hv k l).le
  have ht := (tiltWeight_pos hv i j).le
  exact le_min (div_nonneg (mul_nonneg (G.q0 i j) ht) (hd i))
    (div_nonneg (mul_nonneg (G.q0 j i) ht) (hd j))

end QuantumXY.Refined
