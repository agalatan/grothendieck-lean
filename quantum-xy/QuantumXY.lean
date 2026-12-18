import QuantumXY.Uniform
import QuantumXY.PayBounds
import QuantumXY.TensorBlocks
import QuantumXY.MatrixFactor
import QuantumXY.RationalScores
import QuantumXY.RationalPrimal
import QuantumXY.CellEstimates
import QuantumXY.MixtureCoin
import QuantumXY.RawEnergy
import QuantumXY.GaussianRounding
import Mathlib.MeasureTheory.Integral.Average
import QuantumXY.BellState
import QuantumXY.AngularLaw
import QuantumXY.SpectralArc
import QuantumXY.FixedPairs
import QuantumXY.Qubit
import QuantumXY.Primal
import QuantumXY.Series
import QuantumXY.Packing
import Mathlib.Analysis.InnerProductSpace.ProdL2

/-! # A comparison theorem for the antiferromagnetic quantum XY Hamiltonian

The model is I − XX − YY. The article proves the 0.7401 bound in
`Weights.finite_guarantee` and `Weights.zero_output`. The theorem
`Weights.from_matrix` accepts a rational factor of a weak matrix solution. -/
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
    7224 / 10000 * P.xyEnergy G ψ ≤ G.mixture signedMoment v m - 1 / 10^6 := by
  simp only [P.expectation (P.gram ψ), neg_mul, neg_neg] at spectral
  have hs := P.spin G hψ (P.gram ψ) loopless spectral
  rw [P.xy_eq] at hopt ⊢
  exact hs.finite_precision D signed_phase hv hgap hopt le_rfl

