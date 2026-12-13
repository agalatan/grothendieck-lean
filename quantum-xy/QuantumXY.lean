import QuantumXY.Qubit
import QuantumXY.Primal
import QuantumXY.Series
import QuantumXY.LocalCheck
import QuantumXY.Pairs
import QuantumXY.Packing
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
The output bound assumes the two-candidate energy estimate with sampling error. -/
theorem approximation {ψ : H} (hψ : ‖ψ‖ = 1) (loopless : ∀ i, G.q i i = 0)
    {m : ℝ} (spectral : ∀ keep : V → V → ℝ, (∀ i j, keep i j = keep j i) →
      (∀ i j, keep i j = 0 ∨ keep i j = 1) →
      G.arc (fun i j => keep i j * (-inner ℝ ψ (P.pair ψ i j) + P.z ψ i j - 1)) ≤ 2*m)
    {y : V → ℝ} {w v : V → WithLp 2 (H × H)} (D : G.Dual y w)
    (hv : ∀ i, ‖v i‖ = 1) (hgap : mean G.μ y - G.arc (corr v) ≤ 1 / 10^22)
    {F Habs : ℝ → ℝ} (hf : Phase F) (ha : AbsPhase Habs)
    {both : V → V → ℝ} (hj : G.Joint v both) (hopt : 1 ≤ P.xyEnergy G ψ)
    {out : ℝ} (hsample :
      (1-c)*G.paired v F Habs both + c*(1+2*m) - 1 / 10^6 ≤ out) :
    7210 / 10000 * P.xyEnergy G ψ ≤ out := by
  simp only [P.expectation (P.gram ψ), neg_mul, neg_neg] at spectral
  have hs := P.spin G hψ (P.gram ψ) loopless spectral
  rw [P.xy_eq] at hopt ⊢
  apply hs.finite_precision D hf hv hgap hopt
  have hp := G.enhanced_le_paired v hf ha hv hj
  unfold Graph.mixture
  unfold c at hsample ⊢
  linarith only [hsample, hp]

/-- A direct lower bound on an explicit analytic score. This version does
not quantify over output energies, angular functions or pair probabilities.
The proof of attainability by a sampler is a separate question. -/
theorem certified_score {ψ : H} (hψ : ‖ψ‖ = 1) (loopless : ∀ i, G.q i i = 0)
    {m : ℝ} (spectral : ∀ keep : V → V → ℝ, (∀ i j, keep i j = keep j i) →
      (∀ i j, keep i j = 0 ∨ keep i j = 1) →
      G.arc (fun i j => keep i j * (-inner ℝ ψ (P.pair ψ i j) + P.z ψ i j - 1)) ≤ 2*m)
    {y : V → ℝ} {w v : V → WithLp 2 (H × H)} (D : G.Dual y w)
    (hv : ∀ i, ‖v i‖ = 1) (hgap : mean G.μ y - G.arc (corr v) ≤ 1 / 10^22)
    (hopt : 1 ≤ P.xyEnergy G ψ) :
    7210 / 10000 * P.xyEnergy G ψ ≤ G.mixture signedMoment v m - 1 / 10^6 := by
  simp only [P.expectation (P.gram ψ), neg_mul, neg_neg] at spectral
  have hs := P.spin G hψ (P.gram ψ) loopless spectral
  rw [P.xy_eq] at hopt ⊢
  exact hs.finite_precision D signed_phase hv hgap hopt le_rfl

/-- Two explicit convergent series, with the modeled expected energy on
the right. In particular no lower bound on an output variable is needed. -/
theorem explicit_comparison {ψ : H} (hψ : ‖ψ‖ = 1) (loopless : ∀ i, G.q i i = 0)
    {m : ℝ} (spectral : ∀ keep : V → V → ℝ, (∀ i j, keep i j = keep j i) →
      (∀ i j, keep i j = 0 ∨ keep i j = 1) →
      G.arc (fun i j => keep i j * (-inner ℝ ψ (P.pair ψ i j) + P.z ψ i j - 1)) ≤ 2*m)
    {y : V → ℝ} {w v : V → WithLp 2 (H × H)} (D : G.Dual y w)
    (hv : ∀ i, ‖v i‖ = 1) (hgap : mean G.μ y - G.arc (corr v) ≤ 1 / 10^22)
    {both : V → V → ℝ} (hj : G.Joint v both) (hopt : 1 ≤ P.xyEnergy G ψ) :
    7210 / 10000 * P.xyEnergy G ψ ≤
      (1-c)*G.paired v signedMoment absoluteMoment both + c*(1+2*m) - 1 / 10^6 :=
  P.approximation G hψ loopless spectral D hv hgap signed_phase absolute_phase hj hopt le_rfl

