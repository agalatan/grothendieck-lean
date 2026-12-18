import QuantumXY.Matching
import Mathlib.Analysis.Convex.Birkhoff

/-! A cut turns a symmetric fractional matching into an ordinary matching
of at least its crossing profit. The cut supplied by the commuting relative
Z observables crosses edge ij with probability (1 + zᵢⱼ)/2. -/
noncomputable section
namespace QuantumXY
namespace Refined

variable {V : Type*} [Fintype V] (G : Graph V)

/-- Each endpoint normalizes its own tilted weights. Taking the smaller
offer gives a symmetric matrix with row sums at most one. -/
def cutRate (w : V → V → ℝ) (i j : V) :=
  min (G.q i j * w i j / mean (G.q i) (w i))
      (G.q j i * w j i / mean (G.q j) (w j))

lemma cutRate_nonneg (w : V → V → ℝ) (hw : ∀ i j, 0 < w i j) (i j : V) :
    0 ≤ cutRate G w i j := by
  have hn (a b : V) := mul_nonneg (G.q0 a b) (hw a b).le
  have hm (a : V) : 0 ≤ mean (G.q a) (w a) := Finset.sum_nonneg fun b _ => hn a b
  exact le_min (div_nonneg (hn i j) (hm i)) (div_nonneg (hn j i) (hm j))

private lemma rate_row (w : V → V → ℝ) (i : V) :
    ∑ j, cutRate G w i j ≤ 1 := by
  calc
    _ ≤ ∑ j, G.q i j * w i j / mean (G.q i) (w i) :=
      Finset.sum_le_sum fun _ _ => min_le_left _ _
    _ ≤ 1 := by
      rw [← Finset.sum_div]
      change mean (G.q i) (w i) / mean (G.q i) (w i) ≤ 1
      by_cases h : mean (G.q i) (w i) = 0 <;> simp [h]

private lemma perm_average [DecidableEq V] (M : Matrix V V ℝ)
    (hM : M ∈ doublyStochastic ℝ V) (F : V × V → ℝ) (B : ℝ)
    (h : ∀ π : Equiv.Perm V, ∑ e : V × V, π.permMatrix ℝ e.1 e.2 * F e ≤ B) :
    ∑ e : V × V, M e.1 e.2 * F e ≤ B := by
  obtain ⟨a,ha,hs,he⟩ := exists_eq_sum_perm_of_mem_doublyStochastic hM
  have rew (i j : V) : M i j = ∑ π, a π * π.permMatrix ℝ i j := by
    rw [← he]
    simp only [Matrix.sum_apply, Matrix.smul_apply, smul_eq_mul]
  simp only [rew, Finset.sum_mul]
  rw [Finset.sum_comm]
  calc
    _ = ∑ π : Equiv.Perm V, a π * ∑ e : V × V, π.permMatrix ℝ e.1 e.2 * F e := by
      simp only [Finset.mul_sum,mul_assoc]
    _ ≤ ∑ π, a π * B :=
      Finset.sum_le_sum fun π _ => mul_le_mul_of_nonneg_left (h π) (ha π)
    _ = B := by rw [← Finset.sum_mul,hs,one_mul]

private def side (s : V → Bool) (k : Bool) (e : V × V) : ℝ :=
  if s e.1 = k ∧ s e.2 ≠ k then 1 else 0

/-- For either orientation of a cut, the crossing arcs of a permutation
with positive weight give a matching. -/
private lemma one_side [DecidableEq V] (σ : V → V → ℝ) {d : Matching G}
    (best : ∀ b : Matching G, b.profit σ ≤ d.profit σ) (s : V → Bool)
    (π : Equiv.Perm V) (k : Bool) :
    ∑ e : V × V, π.permMatrix ℝ e.1 e.2 * (weight G e * side s k e * σ e.1 e.2)
      ≤ d.profit σ / 2 := by
  let C := (Finset.univ : Finset (V × V)).filter fun e =>
    π e.1 = e.2 ∧ s e.1 = k ∧ s e.2 ≠ k ∧ 0 < weight G e
  have dis : ∀ e ∈ C, ∀ f ∈ C, touch e f → e = f := by
    rintro ⟨i,j⟩ he ⟨l,m⟩ hf ht
    obtain ⟨hij,hi,hj,_⟩ := (Finset.mem_filter.mp he).2
    obtain ⟨hlm,hl,hm,_⟩ := (Finset.mem_filter.mp hf).2
    change l = i ∨ l = j ∨ m = i ∨ m = j at ht
    have hinj := π.injective
    unfold Function.Injective at hinj
    grind
  let b : Matching G := ⟨C,fun _ h => (Finset.mem_filter.mp h).2.2.2.2,dis⟩
  apply (le_div_iff₀ (by norm_num : (0:ℝ) < 2)).mpr
  apply le_trans _ (best b)
  apply le_of_eq
  rw [Finset.sum_mul]
  change _ = ∑ e ∈ C, 2 * weight G e * σ e.1 e.2
  unfold C
  rw [Finset.sum_filter]
  refine Finset.sum_congr rfl ?_
  rintro ⟨i,j⟩ _
  by_cases hw : 0 < weight G (i,j)
  · simp [side, Equiv.toPEquiv_apply,hw]
    split_ifs <;> first | ring1 | grind
  · have hh := le_antisymm (not_lt.mp hw) (weight_nonneg G (i,j))
    simp [hh]

