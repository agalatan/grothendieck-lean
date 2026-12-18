import QuantumXY.Variance

/-! Covariance of the weighted XY star with the ZZ operator on one incident edge. -/
noncomputable section
namespace QuantumXY.Pauli
variable {V H R : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup R] [InnerProductSpace ℝ R] (P : Pauli V H)
  {i j k : V} {ψ : H} {g : V → R}

private lemma JX (hij : i ≠ j) (a : H) :
    P.J i (P.X j a) = P.X j (P.J i a) := by
  unfold J
  rw [← P.xy hij.symm, P.xx hij]

private lemma JY (hij : i ≠ j) (a : H) :
    P.J i (P.Y j a) = P.Y j (P.J i a) := by
  unfold J
  rw [P.yy hij, P.xy hij]

private lemma twist (a : H) (hik : i ≠ k) :
    P.J i (P.pair a i k) = -P.pair (P.J i a) i k := by
  unfold pair
  rw [← P.JX hik, ← P.JY hik]
  unfold J
  simp only [map_add, P.anti, P.sqY, map_neg, P.sqX]
  abel

private lemma vanish (a : H) (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) :
    inner ℝ (P.J i (P.J j a)) (P.pair a i k) = 0 := by
  have hs : ∀ b : H, inner ℝ a (P.pair b i k) = inner ℝ (P.pair a i k) b := by
    intro b
    unfold pair
    rw [inner_add_right, inner_add_left, ← P.adjX, ← P.adjX, ← P.adjY, ← P.adjY,
      P.xx hik, P.yy hik]
  have h := P.skew i (P.J j a) (P.pair a i k)
  rw [P.twist a hik, inner_neg_right, neg_inj] at h
  have h' := P.skew j a (P.pair (P.J i a) i k)
  rw [show P.J j (P.pair (P.J i a) i k) = P.pair (P.J j (P.J i a)) i k by
      unfold pair J
      simp only [map_add]
      rw [← P.xy hij, ← P.xy hjk.symm, P.xx hij.symm, P.xx hjk, P.yy hij.symm,
        P.yy hjk, P.xy hij.symm, P.xy hjk], hs,
      show P.J j (P.J i a) = P.J i (P.J j a) by
        change P.J j (P.X i (P.Y i a)) = _
        rw [P.JX hij.symm, P.JY hij.symm]; rfl, real_inner_comm (P.J i (P.J j a))] at h'
  linarith only [h, h']

variable [Fintype V] (G : Graph V)

theorem star_overlap (hg : P.Gram ψ g) (loopless : ∀ i, G.q i i = 0) (hij : i ≠ j) :
    inner ℝ (P.J i (P.J j ψ)) (P.star G ψ i) = -2 * G.q i j * corr g i j := by
  classical
  unfold star
  rw [inner_sum, Finset.sum_eq_single j]
  · rw [real_inner_smul_right, show inner ℝ (P.J i (P.J j ψ)) (P.pair ψ i j) =
        -inner ℝ (P.J j ψ) (P.J i (P.pair ψ i j)) by rw [P.skew, neg_neg],
      P.pair_skew ψ hij, inner_neg_right, P.isoJ, P.expectation hg]
    ring
  · intro k _ hkj
    by_cases h : i = k
    · subst k
      simp [loopless]
    rw [real_inner_smul_right, P.vanish ψ hij h hkj.symm, mul_zero]
  · simp

end QuantumXY.Pauli