/-- Conditional covariance comparison. The inputs `cert`, `best`, `optimal`
and `weighted` are hypotheses. The separate integer replay checks the scalar
inequalities underlying `cert` outside Lean. The table is state independent. -/
theorem covariance_comparison {ψ : H} (hψ : ‖ψ‖ = 1) (loopless : ∀ i, G.q i i = 0)
    {m : ℝ} (spectral : ∀ keep : V → V → ℝ, (∀ i j, keep i j = keep j i) →
      (∀ i j, keep i j = 0 ∨ keep i j = 1) →
      G.arc (fun i j => keep i j * (-inner ℝ ψ (P.pair ψ i j) + P.z ψ i j - 1)) ≤ 2*m)
    {y : V → ℝ} {w v : V → WithLp 2 (H × H)} (D : G.Dual y w)
    (hv : ∀ i, ‖v i‖ = 1) (hgap : mean G.μ y - G.arc (corr v) ≤ 1 / 10^32)
    (hopt : 1 ≤ P.xyEnergy G ψ) (p p' : Refined.Pairs G) {σ f : V → V → ℝ}
    (cert : Refined.Certificate G y v σ f)
    (best : G.arc ((p'.plan v Refined.momentFloor).net v (G.localX v)) ≤
      G.arc ((p.plan v Refined.momentFloor).net v (G.localX v)))
    (optimal : ∀ b : Finset (V × V), (∀ e ∈ b, 0 < Refined.weight G e) →
      (∀ e ∈ b, ∀ a ∈ b, Refined.touch e a → e = a) →
      (∑ e ∈ b, 2*Refined.weight G e*σ e.1 e.2) ≤ G.arc ((p'.plan v Refined.momentFloor).net v y))
    (weighted : ∀ keep : V → V → ℝ, (∀ i j, keep i j = keep j i) →
      (∀ i j, keep i j = 0 ∨ keep i j = 1) →
      G.arc (fun i j => keep i j * σ i j * (-inner ℝ ψ (P.pair ψ i j) + P.z ψ i j - 1)) ≤
        2*G.arc ((p'.plan v Refined.momentFloor).net v y)) :
    7308/10000 * P.xyEnergy G ψ ≤
      (1-Refined.c)*(p.plan v absoluteMoment).paired v+Refined.c*(1+2*m)-1/10^6 := by
  simp only [P.expectation (P.gram ψ), neg_mul, neg_neg] at spectral weighted
  have hs := P.spin G hψ (P.gram ψ) loopless spectral
  rw [P.xy_eq] at hopt ⊢
  obtain ⟨b,hb,hd,hval⟩ := Refined.packing G cert.score
  have clock := hval.trans (optimal b hb hd)
  have hi := p.plan_le v hv
  apply le_trans (b := (1-Refined.c)*(p.plan v Refined.momentFloor).paired v +
    Refined.c*(1+2*m)-1/10^6) _ (by unfold Refined.c; linarith only [hi])
  apply Refined.finite P hψ (P.gram ψ) loopless hs D hv hgap hopt
    (p.plan v Refined.momentFloor) (p'.plan v Refined.momentFloor) cert best clock
  let val := fun i j => 2*corr (P.vectors ψ) i j + P.z ψ i j - 1
  let mask := fun i j => if 0 < val i j then (1 : ℝ) else 0
  have hw := weighted mask (by
    intro i j
    unfold mask val corr
    rw [real_inner_comm (P.vectors ψ j),hs.symm i j]) (by
      intro i j
      unfold mask
      split <;> simp)
  have he : (fun i j => mask i j * σ i j * val i j) = fun i j =>
      2 * (σ i j * Refined.singlet (corr (P.vectors ψ) i j) (P.z ψ i j)) := by
    funext i j
    unfold mask Refined.singlet
    change (if 0 < val i j then _ else _) * _ * _ = 2*(σ i j*max 0 (val i j/2))
    split
    · rename_i h
      rw [max_eq_right (by linarith : 0 ≤ val i j/2)]
      ring
    · rename_i h
      rw [max_eq_left (by linarith : val i j/2 ≤ 0)]
      ring
  change G.arc (fun i j => mask i j * σ i j * val i j) ≤ _ at hw
  rw [he, Graph.arc_mul] at hw
  linarith only [hw]

/-- The input vector need not maximize the Hamiltonian. For any accurate
primal family, the only nonlocal quantum input is the spectral bound. -/
theorem primal_score (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    {ψ : H} (hψ : ‖ψ‖ = 1) {m : ℝ}
    (spectral : ∀ keep : V → V → ℝ, (∀ i j, keep i j = keep j i) →
      (∀ i j, keep i j = 0 ∨ keep i j = 1) →
      G.arc (fun i j => keep i j * (-inner ℝ ψ (P.pair ψ i j) + P.z ψ i j - 1)) ≤ 2*m)
    {v : V → EuclideanSpace ℝ V} (hv : G.Primal v (1/10^22)) :
    7210/10000 * P.xyEnergy G ψ ≤ G.mixture signedMoment v m - 1/10^6 := by
  obtain ⟨g,_,hinner⟩ := Graph.compress (P.vectors ψ)
  have hg : P.Gram ψ g := by
    intro i j
    rw [hinner]
    exact P.gram ψ i j
  simp only [P.expectation hg,neg_mul,neg_neg] at spectral
  have hs := P.spin G hψ hg loopless spectral
  have he : P.xyEnergy G ψ = G.energy g := by
    unfold xyEnergy Graph.energy
    simp only [P.expectation hg,neg_mul,sub_neg_eq_add,Graph.arc_add,Graph.arc_const,Graph.arc_mul]
  rw [he]
  exact hs.primal_score hμ loopless hv

end QuantumXY.Pauli

noncomputable section
namespace QuantumXY.Qubit

variable {V : Type*} [Fintype V] [DecidableEq V] (G : Graph V)

/-- The normalized operator I − XX − YY averaged over edges. -/
def hamiltonian (ψ : State V) : State V :=
  ∑ i, G.μ i • ∑ j, G.q i j • (ψ - (X i (X j ψ) + Y i (Y j ψ)))

theorem expectation {ψ : State V} (hψ : ‖ψ‖ = 1) :
    inner ℝ ψ (hamiltonian G ψ) = (operators V).xyEnergy G ψ := by
  simp only [hamiltonian,inner_sum,real_inner_smul_right,inner_sub_right,
    real_inner_self_eq_norm_sq,hψ,one_pow]
  rfl

/-- The same primal family works simultaneously for every unit vector of
the complex qubit register. The spectral inequality is still a hypothesis.
This is an existence theorem for a score, with no runtime assertion. -/
theorem simultaneous (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0) :
    ∃ v : V → EuclideanSpace ℝ V, G.Primal v (1/10^22) ∧
      ∀ (m : ℝ) (ψ : State V), ‖ψ‖ = 1 →
        (∀ keep : V → V → ℝ, (∀ i j, keep i j = keep j i) →
          (∀ i j, keep i j = 0 ∨ keep i j = 1) →
          G.arc (fun i j => keep i j * (-inner ℝ ψ ((operators V).pair ψ i j) +
            (operators V).z ψ i j - 1)) ≤ 2*m) →
        7210/10000 * inner ℝ ψ (hamiltonian G ψ) ≤ G.mixture signedMoment v m - 1/10^6 := by
  obtain ⟨v,hv⟩ := G.exists_primal (show (0 : ℝ) ≤ 1/10^22 by norm_num)
  refine ⟨v,hv,fun m ψ hψ spectral => ?_⟩
  rw [expectation G hψ]
  exact (operators V).primal_score G hμ loopless hψ spectral hv

end QuantumXY.Qubit