private def cut (s : V → Bool) (i j : V) : ℝ := if s i = s j then 0 else 1

private lemma sign_cut (w : V → V → ℝ) (hw : ∀ i j, 0 < w i j)
    (σ : V → V → ℝ) {d : Matching G}
    (best : ∀ b : Matching G, b.profit σ ≤ d.profit σ) (s : V → Bool) :
    G.arc (fun i j => cutRate G w i j * σ i j * cut s i j) ≤ d.profit σ := by
  classical
  let M := Matrix.of fun i j => cutRate G w i j +
    if i = j then 1 - ∑ l, cutRate G w i l else 0
  have sym (i j : V) : M i j = M j i := by
    by_cases h : i = j
    · rw [h]
    simp [M,cutRate,h,Ne.symm h,min_comm]
  have row (i : V) : ∑ j, M i j = 1 := by
    simp [M, Finset.sum_add_distrib]
  have hM : M ∈ doublyStochastic ℝ V := by
    refine mem_doublyStochastic_iff_sum.mpr ⟨?_,row,?_⟩
    · intro i j
      simp only [M,Matrix.of_apply]
      refine add_nonneg (cutRate_nonneg G w hw i j) ?_
      split
      · exact sub_nonneg.mpr (rate_row G w i)
      · exact le_rfl
    · intro j
      simp only [fun i => sym i j, row]
  let F (e : V × V) := weight G e * cut s e.1 e.2 * σ e.1 e.2
  rw [arc_sum]
  have he : ∀ e : V × V, weight G e * (cutRate G w e.1 e.2 * σ e.1 e.2 * cut s e.1 e.2)
      = M e.1 e.2 * F e := by
    rintro ⟨i,j⟩
    by_cases h : i = j
    · simp [F,cut,h]
    simp [F,M,h]
    ring
  simp only [he]
  refine perm_average M hM F _ ?_
  intro π
  have hc (i j : V) : cut s i j = side s true (i,j) + side s false (i,j) := by
    cases hi : s i <;> cases hj : s j <;> simp [cut,side,hi,hj]
  simp only [F,hc,mul_add,add_mul,Finset.sum_add_distrib]
  linarith only [one_side G σ best s π true, one_side G σ best s π false]

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]

