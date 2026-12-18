import QuantumXY.Weights
import QuantumXY.GaussianRounding

/-! The unnormalized Hamiltonian. Each ordered pair has half the supplied
weight. The padding error estimate is uniform over the unit sphere. -/
noncomputable section
namespace QuantumXY.Weights
open MeasureTheory Qubit
variable {V : Type*} [Fintype V] [DecidableEq V] (W : Weights V)

def operator (ψ : State V) : State V :=
  ∑ e : V × V, (W.w e.1 e.2 / 2) •
    (ψ - (X e.1 (X e.2 ψ) + Y e.1 (Y e.2 ψ)))

def energy (ψ : State V) := inner ℝ ψ (W.operator ψ)

theorem zero_energy (h : W.total = 0) (ψ : State V) : W.energy ψ = 0 := by
  simp [energy,operator,W.zero_weights h]

def edge (ψ : State V) (i j : V) := 1 - inner ℝ ψ ((operators V).pair ψ i j)

theorem energy_sum {ψ : State V} (hψ : ‖ψ‖ = 1) :
    2 * W.energy ψ = ∑ e : V × V, W.w e.1 e.2 * edge ψ e.1 e.2 := by
  simp only [energy,operator,inner_sum,real_inner_smul_right,inner_sub_right,
    real_inner_self_eq_norm_sq,hψ,one_pow,Finset.mul_sum]
  refine Finset.sum_congr rfl fun e _ => ?_
  rw [← mul_assoc,mul_div_cancel₀ _ (by norm_num : (2:ℝ) ≠ 0)]
  rfl

lemma edge_bound {ψ : State V} (hψ : ‖ψ‖ = 1) (i j : V) : |edge ψ i j| ≤ 3 := by
  let P := operators V
  have hx (k : V) : ‖P.X k ψ‖ = 1 := by
    have h := P.isoX k ψ ψ
    rw [real_inner_self_eq_norm_sq,real_inner_self_eq_norm_sq,hψ] at h
    nlinarith [norm_nonneg (P.X k ψ)]
  have hy (k : V) : ‖P.Y k ψ‖ = 1 := by
    have h := P.isoY k ψ ψ
    rw [real_inner_self_eq_norm_sq,real_inner_self_eq_norm_sq,hψ] at h
    nlinarith [norm_nonneg (P.Y k ψ)]
  have h := abs_real_inner_le_norm (P.X i ψ) (P.X j ψ)
  have k := abs_real_inner_le_norm (P.Y i ψ) (P.Y j ψ)
  rw [hx,hx,abs_le] at h
  rw [hy,hy,abs_le] at k
  change |1 - inner ℝ ψ (P.pair ψ i j)| ≤ 3
  rw [Pauli.pair,inner_add_right,← P.adjX,← P.adjY,abs_le]
  constructor <;> linarith

theorem padding_error {G : Graph V}
    (scale : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    {ψ : State V} (hψ : ‖ψ‖ = 1) :
    |W.padded.total * G.arc (edge ψ) - 2*W.energy ψ| ≤ 3*W.padded.total / 10^8 := by
  rw [Refined.arc_sum,Finset.mul_sum,W.energy_sum hψ,← Finset.sum_sub_distrib]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  calc
    _ ≤ ∑ e : V × V, 3 * W.extra e.1 e.2 := by
      refine Finset.sum_le_sum fun e _ => ?_
      rw [← mul_assoc,scale,← sub_mul]
      change |(W.w e.1 e.2 + W.extra e.1 e.2 - W.w e.1 e.2) * _| ≤ _
      rw [add_sub_cancel_left,abs_mul,abs_of_nonneg (W.extra_nonneg _ _),mul_comm]
      exact mul_le_mul_of_nonneg_right (edge_bound hψ _ _) (W.extra_nonneg _ _)
    _ ≤ _ := by
      rw [← Finset.mul_sum]
      linarith only [W.budget,W.total_le]

lemma planar_sum {G : Graph V} (b : Matching G) (v : V → EuclideanSpace ℝ V)
    (loopless : ∀ i, G.q i i = 0)
    {z : V → ℂ} (hz : ∀ i, ‖z i‖ = 1) :
    2 * W.energy ((partialPair G v z).state b z) =
      ∑ e : V × V, W.w e.1 e.2 * planarValue b v z e.1 e.2 := by
  rw [W.energy_sum (Shape.state_unit _ b loopless hz)]
  refine Finset.sum_congr rfl ?_
  rintro ⟨i,j⟩ _
  by_cases he : i = j
  · subst j
    simp [W.diag]
  exact congrArg (W.w i j * ·) (partial_energy b v z loopless hz he)

theorem integrable {G : Graph V} (b : Matching G) (loopless : ∀ i, G.q i i = 0)
    {v : V → EuclideanSpace ℝ V} (hv : ∀ i, ‖v i‖ = 1) :
    Integrable (fun g => W.energy ((partialPair G v (Gaussian.draw v g)).state b (Gaussian.draw v g)))
      (Gaussian.source V) := by
  have hp := Gaussian.moments G hv
  have hi : Integrable (fun g => ∑ e : V × V,
      W.w e.1 e.2 * planarValue b v (Gaussian.draw v g) e.1 e.2) (Gaussian.source V) :=
    integrable_finsetSum _ (fun e _ => (avg_integrable b hp e.1 e.2).const_mul _)
  refine (hi.const_mul (1/2:ℝ)).congr (Filter.Eventually.of_forall fun g => ?_)
  beta_reduce
  rw [← W.planar_sum b v loopless (Gaussian.draw_unit g)]
  ring

end QuantumXY.Weights
