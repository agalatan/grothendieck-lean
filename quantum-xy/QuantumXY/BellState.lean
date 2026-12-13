import QuantumXY.BlockGain

/-! A pure state for the maximum-weight matching. Choose opposite phases
on each matched edge. Every edge of positive weight meets the matching, so
we can take a fixed planar qubit at any unmatched site. -/
noncomputable section
namespace QuantumXY.Qubit
open Refined
variable {V : Type*} [Fintype V] {G : Graph V} (m : Matching G)

def bellShape (V : Type*) : Shape V where
  low _ := 0
  high _ := Real.sqrt 2
  unit _ := by rw [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]; norm_num

open Classical in
def coloring (i : V) : ℂ := if ∃ j, (i,j) ∈ m.edges then 1 else -1

lemma color_unit (i : V) : ‖coloring m i‖ = 1 := by
  unfold coloring
  split <;> simp

lemma opposite (loopless : ∀ i, G.q i i = 0) {i j : V} (h : (i,j) ∈ m.edges) :
    cosine (coloring m) i j = 1 := by
  have hn : ¬∃ k, (j,k) ∈ m.edges := by
    rintro ⟨k,hk⟩
    have hh := m.disjoint (i,j) h (j,k) hk (Or.inr (Or.inl rfl))
    have he : i = j := congrArg Prod.fst hh
    subst j
    have hi := m.pos (i,i) h
    simp [weight,loopless] at hi
  unfold cosine coloring
  rw [ite_eq_left (show ∃ k, (i,k) ∈ m.edges from ⟨j,h⟩),ite_eq_right hn]
  norm_num

lemma maximal (hmax : ∀ d : Matching G, d.mass ≤ m.mass)
    {i j : V} (hp : 0 < weight G (i,j)) : ∃ e ∈ m.edges, touch (i,j) e := by
  classical
  by_contra! h
  have hn : (i,j) ∉ m.edges := fun he => h (i,j) he (Or.inl rfl)
  let d : Matching G := {
    edges := insert (i,j) m.edges
    pos := by
      intro e he
      rcases Finset.mem_insert.mp he with rfl | he'
      · exact hp
      exact m.pos e he'
    disjoint := by
      intro e he f hf ht
      rcases Finset.mem_insert.mp he with rfl | he'
      · rcases Finset.mem_insert.mp hf with rfl | hf'
        · rfl
        exact (h f hf' ht).elim
      rcases Finset.mem_insert.mp hf with rfl | hf'
      · exact (h e he' (by unfold touch at ht ⊢; grind)).elim
      exact m.disjoint e he' f hf' ht }
  have hh := hmax d
  simp only [Matching.mass,Matching.profit,d,Finset.sum_insert hn] at hh
  linarith

lemma bell_gain (loopless : ∀ i, G.q i i = 0) (hmax : ∀ d : Matching G, d.mass ≤ m.mass)
    {i j : V} (hp : 0 < weight G (i,j)) :
    cosine (coloring m) i j * (∏ e ∈ m.edges, (bellShape V).gain i j e) = 2*m.flag i j := by
  have hij : i ≠ j := by
    intro he
    subst j
    simp [weight,loopless] at hp
  rcases m.capacity loopless i j with h | h
  · have hb : ∀ e, (bellShape V).low e * (bellShape V).high e = 0 := by simp [bellShape]
    rw [Shape.external m loopless _ hij h hb,h,mul_zero]
    obtain ⟨e,he,ht⟩ := maximal m hmax hp
    have hh : hit i e ∨ hit j e := by unfold hit; unfold touch at ht; grind
    rcases hh with hi | hj
    · rw [degree_hit m loopless he hi]
      ring
    rw [degree_hit m loopless he hj]
    ring
  have hh : m.flag i j ≠ 0 := by rw [h]; norm_num
  have hc : cosine (coloring m) i j = 1 := by
    rcases m.incident i j hh with hk | hk
    · exact opposite m loopless hk
    rw [show cosine (coloring m) i j = cosine (coloring m) j i by unfold cosine; rw [real_inner_comm]]
    exact opposite m loopless hk
  have he : ∀ e, (bellShape V).high e ^ 2 = 2 := fun _ => Real.sq_sqrt (by norm_num)
  rw [Shape.internal m _ hh (he _) (he _),hc,h,one_mul,mul_one]

variable [DecidableEq V]

def bellState := (bellShape V).state m (coloring m)

theorem bell_unit (loopless : ∀ i, G.q i i = 0) : ‖bellState m‖ = 1 :=
  Shape.state_unit _ m loopless (color_unit m)

theorem bell_energy (loopless : ∀ i, G.q i i = 0) (hmax : ∀ d : Matching G, d.mass ≤ m.mass)
    {i j : V} (hp : 0 < weight G (i,j)) :
    1 - inner ℝ (bellState m) ((operators V).pair (bellState m) i j) = 1 + 2*m.flag i j := by
  have hij : i ≠ j := by
    intro he
    subst j
    simp [weight,loopless] at hp
  rw [bellState,Shape.pair_expectation _ m loopless (color_unit m) hij,sub_neg_eq_add,
    bell_gain m loopless hmax hp]

end QuantumXY.Qubit
