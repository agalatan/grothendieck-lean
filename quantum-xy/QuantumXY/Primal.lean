import QuantumXY.Diagonal
import QuantumXY.Perturb
import QuantumXY.Series

/-! An optimum and its complementary dual exist on every loopless graph
with positive vertex masses. Only primal accuracy is needed for the score. -/
noncomputable section
namespace QuantumXY.Graph
variable {V : Type*} [Fintype V] (G : Graph V)

/-- The graph and the desired tolerance determine this predicate without
reference to any quantum state, dual certificate or rounding outcome. -/
def Primal (v : V → EuclideanSpace ℝ V) (ε : ℝ) : Prop :=
  (∀ i, ‖v i‖ = 1) ∧ ∀ u : V → EuclideanSpace ℝ V, (∀ i, ‖u i‖ = 1) →
    G.arc (corr u) - G.arc (corr v) ≤ ε

theorem exists_dual (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0) :
    ∃ w : V → EuclideanSpace ℝ V, G.Dual (G.localX w) w := by
  obtain ⟨w,hw,best⟩ := G.exists_max
  exact ⟨w,G.psd_dual hμ loopless hw (G.optimal_psd hw best)⟩

theorem exists_primal {ε : ℝ} (hε : 0 ≤ ε) : ∃ v, G.Primal v ε := by
  obtain ⟨w,hw,best⟩ := G.exists_max
  exact ⟨w,hw,fun v hv => (sub_nonpos.mpr (best v hv)).trans hε⟩

variable {G} {g v : V → EuclideanSpace ℝ V} {z : V → V → ℝ} {m : ℝ}

/-- Even on input vectors with energy below one the score has a uniform
floor. No hypothesis that the input maximizes the Hamiltonian is needed. -/
private theorem score_floor (S : G.Spin g z m)
    (hv : ∀ i, ‖v i‖ = 1) (hr : -(1/10^22) ≤ G.arc (corr v)) :
    9/10 ≤ G.mixture signedMoment v m := by
  have hm := S.spectral (fun _ _ => 0) (fun _ _ => rfl) (fun _ _ => Or.inl rfl)
  simp only [zero_mul,arc_const] at hm
  have he := G.arc_mono (f := fun _ _ => 0) (g := fun i j => excess signedMoment (corr v i j))
    (fun i j => excess_nonneg signed_phase (corr_bounds hv i j).1 (corr_bounds hv i j).2)
  have hi := G.arc_mono (f := fun _ _ => 0) (g := G.improvement v)
    (fun _ _ => le_max_right _ _)
  rw [arc_const] at he hi
  unfold mixture enhanced
  rw [planar_eq]
  unfold c α keep loss
  linarith only [he,hi,hr,hm]

theorem Spin.primal_score (S : G.Spin g z m)
    (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    (hv : G.Primal v (1/10^22)) :
    7220/10000 * G.energy g ≤ G.mixture signedMoment v m - 1/10^6 := by
  obtain ⟨w,D⟩ := G.exists_dual hμ loopless
  have gap := hv.2 w D.unit
  rw [D.value] at gap
  rcases le_total 1 (G.energy g) with h | h
  · exact S.finite_precision D signed_phase hv.1 gap h le_rfl
  have hn : 0 ≤ mean G.μ (G.localX w) :=
    Finset.sum_nonneg fun i _ => mul_nonneg (G.μ0 i) (D.nonneg i)
  have hh := score_floor S hv.1 (by linarith only [gap,hn])
  linarith only [hh,h]

end QuantumXY.Graph
