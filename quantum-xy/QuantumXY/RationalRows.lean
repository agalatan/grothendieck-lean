import QuantumXY.Chord

/-! Rounding a near-optimal SDP factor to rational unit rows without
using arbitrary real comparisons on the resulting matching weights. -/

namespace QuantumXY.Chord
variable {V : Type*} [Fintype V] [DecidableEq V]

def scale (V : Type*) [Fintype V] : ℕ := 10^25 * (Fintype.card V+1)

def row (m : V → ℤ) (j : V) : ℚ := m j / (scale V : ℚ)
def pole (i : V) (m : V → ℤ) (j : V) : ℚ :=
  if j = i then if 0 ≤ row m i then 1 else -1 else 0

/-- Only rational operations on the integer input and a single sign test. -/
def decode (i : V) (m : V → ℤ) (j : V) : ℚ :=
  let d := fun k => row m k + pole i m k
  (2 * (∑ k, d k * pole i m k) / (∑ k, d k * d k)) * d j - pole i m j

noncomputable section

def realRow (q : V → ℚ) : EuclideanSpace ℝ V := WithLp.toLp 2 fun j => (q j : ℝ)

omit [Fintype V] [DecidableEq V] in
lemma realRow_apply (q : V → ℚ) (j : V) : realRow q j = (q j : ℝ) := rfl

theorem decode_eq (i : V) (m : V → ℤ) :
    realRow (decode i m) = restore (realRow (pole i m)) (realRow (row m)) := by
  ext j
  unfold restore
  rw [← real_inner_self_eq_norm_sq]
  simp only [PiLp.sub_apply,PiLp.smul_apply,PiLp.inner_apply,Real.inner_apply,
    PiLp.add_apply,realRow_apply,smul_eq_mul,decode]
  push_cast
  rfl

lemma pole_ok (i : V) (m : V → ℤ) :
    ‖realRow (pole i m)‖ = 1 ∧ 0 ≤ inner ℝ (realRow (row m)) (realRow (pole i m)) := by
  let s : ℝ := if 0 ≤ row m i then 1 else -1
  have he : realRow (pole i m) = EuclideanSpace.single i s := by
    ext j
    by_cases hj : j = i <;> by_cases hi : 0 ≤ row m i <;>
      simp [realRow_apply,pole,EuclideanSpace.single,s,hj,hi]
  rw [he,EuclideanSpace.inner_single_right,realRow_apply]
  constructor
  · rw [EuclideanSpace.single,PiLp.norm_single]
    unfold s
    split <;> norm_num
  simp only [starRingEnd_apply,star_trivial]
  unfold s
  split
  next h => rw [one_mul]; exact_mod_cast h
  next h => rw [neg_one_mul,neg_nonneg]; exact_mod_cast (le_of_not_ge h)

theorem decode_unit (i : V) (m : V → ℤ) : ‖realRow (decode i m)‖ = 1 := by
  rw [decode_eq]
  exact unit (pole_ok i m).1 (pole_ok i m).2

omit [DecidableEq V] in
lemma error (z : EuclideanSpace ℝ V) (h : ∀ j, |z j| ≤ 1 / (scale V : ℝ)) :
    ‖z‖ ≤ 1/10^25 := by
  have he : ‖z‖^2 = ∑ j, |z j|^2 := by
    rw [← real_inner_self_eq_norm_sq]
    simp only [PiLp.inner_apply,Real.inner_apply,sq_abs,← sq]
  have hl : ∑ j, |z j| ≤ 1/(10:ℝ)^25 := by
    refine (Finset.sum_le_sum (fun j _ => h j)).trans ?_
    rw [Finset.sum_const,Finset.card_univ,nsmul_eq_mul,scale]
    push_cast
    field_simp
    linarith
  have hh : ‖z‖^2 ≤ (∑ j, |z j|)^2 := by
    rw [he]
    exact Finset.sum_sq_le_sq_sum_of_nonneg fun _ _ => abs_nonneg _
  nlinarith [show 0 ≤ ∑ j, |z j| by positivity]

end
end QuantumXY.Chord
