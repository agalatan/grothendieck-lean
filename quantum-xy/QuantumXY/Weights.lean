import QuantumXY.Packing

/-! Raw undirected edge weights may have isolated sites. Add a small
positive weight to every off-diagonal entry before normalizing. The
fixed slack in the rounded comparison covers the cost of this perturbation. -/
noncomputable section
namespace QuantumXY

structure Weights (V : Type*) where
  w : V → V → ℝ
  nonneg : ∀ i j, 0 ≤ w i j
  symm : ∀ i j, w i j = w j i
  diag : ∀ i, w i i = 0

namespace Weights
variable {V : Type*} [Fintype V] (W : Weights V)

/-- The oriented sum counts each undirected edge twice. -/
def total := ∑ e : V × V, W.w e.1 e.2

lemma total_nonneg : 0 ≤ W.total := Finset.sum_nonneg fun _ _ => W.nonneg _ _

lemma zero_weights (h : W.total = 0) (i j : V) : W.w i j = 0 := by
  have he : W.w i j ≤ W.total := Finset.single_le_sum
    (f := fun e : V × V => W.w e.1 e.2) (fun _ _ => W.nonneg _ _) (Finset.mem_univ (i,j))
  exact le_antisymm (he.trans_eq h) (W.nonneg _ _)

def degree (i : V) := ∑ j, W.w i j

theorem normalize (h : 0 < W.total) (hd : ∀ i, 0 < W.degree i) :
    ∃ G : Graph V, (∀ i, 0 < G.μ i) ∧ (∀ i, G.q i i = 0) ∧
      ∀ e : V × V, W.total * Refined.weight G e = W.w e.1 e.2 := by
  have hh (i j : V) : W.degree i / W.total * (W.w i j / W.degree i) =
      W.w i j / W.total := by
    have := hd i
    field_simp
  let G : Graph V := {
    μ := fun i => W.degree i / W.total
    q := fun i j => W.w i j / W.degree i
    μ0 := fun i => (div_pos (hd i) h).le
    q0 := fun i j => div_nonneg (W.nonneg i j) (hd i).le
    total := by
      rw [← Finset.sum_div,show ∑ i, W.degree i = W.total by
        simp only [degree,total,Fintype.sum_prod_type],
        div_self h.ne']
    row := fun i => by rw [← Finset.sum_div]; exact div_self (hd i).ne'
    balance := fun i j => by rw [hh,hh,W.symm i j] }
  refine ⟨G,fun i => div_pos (hd i) h,fun i => by simp [G,W.diag],?_⟩
  rintro ⟨i,j⟩
  change W.total * (W.degree i / W.total * (W.w i j / W.degree i)) = W.w i j
  rw [hh,mul_div_cancel₀ _ h.ne']

def epsilon :=
  W.total / ((Fintype.card (V × V) : ℝ)+1) / 10^8

variable [DecidableEq V]

def extra (i j : V) := if i = j then 0 else W.epsilon

lemma extra_nonneg (i j : V) : 0 ≤ W.extra i j := by
  have := W.total_nonneg
  unfold extra epsilon
  split <;> positivity

def padded : Weights V where
  w i j := W.w i j + W.extra i j
  nonneg i j := add_nonneg (W.nonneg i j) (W.extra_nonneg i j)
  symm i j := by rw [W.symm i j]; simp only [extra,eq_comm (a := i)]
  diag i := by simp [W.diag,extra]

lemma total_le : W.total ≤ W.padded.total :=
  Finset.sum_le_sum fun _ _ => le_add_of_nonneg_right (W.extra_nonneg _ _)

lemma budget : (∑ e : V × V, W.extra e.1 e.2) ≤ W.total / 10^8 := by
  have hn := W.total_nonneg
  have he : 0 ≤ W.epsilon := by unfold epsilon; positivity
  calc
    _ ≤ ∑ _e : V × V, W.epsilon := Finset.sum_le_sum fun e _ => by
      unfold extra
      split
      · exact he
      exact le_rfl
    _ = (Fintype.card (V × V) : ℝ)*W.epsilon := by simp
    _ ≤ ((Fintype.card (V × V) : ℝ)+1)*W.epsilon :=
      mul_le_mul_of_nonneg_right (by linarith) he
    _ = _ := by unfold epsilon; field_simp

lemma padded_positive (h : 0 < W.total) (i : V) : 0 < W.padded.degree i := by
  have hx : ∃ j, i ≠ j := by
    by_contra! hh
    have hz : W.total = 0 := Finset.sum_eq_zero fun e _ => by
      rw [← hh e.1,← hh e.2,W.diag]
    exact h.ne' hz
  obtain ⟨j,hj⟩ := hx
  have hp : 0 < W.extra i j := by rw [extra,ite_eq_right hj]; unfold epsilon; positivity
  exact lt_of_lt_of_le (add_pos_of_nonneg_of_pos (W.nonneg i j) hp)
    (Finset.single_le_sum (f := W.padded.w i) (fun _ _ => W.padded.nonneg _ _)
      (Finset.mem_univ j))

theorem prepare (h : 0 < W.total) :
    ∃ G : Graph V, (∀ i, 0 < G.μ i) ∧ (∀ i, G.q i i = 0) ∧
      ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2 :=
  W.padded.normalize (lt_of_lt_of_le h W.total_le) (W.padded_positive h)

end Weights
end QuantumXY
