import QuantumXY.FlipSum

/-! Exact amplitudes of the output blocks in the computational basis.
The common normalization is the square root of the number of bit strings. -/
noncomputable section
namespace QuantumXY.Qubit
open scoped ComplexConjugate
variable {V : Type*} [DecidableEq V] [Fintype V]

def azimuth (z : V → ℂ) (b : V → Bool) : ℂ :=
  ∏ i, if b i then z i else 1

def cosine (z : V → ℂ) (i j : V) := -inner ℝ (z i) (z j)

variable {z : V → ℂ}

omit [DecidableEq V] in
lemma azimuth_unit (hz : ∀ i, ‖z i‖ = 1) (b : V → Bool) :
    ‖azimuth z b‖ = 1 := by
  unfold azimuth
  rw [norm_prod]
  exact Finset.prod_eq_one fun i _ => by split <;> simp [hz]

private lemma shift (hz : ∀ i, ‖z i‖ = 1) (i : V) (b : V → Bool) :
    azimuth z (toggle i b) = (if b i then conj (z i) else z i) * azimuth z b := by
  let f := fun (x : V → Bool) k => if x k then z k else 1
  have he : ∏ k ∈ Finset.univ.erase i, f (toggle i b) k =
      ∏ k ∈ Finset.univ.erase i, f b k := by
    refine Finset.prod_congr rfl fun k hk => ?_
    simp [f,toggle,(Finset.mem_erase.mp hk).1]
  have hi := Finset.mem_univ i
  change (∏ k, f (toggle i b) k) = _ * (∏ k, f b k)
  rw [← Finset.prod_erase_mul _ (f (toggle i b)) hi,← Finset.prod_erase_mul _ (f b) hi,he]
  have hc : conj (z i)*z i = 1 := by
    rw [← Complex.normSq_eq_conj_mul_self,Complex.normSq_eq_norm_sq,hz]
    norm_num
  have hh : f (toggle i b) i = (if b i then conj (z i) else z i)*f b i := by
    cases h : b i <;> simp [f,toggle,h,hc]
  rw [hh]
  ring

private lemma direction (hz : ∀ i, ‖z i‖ = 1) {i j : V} (hij : i ≠ j)
    {b : V → Bool} (hd : b i ≠ b j) :
    inner ℝ (azimuth z b) (azimuth z (flip i j b)) = -cosine z i j := by
  have he : azimuth z b * conj (azimuth z b) = 1 := by
    rw [Complex.mul_conj,Complex.normSq_eq_norm_sq,azimuth_unit hz]
    norm_num
  rw [Complex.inner,flip,shift hz,shift hz,show toggle i b j = b j by simp [toggle,hij.symm],
    ← mul_assoc,mul_assoc _ (azimuth z b),he,mul_one]
  unfold cosine
  rw [neg_neg]
  cases hi : b i <;> cases hj : b j <;> simp [hi,hj] at hd ⊢

lemma pair_bits (ψ : State V) {i j : V} (hij : i ≠ j) (b : V → Bool) :
    (operators V).pair ψ i j b = (Shape.diff i j b) • ψ (flip i j b) := by
  change X i (X j ψ) b + Y i (Y j ψ) b = _
  rw [X_apply,X_apply,Y_apply,Y_apply,show toggle i b j = b j by simp [toggle,hij.symm],← mul_assoc]
  unfold Shape.diff flip
  cases b i <;> cases b j <;> simp [phase,Complex.I_mul_I,two_smul]

namespace Shape
variable (s : Shape V) {G : Graph V} (m : Matching G)

def raw (z : V → ℂ) : State V :=
  WithLp.toLp 2 fun b => s.amp m.edges b • azimuth z b

def state (z : V → ℂ) : State V :=
  (Real.sqrt (Fintype.card (V → Bool) : ℝ))⁻¹ • s.raw m z

private lemma scale_id : let c : ℝ := Fintype.card (V → Bool); (Real.sqrt c)⁻¹ * (Real.sqrt c)⁻¹ * c = 1 := by
  have h : (0 : ℝ) < Fintype.card (V → Bool) := by exact_mod_cast Fintype.card_pos
  dsimp
  rw [← mul_inv,← sq,Real.sq_sqrt h.le,inv_mul_cancel₀ h.ne']

theorem state_unit (loopless : ∀ i, G.q i i = 0) (hz : ∀ i, ‖z i‖ = 1) :
    ‖s.state m z‖ = 1 := by
  have he : inner ℝ (s.raw m z) (s.raw m z) = (Fintype.card (V → Bool) : ℝ) := by
    rw [PiLp.inner_apply,← s.norm_amp m loopless]
    refine Finset.sum_congr rfl fun b _ => ?_
    change inner ℝ (s.amp m.edges b • azimuth z b) (s.amp m.edges b • azimuth z b) = _
    rw [real_inner_smul_left,real_inner_smul_right,real_inner_self_eq_norm_sq,azimuth_unit hz]
    ring
  have h : inner ℝ (s.state m z) (s.state m z) = 1 := by
    rw [state,real_inner_smul_left,real_inner_smul_right,he,← mul_assoc]
    exact scale_id (V := V)
  rw [real_inner_self_eq_norm_sq] at h
  nlinarith [norm_nonneg (s.state m z)]

theorem pair_expectation (loopless : ∀ i, G.q i i = 0) (hz : ∀ i, ‖z i‖ = 1)
    {i j : V} (hij : i ≠ j) :
    inner ℝ (s.state m z) ((operators V).pair (s.state m z) i j) =
      -(cosine z i j * ∏ e ∈ m.edges, s.gain i j e) := by
  have he : inner ℝ (s.raw m z) ((operators V).pair (s.raw m z) i j) =
      -cosine z i j * ((Fintype.card (V → Bool) : ℝ) * ∏ e ∈ m.edges, s.gain i j e) := by
    rw [PiLp.inner_apply,← s.flip_sum m loopless hij,Finset.mul_sum]
    refine Finset.sum_congr rfl fun b _ => ?_
    rw [pair_bits _ hij,real_inner_smul_right]
    change _ * inner ℝ (s.amp m.edges b • azimuth z b)
      (s.amp m.edges (flip i j b) • azimuth z (flip i j b)) = _
    rw [real_inner_smul_left,real_inner_smul_right]
    by_cases h : b i = b j
    · simp [diff,h]
    rw [direction hz hij h]
    ring
  have hlin : ∀ r : ℝ, (operators V).pair (r • s.raw m z) i j =
      r • (operators V).pair (s.raw m z) i j := by
    intro r
    simp only [Pauli.pair,map_smul,smul_add]
  rw [state,hlin,real_inner_smul_left,real_inner_smul_right,he]
  have hs := scale_id (V := V)
  dsimp only at hs
  linarith only [congrArg (fun t => cosine z i j * (∏ e ∈ m.edges, s.gain i j e) * t) hs]

end Shape
end QuantumXY.Qubit
