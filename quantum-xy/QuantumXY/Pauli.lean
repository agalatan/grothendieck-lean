import QuantumXY.Guarantee

/-! Local Pauli algebra on the underlying real inner product space.
J = XY represents iZ, so that -⟪Jᵢψ,Jⱼψ⟫ is the negative ZZ correlation.
Only the real part of a complex inner product enters any energy. -/
noncomputable section
namespace QuantumXY

structure Pauli (V H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℝ H] where
  X : V → H →ₗ[ℝ] H
  Y : V → H →ₗ[ℝ] H
  adjX : ∀ i a b, inner ℝ (X i a) b = inner ℝ a (X i b)
  adjY : ∀ i a b, inner ℝ (Y i a) b = inner ℝ a (Y i b)
  sqX : ∀ i a, X i (X i a) = a
  sqY : ∀ i a, Y i (Y i a) = a
  anti : ∀ i a, Y i (X i a) = -X i (Y i a)
  xx : ∀ {i j}, i ≠ j → ∀ a, X i (X j a) = X j (X i a)
  yy : ∀ {i j}, i ≠ j → ∀ a, Y i (Y j a) = Y j (Y i a)
  xy : ∀ {i j}, i ≠ j → ∀ a, X i (Y j a) = Y j (X i a)

namespace Pauli
variable {V H R : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup R] [InnerProductSpace ℝ R] (P : Pauli V H)

def J (i : V) (a : H) := P.X i (P.Y i a)
def z (ψ : H) (i j : V) : ℝ := -inner ℝ (P.J i ψ) (P.J j ψ)
def pair (ψ : H) (i j : V) : H := P.X i (P.X j ψ) + P.Y i (P.Y j ψ)

/-- A real Gram realization of the two spin components. -/
def Gram (ψ : H) (g : V → R) : Prop :=
  ∀ i j, 2 * inner ℝ (g i) (g j) =
    inner ℝ (P.X i ψ) (P.X j ψ) + inner ℝ (P.Y i ψ) (P.Y j ψ)

lemma isoX (i : V) (a b : H) : inner ℝ (P.X i a) (P.X i b) = inner ℝ a b := by
  rw [P.adjX, P.sqX]

lemma isoY (i : V) (a b : H) : inner ℝ (P.Y i a) (P.Y i b) = inner ℝ a b := by
  rw [P.adjY, P.sqY]

lemma isoJ (i : V) (a b : H) : inner ℝ (P.J i a) (P.J i b) = inner ℝ a b := by
  rw [J, J, P.isoX, P.isoY]

lemma normJ (i : V) (a : H) : ‖P.J i a‖ = ‖a‖ := by
  have h := P.isoJ i a a
  rw [real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq] at h
  nlinarith [norm_nonneg (P.J i a), norm_nonneg a]

lemma skew (i : V) (a b : H) : inner ℝ a (P.J i b) = -inner ℝ (P.J i a) b := by
  unfold J
  rw [← P.adjX i a, ← P.adjY, P.anti, inner_neg_left]

variable {i j k : V} {ψ : H} {g : V → R}

lemma gram_unit (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g) (i : V) : ‖g i‖ = 1 := by
  have h := hg i i
  rw [P.isoX, P.isoY, real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, hψ] at h
  nlinarith [norm_nonneg (g i)]

lemma expectation (hg : P.Gram ψ g) (i j : V) :
    inner ℝ ψ (P.pair ψ i j) = -2*corr g i j := by
  unfold pair corr
  rw [inner_add_right, ← P.adjX, ← P.adjY, ← hg i j]
  ring

lemma cross (ψ : H) (hij : i ≠ j) (k : V) :
    inner ℝ (P.X i (P.X j ψ)) (P.Y i (P.Y k ψ)) =
      -inner ℝ (P.J i ψ) (P.X j (P.Y k ψ)) := by
  rw [P.adjX]
  change inner ℝ (P.X j ψ) (P.J i (P.Y k ψ)) = _
  have hx : P.J i (P.X j ψ) = P.X j (P.J i ψ) := by
    unfold J
    rw [← P.xy hij.symm, P.xx hij]
  rw [P.skew, hx, P.adjX]

lemma cross_zero (ψ : H) (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) :
    inner ℝ (P.X i (P.X j ψ)) (P.Y i (P.Y k ψ)) = 0 := by
  have hy : P.J i (P.Y k ψ) = P.Y k (P.J i ψ) := by
    unfold J
    rw [P.yy hik, P.xy hik]
  have h := P.cross ψ hij k
  rw [P.adjX] at h ⊢
  change inner ℝ (P.X j ψ) (P.J i (P.Y k ψ)) = _ at h ⊢
  rw [hy, ← P.adjY, ← P.xy hjk, real_inner_comm (P.J i ψ)] at h ⊢
  linarith

lemma pair_sq (hψ : ‖ψ‖ = 1) (hij : i ≠ j) :
    ‖P.pair ψ i j‖^2 = 2 + 2*P.z ψ i j := by
  unfold pair z
  rw [norm_add_sq_real, ← real_inner_self_eq_norm_sq, ← real_inner_self_eq_norm_sq,
    P.isoX, P.isoX, P.isoY, P.isoY, P.cross ψ hij, real_inner_self_eq_norm_sq, hψ]
  unfold J
  ring

lemma pair_skew (ψ : H) (hij : i ≠ j) :
    P.J i (P.pair ψ i j) = -P.J j (P.pair ψ i j) := by
  conv => rhs; rw [pair, P.xx hij, P.yy hij]
  unfold J pair
  simp only [map_add, P.anti, P.sqY, map_neg, P.sqX]
  rw [P.xy hij, P.xy hij.symm]
  abel

/-- Bell positivity, obtained as a squared norm with the same z used in variance. -/
theorem bell (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g) (i j : V) :
    2*corr g i j ≤ 1 + P.z ψ i j := by
  by_cases hij : i = j
  · subst j
    unfold corr z
    rw [real_inner_self_eq_norm_sq, P.gram_unit hψ hg, P.isoJ, real_inner_self_eq_norm_sq, hψ]
    norm_num
  have h := sq_nonneg ‖P.J i ψ - P.J j ψ + P.J i (P.pair ψ i j)‖
  rw [norm_add_sq_real, norm_sub_sq_real, P.normJ, P.normJ, P.normJ, hψ,
    P.pair_sq hψ hij, inner_sub_left, P.isoJ, P.pair_skew ψ hij, inner_neg_right,
    P.isoJ, P.expectation hg] at h
  unfold z at *
  linarith only [h]

end Pauli
end QuantumXY
