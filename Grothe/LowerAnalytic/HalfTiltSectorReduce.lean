import Grothe.LowerAnalytic.HalfTiltSectorPoly
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.Linarith

/-!
# Reduction and collection of sector polynomials

Sort each word to put the last coordinate at its right end. Replace
one pair of last coordinates by one minus the other nine squares.
One pass suffices for the Gram products used here. Every pass is valid
on the sphere, regardless of the initial degree in that coordinate.
Finally sort and combine equal coefficients. The evaluation proof for
collection works even when the input terms are in arbitrary order.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SectorSOS

namespace Word

@[simp] theorem eval_reverse (w : Word) (x : Fin 10 → ℝ) :
    eval w.reverse x = eval w x := eval_perm (List.reverse_perm w) x

end Word

namespace Poly

def missing : Poly :=
  sub (const 1) (sum (List.ofFn fun i : Fin 9 ↦ pow (var i.castSucc) 2))

theorem eval_missing (x : Fin 10 → ℝ) (hx : ∑ i, x i ^ 2 = 1) :
    eval missing x = x 9 ^ 2 := by
  simp only [missing, eval_sub, eval_const, Rat.cast_one, eval_sum, List.map_ofFn,
    Function.comp_def, eval_pow, eval_var, List.sum_ofFn]
  rw [Fin.sum_univ_castSucc] at hx
  change (∑ i : Fin 9, x i.castSucc ^ 2) + x 9 ^ 2 = 1 at hx
  linarith

def reduceRev (w : Word) : Poly :=
  match w with
  | i :: j :: t =>
    if i = 9 ∧ j = 9 then mulTerm (t.reverse, 1) missing else [(w.reverse, 1)]
  | _ => [(w.reverse, 1)]

theorem eval_reduceRev (w : Word) (x : Fin 10 → ℝ) (hx : ∑ i, x i ^ 2 = 1) :
    eval (reduceRev w) x = Word.eval w x := by
  match w with
  | [] => simp [reduceRev]
  | [_] => simp [reduceRev]
  | i :: j :: t =>
    rw [reduceRev]
    split
    · next h =>
        obtain ⟨rfl, rfl⟩ := h
        rw [eval_mulTerm, eval_missing x hx]
        simp only [Word.eval_reverse, Word.eval_cons, Rat.cast_one, one_mul]
        ring
    · simp only [eval_cons, Word.eval_reverse, Rat.cast_one, one_mul, eval_nil, add_zero]

def reduce (p : Poly) : Poly :=
  p.flatMap fun t ↦ scale t.2 (reduceRev (Word.sort t.1).reverse)

theorem eval_reduce (p : Poly) (x : Fin 10 → ℝ) (hx : ∑ i, x i ^ 2 = 1) :
    eval (reduce p) x = eval p x := by
  induction p with
  | nil => simp [reduce]
  | cons t p ih =>
    rw [show reduce (t :: p) = scale t.2 (reduceRev (Word.sort t.1).reverse) ++ reduce p
      from rfl, eval_append, eval_scale, eval_reduceRev _ x hx, Word.eval_reverse,
      Word.eval_sort, ih, eval_cons]

def combine (t : Word × ℚ) : Poly → Poly
  | [] => [t]
  | u :: p => if t.1 = u.1 then (u.1, t.2 + u.2) :: p else t :: u :: p

theorem eval_combine (t : Word × ℚ) (p : Poly) (x : Fin 10 → ℝ) :
    eval (combine t p) x = (t.2 : ℝ) * Word.eval t.1 x + eval p x := by
  cases p with
  | nil => simp [combine]
  | cons u p =>
    rw [combine]
    split
    · next h =>
        simp only [eval_cons, h, Rat.cast_add]
        ring
    · rw [eval_cons]

theorem eval_fold (p : Poly) (x : Fin 10 → ℝ) :
    eval (p.foldr combine []) x = eval p x := by
  induction p with
  | nil => rfl
  | cons t p ih => rw [List.foldr_cons, eval_combine, ih, eval_cons]

def ordered (p : Poly) : Poly :=
  (p.map fun t ↦ (Word.sort t.1, t.2)).mergeSort fun t u ↦ decide (t.1 ≤ u.1)

theorem eval_ordered (p : Poly) (x : Fin 10 → ℝ) : eval (ordered p) x = eval p x := by
  have he : (ordered p).Perm (p.map fun t ↦ (Word.sort t.1, t.2)) :=
    List.mergeSort_perm _ _
  unfold eval
  rw [(he.map _).sum_eq, List.map_map]
  simp only [Function.comp_def, Word.eval_sort]

def collect (p : Poly) : Poly := (ordered p).foldr combine []

@[simp] theorem eval_collect (p : Poly) (x : Fin 10 → ℝ) :
    eval (collect p) x = eval p x := by rw [collect, eval_fold, eval_ordered]

end Poly

end Grothe.LowerAnalytic.HalfTilt.SectorSOS
