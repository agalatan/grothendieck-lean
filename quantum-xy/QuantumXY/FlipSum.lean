import QuantumXY.Blocks

/-! Flipping the two sites of an XY edge. For different bits an internal
pair contributes the square of its high coefficient. A block crossing the
edge contributes the product of its two coefficients. -/
noncomputable section
namespace QuantumXY.Qubit.Shape
open Refined
variable {V : Type*} [DecidableEq V] (s : Shape V)

open Classical in
def gain (i j : V) (e : V × V) : ℝ :=
  if hit i e ∧ hit j e then s.high e ^ 2
  else if touch (i,j) e then s.low e * s.high e else 1

private lemma one_hit {i j : V} {e : V × V} (he : e.1 ≠ e.2)
    (hi : hit i e) (hj : ¬hit j e) (x : V → Bool) :
    s.fac e x * s.fac e (flip i j x) = s.low e * s.high e := by
  unfold flip
  rw [s.unchanged hj]
  rcases hi with h | h
  · subst i
    simp only [fac,toggle,ite_eq_right he.symm]
    cases x e.1 <;> cases x e.2 <;> simp [mul_comm]
  subst i
  simp only [fac,toggle,ite_eq_right he]
  cases x e.1 <;> cases x e.2 <;> simp [mul_comm]

private lemma touched {i j : V} (hij : i ≠ j) {e : V × V} (he : e.1 ≠ e.2)
    (h : touch (i,j) e) {x : V → Bool} (hd : x i ≠ x j) :
    s.fac e x * s.fac e (flip i j x) = s.gain i j e := by
  unfold gain
  rw [ite_eq_left h]
  split
  · rename_i ht
    have hab : e = (i,j) ∨ e = (j,i) := by
      obtain ⟨a,b⟩ := e
      simp only [hit,Prod.mk.injEq] at ht he ⊢
      grind
    rcases hab with rfl | rfl <;>
      simp [fac,flip,toggle,hij,hij.symm,hd,Ne.symm hd,sq]
  rename_i ht
  by_cases hi : hit i e
  · exact s.one_hit he hi (fun hj => ht ⟨hi,hj⟩) x
  have hj : hit j e := by unfold hit at hi ⊢; unfold touch at h; grind
  unfold flip
  rw [commute]
  exact s.one_hit he hj hi x

variable [Fintype V] {G : Graph V}

open Classical in
private lemma product (m : Matching G) (loopless : ∀ i, G.q i i = 0)
    {i j : V} (hij : i ≠ j) {x : V → Bool} (hd : x i ≠ x j) :
    s.amp m.edges x * s.amp m.edges (flip i j x) =
    (∏ e ∈ m.edges, s.gain i j e) *
      s.amp (m.edges.filter fun e => ¬touch (i,j) e) x ^ 2 := by
  unfold amp
  rw [← Finset.prod_mul_distrib,Finset.prod_filter,← Finset.prod_pow,← Finset.prod_mul_distrib]
  refine Finset.prod_congr rfl fun e he => ?_
  have hn : e.1 ≠ e.2 := by
    have hh := m.pos e he
    intro h
    simp [weight,h,loopless] at hh
  by_cases h : touch (i,j) e
  · rw [s.touched hij hn h hd,ite_eq_right (not_not.mpr h),one_pow,mul_one]
  have hi : ¬hit i e := by unfold hit; unfold touch at h; grind
  have hj : ¬hit j e := by unfold hit; unfold touch at h; grind
  rw [gain,ite_eq_right (fun k => hi k.1),ite_eq_right h,ite_eq_left h,one_mul,
    flip,s.unchanged hj,s.unchanged hi,sq]

def diff (i j : V) (x : V → Bool) : ℝ := if x i = x j then 0 else 2

lemma count {i j : V} (hij : i ≠ j) :
    ∑ x, diff i j x = (Fintype.card (V → Bool) : ℝ) := by
  have hh : ∀ x, diff i j x + diff i j (toggle i x) = 2 := by
    intro x
    simp only [diff,toggle,ite_eq_right hij.symm]
    cases x i <;> cases x j <;> norm_num
  have he := Equiv.sum_comp (Function.Involutive.toPerm (toggle i) (twice i)) (diff i j)
  change ∑ x, diff i j (toggle i x) = ∑ x, diff i j x at he
  have ht : (∑ x, (diff i j x + diff i j (toggle i x))) = ∑ _ : V → Bool, (2:ℝ) :=
    Finset.sum_congr rfl fun x _ => hh x
  rw [Finset.sum_add_distrib,he,Finset.sum_const,Finset.card_univ,nsmul_eq_mul] at ht
  linarith

theorem flip_sum (m : Matching G) (loopless : ∀ i, G.q i i = 0) {i j : V} (hij : i ≠ j) :
    ∑ x, diff i j x * (s.amp m.edges x * s.amp m.edges (flip i j x)) =
    (Fintype.card (V → Bool) : ℝ) * ∏ e ∈ m.edges, s.gain i j e := by
  classical
  let E := m.edges.filter fun e => ¬touch (i,j) e
  have h := s.reduce m loopless E (Finset.filter_subset _ _) (diff i j) (by
    intro e he x
    have hh := (Finset.mem_filter.mp he).2
    have hi : i ≠ e.1 := fun k => hh (Or.inl k.symm)
    have hj : j ≠ e.1 := fun k => hh (Or.inr (Or.inl k.symm))
    simp [diff,toggle,hi,hj])
  rw [count hij] at h
  rw [← h,Finset.sum_mul]
  refine Finset.sum_congr rfl fun x _ => ?_
  by_cases he : x i = x j
  · simp [diff,he]
  rw [s.product m loopless hij he]
  unfold E
  ring

end QuantumXY.Qubit.Shape
