import QuantumXY.BlockGain

/-! Partial entanglement in the computational basis. For a selected
pair the coefficients for equal and different bits are (11−2s)/√125 and
(11+2s)/√125. The sign s depends on the planar directions. -/
noncomputable section
namespace QuantumXY.Qubit
variable {V : Type*}

def chooseSign (d : ℝ) : ℝ := if 0 ≤ d then 1 else -1

def partialPair (z : V → ℂ) : Shape V where
  low e := (11-2*chooseSign (cosine z e.1 e.2))/Real.sqrt 125
  high e := (11+2*chooseSign (cosine z e.1 e.2))/Real.sqrt 125
  unit e := by
    rw [div_pow,div_pow,Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 125)]
    unfold chooseSign
    split <;> norm_num

lemma partial_product (z : V → ℂ) (e : V × V) :
    (partialPair z).low e * (partialPair z).high e = 1-loss := by
  simp only [partialPair,div_mul_div_comm,← sq,Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 125)]
  unfold chooseSign loss
  split <;> norm_num

lemma partial_high (z : V → ℂ) (i j : V) :
    (partialPair z).high (i,j) ^ 2 = 1+boost*chooseSign (cosine z i j) := by
  simp only [partialPair,div_pow,Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 125)]
  unfold chooseSign boost
  split <;> norm_num

lemma signed_abs (d : ℝ) : chooseSign d*d = |d| := by
  unfold chooseSign
  split
  · rename_i h
    rw [abs_of_nonneg h,one_mul]
  · rename_i h
    rw [abs_of_neg (not_le.mp h),neg_one_mul]

variable [Fintype V] {G : Graph V} (m : Matching G) (z : V → ℂ)

def retain (i j : V) :=
  (1-loss*m.outside i j)*(1-loss*m.outside j i)

lemma retain_nonneg (loopless : ∀ i, G.q i i = 0) (i j : V) :
    0 ≤ retain m i j := by
  have hh : ∀ a b, 0 ≤ 1-loss*m.outside a b := by
    intro a b
    unfold loss
    linarith only [(m.bounds loopless a b).2]
  exact mul_nonneg (hh i j) (hh j i)

def planarValue (i j : V) :=
  1 + retain m i j * cosine z i j + m.flag i j * boost * |cosine z i j|

lemma partial_gain (loopless : ∀ i, G.q i i = 0) {i j : V} (hij : i ≠ j) :
    1 + cosine z i j * (∏ e ∈ m.edges, (partialPair z).gain i j e) =
      planarValue m z i j := by
  unfold planarValue retain Matching.outside
  rw [← m.symm i j]
  by_cases h : m.flag i j = 0
  · rw [Shape.external m loopless _ hij h (partial_product z),h]
    ring
  have hh := (m.capacity loopless i j).resolve_left h
  have hi : m.degree i = 1 := by
    have hu : m.flag i j ≤ m.degree i :=
      Finset.single_le_sum (f := m.flag i) (fun k _ => m.nonneg i k) (Finset.mem_univ j)
    exact le_antisymm (m.degree_le loopless i) (hh.ge.trans hu)
  have hj : m.degree j = 1 := by
    have hu : m.flag j i ≤ m.degree j :=
      Finset.single_le_sum (f := m.flag j) (fun k _ => m.nonneg j k) (Finset.mem_univ i)
    rw [← m.symm i j] at hu
    exact le_antisymm (m.degree_le loopless j) (hh.ge.trans hu)
  have hc : cosine z j i = cosine z i j := by unfold cosine; rw [real_inner_comm]
  rw [Shape.internal m _ h (partial_high z i j) (by rw [partial_high,hc]),hi,hj,hh,
    ← signed_abs (cosine z i j)]
  ring

variable [DecidableEq V]

/-- Every realization of the planar directions has the predicted pointwise
energy. No integral identity or independence between edges enters here. -/
theorem partial_energy (loopless : ∀ i, G.q i i = 0) (hz : ∀ i, ‖z i‖ = 1)
    {i j : V} (hij : i ≠ j) :
    let ψ := (partialPair z).state m z
    1 - inner ℝ ψ ((operators V).pair ψ i j) = planarValue m z i j := by
  dsimp only
  rw [Shape.pair_expectation _ m loopless hz hij,sub_neg_eq_add,partial_gain m z loopless hij]

end QuantumXY.Qubit
