import QuantumXY.BlockGain

/-! A menu of Schmidt profiles in the computational basis. Select a profile
from the SDP scores before drawing the planar directions. -/
noncomputable section
namespace QuantumXY.Qubit
open Matching
variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  (G : Graph V)

section
variable (v : V → R)

def chooseSign (d : ℝ) : ℝ := if 0 ≤ d then 1 else -1

def pairCoeff (k : Fin 270) (s : ℝ) : ℝ :=
  (1000+(k.val:ℝ)*s) / Real.sqrt (1000000+(k.val:ℝ)^2)

private lemma pairCoeff_unit (k : Fin 270) (d : ℝ) :
    pairCoeff k (-chooseSign d)^2 + pairCoeff k (chooseSign d)^2 = 2 := by
  unfold pairCoeff chooseSign
  split_ifs <;> rw [div_pow,div_pow,Real.sq_sqrt (by positivity)] <;> field_simp <;> ring

def partialPair (z : V → ℂ) : Shape V where
  low e := pairCoeff (chosen G v e.1 e.2) (-chooseSign (cosine z e.1 e.2))
  high e := pairCoeff (chosen G v e.1 e.2) (chooseSign (cosine z e.1 e.2))
  unit _ := pairCoeff_unit _ _

lemma partial_product (z : V → ℂ) (e : V × V) :
    (partialPair G v z).low e * (partialPair G v z).high e =
      1-pairLoss G v e.1 e.2 := by
  simp only [partialPair,pairCoeff,pairLoss,chooseSign,Refined.lossK]
  split_ifs <;> rw [div_mul_div_comm, ← sq, Real.sq_sqrt (by positivity)] <;>
    field_simp <;> ring

lemma partial_high (z : V → ℂ) (i j : V) :
    (partialPair G v z).high (i,j) ^ 2 = 1+pairBoost G v i j*chooseSign (cosine z i j) := by
  simp only [partialPair,pairCoeff,pairBoost,chooseSign,Refined.boostK]
  split_ifs <;> rw [div_pow,Real.sq_sqrt (by positivity)] <;> field_simp <;> ring

lemma signed_abs (d : ℝ) : chooseSign d*d = |d| := by
  unfold chooseSign
  split
  · rename_i h
    rw [abs_of_nonneg h,one_mul]
  · rename_i h
    rw [abs_of_neg (not_le.mp h),neg_one_mul]

end

variable {G} (m : Matching G) (v : V → R) (z : V → ℂ)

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
  1 + retain m v i j * cosine z i j + m.flag i j * pairBoost G v i j * |cosine z i j|

private lemma site_factor (loopless : ∀ i, G.q i i = 0) (i : V)
    (e : V × V) (he : e ∈ m.edges) (hi : hit i e) :
    (partialPair G v z).low e * (partialPair G v z).high e = 1-m.localLoss v i := by
  rw [partial_product]
  obtain ⟨j,k⟩ := e
  have hf : m.flag j k = 1 :=
    (m.capacity loopless j k).resolve_left (fun h => ((flags m).mp h).1 he)
  change j = i ∨ k = i at hi
  rcases hi with h | h
  · subst i
    rw [m.localLoss_eq v j k hf]
  subst i
  rw [m.localLoss_eq v k j ((m.symm k j).trans hf),pairLoss_symm G v k j]

private lemma site_id (loopless : ∀ i, G.q i i = 0) (i : V) :
    1+((1-m.localLoss v i)-1)*m.degree i = 1-m.localLoss v i := by
  by_cases h : ∃ e ∈ m.edges, hit i e
  · obtain ⟨e,he,hi⟩ := h
    rw [degree_hit m loopless he hi]
    ring
  push Not at h
  have ht : ∀ j, m.flag i j = 0 :=
    fun j ↦ (flags m).mpr ⟨fun he => h (i,j) he (Or.inl rfl),fun he => h (j,i) he (Or.inr rfl)⟩
  simp [localLoss, ht]

lemma partial_gain (loopless : ∀ i, G.q i i = 0) {i j : V} (hij : i ≠ j) :
    1 + cosine z i j * (∏ e ∈ m.edges, (partialPair G v z).gain i j e) =
      planarValue m v z i j := by
  unfold planarValue retain
  by_cases h : m.flag i j = 0
  · rw [Shape.external_sites m loopless _ hij h (site_factor m v z loopless i)
      (site_factor m v z loopless j), site_id m v loopless i, site_id m v loopless j]
    unfold outerLoss
    rw [← m.symm i j, h]
    ring
  have hh := (m.capacity loopless i j).resolve_left h
  have hc : cosine z j i = cosine z i j := by unfold cosine; rw [real_inner_comm]
  rw [Shape.internal m _ h (partial_high G v z i j)
    (by rw [partial_high,hc,pairBoost_symm G v j i]), m.outerLoss_zero v i j hh,
    m.outerLoss_zero v j i ((m.symm j i).trans hh),hh,← signed_abs (cosine z i j)]
  ring

variable [DecidableEq V]

/-- Every realization of the planar directions has the predicted pointwise
energy. No integral identity or independence between edges enters here. -/
theorem partial_energy (loopless : ∀ i, G.q i i = 0) (hz : ∀ i, ‖z i‖ = 1)
    {i j : V} (hij : i ≠ j) :
    let ψ := (partialPair G v z).state m z
    1 - inner ℝ ψ ((operators V).pair ψ i j) = planarValue m v z i j := by
  dsimp only
  rw [Shape.pair_expectation _ m loopless hz hij,sub_neg_eq_add,partial_gain m v z loopless hij]

end QuantumXY.Qubit
