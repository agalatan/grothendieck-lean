import QuantumXY.SDP

/-! From the spin and spectral inputs to the two averaged budgets.
All quantities have been divided by the total edge weight. -/
noncomputable section
namespace QuantumXY.Graph
variable {V H : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]

def localT (G : Graph V) (z : V → V → ℝ) (i : V) : ℝ :=
  mean (G.q i) fun j => G.q i j * z i j

/-- Quantum input to the rounding theorem. Use a Gram realization g of the
averaged XX and YY correlations, z = -⟨ZZ⟩ and m = matching weight / total weight.
The spectral bound is required on every undirected edge subset. -/
structure Spin (G : Graph V) (g : V → H) (z : V → V → ℝ) (m : ℝ) : Prop where
  unit : ∀ i, ‖g i‖ = 1
  symm : ∀ i j, z i j = z j i
  upper : ∀ i j, z i j ≤ 1
  bell : ∀ i j, 2*corr g i j ≤ 1+z i j
  variance : ∀ i, (-2*G.localX g i)^2 ≤ 2*G.localB g i + 2*G.localT z i
  spectral : ∀ keep : V → V → ℝ, (∀ i j, keep i j = keep j i) →
    (∀ i j, keep i j = 0 ∨ keep i j = 1) →
    G.arc (fun i j => keep i j * (2*corr g i j + z i j - 1)) ≤ 2*m

def debt (G : Graph V) (y : V → ℝ) (z : V → V → ℝ) : ℝ :=
  mean G.μ fun i => price (U (y i))/(1+y i) * G.localT z i

variable {G : Graph V} {g v w : V → H} {z : V → V → ℝ} {m : ℝ} {y : V → ℝ}

/-- Select the positive subgraph and apply the Bell inequality to the other edges. -/
theorem Spin.matching (S : G.Spin g z m) :
    2*G.arc (corr g) + G.arc (fun i j => max (z i j) 0) ≤ 1+2*m := by
  let keep := fun i j => if 0 < 2*corr g i j + z i j - 1 then (1 : ℝ) else 0
  have h := S.spectral keep (by
    intro i j
    unfold keep corr
    rw [real_inner_comm (g j) (g i), S.symm i j]) (by
    intro i j
    unfold keep
    split <;> simp)
  have he := G.arc_mono (f := fun i j => 2*corr g i j + max (z i j) 0)
    (g := fun i j => 1 + keep i j*(2*corr g i j + z i j - 1)) (by
      intro i j
      unfold keep
      have hb := S.bell i j
      rw [add_max, max_le_iff]
      split <;> constructor <;> linarith)
  rw [arc_add, arc_mul, arc_add, arc_const] at he
  linarith only [h, he]

/-- Full-modulus singlet matching bound, retaining -z on negative-z edges. -/
theorem Spin.matching_abs (S : G.Spin g z m) :
    2*G.arc (corr g) + G.arc (fun i j => |z i j|) ≤ 1+2*m := by
  let keep := fun i j => if 0 < 2*corr g i j + z i j - 1 then (1 : ℝ) else 0
  have h := S.spectral keep (by
    intro i j
    unfold keep corr
    rw [real_inner_comm (g j) (g i), S.symm i j]) (by
    intro i j
    unfold keep
    split <;> simp)
  have he := G.arc_mono (f := fun i j => 2*corr g i j + |z i j|)
    (g := fun i j => 1 + keep i j*(2*corr g i j + z i j - 1)) (by
      intro i j
      unfold keep
      have hb := S.bell i j
      rcases le_total 0 (z i j) with hz | hz
      · rw [abs_of_nonneg hz]
        split <;> linarith
      · rw [abs_of_nonpos hz]
        split <;> linarith)
  rw [arc_add, arc_mul, arc_add, arc_const] at he
  linarith only [h, he]

