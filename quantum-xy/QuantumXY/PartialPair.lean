import QuantumXY.EnhancedBlocks
import QuantumXY.EnhancedPair
import QuantumXY.EnhancedPairValue

/-! Exact amplitudes for the planar branch. The SDP fixes the attenuation
before sampling. The sampled angle then selects the pure two-site state.
The one-site coherences are independent of this last choice. -/
noncomputable section
namespace QuantumXY.Qubit
open Matching
open scoped ComplexConjugate

variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  (G : Graph V) (m : Matching G) (v : V → R) (z : V → ℂ)

def pairedArray (e : V × V) : Bool → Bool → ℂ :=
  Enhanced.pair (chosen G v e.1 e.2) (z e.1) (z e.2)

private lemma array_unit (hz : ∀ i, ‖z i‖ = 1) (e : V × V) (_ : e ∈ m.edges) :
    ‖pairedArray G v z e false false‖^2 + ‖pairedArray G v z e false true‖^2 +
    ‖pairedArray G v z e true false‖^2 + ‖pairedArray G v z e true true‖^2 = 1 :=
  Enhanced.pair_unit (chosen G v e.1 e.2) (hz e.1) (hz e.2)

private def polarization (i : V) : ℂ := (1-m.localLoss v i) • z i

private lemma endpoints (loopless : ∀ i, G.q i i = 0)
    (e : V × V) (he : e ∈ m.edges) :
    m.localLoss v e.1 = pairLoss G v e.1 e.2 ∧
    m.localLoss v e.2 = pairLoss G v e.1 e.2 := by
  have hf : m.flag e.1 e.2 = 1 :=
    (m.capacity loopless _ _).resolve_left (fun h => ((flags m).mp h).1 he)
  exact ⟨m.localLoss_eq v _ _ hf,
    (m.localLoss_eq v _ _ ((m.symm _ _).trans hf)).trans (pairLoss_symm G v _ _)⟩

private lemma array_left (loopless : ∀ i, G.q i i = 0) (hz : ∀ i, ‖z i‖ = 1)
    (e : V × V) (he : e ∈ m.edges) :
    conj (pairedArray G v z e false false)*pairedArray G v z e true false +
    conj (pairedArray G v z e false true)*pairedArray G v z e true true =
    polarization G m v z e.1 / 2 := by
  rw [polarization, Complex.real_smul, (endpoints G m v loopless e he).1]
  exact Enhanced.pair_left (chosen G v e.1 e.2) (hz e.1) (hz e.2)

private lemma array_right (loopless : ∀ i, G.q i i = 0) (hz : ∀ i, ‖z i‖ = 1)
    (e : V × V) (he : e ∈ m.edges) :
    conj (pairedArray G v z e false false)*pairedArray G v z e false true +
    conj (pairedArray G v z e true false)*pairedArray G v z e true true =
    polarization G m v z e.2 / 2 := by
  rw [polarization, Complex.real_smul, (endpoints G m v loopless e he).2]
  exact Enhanced.pair_right (chosen G v e.1 e.2) (hz e.1) (hz e.2)

variable [DecidableEq V]

private lemma singles_polarization (i : V) (hi : i ∈ singles m.edges) :
    z i = polarization G m v z i := by
  have hf (j : V) : m.flag i j = 0 :=
    (flags m).mpr ⟨fun he => mem_singles.mp hi (i,j) he (Or.inl rfl),
      fun he => mem_singles.mp hi (j,i) he (Or.inr rfl)⟩
  simp [polarization, localLoss, hf]

/-- The state prepared from one common draw of planar directions. -/
def pairedState : State V := enhancedState m z (pairedArray G v z)

theorem paired_unit (loopless : ∀ i, G.q i i = 0)
    {z : V → ℂ} (hz : ∀ i, ‖z i‖ = 1) : ‖pairedState G m v z‖ = 1 :=
  enhanced_unit m z _ loopless hz (array_unit G m v z hz)

theorem paired_blocks (loopless : ∀ i, G.q i i = 0)
    {z : V → ℂ} (hz : ∀ i, ‖z i‖ = 1) : BlockProduct (pairedState G m v z) :=
  enhanced_blocks m z _ loopless hz (array_unit G m v z hz)

private lemma inside (loopless : ∀ i, G.q i i = 0) (hz : ∀ i, ‖z i‖ = 1)
    {i j : V} (hij : i ≠ j) (he : (i,j) ∈ m.edges) :
    -inner ℝ (pairedState G m v z) ((operators V).pair (pairedState G m v z) i j) =
      cosine z i j + Refined.tentGain (chosen G v i j) (cosine z i j) := by
  have hc : cosine z i j = -(conj (z i)*z j).re := by rw [cosine, Complex.inner, mul_comm]
  unfold pairedState
  rw [enhanced_internal m z _ loopless hz (array_unit G m v z hz) hij he, ← neg_mul, hc]
  exact Enhanced.pair_inner (chosen G v i j) (hz i) (hz j)

/-- Every realization has the predicted pointwise energy. Matched edges
use the internal reward even if the matching stores the opposite orientation. -/
theorem paired_energy (loopless : ∀ i, G.q i i = 0) (hz : ∀ i, ‖z i‖ = 1)
    {i j : V} (hij : i ≠ j) :
    let ψ := pairedState G m v z
    1 - inner ℝ ψ ((operators V).pair ψ i j) = planarValue m v z i j := by
  dsimp only
  unfold planarValue retain
  by_cases hf : m.flag i j = 0
  · have hf' := (m.symm j i).trans hf
    unfold pairedState
    rw [enhanced_external m z _ loopless hz (array_unit G m v z hz)
      (polarization G m v z) (singles_polarization G m v z) (array_left G m v z loopless hz)
      (array_right G m v z loopless hz) hij hf]
    unfold polarization outerLoss cosine
    rw [real_inner_smul_left, real_inner_smul_right, hf, hf']
    ring
  have hm := (m.capacity loopless i j).resolve_left hf
  rw [m.outerLoss_zero v i j hm, m.outerLoss_zero v j i ((m.symm j i).trans hm), hm, sub_eq_add_neg]
  rcases m.incident i j hf with he | he
  · rw [inside G m v z loopless hz hij he]
    ring
  have hs (ψ : State V) : (operators V).pair ψ i j = (operators V).pair ψ j i := by
    rw [Pauli.pair, Pauli.pair, (operators V).xx hij, (operators V).yy hij]
  have hc : cosine z j i = cosine z i j := by unfold cosine; rw [real_inner_comm]
  rw [hs, inside G m v z loopless hz hij.symm he, chosen_symm G v j i, hc]
  ring

end QuantumXY.Qubit
