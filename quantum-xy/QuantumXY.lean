import QuantumXY.Variance
import Mathlib.Analysis.InnerProductSpace.ProdL2

/-! # A comparison theorem for the antiferromagnetic quantum XY Hamiltonian

The model is I − XX − YY. See main.tex and README.md for the external inputs,
the physical candidates and the distinction between ideal and sampled energies. -/
noncomputable section
namespace QuantumXY.Pauli
variable {V H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] (P : Pauli V H)

/-- The Gram realization in the real Hilbert direct sum H ⊕ H. -/
def vectors (ψ : H) (i : V) : WithLp 2 (H × H) :=
  (Real.sqrt 2 / 2) • WithLp.toLp 2 (P.X i ψ, P.Y i ψ)

lemma gram (ψ : H) : P.Gram ψ (P.vectors ψ) := by
  intro i j
  have h : 2 * (Real.sqrt 2/2) * (Real.sqrt 2/2) = 1 := by
    nlinarith [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
  unfold vectors
  rw [real_inner_smul_left, real_inner_smul_right, ← mul_assoc, ← mul_assoc,
    h, one_mul, WithLp.prod_inner_apply]

variable [Fintype V] (G : Graph V)

/-- Normalized energy of the input vector for I − XX − YY. -/
def xyEnergy (ψ : H) : ℝ := G.arc fun i j => 1 - inner ℝ ψ (P.pair ψ i j)

lemma xy_eq (ψ : H) : P.xyEnergy G ψ = G.energy (P.vectors ψ) := by
  unfold xyEnergy Graph.energy
  simp only [P.expectation (P.gram ψ), neg_mul, sub_neg_eq_add, Graph.arc_add, Graph.arc_const,
    Graph.arc_mul]

/-- Comparison for a unit vector ψ (take a maximizing eigenvector).
The nonlocal spectral input has the normalization 2m, where m = M/W.
The output bound assumes the indicated additive accuracy of the classical sampler. -/
theorem approximation {ψ : H} (hψ : ‖ψ‖ = 1) (loopless : ∀ i, G.q i i = 0)
    {m : ℝ} (spectral : ∀ keep : V → V → ℝ, (∀ i j, keep i j = keep j i) →
      (∀ i j, keep i j = 0 ∨ keep i j = 1) →
      G.arc (fun i j => keep i j * (-inner ℝ ψ (P.pair ψ i j) + P.z ψ i j - 1)) ≤ 2*m)
    {y : V → ℝ} {w v : V → WithLp 2 (H × H)} (D : G.Dual y w)
    (hv : ∀ i, ‖v i‖ = 1) (hgap : mean G.μ y - G.arc (corr v) ≤ 1 / 10^22)
    {F : ℝ → ℝ} (hf : Phase F) (hopt : 1 ≤ P.xyEnergy G ψ)
    {out : ℝ} (hsample : G.mixture F v m - 1 / 10^6 ≤ out) :
    709 / 1000 * P.xyEnergy G ψ ≤ out := by
  simp only [P.expectation (P.gram ψ), neg_mul, neg_neg] at spectral
  have hs := P.spin G hψ (P.gram ψ) loopless spectral
  rw [P.xy_eq] at hopt ⊢
  exact hs.finite_precision D hf hv hgap hopt hsample

end QuantumXY.Pauli
