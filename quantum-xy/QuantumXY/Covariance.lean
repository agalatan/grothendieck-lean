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

/-- Keeping the component along the centered ZZ observable strengthens the
ordinary star variance inequality at every incident edge. -/
theorem covariance (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g)
    (loopless : ∀ i, G.q i i = 0) (hij : i ≠ j) :
    4*(G.localX g i * P.z ψ i j - G.q i j * corr g i j)^2 ≤
      (1-(P.z ψ i j)^2)*(2*G.localB g i + 2*G.localT (P.z ψ) i - 4*(G.localX g i)^2) := by
  let a := P.J i (P.J j ψ) - P.z ψ i j • ψ
  let b := P.star G ψ i + (2*G.localX g i) • ψ
  have hz : inner ℝ (P.J i (P.J j ψ)) ψ = P.z ψ i j := by
    rw [real_inner_comm, P.skew]
    rfl
  have h₁ : ‖a‖^2 = 1-(P.z ψ i j)^2 := by
    unfold a
    rw [norm_sub_sq_real, P.normJ, P.normJ, norm_smul, hψ, Real.norm_eq_abs,
      mul_one, sq_abs, real_inner_smul_right, hz]
    ring
  have h₂ : ‖b‖^2 = 2*G.localB g i + 2*G.localT (P.z ψ) i - 4*(G.localX g i)^2 := by
    unfold b
    rw [norm_add_sq_real, P.star_sq G hψ hg loopless, norm_smul, hψ, Real.norm_eq_abs,
      mul_one, sq_abs, real_inner_smul_right, real_inner_comm, P.star_expectation G hg]
    ring
  have h₃ : inner ℝ a b = 2*(G.localX g i * P.z ψ i j - G.q i j*corr g i j) := by
    unfold a b
    rw [inner_add_right, inner_sub_left, real_inner_smul_left, P.star_overlap G hg loopless hij,
      P.star_expectation G hg, real_inner_smul_right, inner_sub_left, hz, real_inner_smul_left,
      real_inner_self_eq_norm_sq, hψ]
    ring
  have h := pow_le_pow_left₀ (abs_nonneg _) (abs_real_inner_le_norm a b) 2
  rw [sq_abs, h₃, mul_pow, mul_pow, h₁, h₂] at h
  linarith only [h]

end QuantumXY.Pauli
