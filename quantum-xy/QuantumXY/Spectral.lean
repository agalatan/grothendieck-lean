import QuantumXY.Singlet

/-! A direct weighted spectral bound by induction on the edge set.
The correction on touching pairs is antisymmetric and vanishes on summing.
It charges the overlap to one endpoint of the ordered pair of edges. -/
noncomputable section
namespace QuantumXY.Pauli
open Refined
variable {V H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] (P : Pauli V H)

def SimpleEdges (s : Finset (V × V)) : Prop :=
  (∀ e ∈ s, e.1 ≠ e.2) ∧ (∀ e ∈ s, ∀ f ∈ s, e ≠ f.swap)

def Budget (w : V × V → ℝ) (s : Finset (V × V)) (m : ℝ) : Prop :=
  ∀ b ⊆ s, (∀ e ∈ b, ∀ f ∈ b, touch e f → e = f) → ∑ e ∈ b, w e ≤ m

open Classical in
private def skewCost (x : H) (e f : V × V) :=
  if touch e f then (‖P.sing e x‖^2 - ‖P.sing f x‖^2)/2 else 0

private def entry (x : H) (e f : V × V) :=
  2 * inner ℝ (P.sing e x) (P.sing f x) + P.skewCost x e f

variable {s : Finset (V × V)} {w : V × V → ℝ} {m : ℝ}