/-- The local spin and dual inequalities averaged over vertices. -/
theorem Spin.vertices (S : G.Spin g z m) (D : G.Dual y w) :
    γ*(1+2*G.arc (corr g)) ≤ (1-c)*α*(1+mean G.μ y) + 2*c*G.arc (corr g) +
      G.debt y z := by
  have h := mean_mono G.μ0 fun i =>
    vertex (y i) (G.localX g i) (G.localB g i) (G.localT z i)
      (D.nonneg i) (G.local_gram S.unit i) (S.variance i)
  simp only [mean_add, mean_sub, mean_mul, mean_const G.total] at h
  have ht := G.trace_bound D.nonneg D.psd S.unit
  have hx : mean G.μ (G.localX g) = G.arc (corr g) := rfl
  rw [hx] at h
  unfold debt
  linarith only [h, mul_le_mul_of_nonneg_left ht (by norm_num [L] : 0 ≤ L)]

/-- Double counting, using reversibility of the edge measure. -/
theorem double_count (G : Graph V) (y : V → ℝ) (hz : ∀ i j, z i j = z j i) :
    G.arc (fun i j => (share (y i) (G.q i j) * price (U (y i)) +
      share (y j) (G.q j i) * price (U (y j)))*z i j/4) = G.debt y z := by
  let f := fun i j => share (y i) (G.q i j)*price (U (y i))*z i j
  have he : G.arc f = 2*G.debt y z := by
    unfold arc debt
    rw [← mean_mul]
    congr 1
    funext i
    simp only [mean, f, localT, Finset.mul_sum, share]
    exact Finset.sum_congr rfl fun j _ => by ring
  have hh : (fun i j => (share (y i) (G.q i j) * price (U (y i)) +
      share (y j) (G.q j i) * price (U (y j)))*z i j/4) =
      fun i j => (1/4 : ℝ)*(f i j + f j i) := by
    funext i j
    unfold f
    rw [hz j i]
    ring
  rw [hh, arc_mul, arc_add, G.swap f, he]
  ring

/-- Gain computed solely from the primal vectors and the graph. -/
def improvement (G : Graph V) (v : V → H) (i j : V) : ℝ :=
  bonus (corr v i j) (G.q i j) (G.q j i) (G.localX v i) (G.localX v j)

lemma row_le (G : Graph V) (y : V → ℝ) (hv : ∀ i, ‖v i‖ = 1) (i : V) :
    G.localX v i ≤ y i + G.err y v i := by
  have hh := abs_real_inner_le_norm (v i) (G.action y v i)
  rw [hv, one_mul, abs_le] at hh
  have h := hh.1
  unfold action at h
  rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq, hv, inner_nbr] at h
  unfold err action
  linarith

/-- The debt in the vertex inequality is paid once per undirected edge. -/
theorem Spin.edges (S : G.Spin g z m) (D : G.Dual y w)
    {F : ℝ → ℝ} (hf : Phase F) (hv : ∀ i, ‖v i‖ = 1) :
    G.debt y z ≤ c*G.arc (fun i j => max (z i j) 0) +
      (1-c)*(keep * G.arc (fun i j => excess F (corr v i j)) + G.arc (G.improvement v)) +
      30000*mean G.μ (G.err y v) := by
  have rev : ∀ i j, EndPoint (y j) (G.q j i) (corr v i j) (G.err y v j) := by
    intro i j
    rw [show corr v i j = corr v j i by unfold corr; rw [real_inner_comm (v i) (v j)]]
    exact D.endpoint hv j i
  have h := G.arc_mono fun i j =>
    edge_loss hf (corr_bounds hv i j).1 (corr_bounds hv i j).2 (D.endpoint hv i j)
      (rev i j) (D.minor i j) (S.upper i j) (G.row_le y hv i) (G.row_le y hv j)
  rw [G.double_count y S.symm] at h
  unfold improvement
  simp only [arc_add, arc_mul, left, right] at h
  linarith only [h]

end QuantumXY.Graph
