import QuantumXY.EnhancedBlocksCore
import QuantumXY.BlockGain

/-! Exact XY contractions for arbitrary normalized pairs. On an external
edge, only the one-site coherences enter. On an internal edge, only the
two entries at 01 and 10 enter. -/
noncomputable section
namespace QuantumXY.Qubit
open scoped ComplexConjugate

namespace Tensor
variable {V : Type*} [DecidableEq V] {i j : V} {z : V → ℂ}
  {A : V × V → Bool → Bool → ℂ} {e : V × V}

private def entry (i j : V) (v : V → ℂ) (k : V) : ℂ :=
  if k = i then v i / 2 else if k = j then conj (v j) / 2 else 1

omit [DecidableEq V] in
private lemma local_forward (z : V → ℂ) (k : V) :
    conj (localOne z k false) * localOne z k true = z k / 2 := by
  simp only [localOne,Bool.false_eq_true,↓reduceIte,mul_one,Complex.conj_inv,Complex.conj_ofReal]
  rw [← mul_assoc,← mul_inv,← sq,← Complex.ofReal_pow,
    Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 2)]
  push_cast
  ring

private lemma single_away (hz : ∀ i, ‖z i‖ = 1) {k : V} (hi : k ≠ i) (hj : k ≠ j) :
    singleVal i j z k = 1 := by
  simp only [singleVal,singleTerm,mask,shift,hi,hj,↓reduceIte,one_mul,square,local_one_sq hz]
  norm_num

private lemma single_external (hij : i ≠ j) (hz : ∀ i, ‖z i‖ = 1)
    {v : V → ℂ} {k : V} (hk : z k = v k) :
    singleVal i j z k = entry i j v k := by
  by_cases hi : k = i
  · subst k
    simp [singleVal,singleTerm,mask,shift,entry,hij,local_forward,hk]
  by_cases hj : k = j
  · subst k
    simpa [singleVal,singleTerm,mask,shift,entry,hij.symm,hk,mul_comm,Complex.conj_ofNat]
      using congrArg (starRingEnd ℂ) (local_forward z j)
  rw [single_away hz hi hj]
  simp [entry,hi,hj]

private lemma pair_away (hn : ‖A e false false‖^2 + ‖A e false true‖^2 +
    ‖A e true false‖^2 + ‖A e true true‖^2 = 1)
    (hi : e.1 ≠ i) (hj : e.1 ≠ j) (hi' : e.2 ≠ i) (hj' : e.2 ≠ j) :
    pairVal i j A e = 1 := by
  simp only [pairVal,pairTerm,mask,shift,hi,hj,hi',hj',↓reduceIte,one_mul,square,
    ← Complex.ofReal_add,hn,Complex.ofReal_one]

