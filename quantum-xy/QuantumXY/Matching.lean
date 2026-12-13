import QuantumXY.Packing

/-! Disjoint positive-weight edges and their normalized profit. Each edge
is stored once, in either orientation, and contributes twice its arc mass. -/
noncomputable section
namespace QuantumXY
open Refined
variable {V : Type*} [Fintype V] {G : Graph V}

structure Matching (G : Graph V) where
  edges : Finset (V × V)
  pos : ∀ a ∈ edges, 0 < weight G a
  disjoint : ∀ a ∈ edges, ∀ b ∈ edges, touch a b → a = b

namespace Matching

variable (b : Matching G)

def profit (f : V → V → ℝ) :=
  ∑ e ∈ b.edges, 2 * weight G e * f e.1 e.2

def mass := b.profit (fun _ _ => 1)

open Classical in
def dir (i j : V) : ℝ := if (i,j) ∈ b.edges then 1 else 0

def flag (i j : V) := b.dir i j + b.dir j i
def degree (i : V) := ∑ j, b.flag i j
def outside (i j : V) := b.degree i - b.flag i j

lemma symm (i j : V) : b.flag i j = b.flag j i := add_comm _ _

lemma nonneg (i j : V) : 0 ≤ b.flag i j := by
  unfold flag dir
  split_ifs <;> norm_num

lemma incident (i j : V) (h : b.flag i j ≠ 0) : (i,j) ∈ b.edges ∨ (j,i) ∈ b.edges := by
  by_contra! hh
  exact h (by simp [flag,dir,hh.1,hh.2])

lemma capacity (loopless : ∀ i, G.q i i = 0) (i j : V) :
    b.flag i j = 0 ∨ b.flag i j = 1 := by
  by_cases h : (i,j) ∈ b.edges
  · have hn : (j,i) ∉ b.edges := by
      intro hk
      have hh := b.disjoint (i,j) h (j,i) hk (Or.inr (Or.inl rfl))
      have he : i = j := congrArg Prod.fst hh
      subst j
      have ht := b.pos (i,i) h
      simp [weight,loopless] at ht
    simp [flag,dir,h,hn]
  by_cases k : (j,i) ∈ b.edges <;> simp [flag,dir,h,k]

lemma unique {i j k : V} (hj : b.flag i j ≠ 0) (hk : b.flag i k ≠ 0) : j = k := by
  rcases b.incident i j hj with h | h <;> rcases b.incident i k hk with l | l
  · exact congrArg Prod.snd (b.disjoint _ h _ l (Or.inl rfl))
  · have hh := b.disjoint _ h _ l (Or.inr (Or.inr (Or.inl rfl)))
    simp only [Prod.mk.injEq] at hh
    exact hh.2.trans hh.1
  · have hh := b.disjoint _ h _ l (Or.inr (Or.inl rfl))
    simp only [Prod.mk.injEq] at hh
    exact hh.1.trans hh.2
  · exact congrArg Prod.fst (b.disjoint _ h _ l (Or.inr (Or.inr (Or.inr rfl))))

lemma degree_le (loopless : ∀ i, G.q i i = 0) (i : V) : b.degree i ≤ 1 := by
  classical
  by_cases h : ∃ j, b.flag i j ≠ 0
  · obtain ⟨j,hj⟩ := h
    unfold degree
    rw [Finset.sum_eq_single j]
    · exact ((b.capacity loopless i j).resolve_left hj).le
    · exact fun k _ hk => Classical.byContradiction fun hh => hk (b.unique hh hj)
    · simp
  simp only [not_exists,not_not] at h
  simp [degree,h]

lemma bounds (loopless : ∀ i, G.q i i = 0) (i j : V) :
    0 ≤ b.outside i j ∧ b.outside i j ≤ 1 := by
  have hh : b.flag i j ≤ b.degree i :=
    Finset.single_le_sum (fun k _ => b.nonneg i k) (Finset.mem_univ j)
  exact ⟨sub_nonneg.mpr hh,(sub_le_self _ (b.nonneg i j)).trans (b.degree_le loopless i)⟩

lemma supported (i j : V) (h : G.q i j = 0) : b.flag i j = 0 := by
  by_contra hh
  rcases b.incident i j hh with hk | hk
  · have ht := b.pos (i,j) hk
    simp [weight,h] at ht
  · have ht := b.pos (j,i) hk
    simp [weight,G.balance j i,h] at ht

theorem profit_eq {f : V → V → ℝ} (hf : ∀ i j, f i j = f j i) :
    b.profit f = G.arc (fun i j => b.flag i j * f i j) := by
  classical
  let d := fun i j => b.dir i j * f i j
  have he : (fun i j => b.flag i j * f i j) = fun i j => d i j + d j i := by
    funext i j
    unfold flag d
    rw [hf j i,add_mul]
  rw [he,Graph.arc_add,G.swap d,← two_mul,arc_sum]
  have hs : ∑ e : V × V, weight G e * d e.1 e.2 =
      ∑ e ∈ b.edges, weight G e * d e.1 e.2 := by
    symm
    refine Finset.sum_subset (Finset.subset_univ _) ?_
    rintro ⟨i,j⟩ _ hn
    simp [d,dir,hn]
  rw [hs,Finset.mul_sum]
  exact Finset.sum_congr rfl fun e he' => by
    simp [d,dir,he',mul_assoc]

theorem maximum (G : Graph V) (f : V → V → ℝ) :
    ∃ b : Matching G, ∀ a : Matching G, a.profit f ≤ b.profit f := by
  classical
  let s := Finset.univ.filter fun E : Finset (V × V) =>
    (∀ a ∈ E, 0 < weight G a) ∧ (∀ a ∈ E, ∀ d ∈ E, touch a d → a = d)
  have hn : s.Nonempty := ⟨∅,by simp [s]⟩
  let score := fun E : Finset (V × V) => ∑ e ∈ E, 2*weight G e*f e.1 e.2
  obtain ⟨E,hE,hmax⟩ := s.exists_max_image score hn
  obtain ⟨hp,hd⟩ := (Finset.mem_filter.mp hE).2
  exact ⟨⟨E,hp,hd⟩,fun a => hmax a.edges
    (Finset.mem_filter.mpr ⟨Finset.mem_univ _,a.pos,a.disjoint⟩)⟩

/-- Drop selected edges with nonpositive profit after packing. -/
theorem pack (G : Graph V) (f : V → V → ℝ) :
    ∃ b : Matching G, G.arc (fun i j => race (G.q i j) (G.q j i) * max (f i j) 0) ≤
      b.profit f := by
  obtain ⟨E,hp,hd,h⟩ := packing G (σ := fun i j => max (f i j) 0) (fun _ _ => le_max_right _ _)
  let s := E.filter fun e => 0 < f e.1 e.2
  have sub : s ⊆ E := Finset.filter_subset _ _
  refine ⟨⟨s,fun a ha => hp a (sub ha),fun a ha d h₁ => hd a (sub ha) d (sub h₁)⟩,h.trans ?_⟩
  apply le_of_eq
  change _ = ∑ e ∈ s, 2*weight G e*f e.1 e.2
  unfold s
  rw [Finset.sum_filter]
  refine Finset.sum_congr rfl fun e _ => ?_
  split
  · rename_i h
    rw [max_eq_left h.le]
  · rename_i h
    rw [max_eq_right (not_lt.mp h),mul_zero]

end Matching
end QuantumXY