/-- Iteratively split along the eigenvalues ±1. The proof uses unnormalized
vectors, so zero branches require no special convention. -/
private lemma lift_cut (T : V → H →ₗ[ℝ] H)
    (sq : ∀ i φ, T i (T i φ) = φ)
    (comm : ∀ i j φ, T i (T j φ) = T j (T i φ))
    (iso : ∀ i φ χ, inner ℝ (T i φ) (T i χ) = inner ℝ φ χ)
    (F : V → V → ℝ) (B : ℝ)
    (hcut : ∀ s, G.arc (fun i j => F i j * cut s i j) ≤ B) (ψ : H) :
    G.arc (fun i j => F i j * ((‖ψ‖^2 - inner ℝ (T i ψ) (T j ψ))/2)) ≤ B * ‖ψ‖^2 := by
  classical
  let cost := fun φ : H =>
    G.arc (fun i j => F i j * ((‖φ‖^2 - inner ℝ (T i φ) (T j φ))/2))
  have norm (i : V) (φ : H) : ‖T i φ‖^2 = ‖φ‖^2 := by
    simpa only [real_inner_self_eq_norm_sq] using iso i φ φ
  have go (s : Finset V) (φ : H) (hφ : ∀ i, i ∉ s → T i φ = φ ∨ T i φ = -φ) :
      cost φ ≤ B * ‖φ‖^2 := by
    induction s using Finset.induction_on generalizing φ with
    | empty =>
      let sign := fun i => decide (T i φ = φ)
      have eq : cost φ = ‖φ‖^2 * G.arc (fun i j => F i j * cut sign i j) := by
        rw [← Graph.arc_mul]
        apply congrArg G.arc
        funext i j
        have pos (k : V) (hk : sign k = true) : T k φ = φ := of_decide_eq_true hk
        have neg (k : V) (hk : sign k = false) : T k φ = -φ :=
          (hφ k (by simp)).resolve_left (of_decide_eq_false hk)
        cases hi : sign i <;> cases hj : sign j
        · simp [cut,hi,hj,neg i hi,neg j hj]
        · simp [cut,hi,hj,neg i hi,pos j hj]
          ring
        · simp [cut,hi,hj,pos i hi,neg j hj]
          ring
        · simp [cut,hi,hj,pos i hi,pos j hj]
      rw [eq,mul_comm B]
      exact mul_le_mul_of_nonneg_left (hcut sign) (sq_nonneg _)
    | @insert i s hi ih =>
      have hp := ih (φ + T i φ) (by
        intro j hj
        by_cases hji : j = i
        · subst j
          left
          rw [map_add,sq,add_comm]
        rw [map_add,comm j i]
        rcases hφ j (by simp [hj,hji]) with h|h
        · left
          rw [h]
        right
        rw [h,map_neg]
        abel)
      have hm := ih (φ - T i φ) (by
        intro j hj
        by_cases hji : j = i
        · subst j
          right
          rw [map_sub,sq,neg_sub]
        rw [map_sub,comm j i]
        rcases hφ j (by simp [hj,hji]) with h|h
        · left
          rw [h]
        right
        rw [h,map_neg]
        abel)
      have he : cost (φ + T i φ) + cost (φ - T i φ) = 4 * cost φ := by
        unfold cost
        rw [← Graph.arc_add,← Graph.arc_mul]
        apply congrArg G.arc
        funext j k
        rw [map_add,map_add,map_sub,map_sub,comm j i,comm k i]
        simp only [norm_add_sq_real,norm_sub_sq_real,inner_add_left,inner_add_right,
          inner_sub_left,inner_sub_right,iso,norm]
        ring
      have hn : ‖φ + T i φ‖^2 + ‖φ - T i φ‖^2 = 4 * ‖φ‖^2 := by
        rw [norm_add_sq_real,norm_sub_sq_real,norm]
        ring
      linarith only [he,hp,hm,congrArg (B * ·) hn]
  exact go Finset.univ ψ (by simp)
end Refined

namespace Pauli
open Refined
variable {V H : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]

/-- At each vertex use the involution Jₒ Jᵢ relative to a fixed vertex o.
The extra Jₒ cancels in every inner product. The optimizer of the original
matching objective pays for all crossing profits, including this average. -/
theorem cut_pack (P : Pauli V H) (G : Graph V) {ψ : H} (hψ : ‖ψ‖ = 1)
    (w : V → V → ℝ) (hw : ∀ i j, 0 < w i j) (σ : V → V → ℝ) {d : Matching G}
    (best : ∀ b : Matching G, b.profit σ ≤ d.profit σ) :
    G.arc (fun i j => cutRate G w i j * ((1 + P.z ψ i j)/2) * σ i j) ≤ d.profit σ := by
  obtain ⟨o⟩ : Nonempty V := by
    by_contra h
    let _ : IsEmpty V := not_nonempty_iff.mp h
    simpa using G.total
  let T (i : V) := ((P.X o).comp (P.Y o)).comp ((P.X i).comp (P.Y i))
  have jj (i j : V) (φ : H) : P.J i (P.J j φ) = P.J j (P.J i φ) := by
    by_cases hij : i = j
    · rw [hij]
    unfold Pauli.J
    rw [← P.xy (Ne.symm hij),P.xx hij,P.yy hij,P.xy hij]
  have square (i : V) (φ : H) : P.J i (P.J i φ) = -φ := by
    unfold Pauli.J
    rw [P.anti,P.sqY,map_neg,P.sqX]
  have prod (i j : V) (φ : H) : T i (T j φ) = -P.J i (P.J j φ) := by
    change P.J o (P.J i (P.J o (P.J j φ))) = _
    rw [jj i o,square]
  have sq (i : V) (φ : H) : T i (T i φ) = φ := by rw [prod,square,neg_neg]
  have comm (i j : V) (φ : H) : T i (T j φ) = T j (T i φ) := by rw [prod,prod,jj i j]
  have iso (i : V) (φ χ : H) : inner ℝ (T i φ) (T i χ) = inner ℝ φ χ :=
    (P.isoJ o (P.J i φ) (P.J i χ)).trans (P.isoJ i φ χ)
  have he (i j : V) : inner ℝ (T i ψ) (T j ψ) = inner ℝ (P.J i ψ) (P.J j ψ) :=
    P.isoJ o _ _
  have h := lift_cut G T sq comm iso (fun i j => cutRate G w i j * σ i j)
    (d.profit σ) (sign_cut G w hw σ best) ψ
  simp only [he,hψ,one_pow,mul_one] at h
  apply le_trans _ h
  apply G.arc_mono
  intro i j
  unfold z
  exact le_of_eq (by ring)
end Pauli
end QuantumXY