private lemma pair_external (hij : i ≠ j) (he : e.1 ≠ e.2) (hf : e ≠ (i,j)) (hb : e ≠ (j,i))
    (hn : ‖A e false false‖^2 + ‖A e false true‖^2 +
      ‖A e true false‖^2 + ‖A e true true‖^2 = 1)
    {v : V → ℂ}
    (hl : conj (A e false false) * A e true false + conj (A e false true) * A e true true = v e.1 / 2)
    (hr : conj (A e false false) * A e false true + conj (A e true false) * A e true true = v e.2 / 2) :
    pairVal i j A e = entry i j v e.1 * entry i j v e.2 := by
  by_cases h : e.1 = i
  · have hi : e.2 ≠ i := fun t => he (h.trans t.symm)
    have hj : e.2 ≠ j := fun t => hf (Prod.ext h t)
    simpa [pairVal,pairTerm,mask,shift,entry,h,hij,hi,hj] using hl
  by_cases k : e.1 = j
  · have hi : e.2 ≠ i := fun t => hb (Prod.ext k t)
    have hj : e.2 ≠ j := fun t => he (k.trans t.symm)
    simpa [pairVal,pairTerm,mask,shift,entry,k,hij.symm,hi,hj,mul_comm,Complex.conj_ofNat]
      using congrArg (starRingEnd ℂ) hl
  by_cases h' : e.2 = i
  · simpa [pairVal,pairTerm,mask,shift,entry,h,k,h',hij] using hr
  by_cases k' : e.2 = j
  · simpa [pairVal,pairTerm,mask,shift,entry,h,k,k',hij.symm,mul_comm,Complex.conj_ofNat]
      using congrArg (starRingEnd ℂ) hr
  rw [pair_away hn h k h' k']
  simp [entry,h,k,h',k']

variable [Fintype V] {G : Graph V}

private lemma entry_prod (hij : i ≠ j) (v : V → ℂ) :
    4 * (∏ k, entry i j v k).re = inner ℝ (v i) (v j) := by
  have hj : j ∈ (Finset.univ : Finset V).erase i :=
    Finset.mem_erase.mpr ⟨hij.symm,Finset.mem_univ _⟩
  have h (k : V) (hk : k ∈ Finset.univ.erase i) (hkj : k ≠ j) : entry i j v k = 1 := by
    simp [entry,hkj,(Finset.mem_erase.mp hk).1]
  rw [← Finset.prod_erase_mul _ _ (Finset.mem_univ i),Finset.prod_eq_single_of_mem j hj h]
  simp [entry,hij.symm,Complex.inner,Complex.mul_re]
  ring

end Tensor

open Tensor
variable {V : Type*} [DecidableEq V] [Fintype V] {G : Graph V}
  (m : Matching G) (z : V → ℂ) (A : V × V → Bool → Bool → ℂ)
  (loopless : ∀ i, G.q i i = 0) (hz : ∀ i, ‖z i‖ = 1)
  (hA : ∀ e ∈ m.edges, ‖A e false false‖^2 + ‖A e false true‖^2 +
    ‖A e true false‖^2 + ‖A e true true‖^2 = 1)

include loopless hz hA in
theorem enhanced_external (v : V → ℂ)
    (hs : ∀ i ∈ singles m.edges, z i = v i)
    (hl : ∀ e ∈ m.edges, conj (A e false false) * A e true false +
      conj (A e false true) * A e true true = v e.1 / 2)
    (hr : ∀ e ∈ m.edges, conj (A e false false) * A e false true +
      conj (A e true false) * A e true true = v e.2 / 2)
    {i j : V} (hij : i ≠ j) (hf : m.flag i j = 0) :
    inner ℝ (enhancedState m z A) ((operators V).pair (enhancedState m z A) i j) =
      inner ℝ (v i) (v j) := by
  obtain ⟨hf,hb⟩ := (flags m).mp hf
  rw [contract m z A loopless hij,← entry_prod hij v,split_prod (entry i j v) (sep m loopless)]
  have hs' (k : V) (hk : k ∈ singles m.edges) := single_external hij hz (hs k hk)
  have he' (e : V × V) (he : e ∈ m.edges) := pair_external hij ((sep m loopless).1 e he)
    (fun h => hf (h ▸ he)) (fun h => hb (h ▸ he)) (hA e he) (hl e he) (hr e he)
  rw [Finset.prod_congr rfl hs',Finset.prod_congr rfl he']

include loopless hz hA in
theorem enhanced_internal {i j : V} (hij : i ≠ j)
    (hmem : (i,j) ∈ m.edges) :
    inner ℝ (enhancedState m z A) ((operators V).pair (enhancedState m z A) i j) =
      4 * (conj (A (i,j) false true) * A (i,j) true false).re := by
  have hs (k : V) (hk : k ∈ singles m.edges) : singleVal i j z k = 1 := by
    have hh := mem_singles.mp hk (i,j) hmem
    exact single_away hz (fun h => hh (Or.inl h.symm)) (fun h => hh (Or.inr h.symm))
  have he (e : V × V) (he : e ∈ m.edges) (hn : e ≠ (i,j)) : pairVal i j A e = 1 := by
    have ht : ¬ Refined.touch (i,j) e := fun h => hn (m.disjoint _ hmem _ he h).symm
    unfold Refined.touch at ht
    push Not at ht
    exact pair_away (hA e he) ht.1 ht.2.1 ht.2.2.1 ht.2.2.2
  rw [contract m z A loopless hij,Finset.prod_eq_one hs,
    Finset.prod_eq_single_of_mem (i,j) hmem he,one_mul]
  simp [pairVal,pairTerm,mask,shift,hij,hij.symm]

end QuantumXY.Qubit
