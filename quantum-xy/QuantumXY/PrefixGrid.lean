import QuantumXY.PrefixTable
import QuantumXY.PrefixMass

/-! # Sampling the Gaussian grid by cumulative probabilities

A cell starts a new interval of words. To find its left boundary we only
need the probability of the preceding rows and of a prefix of this row.
The last theorem supplies the two sampling hypotheses of `Weights.from_matrix`
using only one-dimensional interval estimates. -/

noncomputable section
namespace QuantumXY.Grid
open MeasureTheory ProbabilityTheory Set QuantumXY.Dyadic Gaussian

/-- Row-major order. The second coordinate changes fastest. -/
def rowOrder (K : ℕ) : Fin (Fintype.card (Cell K)) ≃ Cell K :=
  (finProdFinEquiv.trans (finCongr (by simp [Cell, Axis]))).symm

variable {K : ℕ}

private lemma earlier (a b : Cell K) :
    ((rowOrder K).symm b).val < ((rowOrder K).symm a).val ↔
      b.1 < a.1 ∨ (b.1 = a.1 ∧ b.2 < a.2) := by
  let n := 2*K*K+1
  change b.2.val + n*b.1.val < a.2.val + n*a.1.val ↔ _
  have gap (x y : Cell K) (h : x.1 < y.1) :
      x.2.val + n*x.1.val < y.2.val + n*y.1.val := by
    have le := Nat.mul_le_mul_left n (show x.1.val + 1 ≤ y.1.val from h)
    rw [Nat.mul_succ] at le
    have : x.2.val < n := x.2.isLt
    omega
  rcases lt_trichotomy b.1 a.1 with h | h | h
  · exact iff_of_true (gap b a h) (Or.inl h)
  · simp [h]
  · exact iff_of_false (not_lt.mpr (gap a b h).le)
      (by simp [ne_of_gt h, not_lt.mpr h.le])

/-- Three kinds of one-dimensional probabilities. All entries use the
same absolute tolerance and are clipped to the unit interval. -/
structure Intervals (K : ℕ) where
  binMass : Axis K → ℚ
  leftMass : Axis K → ℚ
  total : ℚ

def Intervals.Accurate (p : Intervals K) (ε : ℝ) : Prop :=
  (∀ i, (p.binMass i : ℝ) ∈ Icc (0:ℝ) 1) ∧
  (∀ i, (p.leftMass i : ℝ) ∈ Icc (0:ℝ) 1) ∧
  (p.total : ℝ) ∈ Icc (0:ℝ) 1 ∧
  (∀ i, |(p.binMass i : ℝ) - (gaussianReal 0 1).real (slice K i)| ≤ ε) ∧
  (∀ i, |(p.leftMass i : ℝ) - (gaussianReal 0 1).real (before K i)| ≤ ε) ∧
  |(p.total : ℝ) - (gaussianReal 0 1).real (window K)| ≤ ε

/-- Two rectangles and the overflow at the origin. -/
def Intervals.rectangles (p : Intervals K) (a : Cell K) : ℚ :=
  p.leftMass a.1 * p.total + p.binMass a.1 * p.leftMass a.2 +
    if (center K).1 < a.1 ∨ ((center K).1 = a.1 ∧ (center K).2 < a.2)
    then 1 - p.total^2 else 0

/-- Evaluate one prefix, with exact endpoints and no sum over earlier cells. -/
def Intervals.cumulative (p : Intervals K) (j : ℕ) : ℚ :=
  if j = 0 then 0 else if h : j < Fintype.card (Cell K) then
    min 1 (max 0 (p.rectangles (rowOrder K ⟨j,h⟩))) else 1

variable (V : Type*) [Fintype V]

def prefixMass (j : ℕ) : ℝ :=
  (bins V).real {b | ((rowOrder (size V)).symm b).val < j}

private lemma mass_step (i : Fin (Fintype.card (Cell (size V)))) :
    prefixMass V (i.val+1) - prefixMass V i.val =
      (bins V).real {rowOrder (size V) i} := by
  let e := rowOrder (size V)
  have split : {b | (e.symm b).val < i.val+1} =
      {b | (e.symm b).val < i.val} ∪ {e i} := by
    ext b
    simp only [mem_ofPred_eq, mem_union, mem_singleton_iff, Nat.lt_succ_iff,
      le_iff_lt_or_eq, ← Fin.ext_iff, Equiv.symm_apply_eq]
  have dis : Disjoint {b | (e.symm b).val < i.val} {e i} := by
    simp [Set.disjoint_singleton_right]
  unfold prefixMass
  rw [split, measureReal_union dis (measurableSet_singleton _), add_sub_cancel_left]

