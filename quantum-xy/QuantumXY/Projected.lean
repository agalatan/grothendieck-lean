import QuantumXY.Covariance

/-! Two estimates for the projected star comparison. Subtracting a multiple of
the ZZ vector retains the covariance term in the norm of the recentered star.
Young's inequality then lets us pay for its projected remainder. -/

noncomputable section
namespace QuantumXY.Pauli
variable {V H R : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup R] [InnerProductSpace ℝ R] (P : Pauli V H)
  {i j : V} {ψ : H} {g : V → R}

omit [InnerProductSpace ℝ H] in
lemma projected_reverse {A B : H} {l : ℝ} (hl : 0 ≤ l) (hl' : l < 1) :
    l*‖A‖^2 - l/(1-l)*‖B‖^2 ≤ ‖A+B‖^2 := by
  have h : ‖A‖ ≤ ‖A+B‖ + ‖B‖ := by simpa using norm_sub_le (A+B) B
  have hp := sub_pos.mpr hl'
  apply le_of_mul_le_mul_left _ hp
  rw [mul_sub, ← mul_assoc (1-l) _ (‖B‖^2), mul_div_cancel₀ _ hp.ne']
  linarith only [sq_nonneg ((1-l)*‖A+B‖-l*‖B‖),
    mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (norm_nonneg _) h 2) (mul_nonneg hp.le hl)]

variable [Fintype V] (G : Graph V)

lemma recentered_sq (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g) (loopless : ∀ i, G.q i i = 0)
    (hij : i ≠ j) (m κ : ℝ) :
    ‖P.star G ψ i + (2*m) • ψ - (2*κ) • P.J i (P.J j ψ)‖^2 =
      2*G.localB g i + 2*G.localT (P.z ψ) i - 4*(G.localX g i)^2 +
      4*(G.localX g i-m)^2 - 8*κ*(m*P.z ψ i j-G.q i j*corr g i j)+4*κ^2 := by
  have hz : inner ℝ ψ (P.J i (P.J j ψ)) = P.z ψ i j := by
    rw [P.skew]
    rfl
  rw [norm_sub_sq_real, norm_add_sq_real, inner_add_left,
    real_inner_smul_left, real_inner_smul_right, real_inner_smul_right, real_inner_smul_right,
    hz, real_inner_comm ψ (P.star G ψ i), P.star_expectation G hg,
    real_inner_comm (P.J i (P.J j ψ)) (P.star G ψ i), P.star_overlap G hg loopless hij,
    P.star_sq G hψ hg loopless, norm_smul, norm_smul, P.normJ, P.normJ, hψ, mul_one, mul_one,
    Real.norm_eq_abs, Real.norm_eq_abs, sq_abs, sq_abs]
  ring

end QuantumXY.Pauli
