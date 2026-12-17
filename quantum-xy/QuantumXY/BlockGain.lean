import QuantumXY.Amplitude

/-! Collapse the product of factors to the one or two blocks meeting
the observed edge. -/
noncomputable section
namespace QuantumXY.Qubit
open Refined
variable {V : Type*} [Fintype V] {G : Graph V}
  (m : Matching G) (loopless : ∀ i, G.q i i = 0)

lemma flags {i j : V} : m.flag i j = 0 ↔ (i,j) ∉ m.edges ∧ (j,i) ∉ m.edges := by
  classical
  by_cases a : (i,j) ∈ m.edges <;> by_cases b : (j,i) ∈ m.edges <;>
    norm_num [Matching.flag,Matching.dir,a,b]

include loopless in
lemma degree_hit {i : V} {e : V × V} (he : e ∈ m.edges) (hi : hit i e) :
    m.degree i = 1 := by
  have hh : ∃ j, m.flag i j ≠ 0 := by
    obtain ⟨k,j⟩ := e
    change k = i ∨ j = i at hi
    rcases hi with h | h
    · subst k
      exact ⟨j,fun h => ((flags m).mp h).1 he⟩
    subst j
    exact ⟨k,fun h => ((flags m).mp h).2 he⟩
  obtain ⟨j,hj⟩ := hh
  have h := Finset.single_le_sum (f := m.flag i) (fun k _ => m.nonneg i k) (Finset.mem_univ j)
  rw [(m.capacity loopless i j).resolve_left hj] at h
  exact le_antisymm (m.degree_le loopless i) h

lemma degree_miss {i : V} (h : ∀ e ∈ m.edges, ¬hit i e) : m.degree i = 0 := by
  refine Finset.sum_eq_zero fun j _ => (flags m).mpr ⟨?_,?_⟩
  · exact fun he => h (i,j) he (Or.inl rfl)
  · exact fun he => h (j,i) he (Or.inr rfl)

private lemma alone {i : V} {e : V × V} (he : e ∈ m.edges) (hi : hit i e)
    {f : V × V} (hf : f ∈ m.edges) (hne : f ≠ e) : ¬hit i f := by
  intro hh
  exact hne (m.disjoint f hf e he (by unfold hit at hi hh; unfold touch; grind))

include loopless in
open Classical in
private lemma site_product (i : V) (r : ℝ) :
    (∏ e ∈ m.edges, if hit i e then r else 1) = 1 + (r-1)*m.degree i := by
  by_cases h : ∃ e ∈ m.edges, hit i e
  · obtain ⟨e,he,hi⟩ := h
    rw [Finset.prod_eq_single_of_mem e he,ite_eq_left hi,degree_hit m loopless he hi]
    · ring
    exact fun f hf hn => ite_eq_right (alone m he hi hf hn)
  push Not at h
  rw [Finset.prod_eq_one (fun e he => ite_eq_right (h e he)),degree_miss m h]
  ring

namespace Shape
variable (s : Shape V)

include loopless in
theorem external_sites {i j : V} (hij : i ≠ j) (h : m.flag i j = 0)
    {r t : ℝ} (hp : ∀ e ∈ m.edges, hit i e → s.low e * s.high e = r)
    (hq : ∀ e ∈ m.edges, hit j e → s.low e * s.high e = t) :
    (∏ e ∈ m.edges, s.gain i j e) =
      (1+(r-1)*m.degree i)*(1+(t-1)*m.degree j) := by
  classical
  rw [← site_product m loopless i,← site_product m loopless j,← Finset.prod_mul_distrib]
  refine Finset.prod_congr rfl fun e he => ?_
  have hn : ¬(hit i e ∧ hit j e) := by
    intro ht
    obtain ⟨a,b⟩ := e
    have hh := (flags m).mp h
    unfold hit at ht
    simp only at ht
    grind
  have ht : touch (i,j) e ↔ hit i e ∨ hit j e := by unfold hit touch; grind
  rw [gain,ite_eq_right hn,ht]
  by_cases hi : hit i e
  · have hj : ¬hit j e := fun hj => hn ⟨hi,hj⟩
    simp [hi,hj,hp e he hi]
  by_cases hj : hit j e
  · simp [hi,hj,hq e he hj]
  simp [hi,hj]

include loopless in
theorem external {i j : V} (hij : i ≠ j) (h : m.flag i j = 0)
    {r : ℝ} (hp : ∀ e, s.low e * s.high e = r) :
    (∏ e ∈ m.edges, s.gain i j e) =
      (1+(r-1)*m.degree i)*(1+(r-1)*m.degree j) :=
  external_sites m loopless s hij h (fun e _ _ ↦ hp e) (fun e _ _ ↦ hp e)

theorem internal {i j : V} (h : m.flag i j ≠ 0) {r : ℝ}
    (hi : s.high (i,j)^2 = r) (hj : s.high (j,i)^2 = r) :
    (∏ e ∈ m.edges, s.gain i j e) = r := by
  classical
  have h' : ∃ e ∈ m.edges, hit i e ∧ hit j e ∧ s.high e ^ 2 = r := by
    rcases m.incident i j h with hh | hh
    · exact ⟨(i,j),hh,Or.inl rfl,Or.inr rfl,hi⟩
    exact ⟨(j,i),hh,Or.inr rfl,Or.inl rfl,hj⟩
  obtain ⟨e,he,hei,hej,hr⟩ := h'
  rw [Finset.prod_eq_single_of_mem e he,gain,ite_eq_left ⟨hei,hej⟩,hr]
  intro f hf hn
  have hfi := alone m he hei hf hn
  have hfj := alone m he hej hf hn
  have ht : ¬touch (i,j) f := by unfold hit at hfi hfj; unfold touch; grind
  rw [gain,ite_eq_right (fun k => hfi k.1),ite_eq_right ht]

end Shape
end QuantumXY.Qubit
