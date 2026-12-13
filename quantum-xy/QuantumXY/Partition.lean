import QuantumXY.Amplitude

/-! Block products expressed in the computational basis. Unpaired sites
are exactly the complement of the union of the disjoint two-site blocks. -/
noncomputable section
namespace QuantumXY.Qubit
open Refined
variable {V : Type*} [Fintype V] [DecidableEq V]

open Classical in
def singles (E : Finset (V × V)) : Finset V :=
  Finset.univ.filter fun i => ∀ e ∈ E, ¬hit i e

def Separated (E : Finset (V × V)) : Prop :=
  (∀ e ∈ E, e.1 ≠ e.2) ∧ (∀ e ∈ E, ∀ a ∈ E, touch e a → e = a)

/-- Coordinate definition of a tensor product over normalized blocks of
size at most two. The predicate is independent of the graph and rounding. -/
def BlockProduct (ψ : State V) : Prop :=
  ∃ (E : Finset (V × V)) (one : V → Bool → ℂ) (two : V × V → Bool → Bool → ℂ),
    Separated E ∧
    (∀ i ∈ singles E, ‖one i false‖^2 + ‖one i true‖^2 = 1) ∧
    (∀ e ∈ E, ‖two e false false‖^2 + ‖two e false true‖^2 +
      ‖two e true false‖^2 + ‖two e true true‖^2 = 1) ∧
    ∀ x : V → Bool, ψ x = (∏ i ∈ singles E, one i (x i)) *
      ∏ e ∈ E, two e (x e.1) (x e.2)

lemma mem_singles {i : V} {E : Finset (V × V)} :
    i ∈ singles E ↔ ∀ e ∈ E, ¬hit i e := by
  classical
  rw [singles,Finset.mem_filter]
  exact ⟨And.right,fun h => ⟨Finset.mem_univ _,h⟩⟩

lemma singles_insert (e : V × V) (E : Finset (V × V)) :
    singles (insert e E) = ((singles E).erase e.1).erase e.2 := by
  ext i
  rw [mem_singles,Finset.forall_mem_insert,Finset.mem_erase,Finset.mem_erase,mem_singles]
  unfold hit
  exact ⟨fun h => ⟨fun hx => h.1 (Or.inr hx.symm),fun hx => h.1 (Or.inl hx.symm),h.2⟩,
    fun h => ⟨fun hx => hx.elim (fun h₁ => h.2.1 h₁.symm) (fun h₂ => h.1 h₂.symm),h.2.2⟩⟩

lemma split_prod (f : V → ℂ) {E : Finset (V × V)} (he : Separated E) :
    (∏ i, f i) = (∏ i ∈ singles E, f i) * ∏ e ∈ E, f e.1 * f e.2 := by
  induction E using Finset.induction_on with
  | empty => simp [singles]
  | @insert e E h ih =>
    have hn := he.1 e (Finset.mem_insert_self _ _)
    have hd (a) (ha : a ∈ E) : ¬touch e a := fun hh =>
      h ((he.2 e (Finset.mem_insert_self _ _) a (Finset.mem_insert_of_mem ha) hh).symm ▸ ha)
    have hx : e.1 ∈ singles E := mem_singles.mpr fun a ha hh =>
      hd a ha (hh.elim (fun h => Or.inl h) (fun h => Or.inr (Or.inr (Or.inl h))))
    have hy : e.2 ∈ (singles E).erase e.1 := Finset.mem_erase.mpr ⟨hn.symm,
      mem_singles.mpr fun a ha hh => hd a ha
        (hh.elim (fun h => Or.inr (Or.inl h)) (fun h => Or.inr (Or.inr (Or.inr h))))⟩
    have he' : Separated E := ⟨fun a ha => he.1 a (Finset.mem_insert_of_mem ha),
      fun a ha b hb => he.2 a (Finset.mem_insert_of_mem ha) b (Finset.mem_insert_of_mem hb)⟩
    rw [ih he',← Finset.prod_erase_mul _ f hx,← Finset.prod_erase_mul _ f hy,
      singles_insert,Finset.prod_insert h]
    ring

variable {G : Graph V}

omit [DecidableEq V] in
lemma sep (m : Matching G) (loopless : ∀ i, G.q i i = 0) : Separated m.edges := by
  refine ⟨?_,m.disjoint⟩
  rintro ⟨i,j⟩ h (rfl : i = j)
  have he := m.pos (i,i) h
  simp [weight,loopless] at he

end QuantumXY.Qubit
