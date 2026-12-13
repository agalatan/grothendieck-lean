import QuantumXY.MatchingGain

/-! A deterministic packing inequality. Pick an edge maximizing its
score times its race probability. Its own profit pays the entire potential
of the edges removed in that step. -/
noncomputable section
namespace QuantumXY.Refined

def touch {V : Type*} (e a : V × V) : Prop :=
  a.1 = e.1 ∨ a.1 = e.2 ∨ a.2 = e.1 ∨ a.2 = e.2

variable {V : Type*} [Fintype V] (G : Graph V)

def weight (e : V × V) := G.μ e.1 * G.q e.1 e.2

lemma weight_nonneg (e : V × V) : 0 ≤ weight G e :=
  mul_nonneg (G.μ0 e.1) (G.q0 e.1 e.2)

lemma arc_sum (f : V → V → ℝ) :
    G.arc f = ∑ e : V × V, weight G e * f e.1 e.2 := by
  simp only [Graph.arc,mean,weight,Fintype.sum_prod_type,Finset.mul_sum,mul_assoc]

private def incident [DecidableEq V] (i j a b : V) : ℝ :=
  (if a = i then 1 else 0) + (if a = j then 1 else 0) -
    (if a = j then if b = i then 1 else 0 else 0)

private lemma incident_sum [DecidableEq V] (i j : V) :
    G.arc (incident i j) = G.μ i+G.μ j-weight G (i,j) := by
  unfold incident
  rw [Graph.arc_sub, Graph.arc_add, G.left, G.left]
  unfold Graph.arc mean weight
  simp [mul_ite, Finset.sum_ite_eq',G.balance i j]

private lemma touch_weight [DecidableEq V] (s : Finset (V × V)) (i j : V)
    (ht : ∀ a ∈ s, touch (i,j) a) :
    ∑ a ∈ s, weight G a ≤ 2*(G.μ i+G.μ j-weight G (i,j)) := by
  let f := fun a b => incident i j a b + incident i j b a
  have hn : ∀ a b, 0 ≤ incident i j a b := by
    intro a b
    unfold incident
    split_ifs <;> norm_num
  have he : G.arc f = 2*(G.μ i+G.μ j-weight G (i,j)) := by
    unfold f
    rw [Graph.arc_add, G.swap (incident i j),incident_sum, two_mul]
  rw [← he, arc_sum]
  apply le_trans _ (Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ s)
    (fun a _ _ => mul_nonneg (weight_nonneg G a) (add_nonneg (hn _ _) (hn _ _))))
  apply Finset.sum_le_sum
  rintro ⟨a,b⟩ ha
  have hc := ht (a,b) ha
  change a = i ∨ a = j ∨ b = i ∨ b = j at hc
  apply le_mul_of_one_le_right (weight_nonneg _ _)
  change 1 ≤ incident i j a b + incident i j b a
  unfold incident
  split_ifs <;> norm_num
  grind

lemma race_eq (i j : V) :
    (G.μ i+G.μ j-weight G (i,j))*race (G.q i j) (G.q j i) = weight G (i,j) := by
  let q := G.q i j
  let r := G.q j i
  have hq : 0 ≤ q := G.q0 i j
  have hr : 0 ≤ r := G.q0 j i
  have hr' : r ≤ 1 := by
    unfold r
    rw [← G.row j]
    exact Finset.single_le_sum (fun k _ => G.q0 j k) (Finset.mem_univ i)
  have he : G.μ i*q = G.μ j*r := G.balance i j
  change (G.μ i+G.μ j-G.μ i*q)*(q*r/(q+r-q*r)) = G.μ i*q
  by_cases h : q+r-q*r = 0
  · have hh : r = 0 := by nlinarith
    rw [h, div_zero, mul_zero, he, hh, mul_zero]
  rw [← mul_div_assoc,div_eq_iff h]
  linarith only [congrArg (q * ·) he]

def credit (σ : V → V → ℝ) (e : V × V) :=
  race (G.q e.1 e.2) (G.q e.2 e.1)*σ e.1 e.2