private lemma clip_error {x y ε : ℝ} (hy : y ∈ Icc (0:ℝ) 1) (h : |x-y| ≤ ε) :
    |min 1 (max 0 x) - y| ≤ ε := by
  have hn := (abs_nonneg _).trans h
  rcases hy with ⟨h0,h1⟩
  rcases abs_le.mp h with ⟨hl,hu⟩
  rw [abs_le, le_sub_iff_add_le, sub_le_iff_le_add]
  constructor
  · exact le_min (by linarith) (le_max_of_le_right (by linarith))
  · exact min_le_of_right_le (max_le (by linarith) (by linarith))

private lemma rectangles_error (p : Intervals K) {ε : ℝ} (hp : p.Accurate ε) (a : Cell K) :
    |(p.rectangles a : ℝ) - (gaussC.map (encode K)).real
      {b | b.1 < a.1 ∨ (b.1 = a.1 ∧ b.2 < a.2)}| ≤ 6*ε := by
  obtain ⟨_,hl,hw,hb,hr,ht⟩ := hp
  have rows := product_error ⟨measureReal_nonneg,measureReal_le_one⟩ hw (hr a.1) ht
  have rest := product_error ⟨measureReal_nonneg,measureReal_le_one⟩ (hl a.2) (hb a.1) (hr a.2)
  have win := product_error ⟨measureReal_nonneg,measureReal_le_one⟩ hw ht ht
  have last := combine_error rest win
    ((center K).1 < a.1 ∨ ((center K).1 = a.1 ∧ (center K).2 < a.2))
  rw [prefix_mass, Intervals.rectangles, Rat.cast_add, apply_ite (fun x : ℚ => (x : ℝ))]
  push_cast
  rw [abs_le]
  constructor <;> linarith only [(abs_le.mp rows).1, (abs_le.mp rows).2,
    (abs_le.mp last).1, (abs_le.mp last).2]

/-- Six one-dimensional errors suffice even when the prefix contains the
overflow cell. No accuracy relative to the nearest integer is needed. -/
theorem prefix_error (p : Intervals (size V))
    (hp : p.Accurate (1/(16*2^depth V))) (j : ℕ) (hj : j ≤ Fintype.card (Cell (size V))) :
    |(p.cumulative j : ℝ) - prefixMass V j| ≤ 1/(2*2^depth V) := by
  unfold Intervals.cumulative
  split
  next hz =>
    subst j
    simp [prefixMass]
  next =>
    split
    next h =>
      push_cast
      apply clip_error (y := prefixMass V j) ⟨measureReal_nonneg, measureReal_le_one⟩
      have he := rectangles_error p hp (rowOrder (size V) ⟨j,h⟩)
      simp_rw [← earlier, Equiv.symm_apply_apply] at he
      refine he.trans ?_
      field_simp
      norm_num
    next h =>
      have hall : {b | ((rowOrder (size V)).symm b).val < j} = univ :=
        Set.eq_univ_of_forall fun b => lt_of_lt_of_le (Fin.isLt _) (by omega)
      rw [prefixMass, hall, probReal_univ, Rat.cast_one, sub_self, abs_zero]
      positivity

/-- The same interval data determine the search boundaries and witness
the cell estimates. The last two conclusions are exactly `hu` and `hb`
of `Weights.from_matrix`. Only the boundaries are used during a draw. -/
theorem prefix_book (p : Intervals (size V))
    (hp : p.Accurate (1/(16*2^depth V))) :
    let u := ticket (depth V) p.binMass p.total
    let B := prefixBoundary (2^depth V) (Fintype.card (Cell (size V))) p.cumulative
    ∃ book : Book V,
      (∀ w i, book w = rowOrder (size V) i ↔ B i.val ≤ w.val ∧ w.val < B (i.val+1)) ∧
      (∀ a, |(u a:ℝ) - 2^depth V * (bins V).real {a}| ≤ 1/2) ∧
      ∀ a, (request (size V) (estimate u) a : ℝ) / 2^depth V ≤ ((coin V).map book).real {a} := by
  have hn (j : ℕ) (_ : j ≤ Fintype.card (Cell (size V))) : 0 ≤ p.cumulative j := by
    unfold Intervals.cumulative
    split_ifs
    · exact le_rfl
    · exact le_min zero_le_one (le_max_left _ _)
    · exact zero_le_one
  have hm : p.cumulative (Fintype.card (Cell (size V))) = 1 := by
    simp [Intervals.cumulative]
  obtain ⟨book,lookup,counts⟩ :=
    prefix_table (bins V) (size_pos V) (rowOrder (size V)) (prefixMass V)
      p.cumulative (mass_step V) (by simp [Intervals.cumulative]) hm hn (prefix_error V p hp)
  obtain ⟨hb,_,hw,he,_,ht⟩ := hp
  have half : (1:ℝ)/(16*2^depth V) ≤ 1/(8*2^depth V) := by
    field_simp
    norm_num
  have hu := ticket_error V p.binMass p.total hb hw (fun i => (he i).trans half) (ht.trans half)
  exact ⟨book, lookup, hu, counts _ (covers_of_estimate (bins V) (size V) _ hu)⟩

end QuantumXY.Grid
