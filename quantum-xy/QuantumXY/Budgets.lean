import QuantumXY.SDP

/-! The spin and spectral inputs of the comparison and the singlet matching bound.
All quantities have been divided by the total edge weight. -/
noncomputable section
namespace QuantumXY.Graph
variable {V H : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]

def localT (G : Graph V) (z : V → V → ℝ) (i : V) : ℝ :=
  mean (G.q i) fun j => G.q i j * z i j

def energy (G : Graph V) (g : V → H) : ℝ := 1 + 2 * G.arc (corr g)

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

variable {G : Graph V} {g v w : V → H} {z : V → V → ℝ} {m : ℝ} {y : V → ℝ}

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

lemma row_le (G : Graph V) (y : V → ℝ) (hv : ∀ i, ‖v i‖ = 1) (i : V) :
    G.localX v i ≤ y i + G.err y v i := by
  have hh := abs_real_inner_le_norm (v i) (G.action y v i)
  rw [hv, one_mul, abs_le] at hh
  have h := hh.1
  unfold action at h
  rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq, hv, inner_nbr] at h
  unfold err action
  linarith

end QuantumXY.Graph