private lemma budget_delete (hm : Budget w s m) {e : V × V} (he : e ∈ s)
    (u : Finset (V × V)) (hs : u ⊆ s) (hu : ∀ f ∈ u, ¬ touch e f) :
    Budget w u (m - w e) := by
  classical
  intro b hb hd
  have hn : ∀ f ∈ b, ¬ touch e f := fun f hf => hu f (hb hf)
  have h := hm (insert e b) (Finset.insert_subset he (hb.trans hs)) (by
    intro a ha f hf ht
    rcases Finset.mem_insert.mp ha with rfl | ha'
    · rcases Finset.mem_insert.mp hf with rfl | hf
      · rfl
      exact (hn f hf ht).elim
    rcases Finset.mem_insert.mp hf with rfl | hf
    · exact (hn a ha' (by unfold touch at ht ⊢; grind)).elim
    exact hd a ha' f hf ht)
  rw [Finset.sum_insert (fun h => hn e h (Or.inl rfl))] at h
  linarith only [h]

private lemma touch_sum (hw : ∀ e, 0 ≤ w e) (hs : SimpleEdges s)
    (x : H) {e : V × V} (he : e ∈ s) (t : Finset (V × V))
    (ht : t ⊆ s) (het : e ∈ t) (hall : ∀ f ∈ t, touch e f) :
    ∑ f ∈ t, w f * P.entry x e f ≤ ((∑ f ∈ t, w f) + w e) * ‖P.sing e x‖^2 := by
  classical
  have hb : ∀ f ∈ t, P.entry x e f ≤ ‖P.sing e x‖^2 +
      if f = e then ‖P.sing e x‖^2 else 0 := by
    intro f hf
    have hh := hall f hf
    unfold entry skewCost
    rw [ite_eq_left hh]
    by_cases h : f = e
    · subst f
      rw [ite_eq_left rfl,real_inner_self_eq_norm_sq]
      linarith
    rw [ite_eq_right h]
    linarith only [P.sing_cross (hs.1 e he) (hs.1 f (ht hf)) hh (Ne.symm h) (hs.2 e he f (ht hf)) x]
  refine le_trans (Finset.sum_le_sum (fun f hf => mul_le_mul_of_nonneg_left (hb f hf) (hw f))) ?_
  simp only [mul_add,mul_ite,mul_zero,Finset.sum_add_distrib,Finset.sum_ite_eq',
    het,ite_true,← Finset.sum_mul,add_mul,le_refl]

private lemma away_sum (x : H) {e : V × V} (he : e.1 ≠ e.2) (u : Finset (V × V))
    (hu : ∀ f ∈ u, ¬ touch e f) (hn : ∀ f ∈ u, f.1 ≠ f.2) :
    ∑ f ∈ u, w f * P.entry x e f =
      2 * ∑ f ∈ u, w f * ‖P.sing f (P.sing e x)‖^2 := by
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun f hf => ?_
  unfold entry skewCost
  rw [ite_eq_right (hu f hf),add_zero,P.sing_norm (hn f hf),← P.sing_apart (hu f hf),
    ← P.sing_adj he,P.sing_sq he]
  ring

private lemma skew_zero (s : Finset (V × V)) (w : V × V → ℝ) (x : H) :
    ∑ e ∈ s, w e * (∑ f ∈ s, w f * P.skewCost x e f) = 0 := by
  have hh : ∀ e f, P.skewCost x e f = -P.skewCost x f e := by
    intro e f
    have ht : touch e f ↔ touch f e := by unfold touch; grind
    unfold skewCost
    by_cases h : touch e f
    · rw [ite_eq_left h,ite_eq_left (ht.mp h)]
      ring
    rw [ite_eq_right h,ite_eq_right (mt ht.mpr h),neg_zero]
  simp only [Finset.mul_sum]
  have h := Finset.sum_comm (s := s) (t := s) (f := fun e f => w e * (w f * P.skewCost x e f))
  have h' : (∑ e ∈ s, ∑ f ∈ s, w f * (w e * P.skewCost x f e)) =
      -(∑ e ∈ s, ∑ f ∈ s, w e * (w f * P.skewCost x e f)) := by
    simp only [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun e _ => Finset.sum_congr rfl fun f _ => ?_
    rw [hh f e]
    ring
  linarith only [h,h']

private lemma square_sum (s : Finset (V × V)) (w : V × V → ℝ) (x : H) :
    ∑ e ∈ s, w e * (∑ f ∈ s, w f * P.entry x e f) =
      2 * ‖∑ e ∈ s, w e • P.sing e x‖^2 := by
  unfold entry
  simp only [mul_add,Finset.sum_add_distrib,P.skew_zero,add_zero]
  rw [← real_inner_self_eq_norm_sq]
  simp only [sum_inner,real_inner_smul_left,inner_sum,real_inner_smul_right,Finset.mul_sum]
  refine Finset.sum_congr rfl fun e _ => Finset.sum_congr rfl fun f _ => ?_
  rw [real_inner_comm (P.sing e x) (P.sing f x)]
  ring

private lemma conclude {A x : H} {c : ℝ} (hc : 0 ≤ c)
    (hs : 2*‖A‖^2 ≤ c*inner ℝ x A) : 2*inner ℝ x A ≤ c*‖x‖^2 := by
  rcases le_or_gt (inner ℝ x A) 0 with h | h
  · exact (by linarith : 2*inner ℝ x A ≤ 0).trans (mul_nonneg hc (sq_nonneg _))
  have hh := pow_le_pow_left₀ (abs_nonneg _) (abs_real_inner_le_norm x A) 2
  rw [sq_abs,mul_pow] at hh
  apply le_of_mul_le_mul_left _ h
  linarith only [hh,mul_le_mul_of_nonneg_left hs (sq_nonneg ‖x‖)]

/-- The weighted singlet bound, for arbitrary real nonnegative weights.
The budget can be any upper bound on the weights of matchings in s. -/
theorem weighted_singlet (hw : ∀ e, 0 ≤ w e) (hs : SimpleEdges s) (hm : Budget w s m)
    (x : H) :
    2 * (∑ e ∈ s, w e * ‖P.sing e x‖^2) ≤ ((∑ e ∈ s, w e) + m) * ‖x‖^2 := by
  classical
  induction s using Finset.strongInductionOn generalizing x m with
  | _ s ih =>
    let C := (∑ e ∈ s, w e) + m
    have hc : 0 ≤ C := add_nonneg (Finset.sum_nonneg fun e _ => hw e)
      (by simpa using hm ∅ (Finset.empty_subset _) (by simp))
    have row : ∀ e ∈ s, ∑ f ∈ s, w f * P.entry x e f ≤ C * ‖P.sing e x‖^2 := by
      intro e he
      let t := s.filter (touch e)
      let u := s.filter fun f => ¬ touch e f
      have hut : u ⊆ s := Finset.filter_subset _ _
      have ht : e ∈ t := Finset.mem_filter.mpr ⟨he,Or.inl rfl⟩
      have hu : ∀ f ∈ u, ¬ touch e f := fun _ h => (Finset.mem_filter.mp h).2
      have hsu : SimpleEdges u :=
        ⟨fun a ha => hs.1 a (hut ha),fun a ha b hb => hs.2 a (hut ha) b (hut hb)⟩
      have hi := ih u ⟨hut,fun h => hu e (h he) (Or.inl rfl)⟩ hsu
        (budget_delete hm he u hut hu) (P.sing e x)
      have hd := P.touch_sum hw hs x he t (Finset.filter_subset _ _) ht
        (fun _ h => (Finset.mem_filter.mp h).2)
      have hsplit : (∑ f ∈ t, w f) + (∑ f ∈ u, w f) = ∑ f ∈ s, w f :=
        Finset.sum_filter_add_sum_filter_not s (touch e) w
      rw [← Finset.sum_filter_add_sum_filter_not s (touch e)]
      change (∑ f ∈ t, w f * P.entry x e f) + (∑ f ∈ u, w f * P.entry x e f) ≤ _
      rw [P.away_sum x (hs.1 e he) u hu hsu.1]
      unfold C
      rw [← hsplit]
      linarith only [hd,hi]
    have hb := Finset.sum_le_sum fun e he => mul_le_mul_of_nonneg_left (row e he) (hw e)
    rw [P.square_sum] at hb
    let a := ∑ e ∈ s, w e • P.sing e x
    have ha : inner ℝ x a = ∑ e ∈ s, w e * ‖P.sing e x‖^2 := by
      unfold a
      rw [inner_sum]
      exact Finset.sum_congr rfl fun e he => by rw [real_inner_smul_right,P.sing_norm (hs.1 e he)]
    rw [← ha]
    apply conclude hc
    rw [ha,Finset.mul_sum]
    exact hb.trans_eq (Finset.sum_congr rfl fun e _ => mul_left_comm _ _ _)

end QuantumXY.Pauli
