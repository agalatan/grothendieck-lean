import QuantumXY.TensorBlocks

/-! Sums over the Boolean cube factor into sums over singleton and pair blocks.
The block entries can be arbitrary complex numbers, including zero. -/
noncomputable section
namespace QuantumXY.Qubit
open Refined
variable {V : Type*} [Fintype V] [DecidableEq V]

private lemma bit_average (i : V) (F : (V → Bool) → ℂ) (g : Bool → ℂ)
    (hi : ∀ x, F (toggle i x) = F x) :
    (∑ x, F x * g (x i)) = (∑ x, F x) * ((g false + g true) / 2) := by
  let T (x : V → Bool) := F x * g (x i)
  have he := Equiv.sum_comp (Function.Involutive.toPerm (toggle i) (twice i)) T
  change (∑ x, T (toggle i x)) = ∑ x, T x at he
  have hb (x : V → Bool) : T x + T (toggle i x) = F x * (g false + g true) := by
    unfold T
    rw [hi, show toggle i x i = !(x i) by simp [toggle]]
    cases x i <;> simp [mul_add,add_comm]
  have h := Finset.sum_congr (s₁ := Finset.univ) rfl (fun x _ => hb x)
  rw [Finset.sum_add_distrib,he,← Finset.sum_mul] at h
  change (∑ x, T x) = _
  rw [← mul_div_assoc, eq_div_iff (by norm_num : (2 : ℂ) ≠ 0), mul_two]
  exact h

private lemma pair_average (i j : V) (hij : i ≠ j)
    (F : (V → Bool) → ℂ) (g : Bool → Bool → ℂ)
    (hi : ∀ x, F (toggle i x) = F x) (hj : ∀ x, F (toggle j x) = F x) :
    (∑ x, F x * g (x i) (x j)) =
      (∑ x, F x) * ((g false false + g false true + g true false + g true true) / 4) := by
  let T (x : V → Bool) := F x * g (x i) (x j)
  have he := Equiv.sum_comp (Function.Involutive.toPerm (toggle i) (twice i)) T
  change (∑ x, T (toggle i x)) = ∑ x, T x at he
  let h (b : Bool) := g false b + g true b
  have hb (x : V → Bool) : T x + T (toggle i x) = F x * h (x j) := by
    unfold T h
    rw [hi, show toggle i x i = !(x i) by simp [toggle],
      show toggle i x j = x j by simp [toggle,hij.symm]]
    cases x i <;> simp [mul_add,add_comm]
  have ha := Finset.sum_congr (s₁ := Finset.univ) rfl (fun x _ => hb x)
  rw [Finset.sum_add_distrib,he,bit_average j F h hj] at ha
  change (∑ x, T x) = _
  unfold h at ha
  linear_combination ha / 2

private lemma single_sum (S : Finset V) (g : V → Bool → ℂ) :
    (∑ x : V → Bool, ∏ i ∈ S, g i (x i)) =
      (Fintype.card (V → Bool) : ℂ) * ∏ i ∈ S, (g i false + g i true) / 2 := by
  induction S using Finset.induction_on with
  | empty => simp
  | @insert i S hn ih =>
    let F (x : V → Bool) := ∏ k ∈ S, g k (x k)
    have hi (x : V → Bool) : F (toggle i x) = F x := by
      exact Finset.prod_congr rfl fun k hk => by
        simp [toggle, show k ≠ i by rintro rfl; exact hn hk]
    simp only [Finset.prod_insert hn]
    rw [show (∑ x : V → Bool, g i (x i) * ∏ k ∈ S, g k (x k)) =
        ∑ x, F x * g i (x i) from Finset.sum_congr rfl (fun _ _ => mul_comm _ _),
      bit_average i F (g i) hi]
    unfold F
    rw [ih]
    ring

private lemma block_average (E : Finset (V × V)) (S : Finset V)
    (he : Separated E) (hs : S ⊆ singles E)
    (g : V → Bool → ℂ) (h : V × V → Bool → Bool → ℂ) :
    (∑ x : V → Bool, (∏ i ∈ S, g i (x i)) * ∏ e ∈ E, h e (x e.1) (x e.2)) =
      (Fintype.card (V → Bool) : ℂ) * (∏ i ∈ S, (g i false + g i true) / 2) *
        ∏ e ∈ E, (h e false false + h e false true + h e true false + h e true true) / 4 := by
  induction E using Finset.induction_on with
  | empty => simp only [Finset.prod_empty,mul_one,single_sum]
  | @insert e E hn ih =>
    have hm := Finset.mem_insert_self e E
    have he' : Separated E := ⟨fun a ha => he.1 a (Finset.mem_insert_of_mem ha),
      fun a ha b hb => he.2 a (Finset.mem_insert_of_mem ha) b (Finset.mem_insert_of_mem hb)⟩
    have hs' : S ⊆ singles E := fun i hi => mem_singles.mpr fun a ha =>
      mem_singles.mp (hs hi) a (Finset.mem_insert_of_mem ha)
    let F (x : V → Bool) :=
      (∏ i ∈ S, g i (x i)) * ∏ a ∈ E, h a (x a.1) (x a.2)
    have inv (i : V) (hi : hit i e) (x : V → Bool) : F (toggle i x) = F x := by
      unfold F
      congr 1
      · refine Finset.prod_congr rfl fun k hk => ?_
        have hki : k ≠ i := by rintro rfl; exact mem_singles.mp (hs hk) e hm hi
        simp [toggle,hki]
      refine Finset.prod_congr rfl fun a ha => ?_
      have hn' : ¬hit i a := by
        intro hai
        have ht : touch e a := by unfold hit at hi hai; unfold touch; grind
        exact hn ((he.2 e hm a (Finset.mem_insert_of_mem ha) ht).symm ▸ ha)
      unfold hit at hn'
      push Not at hn'
      simp [toggle,hn'.1,hn'.2]
    have hprod (x : V → Bool) : (∏ i ∈ S, g i (x i)) *
        (∏ a ∈ insert e E, h a (x a.1) (x a.2)) = F x * h e (x e.1) (x e.2) := by
      rw [Finset.prod_insert hn]
      unfold F
      ring
    simp only [hprod]
    rw [pair_average _ _ (he.1 e hm) F (h e) (inv _ (Or.inl rfl)) (inv _ (Or.inr rfl))]
    unfold F
    rw [ih he' hs',Finset.prod_insert hn]
    ring

/-- Contraction of a tensor product over the computational basis. -/
lemma sum_blocks (E : Finset (V × V)) (he : Separated E)
    (g : V → Bool → ℂ) (h : V × V → Bool → Bool → ℂ) :
    (∑ x : V → Bool, (∏ i ∈ singles E, g i (x i)) * ∏ e ∈ E, h e (x e.1) (x e.2)) =
      (∏ i ∈ singles E, (g i false + g i true)) *
        ∏ e ∈ E, (h e false false + h e false true + h e true false + h e true true) := by
  have hc : (Fintype.card (V → Bool) : ℂ) =
      (∏ _i ∈ singles E, (2:ℂ)) * ∏ _e ∈ E, (4:ℂ) := by
    simpa [Fintype.card_fun,Fintype.card_bool,show (2:ℂ)*2=4 by norm_num] using split_prod (fun _ : V => (2 : ℂ)) he
  rw [block_average E (singles E) he (Finset.Subset.refl _) g h,hc,
    Finset.prod_div_distrib,Finset.prod_div_distrib]
  simp only [Finset.prod_const]
  field_simp

end QuantumXY.Qubit
