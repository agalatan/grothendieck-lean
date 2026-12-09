import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.List.Sort
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring

/-!
# Exact sparse polynomials in the ten real sector coordinates

A word represents a product of coordinates. Sorting words and collecting
coefficients can be postponed until a comparison. The operations here
preserve evaluation at every real point, before using the sphere relation.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SectorSOS

abbrev Word := List (Fin 10)
abbrev Poly := List (Word × ℚ)

namespace Word

noncomputable def eval (w : Word) (x : Fin 10 → ℝ) : ℝ := (w.map x).prod

@[simp] theorem eval_nil (x : Fin 10 → ℝ) : eval [] x = 1 := by simp [eval]

@[simp] theorem eval_cons (i : Fin 10) (w : Word) (x : Fin 10 → ℝ) :
    eval (i :: w) x = x i * eval w x := by simp [eval]

@[simp] theorem eval_append (u v : Word) (x : Fin 10 → ℝ) :
    eval (u ++ v) x = eval u x * eval v x := by simp [eval]

theorem eval_perm {u v : Word} (h : u.Perm v) (x : Fin 10 → ℝ) :
    eval u x = eval v x := (h.map x).prod_eq

def sort (w : Word) : Word := w.mergeSort (fun i j ↦ decide (i ≤ j))

@[simp] theorem eval_sort (w : Word) (x : Fin 10 → ℝ) : eval (sort w) x = eval w x :=
  eval_perm (List.mergeSort_perm _ _) x

end Word

namespace Poly

noncomputable def eval (p : Poly) (x : Fin 10 → ℝ) : ℝ :=
  (p.map fun t ↦ (t.2 : ℝ) * Word.eval t.1 x).sum

def const (a : ℚ) : Poly := [([], a)]
def var (i : Fin 10) : Poly := [([i], 1)]
def add (p q : Poly) : Poly := p ++ q
def scale (a : ℚ) (p : Poly) : Poly := p.map fun t ↦ (t.1, a*t.2)
def sub (p q : Poly) : Poly := add p (scale (-1) q)
def sum (ps : List Poly) : Poly := ps.flatten

def mulTerm (t : Word × ℚ) (q : Poly) : Poly :=
  q.map fun u ↦ (t.1 ++ u.1, t.2*u.2)

def mul (p q : Poly) : Poly := p.flatMap fun t ↦ mulTerm t q

def pow (p : Poly) : ℕ → Poly
  | 0 => const 1
  | k+1 => mul (pow p k) p

@[simp] theorem eval_nil (x : Fin 10 → ℝ) : eval [] x = 0 := by simp [eval]

@[simp] theorem eval_cons (t : Word × ℚ) (p : Poly) (x : Fin 10 → ℝ) :
    eval (t :: p) x = (t.2 : ℝ)*Word.eval t.1 x + eval p x := by simp [eval]

@[simp] theorem eval_const (a : ℚ) (x : Fin 10 → ℝ) : eval (const a) x = a := by
  simp [const]

@[simp] theorem eval_var (i : Fin 10) (x : Fin 10 → ℝ) : eval (var i) x = x i := by
  simp [var]

@[simp] theorem eval_append (p q : Poly) (x : Fin 10 → ℝ) :
    eval (p ++ q) x = eval p x + eval q x := by simp [eval]

@[simp] theorem eval_add (p q : Poly) (x : Fin 10 → ℝ) :
    eval (add p q) x = eval p x + eval q x := eval_append p q x

@[simp] theorem eval_scale (a : ℚ) (p : Poly) (x : Fin 10 → ℝ) :
    eval (scale a p) x = a * eval p x := by
  induction p with
  | nil => simp [scale]
  | cons t p ih =>
    rw [show scale a (t :: p) = (t.1, a*t.2) :: scale a p from rfl, eval_cons, eval_cons, ih]
    simp only [Rat.cast_mul]
    ring

@[simp] theorem eval_sub (p q : Poly) (x : Fin 10 → ℝ) :
    eval (sub p q) x = eval p x - eval q x := by simp [sub, sub_eq_add_neg]

@[simp] theorem eval_sum (ps : List Poly) (x : Fin 10 → ℝ) :
    eval (sum ps) x = (ps.map (fun p ↦ eval p x)).sum := by
  induction ps with
  | nil => simp [sum]
  | cons p ps ih =>
    rw [show sum (p :: ps) = p ++ sum ps from rfl, eval_append, ih]
    simp

@[simp] theorem eval_mulTerm (t : Word × ℚ) (q : Poly) (x : Fin 10 → ℝ) :
    eval (mulTerm t q) x = (t.2 : ℝ)*Word.eval t.1 x * eval q x := by
  induction q with
  | nil => simp [mulTerm]
  | cons u q ih =>
    rw [show mulTerm t (u :: q) = (t.1 ++ u.1, t.2*u.2) :: mulTerm t q from rfl,
      eval_cons, eval_cons, ih]
    simp only [Rat.cast_mul, Word.eval_append]
    ring

@[simp] theorem eval_mul (p q : Poly) (x : Fin 10 → ℝ) :
    eval (mul p q) x = eval p x * eval q x := by
  induction p with
  | nil => simp [mul]
  | cons t p ih =>
    rw [show mul (t :: p) q = mulTerm t q ++ mul p q from rfl,
      eval_append, eval_mulTerm, ih, eval_cons, add_mul]

@[simp] theorem eval_pow (p : Poly) (k : ℕ) (x : Fin 10 → ℝ) :
    eval (pow p k) x = eval p x ^ k := by
  induction k with
  | zero => simp [pow]
  | succ k ih => rw [pow, eval_mul, ih, pow_succ]

end Poly

end Grothe.LowerAnalytic.HalfTilt.SectorSOS
