import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Integer Gram certificates by fraction-free elimination

A check of each leading pivot, first-row symmetry and exact division
suffices for a certificate. No factorization or auxiliary data need to
be supplied. Each smaller matrix is materialized once, so evaluating
the checker takes cubic many integer arithmetic operations.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SectorSOS.Gram

variable {n : ℕ}

abbrev Block (n : ℕ) := Fin n → Fin n → ℤ

private abbrev CachedBlock (n : ℕ) := Vector (Vector ℤ n) n

/-- Return a concrete value so that the recursive checker can share the
rows even when the evaluator expands function-valued definitions. -/
@[noinline] private def cache (A : Block n) : CachedBlock n :=
  Vector.ofFn fun i ↦ Vector.ofFn (A i)

private def read (v : CachedBlock n) : Block n := fun i j ↦ v[i.val][j.val]

def materialize (A : Block n) : Block n := read (cache A)

@[simp] theorem materialize_apply (A : Block n) (i j : Fin n) :
    materialize A i j = A i j := by simp [materialize, read, cache]

def minor (A : Block (n+1)) (i j : Fin n) : ℤ :=
  A 0 0 * A i.succ j.succ - A i.succ 0 * A 0 j.succ

def nextBlock (A : Block (n+1)) (d : ℤ) : Block n :=
  materialize fun i j ↦ minor A i j / d

def checkAux : (n : ℕ) → ℤ → Block n → Bool
  | 0, _, _ => true
  | n+1, d, A =>
    let B := nextBlock A d
    decide (0 < A 0 0) &&
      decide (∀ i : Fin n, A i.succ 0 = A 0 i.succ) &&
      decide (∀ i j : Fin n, d * B i j = minor A i j) &&
      checkAux n (A 0 0) B

/-- Keep the matrix in a vector across each recursive call. The reference
equations above remain available for the proof by elimination. -/
private def checkCached : (n : ℕ) → ℤ → CachedBlock n → Bool
  | 0, _, _ => true
  | n+1, d, v =>
    let A := read v
    let u := cache fun i j : Fin n ↦ minor A i j / d
    decide (0 < A 0 0) &&
      decide (∀ i : Fin n, A i.succ 0 = A 0 i.succ) &&
      decide (∀ i j : Fin n, d * read u i j = minor A i j) &&
      checkCached n (A 0 0) u

private theorem checkCached_eq (n : ℕ) (d : ℤ) (v : CachedBlock n) :
    checkCached n d v = checkAux n d (read v) := by
  induction n generalizing d with
  | zero => rfl
  | succ n ih =>
    simp only [checkCached, checkAux, ih, nextBlock, materialize]
    rfl

def check (A : Block n) : Bool := checkCached n 1 (cache A)

theorem check_eq (A : Block n) : check A = checkAux n 1 (materialize A) :=
  checkCached_eq n 1 (cache A)

noncomputable def form (A : Block n) (x : Fin n → ℝ) : ℝ :=
  ∑ i, ∑ j, (A i j : ℝ) * x i * x j

private theorem split_form (A : Block (n+1)) (x : Fin (n+1) → ℝ)
    (hs : ∀ i : Fin n, A i.succ 0 = A 0 i.succ) :
    form A x = (A 0 0 : ℝ) * x 0 * x 0 +
      2*x 0*(∑ i : Fin n, (A 0 i.succ : ℝ)*x i.succ) +
      ∑ i : Fin n, ∑ j : Fin n, (A i.succ j.succ : ℝ) * x i.succ * x j.succ := by
  unfold form
  rw [Fin.sum_univ_succ, Fin.sum_univ_succ]
  have hex (i : Fin n) :
      (∑ j, (A i.succ j : ℝ) * x i.succ * x j) =
        (A i.succ 0 : ℝ)*x i.succ*x 0 +
          ∑ j : Fin n, (A i.succ j.succ : ℝ)*x i.succ*x j.succ := Fin.sum_univ_succ _
  simp_rw [hex]
  rw [Finset.sum_add_distrib, Finset.mul_sum]
  have he : (∑ i : Fin n, (A 0 i.succ : ℝ) * x 0 * x i.succ) +
      (∑ i : Fin n, (A i.succ 0 : ℝ) * x i.succ * x 0) =
      ∑ i : Fin n, 2*x 0*((A 0 i.succ : ℝ)*x i.succ) := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [hs i]
    ring
  linarith only [he]

private theorem step (A : Block (n+1)) (B : Block n) (d : ℤ)
    (hs : ∀ i : Fin n, A i.succ 0 = A 0 i.succ)
    (he : ∀ i j, d * B i j = minor A i j) (x : Fin (n+1) → ℝ) :
    (A 0 0 : ℝ) * form A x =
      ((A 0 0 : ℝ)*x 0 + ∑ i : Fin n, (A 0 i.succ : ℝ)*x i.succ)^2 +
      d * form B (fun i ↦ x i.succ) := by
  let z := ∑ i : Fin n, (A 0 i.succ : ℝ)*x i.succ
  have hh : (A 0 0 : ℝ)*(∑ i : Fin n, ∑ j : Fin n,
      (A i.succ j.succ : ℝ)*x i.succ*x j.succ) =
      z^2 + d*form B (fun i ↦ x i.succ) := by
    unfold z form
    rw [sq, Finset.sum_mul_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    have h := congrArg (Int.cast (R := ℝ)) (he i j)
    simp only [minor, hs, Int.cast_mul, Int.cast_sub] at h
    linear_combination -(x i.succ*x j.succ) * h
  rw [split_form A x hs, mul_add, hh]
  unfold z
  ring

private theorem sound_aux (n : ℕ) (d : ℤ) (A : Block n) (hd : 0 < d)
    (h : checkAux n d A = true) (x : Fin n → ℝ) : 0 ≤ form A x := by
  induction n generalizing d with
  | zero => simp [form]
  | succ n ih =>
    simp only [checkAux, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨⟨hp, hs⟩, he⟩, hh⟩ := h
    have hi := ih _ (nextBlock A d) hp hh (fun i ↦ x i.succ)
    have h₀ : (0 : ℝ) < A 0 0 := by exact_mod_cast hp
    apply nonneg_of_mul_nonneg_right _ h₀
    rw [step A (nextBlock A d) d hs he x]
    exact add_nonneg (sq_nonneg _) (mul_nonneg (by exact_mod_cast hd.le) hi)

theorem sound (M : Block n) (h : check M = true) (y : Fin n → ℝ) :
    0 ≤ ∑ i, ∑ j, (M i j : ℝ) * y i * y j := by
  rw [check_eq] at h
  simpa only [form, materialize_apply] using sound_aux n 1 (materialize M) one_pos h y

end Grothe.LowerAnalytic.HalfTilt.SectorSOS.Gram
