import QuantumXY.BlockGain
import QuantumXY.TentProfile

/-! The prediction on an edge after drawing the common planar directions.
Across distinct blocks the attenuations multiply. On an internal edge
both attenuations are one and the best local reward is added. -/
noncomputable section
namespace QuantumXY.Qubit
open Matching
variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  {G : Graph V} (m : Matching G) (v : V → R) (z : V → ℂ)

def retain (i j : V) :=
  (1-m.outerLoss v i j)*(1-m.outerLoss v j i)

lemma retained_bounds (loopless : ∀ i, G.q i i = 0) (i j : V) :
    0 ≤ retain m v i j ∧ retain m v i j ≤ 1 := by
  have hh : ∀ a b, 0 ≤ 1-m.outerLoss v a b ∧ 1-m.outerLoss v a b ≤ 1 := by
    intro a b
    obtain ⟨hl,hu⟩ := m.outerLoss_bounds v loopless a b
    unfold Refined.δ at hu
    constructor <;> linarith
  exact ⟨mul_nonneg (hh i j).1 (hh j i).1,
    (mul_le_mul (hh i j).2 (hh j i).2 (hh j i).1 zero_le_one).trans_eq (one_mul _)⟩

def planarValue (i j : V) :=
  1 + retain m v i j * cosine z i j +
    m.flag i j * Refined.tentGain (chosen G v i j) (cosine z i j)

end QuantumXY.Qubit
