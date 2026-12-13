import QuantumXY.Pauli

/-! Squaring a weighted star and using Cauchy–Schwarz. Cross terms vanish
at different leaves. A repeated leaf contributes its ZZ correlation. -/
noncomputable section
namespace QuantumXY.Pauli

variable {V H R : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup R] [InnerProductSpace ℝ R] (P : Pauli V H)
  {ψ : H} {g : V → R}

lemma pair_inner [DecidableEq V] (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g)
    {i j k : V} (hij : i ≠ j) (hik : i ≠ k) :
    inner ℝ (P.pair ψ i j) (P.pair ψ i k) =
      2 * inner ℝ (g j) (g k) + if k = j then 2 * P.z ψ i j else 0 := by
  by_cases h : k = j
  · subst k
    rw [ite_eq_left rfl, real_inner_self_eq_norm_sq, P.pair_sq hψ hij,
      real_inner_self_eq_norm_sq, P.gram_unit hψ hg]
    ring
  · rw [ite_eq_right h, hg j k]
    unfold pair
    rw [inner_add_left, inner_add_right, inner_add_right, P.isoX, P.isoY,
      P.cross_zero ψ hij hik (Ne.symm h), real_inner_comm (P.X i (P.X k ψ)) (P.Y i (P.Y j ψ)),
      P.cross_zero ψ hik hij h]
    ring

variable [Fintype V] (G : Graph V)

/-- The weighted local XY interaction applied to the state. -/
def star (ψ : H) (i : V) : H := ∑ j, G.q i j • P.pair ψ i j

lemma star_expectation (hg : P.Gram ψ g) (i : V) :
    inner ℝ ψ (P.star G ψ i) = -2 * G.localX g i := by
  simp only [star, inner_sum, real_inner_smul_right, P.expectation hg, Graph.localX,
    mean, Finset.mul_sum]
  exact Finset.sum_congr rfl fun j _ => by ring

/-- The diagonal correction uses the square of the directed edge weight. -/
theorem star_sq (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g) (loopless : ∀ i, G.q i i = 0)
    (i : V) : ‖P.star G ψ i‖^2 = 2*G.localB g i + 2*G.localT (P.z ψ) i := by
  classical
  have hp : ∀ j k, G.q i j * (G.q i k * inner ℝ (P.pair ψ i j) (P.pair ψ i k)) =
      2 * (G.q i j * (G.q i k * inner ℝ (g j) (g k))) +
        if k = j then 2 * (G.q i j * (G.q i j * P.z ψ i j)) else 0 := by
    intro j k
    by_cases hj : i = j
    · subst j
      simp [loopless]
    by_cases hk : i = k
    · subst k
      simp [loopless, hj]
    rw [P.pair_inner hψ hg hj hk]
    split
    · subst k
      ring
    · ring
  unfold star Graph.localB Graph.nbr Graph.localT mean
  rw [← real_inner_self_eq_norm_sq, ← real_inner_self_eq_norm_sq]
  simp only [sum_inner, real_inner_smul_left]
  simp only [inner_sum, real_inner_smul_right, Finset.mul_sum,
    hp, Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.mem_univ, ite_true]

theorem variance (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g) (loopless : ∀ i, G.q i i = 0)
    (i : V) : (-2*G.localX g i)^2 ≤ 2*G.localB g i + 2*G.localT (P.z ψ) i := by
  have h := abs_real_inner_le_norm ψ (P.star G ψ i)
  rw [hψ, one_mul, P.star_expectation G hg] at h
  have hs := pow_le_pow_left₀ (abs_nonneg _) h 2
  rwa [sq_abs, P.star_sq G hψ hg loopless] at hs

/-- All the local quantum data follow from the spin relations and a Gram realization.
The only remaining nonlocal quantum input is the weighted spectral theorem. -/
theorem spin (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g) (loopless : ∀ i, G.q i i = 0)
    {m : ℝ} (spectral : ∀ keep : V → V → ℝ, (∀ i j, keep i j = keep j i) →
      (∀ i j, keep i j = 0 ∨ keep i j = 1) →
      G.arc (fun i j => keep i j * (2*corr g i j + P.z ψ i j - 1)) ≤ 2*m) :
    G.Spin g (P.z ψ) m := by
  refine ⟨P.gram_unit hψ hg, ?_, ?_, P.bell hψ hg, P.variance G hψ hg loopless, spectral⟩
  · intro i j
    unfold z
    rw [real_inner_comm]
  · intro i j
    have h := abs_real_inner_le_norm (P.J i ψ) (P.J j ψ)
    rw [P.normJ, P.normJ, hψ, one_mul, abs_le] at h
    unfold z
    linarith

end QuantumXY.Pauli