/-- The input vector need not maximize the Hamiltonian. For any accurate
primal family, the only nonlocal quantum input is the spectral bound. -/
theorem primal_score (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    {ψ : H} (hψ : ‖ψ‖ = 1) {m : ℝ}
    (spectral : ∀ keep : V → V → ℝ, (∀ i j, keep i j = keep j i) →
      (∀ i j, keep i j = 0 ∨ keep i j = 1) →
      G.arc (fun i j => keep i j * (-inner ℝ ψ (P.pair ψ i j) + P.z ψ i j - 1)) ≤ 2*m)
    {v : V → EuclideanSpace ℝ V} (hv : G.Primal v (1/10^22)) :
    7224/10000 * P.xyEnergy G ψ ≤ G.mixture signedMoment v m - 1/10^6 := by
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

private lemma compare_pair (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    {v : V → EuclideanSpace ℝ V} (hv : G.Primal v (1/10^22)) (a b : Matching G)
    (ha : ∀ d : Matching G, d.mass ≤ a.mass)
    (hb : ∀ d : Matching G, d.profit (Matching.net G v) ≤ b.profit (Matching.net G v))
    (ψ : State V) (hψ : ‖ψ‖ = 1) :
    7401/10000 * inner ℝ ψ (hamiltonian G ψ) ≤
      (1-Refined.c)*b.energy v + Refined.c*(1+2*a.mass) - 1/10^6 := by
  let P := operators V
  obtain ⟨g,_,hinner⟩ := Graph.compress (P.vectors ψ)
  have hg : P.Gram ψ g := by
    intro i j
    rw [hinner]
    exact P.gram ψ i j
  have he : P.xyEnergy G ψ = G.energy g := by
    unfold Pauli.xyEnergy Graph.energy
    simp only [P.expectation hg,neg_mul,sub_neg_eq_add,Graph.arc_add,Graph.arc_const,Graph.arc_mul]
  rw [expectation G hψ]
  change 7401/10000 * P.xyEnergy G ψ ≤ _
  rw [he]
  exact Refined.global_gain Refined.uniform P G hμ loopless hψ hg hv a b ha hb

/-- For every accurate feasible primal solution we can choose two
deterministic matchings before seeing the input state. The conclusion
compares the physical input energy with the explicit two-moment model. -/
theorem paired_bound (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    {v : V → EuclideanSpace ℝ V} (hv : G.Primal v (1/10^22)) :
    ∃ a b : Matching G, (∀ d : Matching G, d.mass ≤ a.mass) ∧
      ∀ ψ : State V, ‖ψ‖ = 1 →
        7401/10000 * inner ℝ ψ (hamiltonian G ψ) ≤
          (1-Refined.c)*b.energy v + Refined.c*(1+2*a.mass) - 1/10^6 := by
  obtain ⟨a,ha⟩ := Matching.maximum G (fun _ _ => 1)
  obtain ⟨b,hb⟩ := Matching.maximum G (Matching.net G v)
  exact ⟨a,b,ha,compare_pair G hμ loopless hv a b ha hb⟩

/-- There exist three witnesses chosen independently of the input state.
This version uses the two series. The theorem `guarantee` below derives
their Gaussian interpretation and evaluates the actual output states. -/
theorem simultaneous (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0) :
    ∃ (v : V → EuclideanSpace ℝ V) (a b : Matching G),
      G.Primal v (1/10^22) ∧ (∀ d : Matching G, d.mass ≤ a.mass) ∧
      ∀ ψ : State V, ‖ψ‖ = 1 →
        7401/10000 * inner ℝ ψ (hamiltonian G ψ) ≤
          (1-Refined.c)*b.energy v + Refined.c*(1+2*a.mass) - 1/10^6 := by
  obtain ⟨v,hv⟩ := G.exists_primal (show (0 : ℝ) ≤ 1/10^22 by norm_num)
  obtain ⟨a,b,ha,hb⟩ := paired_bound G hμ loopless hv
  exact ⟨v,a,b,hv,ha,hb⟩

omit [DecidableEq V] in
private lemma positive_congr {f g : V → V → ℝ}
    (h : ∀ i j, 0 < Refined.weight G (i,j) → f i j = g i j) :
    G.arc f = G.arc g := by
  rw [Refined.arc_sum,Refined.arc_sum]
  refine Finset.sum_congr rfl ?_
  rintro ⟨i,j⟩ _
  rcases (Refined.weight_nonneg G (i,j)).eq_or_lt with he | he
  · rw [← he,zero_mul,zero_mul]
  exact congrArg (Refined.weight G (i,j) * ·) (h i j he)

theorem bell_expectation (a : Matching G) (loopless : ∀ i, G.q i i = 0)
    (ha : ∀ d : Matching G, d.mass ≤ a.mass) :
    inner ℝ (bellState a) (hamiltonian G (bellState a)) = 1+2*a.mass := by
  rw [expectation G (bell_unit a loopless)]
  have he : (operators V).xyEnergy G (bellState a) = G.arc (fun i j => 1+2*a.flag i j) :=
    positive_congr G (fun _ _ hp => bell_energy a loopless ha hp)
  rw [he,Graph.arc_add,Graph.arc_const,Graph.arc_mul,Matching.mass,
    a.profit_eq (f := fun _ _ => 1) (fun _ _ => rfl)]
  simp only [mul_one]

/-- The state prepared from one common draw of planar directions. -/
def pairedState (b : Matching G) (v : V → EuclideanSpace ℝ V) (z : V → ℂ) := (partialPair G v z).state b z

theorem paired_unit (b : Matching G) (v : V → EuclideanSpace ℝ V)
    (loopless : ∀ i, G.q i i = 0)
    {z : V → ℂ} (hz : ∀ i, ‖z i‖ = 1) : ‖pairedState G b v z‖ = 1 :=
  Shape.state_unit _ b loopless hz

theorem partial_expectation (b : Matching G) (v : V → EuclideanSpace ℝ V)
    (loopless : ∀ i, G.q i i = 0)
    {z : V → ℂ} (hz : ∀ i, ‖z i‖ = 1) :
    inner ℝ (pairedState G b v z) (hamiltonian G (pairedState G b v z)) =
      G.arc (planarValue b v z) := by
  rw [expectation G (paired_unit G b v loopless hz)]
  apply positive_congr
  intro i j hp
  have hij : i ≠ j := by
    intro he
    subst j
    simp [Refined.weight,loopless] at hp
  exact partial_energy b v z loopless hz hij

open MeasureTheory

/-- With the two angular moment estimates, the comparison holds for
actual normalized output states. All matchings are fixed before sampling.
The same pair of matchings works for every input and every admissible law. -/
theorem sampled {Ω : Type*} [MeasurableSpace Ω]
    (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    {v : V → EuclideanSpace ℝ V} (hv : G.Primal v (1/10^22)) :
    ∃ a b : Matching G, ‖bellState a‖ = 1 ∧
      (∀ z : V → ℂ, (∀ i, ‖z i‖ = 1) → ‖pairedState G b v z‖ = 1) ∧
      ∀ (μ : Measure Ω) [IsProbabilityMeasure μ] (z : Ω → V → ℂ), Moments G v μ z →
        ∀ ψ : State V, ‖ψ‖ = 1 →
          7401/10000 * inner ℝ ψ (hamiltonian G ψ) ≤
            (1-Refined.c) * (∫ ω, inner ℝ (pairedState G b v (z ω))
              (hamiltonian G (pairedState G b v (z ω))) ∂μ) +
            Refined.c * inner ℝ (bellState a) (hamiltonian G (bellState a)) := by
  obtain ⟨a,b,ha,h⟩ := paired_bound G hμ loopless hv
  refine ⟨a,b,bell_unit a loopless,fun _ hz => paired_unit G b v loopless hz,?_⟩
  intro μ _ z hz ψ hψ
  have he : (fun ω => inner ℝ (pairedState G b v (z ω))
      (hamiltonian G (pairedState G b v (z ω)))) =
      (fun ω => G.arc (planarValue b v (z ω))) :=
    funext fun ω => partial_expectation G b v loopless (hz.unit ω)
  rw [he,bell_expectation G a loopless ha]
  have hs := h ψ hψ
  unfold Refined.c at hs ⊢
  linarith only [hs,average_lower b loopless hz]

/-- Energy of a physical state in units of total edge weight. -/
def value (ψ : State V) : ℝ := inner ℝ ψ (hamiltonian G ψ)

variable {v : V → EuclideanSpace ℝ V}

/-- A common complex Gaussian is sampled once, after choosing the matching. -/
def rounded (b : Matching G) (v : V → EuclideanSpace ℝ V) (g : V → ℂ) : State V :=
  pairedState G b v (Gaussian.draw v g)

theorem rounded_unit (b : Matching G) (loopless : ∀ i, G.q i i = 0)
    (g : V → ℂ) : ‖rounded G b v g‖ = 1 :=
  paired_unit G b v loopless (Gaussian.draw_unit g)

private lemma rounded_eq (b : Matching G) (loopless : ∀ i, G.q i i = 0) :
    (fun g => value G (rounded G b v g)) =
      (fun g => G.arc (planarValue b v (Gaussian.draw v g))) :=
  funext fun g => partial_expectation G b v loopless (Gaussian.draw_unit g)

theorem rounded_integrable (b : Matching G) (loopless : ∀ i, G.q i i = 0)
    (hv : ∀ i, ‖v i‖ = 1) :
    Integrable (fun g => value G (rounded G b v g)) (Gaussian.source V) := by
  rw [rounded_eq G b loopless]
  exact average_integrable b (Gaussian.moments G hv)

/-- Exact equality for every matching, including vertices outside the
matching and edges that connect two distinct pairs. -/
theorem gaussian_expectation (b : Matching G) (loopless : ∀ i, G.q i i = 0)
    (hv : ∀ i, ‖v i‖ = 1) :
    (∫ g, value G (rounded G b v g) ∂Gaussian.source V) = b.energy v := by
  rw [rounded_eq G b loopless,average_eq b (Gaussian.moments G hv)]
  simp_rw [Gaussian.signed_draw hv,Gaussian.absolute_draw hv]
  rfl

/-- The expected energy using the original mixture coin. -/
def output (v : V → EuclideanSpace ℝ V) (a b : Matching G) : ℝ :=
  (1-Refined.c) * (∫ g, value G (rounded G b v g) ∂Gaussian.source V) + Refined.c * value G (bellState a)

/-- The two optimization objectives are explicit. Any pair of maximizers
works for every input state, with no restriction on tie breaking. -/
theorem for_matchings (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    (hv : G.Primal v (1/10^22)) (a b : Matching G)
    (ha : ∀ d : Matching G, d.mass ≤ a.mass)
    (hb : ∀ d : Matching G, d.profit (Matching.net G v) ≤ b.profit (Matching.net G v))
    (ψ : State V) (hψ : ‖ψ‖ = 1) :
    7401/10000 * value G ψ ≤ output G v a b - 1/10^6 := by
  rw [output,gaussian_expectation G b loopless hv.1,
    show value G (bellState a) = _ from bell_expectation G a loopless ha]
  exact compare_pair G hμ loopless hv a b ha hb ψ hψ

/-- Every feasible SDP point within the stated tolerance suffices. -/
theorem gaussian_bound (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    (hv : G.Primal v (1/10^22)) :
    ∃ a b : Matching G, (∀ d : Matching G, d.mass ≤ a.mass) ∧
      (∀ d : Matching G, d.profit (Matching.net G v) ≤ b.profit (Matching.net G v)) ∧
      ∀ ψ : State V, ‖ψ‖ = 1 → 7401/10000 * value G ψ ≤ output G v a b - 1/10^6 := by
  obtain ⟨a,ha⟩ := Matching.maximum G (fun _ _ => 1)
  obtain ⟨b,hb⟩ := Matching.maximum G (Matching.net G v)
  exact ⟨a,b,ha,hb,for_matchings G hμ loopless hv a b ha hb⟩

/-- The frozen 0.7401 guarantee. The only hypotheses concern the normalized
graph. The two matchings and the vector family work simultaneously for the
entire complex unit sphere. Both outputs are normalized for every draw. -/
theorem guarantee (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0) :
    ∃ (v : V → EuclideanSpace ℝ V) (a b : Matching G),
      G.Primal v (1/10^22) ∧ (∀ d : Matching G, d.mass ≤ a.mass) ∧
      (∀ d : Matching G, d.profit (Matching.net G v) ≤ b.profit (Matching.net G v)) ∧
      ‖bellState a‖ = 1 ∧ (∀ g, ‖rounded G b v g‖ = 1) ∧
      Integrable (fun g => value G (rounded G b v g)) (Gaussian.source V) ∧
      ∀ ψ : State V, ‖ψ‖ = 1 → 7401/10000 * value G ψ ≤ output G v a b - 1/10^6 := by
  obtain ⟨v,hv⟩ := G.exists_primal (show (0 : ℝ) ≤ 1/10^22 by norm_num)
  obtain ⟨a,b,ha,hb,h⟩ := gaussian_bound G hμ loopless hv
  exact ⟨v,a,b,hv,ha,hb,bell_unit a loopless,rounded_unit G b loopless,
    rounded_integrable G b loopless hv.1,h⟩

/-- Some single block state achieves the bound against every input. This
consequence uses the first moment method and makes no search-time claim. -/
theorem block_state (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0) :
    ∃ (b : Matching G) (s : Shape V) (z : V → ℂ), (∀ i, ‖z i‖ = 1) ∧
      ‖s.state b z‖ = 1 ∧ ∀ ψ : State V, ‖ψ‖ = 1 →
        7401/10000 * value G ψ ≤ value G (s.state b z) := by
  obtain ⟨v,a,b,_,_,_,ha,hb,hi,h⟩ := guarantee G hμ loopless
  obtain ⟨g,hg⟩ := exists_integral_le hi
  rcases le_total (value G (rounded G b v g)) (value G (bellState a)) with le | le
  · refine ⟨a,bellShape V,coloring a,color_unit a,ha,fun ψ hψ => ?_⟩
    apply (h ψ hψ).trans
    change output G v a b - 1/10^6 ≤ value G (bellState a)
    unfold output Refined.c
    linarith only [hg,le]
  refine ⟨b,partialPair G v (Gaussian.draw v g),Gaussian.draw v g,Gaussian.draw_unit g,hb g,
    fun ψ hψ => ?_⟩
  apply (h ψ hψ).trans
  change output G v a b - 1/10^6 ≤ value G (rounded G b v g)
  unfold output Refined.c
  linarith only [hg,le]

end QuantumXY.Qubit

noncomputable section
namespace QuantumXY.Weights
open MeasureTheory Qubit
variable {V : Type*} [Fintype V] [DecidableEq V] (W : Weights V) {G : Graph V}

private lemma transfer
    (scale : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    {ψ : State V} (hψ : ‖ψ‖ = 1) :
    |W.padded.total * value G ψ - 2*W.energy ψ| ≤ 3*W.padded.total / 10^8 := by
  rw [value,expectation G hψ]
  exact W.padding_error scale hψ

/-- The expected energy for the supplied weights, evaluated on the original
register. The auxiliary positive graph is used only to choose the blocks. -/
def expected (G : Graph V) (v : V → EuclideanSpace ℝ V) (a b : Matching G) : ℝ :=
  (1-Refined.c) * (∫ g, W.energy (rounded G b v g) ∂Gaussian.source V) + Refined.c * W.energy (bellState a)

/-- Raw graph version of the 0.7401 theorem. Weights can be arbitrary
nonnegative reals. Isolated vertices stay in the register. If the total
vanishes, `zero_energy` applies to every vector. -/
theorem guarantee (h : 0 < W.total) :
    ∃ (G : Graph V) (v : V → EuclideanSpace ℝ V) (a b : Matching G),
      (∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2) ∧
      G.Primal v (1/10^22) ∧ (∀ d : Matching G, d.mass ≤ a.mass) ∧
      (∀ d : Matching G, d.profit (Matching.net G v) ≤ b.profit (Matching.net G v)) ∧
      ‖bellState a‖ = 1 ∧ (∀ g, ‖rounded G b v g‖ = 1) ∧
      Integrable (fun g => W.energy (rounded G b v g)) (Gaussian.source V) ∧
      ∀ ψ : State V, ‖ψ‖ = 1 → 7401/10000 * W.energy ψ ≤ W.expected G v a b := by
  obtain ⟨G,hμ,loopless,scale⟩ := W.prepare h
  obtain ⟨v,a,b,hv,hm,hn,ha,hb,hi,hs⟩ := Qubit.guarantee G hμ loopless
  have hw : Integrable (fun g => W.energy (rounded G b v g)) (Gaussian.source V) :=
    W.integrable b loopless hv.1
  refine ⟨G,v,a,b,scale,hv,hm,hn,ha,hb,hw,fun ψ hψ => ?_⟩
  have hi' : Integrable (fun g => W.padded.total * value G (rounded G b v g) -
      2 * W.energy (rounded G b v g)) (Gaussian.source V) :=
    (hi.const_mul _).sub (hw.const_mul _)
  have he := integral_mono hi' (integrable_const (3*W.padded.total / 10^8))
    (fun g => (abs_le.mp (W.transfer scale (hb g))).2)
  rw [integral_sub (hi.const_mul _) (hw.const_mul _),integral_const_mul,integral_const_mul,
    integral_const,probReal_univ,one_smul] at he
  have ht := W.padded.total_nonneg
  have ho := mul_le_mul_of_nonneg_left (hs ψ hψ) ht
  unfold output Refined.c at ho
  unfold expected Refined.c
  linarith only [ho,he,ht,(abs_le.mp (W.transfer scale hψ)).1,
    (abs_le.mp (W.transfer scale ha)).2]

end QuantumXY.Weights

noncomputable section
namespace QuantumXY.Qubit
open MeasureTheory
variable {V : Type*} [Fintype V] [DecidableEq V] (G : Graph V)
  (v : V → EuclideanSpace ℝ V) (a b : Matching G) (book : Grid.Book V)

/-- Independent words index one table at each site. A separate 24-bit
word chooses the branch. All decisions about the matchings precede the draw. -/
def run (x : V → Grid.Letter V) (w : Dyadic.Word 24) : State V :=
  if w.val < 1233126 then bellState a else rounded G b v (Grid.input book x)

theorem run_unit (loopless : ∀ i, G.q i i = 0)
    (x : V → Grid.Letter V) (w : Dyadic.Word 24) :
    ‖run G v a b book x w‖ = 1 := by
  unfold run
  split
  · exact bell_unit a loopless
  exact rounded_unit G b loopless _

/-- Every realization is a product of local unit amplitudes on a partition
of the register into singleton and two-site blocks. -/
theorem run_product (loopless : ∀ i, G.q i i = 0)
    (x : V → Grid.Letter V) (w : Dyadic.Word 24) :
    BlockProduct (run G v a b book x w) := by
  unfold run
  split
  · exact Shape.blocks (bellShape V) a loopless (color_unit a)
  exact Shape.blocks _ b loopless (Gaussian.draw_unit _)

def meanRun (f : State V → ℝ) :=
  ∫ x, ∫ w, f (run G v a b book x w) ∂Dyadic.fair 24 ∂Grid.seeds V

theorem split_run (f : State V → ℝ) :
    meanRun G v a b book f =
      (1-Dyadic.prob) * (∫ x, f (rounded G b v (Grid.input book x)) ∂Grid.seeds V) +
        Dyadic.prob * f (bellState a) := by
  have he (x : V → Grid.Letter V) :
      (∫ w, f (run G v a b book x w) ∂Dyadic.fair 24) =
        (1-Dyadic.prob)*f (rounded G b v (Grid.input book x)) +
          Dyadic.prob*f (bellState a) := by
    simp only [run,apply_ite f]
    exact Dyadic.mix24 _ _
  unfold meanRun
  simp_rw [he]
  rw [integral_add Integrable.of_finite (integrable_const _),integral_const_mul,
    integral_const,probReal_univ,one_smul]

private lemma value_le {ψ : State V} (hψ : ‖ψ‖ = 1) : value G ψ ≤ 3 := by
  rw [value,expectation G hψ,← G.arc_const 3]
  exact G.arc_mono fun i j => (abs_le.mp (Weights.edge_bound hψ i j)).2

/-- The roundoff in the two moments and the last 24-bit choice still
leave a uniform margin on the normalized graph. -/
theorem finite_bound (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    (hv : G.Primal v (1/10^22)) (hc : Grid.Law book)
    (ha : ∀ d : Matching G, d.mass ≤ a.mass)
    (hb : ∀ d : Matching G, d.profit (Matching.net G v) ≤ b.profit (Matching.net G v))
    (ψ : State V) (hψ : ‖ψ‖ = 1) :
    7401/10000 * value G ψ ≤ meanRun G v a b book (value G) - 5/10^7 := by
  have hs := compare_pair G hμ loopless hv a b ha hb ψ hψ
  let f := fun x => value G (rounded G b v (Grid.input book x))
  have hl : b.energy v - 2/10^7 ≤ ∫ x, f x ∂Grid.seeds V := by
    have he : f = fun x => G.arc (planarValue b v (Gaussian.draw v (Grid.input book x))) :=
      funext fun _ => partial_expectation G b v loopless (Gaussian.draw_unit _)
    rw [he]
    exact average_lower b loopless (Grid.moments G hc hv.1)
  have hu : (∫ x, f x ∂Grid.seeds V) ≤ 3 := by
    have hh := integral_mono (μ := Grid.seeds V) (f := f) Integrable.of_finite
      (integrable_const 3) (fun x => value_le G (rounded_unit G b loopless (Grid.input book x)))
    simpa using hh
  have hm : 0 ≤ a.mass :=
    Finset.sum_nonneg fun e _ => mul_nonneg (mul_nonneg (by norm_num)
      (Refined.weight_nonneg G e)) (by norm_num)
  rw [split_run,show value G (bellState a) = _ from bell_expectation G a loopless ha]
  change 7401/10000 * value G ψ ≤ (1-Dyadic.prob)*(∫ x, f x ∂Grid.seeds V) +
    Dyadic.prob*(1+2*a.mass) - 5/10^7
  change 7401/10000 * value G ψ ≤ _ at hs
  unfold Refined.c at hs
  unfold Dyadic.prob
  linarith only [hs,hl,hu,hm]

end QuantumXY.Qubit

noncomputable section
namespace QuantumXY.Weights
open MeasureTheory Qubit
variable {V : Type*} [Fintype V] [DecidableEq V] (W : Weights V) {G : Graph V}

/-- The guarantee is uniform over the allowed numerical and combinatorial choices. -/
theorem finite_for (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    (scale : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    {v : V → EuclideanSpace ℝ V} (hv : G.Primal v (1/10^22))
    {book : Grid.Book V} (hc : Grid.Law book) (a b : Matching G)
    (ha : ∀ d : Matching G, d.mass ≤ a.mass)
    (hb : ∀ d : Matching G, d.profit (Matching.net G v) ≤ b.profit (Matching.net G v))
    (ψ : State V) (hψ : ‖ψ‖ = 1) :
    7401/10000 * W.energy ψ ≤ meanRun G v a b book W.energy := by
  have ht := W.padded.total_nonneg
  have ho := mul_le_mul_of_nonneg_left (finite_bound G v a b book hμ loopless hv hc ha hb ψ hψ) ht
  have he : W.padded.total * meanRun G v a b book (value G) -
      2 * meanRun G v a b book W.energy ≤ 3 * W.padded.total / 10^8 := by
    let A := fun x w => value G (run G v a b book x w)
    let B := fun x w => W.energy (run G v a b book x w)
    have hw (x : V → Grid.Letter V) :
        W.padded.total * (∫ w, A x w ∂Dyadic.fair 24) -
        2 * (∫ w, B x w ∂Dyadic.fair 24) ≤ 3 * W.padded.total / 10^8 := by
      rw [← integral_const_mul,← integral_const_mul,
        ← integral_sub Integrable.of_finite Integrable.of_finite]
      have h := integral_mono (μ := Dyadic.fair 24)
        (f := fun w => W.padded.total * A x w - 2*B x w) Integrable.of_finite
        (integrable_const _) (fun w => (abs_le.mp (W.transfer scale
          (run_unit G v a b book loopless x w))).2)
      simpa only [integral_const,probReal_univ,one_smul] using h
    unfold meanRun
    rw [← integral_const_mul,← integral_const_mul,
      ← integral_sub Integrable.of_finite Integrable.of_finite]
    simpa only [integral_const,probReal_univ,one_smul] using
      integral_mono (μ := Grid.seeds V) Integrable.of_finite (integrable_const _) hw
  linarith only [ho,he,ht,(abs_le.mp (W.transfer scale hψ)).1]

/-- A single table for a vertex type works for all weighted instances.
The output is a genuine normalized state for every realization of the bits.
The zero-total case is covered by `Weights.zero_energy`. -/
theorem finite_guarantee (V : Type*) [Fintype V] [DecidableEq V] :
    ∃ book : Grid.Book V, Grid.Law book ∧
    ∀ W : Weights V, 0 < W.total →
    ∃ (G : Graph V) (m : V → V → ℤ) (a b : Matching G),
      let v := Chord.rows m
      Chord.Small m ∧
      (∀ i, 0 < G.μ i) ∧ (∀ i, G.q i i = 0) ∧
      (∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2) ∧
      G.Primal v (1/10^22) ∧ (∀ d : Matching G, d.mass ≤ a.mass) ∧
      (∀ d : Matching G, d.profit (Matching.net G v) ≤ b.profit (Matching.net G v)) ∧
      (∀ x w, ‖run G v a b book x w‖ = 1 ∧ BlockProduct (run G v a b book x w)) ∧
      ∀ ψ : State V, ‖ψ‖ = 1 → 7401/10000 * W.energy ψ ≤ meanRun G v a b book W.energy := by
  obtain ⟨book,hc⟩ := Grid.exists_book V
  refine ⟨book,hc,fun W h => ?_⟩
  obtain ⟨G,hμ,loopless,scale⟩ := W.prepare h
  obtain ⟨m,hs,hv⟩ := Chord.finite_primal G
  let v := Chord.rows m
  obtain ⟨a,ha⟩ := Matching.maximum G (fun _ _ => 1)
  obtain ⟨b,hb⟩ := Matching.maximum G (Matching.net G v)
  exact ⟨G,m,a,b,hs,hμ,loopless,scale,hv,ha,hb,
    fun x r => ⟨run_unit G v a b book loopless x r,run_product G v a b book loopless x r⟩,
    W.finite_for hμ loopless scale hv hc a b ha hb⟩

private theorem rational_for {w : V → V → ℚ} (hw : ∀ i j, (w i j : ℝ) = W.w i j)
    (h : 0 < W.total) (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    (scale : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    (t : V → V → ℚ) (hv : G.Primal (Chord.rows (Chord.nearest t)) (1/10^22))
    (u : Grid.Cell (Grid.size V) → ℚ)
    (hu : ∀ a, |(u a:ℝ) - 2^Grid.depth V * (Grid.bins V).real {a}| ≤ 1/2)
    (book : Grid.Book V)
    (hb : ∀ a, (Dyadic.request (Grid.size V) (Dyadic.estimate u) a : ℝ) /
      2^Grid.depth V ≤ ((Grid.coin V).map book).real {a})
    (a b : Matching G)
    (ha : ∀ d : Matching G, Rational.objective w d (fun _ _ => 1) ≤
      Rational.objective w a (fun _ _ => 1))
    (hp : ∀ d : Matching G, Rational.objective w d (Rational.score w (Chord.nearest t)) ≤
      Rational.objective w b (Rational.score w (Chord.nearest t))) :
    let v := Chord.rows (Chord.nearest t)
    (∀ y r, ‖run G v a b book y r‖ = 1 ∧ BlockProduct (run G v a b book y r)) ∧
    ∀ ψ : State V, ‖ψ‖ = 1 → 7401/10000 * W.energy ψ ≤ meanRun G v a b book W.energy := by
  have hc : Grid.Law book := Dyadic.any_assignment (Grid.bins V) (Grid.size_pos V)
    (Dyadic.covers_of_estimate _ _ u hu) book hb
  exact ⟨fun y r => ⟨run_unit G _ a b book loopless y r,run_product G _ a b book loopless y r⟩,
    W.finite_for hμ loopless scale hv hc a b
    (Rational.optimal hw h scale (f := fun _ _ => 1) (g := fun _ _ => 1)
      (fun _ _ => Rat.cast_one) ha)
    (Rational.optimal hw h scale (Rational.score_eq _ hw h scale) hp)⟩

/-- The oracle interface for rational inputs. Every approximate row and mass
estimate in the stated windows works. The last two inputs use only rational
matching weights. No promise about a quantum state enters these choices. -/
theorem from_estimates {w : V → V → ℚ} (hw : ∀ i j, (w i j : ℝ) = W.w i j)
    (h : 0 < W.total) (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    (scale : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    {x : V → EuclideanSpace ℝ V} (hx : G.Primal x (1/10^23))
    (t : V → V → ℚ) (ht : ∀ i j, |(t i j:ℝ) - x i j| ≤ 1 / (2 * Chord.scale V : ℝ))
    (u : Grid.Cell (Grid.size V) → ℚ)
    (hu : ∀ a, |(u a:ℝ) - 2^Grid.depth V * (Grid.bins V).real {a}| ≤ 1/2)
    (book : Grid.Book V)
    (hb : ∀ a, (Dyadic.request (Grid.size V) (Dyadic.estimate u) a : ℝ) /
      2^Grid.depth V ≤ ((Grid.coin V).map book).real {a})
    (a b : Matching G)
    (ha : ∀ d : Matching G, Rational.objective w d (fun _ _ => 1) ≤
      Rational.objective w a (fun _ _ => 1))
    (hp : ∀ d : Matching G, Rational.objective w d (Rational.score w (Chord.nearest t)) ≤
      Rational.objective w b (Rational.score w (Chord.nearest t))) :
    let v := Chord.rows (Chord.nearest t)
    (∀ y r, ‖run G v a b book y r‖ = 1 ∧ BlockProduct (run G v a b book y r)) ∧
    ∀ ψ : State V, ‖ψ‖ = 1 → 7401/10000 * W.energy ψ ≤ meanRun G v a b book W.energy := by
  exact W.rational_for hw h hμ loopless scale t
    (Chord.primal G hx (Chord.near_of_estimate t ht)) u hu book hb a b ha hp

/-- Rational estimates of a Gram factor are allowed to violate the unit
diagonal. The matrix solver supplies an objective tolerance of 10⁻²⁴.
The diagonal and other entries of the factor Gram matrix may err by 10⁻²⁵. -/
theorem from_matrix {w : V → V → ℚ} (hw : ∀ i j, (w i j : ℝ) = W.w i j)
    (h : 0 < W.total) (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    (scale : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    {X : Matrix V V ℝ} (hx : Elliptope.Solution G X)
    (t : V → V → ℚ) (ht : Elliptope.Accurate X t)
    (u : Grid.Cell (Grid.size V) → ℚ)
    (hu : ∀ a, |(u a:ℝ) - 2^Grid.depth V * (Grid.bins V).real {a}| ≤ 1/2)
    (book : Grid.Book V)
    (hb : ∀ a, (Dyadic.request (Grid.size V) (Dyadic.estimate u) a : ℝ) /
      2^Grid.depth V ≤ ((Grid.coin V).map book).real {a})
    (a b : Matching G)
    (ha : ∀ d : Matching G, Rational.objective w d (fun _ _ => 1) ≤
      Rational.objective w a (fun _ _ => 1))
    (hp : ∀ d : Matching G, Rational.objective w d (Rational.score w (Chord.nearest t)) ≤
      Rational.objective w b (Rational.score w (Chord.nearest t))) :
    let v := Chord.rows (Chord.nearest t)
    (∀ y r, ‖run G v a b book y r‖ = 1 ∧ BlockProduct (run G v a b book y r)) ∧
    ∀ ψ : State V, ‖ψ‖ = 1 → 7401/10000 * W.energy ψ ≤ meanRun G v a b book W.energy := by
  exact W.rational_for hw h hμ loopless scale t
    (Elliptope.feasible_rows hx ht) u hu book hb a b ha hp

/-- On a zero-weight instance return the all-zero computational basis state. -/
theorem zero_output (h : W.total = 0) :
    let zero : State V := EuclideanSpace.single (fun _ => false) 1
    ‖zero‖ = 1 ∧ BlockProduct zero ∧ ∀ ψ : State V, 7401/10000 * W.energy ψ ≤ W.energy zero := by
  dsimp only
  constructor
  · rw [EuclideanSpace.single,PiLp.norm_single,norm_one]
  refine ⟨zero_blocks,fun ψ => ?_⟩
  rw [W.zero_energy h,W.zero_energy h,mul_zero]

/-- Passing between the two common multiplicative normalizations. -/
theorem half_scale (x y : ℝ) :
    7401/10000 * (x/2) ≤ y/2 ↔ 7401/10000 * x ≤ y := by
  constructor <;> intro hx <;> linarith

/-- The finite coin, angular error and padding allowances in the paper. -/
theorem error_budget :
    Refined.c ≤ Dyadic.prob ∧ Dyadic.prob < Refined.c + 1/2^24 ∧
    (1-Refined.c) * (2/10^7) + 3 * (Dyadic.prob-Refined.c) ≤ 5/10^7 ∧
    3 * (1+(7401/10000 : ℝ))/10^8 = 52203/10^12 ∧
    (52203/10^12 : ℝ) ≤ 5/10^7 := by
  norm_num [Refined.c, Dyadic.prob]

theorem benchmarks :
    (7401/10000 : ℝ) - 7400/10000 = 1/10000 ∧
    (7401/10000 : ℝ) - 7350/10000 = 51/10000 ∧
    (7401/10000 : ℝ) - 7336/10000 = 13/2000 ∧
    (7401/10000 : ℝ) - 7301/10000 = 1/100 ∧
    (7401/10000 : ℝ) - 7224/10000 = 177/10000 ∧
    (7401/10000 : ℝ) - 7210/10000 = 191/10000 ∧
    (7401/10000 : ℝ) - 68510/100000 = 11/200 ∧
    (7401/10000 : ℝ) - 5/7 = 1807/70000 ∧
    (68510/100000 : ℝ) < 5/7 ∧ (5/7 : ℝ) < 7350/10000 ∧
    (7350/10000 : ℝ) < 7401/10000 := by norm_num

end QuantumXY.Weights

noncomputable section
namespace QuantumXY.Weights
open Qubit MeasureTheory

private lemma one_word {k : ℕ} (u : Dyadic.Word k) :
    (Dyadic.fair k).real {u} = (1:ℝ) / 2^k := by
  simpa only [Finset.coe_singleton,Finset.card_singleton,Nat.cast_one] using
    Dyadic.fair_mass (k := k) {u}

variable {V : Type*} [Fintype V] [DecidableEq V]

private lemma flatten (h : (V → Grid.Letter V) → Dyadic.Word 24 → ℝ) :
    (∫ x, ∫ w, h x w ∂Dyadic.fair 24 ∂Grid.seeds V) =
      (∑ x, ∑ w, h x w) / (2:ℝ)^(Fintype.card V * Grid.depth V + 24) := by
  have hw (x : V → Grid.Letter V) :
      (∫ w, h x w ∂Dyadic.fair 24) = (1/(2:ℝ)^24) * ∑ w, h x w := by
    rw [integral_fintype Integrable.of_finite, Finset.mul_sum]
    simp only [one_word, smul_eq_mul]
  simp_rw [hw]
  rw [integral_fintype Integrable.of_finite]
  have hx (x : V → Grid.Letter V) :
      (Grid.seeds V).real {x} = (1/(2:ℝ)^(Grid.depth V))^(Fintype.card V) := by
    rw [Grid.seeds, Dyadic.atom]
    simp only [Grid.coin, one_word, Finset.prod_const, Finset.card_univ]
  simp only [hx, smul_eq_mul, ← Finset.mul_sum, div_pow, one_pow, ← pow_mul]
  rw [pow_add, Nat.mul_comm (Fintype.card V)]
  ring

/-- Raw finite average over fair words on every weight matrix, including zero total. -/
theorem finite_average (W : Weights V) :
    ∃ f : (V → Grid.Letter V) → Dyadic.Word 24 → State V,
      (∀ x w, ‖f x w‖ = 1 ∧ BlockProduct (f x w)) ∧
      ∀ ψ : State V, ‖ψ‖ = 1 →
        (7401:ℝ)/10000 * W.energy ψ ≤
          (∑ x, ∑ w, W.energy (f x w)) / (2:ℝ)^(Fintype.card V * Grid.depth V + 24) := by
  rcases W.total_nonneg.eq_or_lt with hz | hp
  · have H := W.zero_output hz.symm
    refine ⟨fun _ _ => EuclideanSpace.single (fun _ => false) 1, fun _ _ => ⟨H.1,H.2.1⟩, ?_⟩
    intro ψ _
    simp [W.zero_energy hz.symm]
  obtain ⟨book, _, h⟩ := Weights.finite_guarantee V
  obtain ⟨G, m, a, b, _, _, _, _, _, _, _, hu, good⟩ := h W hp
  refine ⟨run G (Chord.rows m) a b book, hu, ?_⟩
  intro ψ hψ
  exact (good ψ hψ).trans_eq (flatten (fun x w => W.energy (run G (Chord.rows m) a b book x w)))

/-- A single block state for all unit inputs, for the unpadded Hamiltonian. -/
theorem one_block_state (W : Weights V) :
    ∃ φ : State V, ‖φ‖ = 1 ∧ BlockProduct φ ∧
      ∀ ψ : State V, ‖ψ‖ = 1 → (7401:ℝ)/10000 * W.energy ψ ≤ W.energy φ := by
  obtain ⟨f, hf, he⟩ := finite_average W
  let Ω := (V → Grid.Letter V) × Dyadic.Word 24
  let E := fun ω : Ω => W.energy (f ω.1 ω.2)
  obtain ⟨a, _, best⟩ := Finset.exists_max_image (Finset.univ : Finset Ω) E
    Finset.univ_nonempty
  refine ⟨f a.1 a.2, (hf a.1 a.2).1, (hf a.1 a.2).2, ?_⟩
  intro ψ hψ
  refine (he ψ hψ).trans ?_
  have h : (∑ ω : Ω, E ω) ≤ ∑ _ω : Ω, E a :=
    Finset.sum_le_sum best
  rw [Finset.sum_const,Finset.card_univ,show Fintype.card Ω = 2^(Fintype.card V * Grid.depth V + 24) from
    Grid.random_bits V,
    nsmul_eq_mul, Nat.cast_pow, Nat.cast_ofNat] at h
  rw [div_le_iff₀ (by positivity), mul_comm]
  rw [Fintype.sum_prod_type] at h
  exact h

end QuantumXY.Weights