private lemma greedy_aux
    {σ : V → V → ℝ} (hσ : ∀ i j, 0 ≤ σ i j)
    (s : Finset (V × V)) (hs : ∀ e ∈ s, 0 < weight G e) :
    ∃ b ⊆ s, (∀ e ∈ b, ∀ a ∈ b, touch e a → e = a) ∧
      ∑ e ∈ s, weight G e * credit G σ e ≤ ∑ e ∈ b, 2*weight G e*σ e.1 e.2 := by
  classical
  induction s using Finset.strongInductionOn with
  | _ s ih =>
    rcases s.eq_empty_or_nonempty with h | h
    · subst s
      exact ⟨∅,Finset.Subset.refl _, by simp⟩
    obtain ⟨⟨i,j⟩,he,hmax⟩ := s.exists_max_image (credit G σ) h
    let u := s.filter (touch (i,j))
    let v := s.filter (fun a => ¬ touch (i,j) a)
    have hvs : v ⊆ s := Finset.filter_subset _ _
    have ht : touch (i,j) (i,j) := Or.inl rfl
    have hne : (i,j) ∉ v := fun h => (Finset.mem_filter.mp h).2 ht
    obtain ⟨b,hb,hdis,hle⟩ := ih v ⟨hvs,fun h => hne (h he)⟩
      (fun a ha => hs a (hvs ha))
    have hx : ∀ a ∈ b, ¬ touch (i,j) a := fun a ha => (Finset.mem_filter.mp (hb ha)).2
    refine ⟨insert (i,j) b, Finset.insert_subset he (hb.trans hvs),?_,?_⟩
    · intro a ha e he' hae
      rcases Finset.mem_insert.mp ha with rfl | ha
      · rcases Finset.mem_insert.mp he' with rfl | he'
        · rfl
        exact (hx e he' hae).elim
      rcases Finset.mem_insert.mp he' with rfl | he'
      · exact (hx a ha (by unfold touch at hae ⊢; grind)).elim
      exact hdis a ha e he' hae
    have hr : G.q j i ≤ 1 := by
      rw [← G.row j]
      exact Finset.single_le_sum (fun k _ => G.q0 j k) (Finset.mem_univ i)
    have hp : 0 ≤ credit G σ (i,j) :=
      mul_nonneg (race_bounds (G.q0 i j) (G.q0 j i) hr).1 (hσ i j)
    have hcost : ∑ a ∈ u, weight G a * credit G σ a ≤ 2*weight G (i,j)*σ i j := by
      have hh := touch_weight G u i j (fun a ha => (Finset.mem_filter.mp ha).2)
      calc
        _ ≤ ∑ a ∈ u, weight G a * credit G σ (i,j) :=
          Finset.sum_le_sum fun a ha => mul_le_mul_of_nonneg_left
            (hmax a (Finset.mem_filter.mp ha).1) (weight_nonneg _ _)
        _ ≤ 2*(G.μ i+G.μ j-weight G (i,j))*credit G σ (i,j) := by
          rw [← Finset.sum_mul]
          exact mul_le_mul_of_nonneg_right hh hp
        _ = _ := by
          change 2*_*(race (G.q i j) (G.q j i)*σ i j) = _
          linarith only [congrArg (· * σ i j) (race_eq G i j)]
    rw [Finset.sum_insert (fun h => hne (hb h)),
      ← Finset.sum_filter_add_sum_filter_not s (touch (i,j))]
    exact add_le_add hcost hle

/-- A matching exists with at least the score predicted by all the clock
marginals. The proof uses a deterministic greedy packing. -/
theorem packing
    {σ : V → V → ℝ} (hσ : ∀ i j, 0 ≤ σ i j) :
    ∃ b : Finset (V × V), (∀ e ∈ b, 0 < weight G e) ∧
      (∀ e ∈ b, ∀ a ∈ b, touch e a → e = a) ∧
      G.arc (fun i j => race (G.q i j) (G.q j i)*σ i j) ≤
        ∑ e ∈ b, 2*weight G e*σ e.1 e.2 := by
  classical
  let s := Finset.univ.filter fun e => 0 < weight G e
  have hs : ∀ e ∈ s, 0 < weight G e := fun _ h => (Finset.mem_filter.mp h).2
  obtain ⟨b,hb,hd,hle⟩ := greedy_aux G hσ s hs
  refine ⟨b,fun e he => hs e (hb he),hd,?_⟩
  rw [arc_sum]
  refine le_trans (le_of_eq ?_) hle
  symm
  apply Finset.sum_subset (Finset.subset_univ s)
  intro e he hn
  have hh : weight G e = 0 := le_antisymm (not_lt.mp fun h =>
    hn (Finset.mem_filter.mpr ⟨he,h⟩)) (weight_nonneg G e)
  rw [hh,zero_mul]

end QuantumXY.Refined
