import QuantumXY.Spectral

/-! Move the weighted spectral inequality to the reversible graph model.
Use a single orientation of the retained positive arcs, with no bipartite
assumption, and compare the resulting matchings to the original graph. -/
noncomputable section
namespace QuantumXY.Pauli
open Refined
variable {V H : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  (P : Pauli V H) (G : Graph V)

private def value (x : H) (i j : V) :=
  -inner ℝ x (P.pair x i j) + P.z x i j - 1

omit [Fintype V] in
private lemma value_symm (x : H) (i j : V) : P.value x i j = P.value x j i := by
  by_cases h : i = j
  · rw [h]
  unfold value pair z
  rw [P.xx h,P.yy h,real_inner_comm (P.J i x)]

private lemma orient (loopless : ∀ i, G.q i i = 0)
    (keep : V → V → ℝ) (sym : ∀ i j, keep i j = keep j i)
    (bin : ∀ i j, keep i j = 0 ∨ keep i j = 1)
    (g : V → V → ℝ) (hg : ∀ i j, g i j = g j i) :
    ∃ s : Finset (V × V), SimpleEdges s ∧ (∀ e ∈ s, 0 < weight G e) ∧
      G.arc (fun i j => keep i j * g i j) = 2 * ∑ e ∈ s, weight G e * g e.1 e.2 := by
  classical
  let r := Fintype.equivFin V
  let a := fun e : V × V => r e.1 < r e.2 ∧ keep e.1 e.2 = 1 ∧ 0 < weight G e
  let s := Finset.univ.filter a
  have ha : ∀ e ∈ s, a e := fun _ h => (Finset.mem_filter.mp h).2
  have hs : SimpleEdges s := by
    constructor
    · intro e he h
      have hh := (ha e he).1
      rw [h] at hh
      exact lt_irrefl _ hh
    intro e he f hf h
    subst e
    exact (not_lt.mpr (ha f hf).1.le) (ha _ he).1
  refine ⟨s,hs,fun e he => (ha e he).2.2,?_⟩
  let d := fun i j => if a (i,j) then g i j else 0
  have hd : G.arc d = ∑ e ∈ s, weight G e * g e.1 e.2 := by
    rw [arc_sum]
    unfold s
    rw [Finset.sum_filter]
    simp only [d,a,mul_ite,mul_zero]
  rw [← hd,two_mul,← G.swap d]
  have hh : G.arc (fun i j => d j i) = G.arc d := G.swap d
  conv_rhs => rhs; rw [hh]
  rw [← Graph.arc_add,arc_sum,arc_sum]
  refine Finset.sum_congr rfl ?_
  rintro ⟨i,j⟩ _
  rcases (weight_nonneg G (i,j)).eq_or_lt with h | h
  · rw [← h,zero_mul,zero_mul]
  have hr : 0 < weight G (j,i) := by
    unfold weight at h ⊢
    rw [G.balance j i]
    exact h
  have hn : r i ≠ r j := by
    intro he
    have hij := r.injective he
    subst j
    simp [weight,loopless] at h
  change _ * (keep i j * g i j) = _ * (d j i + d i j)
  rcases bin i j with hk | hk <;> rcases lt_or_gt_of_ne hn with hl | hl <;>
    simp [d,a,← sym i j,← hg i j,hk,h,hr,hl,not_lt.mpr hl.le]

/-- Reweighting by any symmetric nonnegative score is allowed. -/
theorem spectral_profit (loopless : ∀ i, G.q i i = 0) {m : ℝ} {σ : V → V → ℝ}
    (hn : ∀ i j, 0 ≤ σ i j) (hsym : ∀ i j, σ i j = σ j i)
    (best : ∀ b : Matching G, b.profit σ ≤ m) {ψ : H} (hψ : ‖ψ‖ = 1)
    (keep : V → V → ℝ) (sym : ∀ i j, keep i j = keep j i)
    (bin : ∀ i j, keep i j = 0 ∨ keep i j = 1) :
    G.arc (fun i j => keep i j * σ i j * (-inner ℝ ψ (P.pair ψ i j) + P.z ψ i j - 1)) ≤ 2*m := by
  let w := fun e : V × V => weight G e * σ e.1 e.2
  have hw : ∀ e, 0 ≤ w e := fun e => mul_nonneg (weight_nonneg _ _) (hn _ _)
  obtain ⟨s,hs,hp,he⟩ := orient G loopless keep sym bin (fun i j => σ i j * P.value ψ i j)
    (fun i j => by rw [hsym i j,P.value_symm ψ i j])
  have hm : Budget w s (m/2) := by
    intro b hb hd
    have h := best ⟨b,fun e he => hp e (hb he),hd⟩
    change (∑ e ∈ b, 2*weight G e*σ e.1 e.2) ≤ m at h
    simp only [mul_assoc,← Finset.mul_sum] at h
    unfold w
    linarith
  have h := P.weighted_singlet hw hs hm ψ
  rw [hψ,one_pow,mul_one] at h
  have hv : ∑ e ∈ s, weight G e * (σ e.1 e.2 * P.value ψ e.1 e.2) =
      4 * (∑ e ∈ s, w e * ‖P.sing e ψ‖^2) - 2 * ∑ e ∈ s, w e := by
    rw [Finset.mul_sum,Finset.mul_sum,← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl ?_
    rintro ⟨i,j⟩ hij
    have ht := P.sing_energy (i := i) (j := j) (hs.1 _ hij) ψ
    rw [hψ,one_pow] at ht
    unfold value w
    linarith only [congrArg (weight G (i,j)*σ i j * ·) ht]
  change G.arc (fun i j => keep i j * σ i j * P.value ψ i j) ≤ _
  simp only [mul_assoc]
  rw [he,hv]
  linarith only [h]

/-- Every matching budget bounds the spectral test on every subset. -/
theorem spectral (loopless : ∀ i, G.q i i = 0) {m : ℝ}
    (best : ∀ b : Matching G, b.mass ≤ m) {ψ : H} (hψ : ‖ψ‖ = 1)
    (keep : V → V → ℝ) (sym : ∀ i j, keep i j = keep j i)
    (bin : ∀ i j, keep i j = 0 ∨ keep i j = 1) :
    G.arc (fun i j => keep i j * (-inner ℝ ψ (P.pair ψ i j) + P.z ψ i j - 1)) ≤ 2*m := by
  simpa only [mul_one] using P.spectral_profit G loopless (σ := fun _ _ => 1)
    (fun _ _ => zero_le_one) (fun _ _ => rfl) best hψ keep sym bin

end QuantumXY.Pauli
